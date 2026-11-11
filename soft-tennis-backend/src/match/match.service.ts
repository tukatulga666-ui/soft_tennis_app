import {
  BadRequestException,
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import {
  OfflineResultDto,
  OfflineSyncCheckDto,
  OnlineScoreDto,
  ScorerTakeoverDto,
} from './dto/offline-scoring.dto';

interface ScoreResult {
  gamesWonTeam1: number;
  gamesWonTeam2: number;
  finished: boolean;
}

interface SyncInput extends ScoreResult {
  baseVersion: number;
  deviceId: string;
  requestId: string;
}

function jsonResult(result: ScoreResult): Prisma.InputJsonObject {
  return {
    gamesWonTeam1: result.gamesWonTeam1,
    gamesWonTeam2: result.gamesWonTeam2,
    finished: result.finished,
  };
}

function readScoreResult(value: Prisma.JsonValue): ScoreResult {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    throw new BadRequestException(
      'Offline үр дүнгийн хадгалсан өгөгдөл буруу байна.',
    );
  }
  const score = value as Prisma.JsonObject;
  if (
    typeof score.gamesWonTeam1 !== 'number' ||
    typeof score.gamesWonTeam2 !== 'number' ||
    typeof score.finished !== 'boolean'
  ) {
    throw new BadRequestException(
      'Offline үр дүнгийн хадгалсан өгөгдөл буруу байна.',
    );
  }
  return {
    gamesWonTeam1: score.gamesWonTeam1,
    gamesWonTeam2: score.gamesWonTeam2,
    finished: score.finished,
  };
}

@Injectable()
export class MatchService {
  constructor(private prisma: PrismaService) {}

  private async serializable<T>(
    work: (transaction: Prisma.TransactionClient) => Promise<T>,
  ): Promise<T> {
    for (let attempt = 0; attempt < 3; attempt += 1) {
      try {
        return await this.prisma.$transaction(work, {
          isolationLevel: Prisma.TransactionIsolationLevel.Serializable,
        });
      } catch (error) {
        if (
          !(error instanceof Prisma.PrismaClientKnownRequestError) ||
          error.code !== 'P2034' ||
          attempt === 2
        ) {
          throw error;
        }
      }
    }
    throw new ConflictException(
      'Тоглолтын өгөгдөл зэрэг өөрчлөгдсөн тул дахин оролдоно уу.',
    );
  }

  private validateResult(input: OfflineResultDto): ScoreResult {
    if (
      !Number.isInteger(input.gamesWonTeam1) ||
      input.gamesWonTeam1 < 0 ||
      !Number.isInteger(input.gamesWonTeam2) ||
      input.gamesWonTeam2 < 0 ||
      !Number.isInteger(input.baseVersion) ||
      input.baseVersion < 0 ||
      typeof input.deviceId !== 'string' ||
      input.deviceId.trim().length === 0 ||
      typeof input.finished !== 'boolean'
    ) {
      throw new BadRequestException('Offline онооны мэдээлэл буруу байна.');
    }
    if (input.finished && input.gamesWonTeam1 === input.gamesWonTeam2) {
      throw new BadRequestException(
        'Тэнцүү оноотой үр дүнг албан ёсоор дуусгах боломжгүй.',
      );
    }
    return {
      gamesWonTeam1: input.gamesWonTeam1,
      gamesWonTeam2: input.gamesWonTeam2,
      finished: input.finished,
    };
  }

  private async requireMatch(
    transaction: Prisma.TransactionClient,
    matchId: string,
  ) {
    const match = await transaction.match.findUnique({
      where: { id: matchId },
    });
    if (!match) {
      throw new NotFoundException('Тоглолт олдсонгүй.');
    }
    return match;
  }

  private async recordConflict(
    transaction: Prisma.TransactionClient,
    match: Awaited<ReturnType<MatchService['requireMatch']>>,
    scorerId: string,
    input: Pick<OfflineResultDto, 'deviceId' | 'baseVersion'>,
    result: ScoreResult,
  ) {
    const existing = await transaction.offlineScoreConflict.findFirst({
      where: { matchId: match.id, resolvedAt: null },
    });
    if (existing) {
      return existing;
    }
    const conflict = await transaction.offlineScoreConflict.create({
      data: {
        matchId: match.id,
        scorerId,
        deviceId: input.deviceId,
        baseVersion: input.baseVersion,
        originalOfflineResult: jsonResult(result),
        originalServerResult: jsonResult({
          gamesWonTeam1: match.gamesWonTeam1,
          gamesWonTeam2: match.gamesWonTeam2,
          finished: match.status === 'COMPLETED' || match.status === 'FINISHED',
        }),
      },
    });
    const update = await transaction.match.updateMany({
      where: {
        id: match.id,
        version: match.version,
        status: { not: 'CONFLICT_PENDING' },
      },
      data: { status: 'CONFLICT_PENDING', version: { increment: 1 } },
    });
    if (update.count !== 1) {
      throw new ConflictException(
        'Тоглолт зэрэг өөрчлөгдсөн тул sync-ийг дахин шалгана уу.',
      );
    }
    return conflict;
  }

  private async requireLease(
    transaction: Prisma.TransactionClient,
    matchId: string,
    userId: string,
    deviceId: string,
  ) {
    const lease = await transaction.scorerLease.findUnique({
      where: { matchId },
    });
    if (!lease || lease.userId !== userId || lease.deviceId !== deviceId) {
      throw new ForbiddenException(
        'Энэ төхөөрөмж тухайн тоглолтын идэвхтэй оноо бүртгэгч биш байна.',
      );
    }
    return lease;
  }

  private async wasLeaseTakenOver(
    transaction: Prisma.TransactionClient,
    matchId: string,
    userId: string,
    deviceId: string,
  ) {
    const takeover = await transaction.scorerTakeoverAudit.findFirst({
      where: {
        matchId,
        previousScorerId: userId,
        previousDeviceId: deviceId,
      },
      select: { id: true },
    });
    return takeover !== null;
  }

  async getMatch(matchId: string) {
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
      include: { team1: true, team2: true, tournament: true },
    });
    if (!match) {
      throw new NotFoundException('Тоглолт олдсонгүй.');
    }
    return match;
  }

  async getReferees() {
    return this.prisma.user.findMany({
      where: { role: 'REFEREE' },
      select: { id: true, name: true, email: true },
      orderBy: { name: 'asc' },
    });
  }

  async claimScorerLease(matchId: string, userId: string, deviceId: string) {
    return this.serializable(async (transaction) => {
      const match = await this.requireMatch(transaction, matchId);
      if (
        match.status === 'CONFLICT_PENDING' ||
        match.status === 'COMPLETED' ||
        match.status === 'FINISHED'
      ) {
        throw new ConflictException(
          'Энэ төлөвт scorer эрх шинээр авах боломжгүй.',
        );
      }
      const current = await transaction.scorerLease.findUnique({
        where: { matchId },
      });
      if (current) {
        if (current.userId === userId && current.deviceId === deviceId) {
          return { state: 'CLAIMED', version: match.version, lease: current };
        }
        if (current.userId === userId && current.deviceId === null) {
          const lease = await transaction.scorerLease.update({
            where: { matchId },
            data: { deviceId },
          });
          return { state: 'CLAIMED', version: match.version, lease };
        }
        throw new ConflictException(
          'Өөр оноо бүртгэгч энэ тоглолтыг эзэмшиж байна.',
        );
      }
      const lease = await transaction.scorerLease.create({
        data: { matchId, userId, deviceId },
      });
      return { state: 'CLAIMED', version: match.version, lease };
    });
  }

  async releaseScorerLease(matchId: string, userId: string, deviceId: string) {
    return this.serializable(async (transaction) => {
      const match = await this.requireMatch(transaction, matchId);
      if (match.status === 'CONFLICT_PENDING') {
        throw new ConflictException(
          'Conflict шийдэгдэх хүртэл scorer эрхийг өөрчлөх боломжгүй.',
        );
      }
      const deleted = await transaction.scorerLease.deleteMany({
        where: { matchId, userId, deviceId },
      });
      if (deleted.count !== 1) {
        throw new ForbiddenException(
          'Энэ төхөөрөмж scorer эрхийг эзэмшдэггүй.',
        );
      }
      return { state: 'RELEASED' };
    });
  }

  async takeoverScorerLease(
    matchId: string,
    adminId: string,
    input: ScorerTakeoverDto,
  ) {
    if (!input.explanation.trim()) {
      throw new BadRequestException(
        'Takeover-ийн тайлбар заавал шаардлагатай.',
      );
    }
    return this.serializable(async (transaction) => {
      const match = await this.requireMatch(transaction, matchId);
      if (
        match.status === 'CONFLICT_PENDING' ||
        match.status === 'COMPLETED' ||
        match.status === 'FINISHED'
      ) {
        throw new ConflictException(
          'Энэ төлөвт scorer эрхийг өөрчлөх боломжгүй.',
        );
      }
      const referee = await transaction.user.findUnique({
        where: { id: input.newScorerId },
        select: { id: true, role: true },
      });
      if (!referee || referee.role !== 'REFEREE') {
        throw new BadRequestException(
          'Шинэ оноо бүртгэгч нь бүртгэлтэй шүүгч байх ёстой.',
        );
      }
      const oldLease = await transaction.scorerLease.findUnique({
        where: { matchId },
      });
      await transaction.scorerLease.upsert({
        where: { matchId },
        create: {
          matchId,
          userId: input.newScorerId,
          deviceId: null,
        },
        update: {
          userId: input.newScorerId,
          deviceId: null,
        },
      });
      await transaction.scorerTakeoverAudit.create({
        data: {
          matchId,
          previousScorerId: oldLease?.userId,
          previousDeviceId: oldLease?.deviceId,
          newScorerId: input.newScorerId,
          adminId,
          explanation: input.explanation.trim(),
        },
      });
      const updated = await transaction.match.updateMany({
        where: { id: matchId, version: match.version },
        data: { version: { increment: 1 } },
      });
      if (updated.count !== 1) {
        throw new ConflictException(
          'Тоглолт зэрэг өөрчлөгдсөн тул takeover-ийг дахин оролдоно уу.',
        );
      }
      return { state: 'TAKEN_OVER', version: match.version + 1 };
    });
  }

  async checkOfflineSync(
    matchId: string,
    scorerId: string,
    input: OfflineSyncCheckDto,
  ) {
    const result = this.validateResult(input);
    return this.serializable(async (transaction) => {
      if (input.requestId) {
        const receipt = await transaction.offlineSyncReceipt.findUnique({
          where: {
            userId_requestId: { userId: scorerId, requestId: input.requestId },
          },
        });
        if (receipt) {
          if (receipt.matchId !== matchId) {
            throw new ConflictException(
              'Sync request ID өөр тоглолтод ашиглагдсан байна.',
            );
          }
          const response = receipt.response as Prisma.JsonObject;
          if (response.state === 'CONFLICT_PENDING') return response;
          return { state: 'READY', serverVersion: input.baseVersion };
        }
      }
      const match = await this.requireMatch(transaction, matchId);
      const lease = await transaction.scorerLease.findUnique({
        where: { matchId },
      });
      const ownsLease =
        lease?.userId === scorerId && lease.deviceId === input.deviceId;
      const wasTakenOver = ownsLease
        ? false
        : await this.wasLeaseTakenOver(
            transaction,
            matchId,
            scorerId,
            input.deviceId,
          );
      if (!ownsLease && !wasTakenOver) {
        throw new ForbiddenException(
          'Энэ төхөөрөмж өмнө нь тухайн тоглолтын scorer байгаагүй байна.',
        );
      }
      if (match.status === 'CONFLICT_PENDING') {
        const conflict = await transaction.offlineScoreConflict.findFirst({
          where: { matchId, resolvedAt: null },
        });
        return { state: 'CONFLICT_PENDING', conflictId: conflict?.id };
      }
      if (wasTakenOver || input.baseVersion !== match.version) {
        const conflict = await this.recordConflict(
          transaction,
          match,
          scorerId,
          input,
          result,
        );
        return { state: 'CONFLICT_PENDING', conflictId: conflict.id };
      }
      return { state: 'READY', serverVersion: match.version };
    });
  }

  async syncOfflineScore(matchId: string, scorerId: string, input: SyncInput) {
    const result = this.validateResult(input);
    return this.serializable(async (transaction) => {
      const receipt = await transaction.offlineSyncReceipt.findUnique({
        where: {
          userId_requestId: { userId: scorerId, requestId: input.requestId },
        },
      });
      if (receipt) {
        if (receipt.matchId !== matchId) {
          throw new ConflictException(
            'Sync request ID өөр тоглолтод ашиглагдсан байна.',
          );
        }
        return receipt.response;
      }
      const match = await this.requireMatch(transaction, matchId);
      const lease = await transaction.scorerLease.findUnique({
        where: { matchId },
      });
      const ownsLease =
        lease?.userId === scorerId && lease.deviceId === input.deviceId;
      const wasTakenOver = ownsLease
        ? false
        : await this.wasLeaseTakenOver(
            transaction,
            matchId,
            scorerId,
            input.deviceId,
          );
      if (!ownsLease && !wasTakenOver) {
        throw new ForbiddenException(
          'Энэ төхөөрөмж өмнө нь тухайн тоглолтын scorer байгаагүй байна.',
        );
      }
      if (match.status === 'CONFLICT_PENDING') {
        const conflict = await transaction.offlineScoreConflict.findFirst({
          where: { matchId, resolvedAt: null },
        });
        const response = {
          state: 'CONFLICT_PENDING',
          conflictId: conflict?.id,
        };
        await transaction.offlineSyncReceipt.create({
          data: {
            matchId,
            userId: scorerId,
            requestId: input.requestId,
            response,
          },
        });
        return response;
      }
      if (wasTakenOver || input.baseVersion !== match.version) {
        const conflict = await this.recordConflict(
          transaction,
          match,
          scorerId,
          input,
          result,
        );
        const response = { state: 'CONFLICT_PENDING', conflictId: conflict.id };
        await transaction.offlineSyncReceipt.create({
          data: {
            matchId,
            userId: scorerId,
            requestId: input.requestId,
            response,
          },
        });
        return response;
      }
      if (match.status === 'COMPLETED' || match.status === 'FINISHED') {
        throw new ConflictException(
          'Дууссан тоглолтын оноог дахин sync хийх боломжгүй.',
        );
      }
      const winnerId = result.finished
        ? result.gamesWonTeam1 > result.gamesWonTeam2
          ? match.team1Id
          : match.team2Id
        : null;
      const updated = await transaction.match.updateMany({
        where: {
          id: matchId,
          version: input.baseVersion,
          status: { not: 'CONFLICT_PENDING' },
        },
        data: {
          gamesWonTeam1: result.gamesWonTeam1,
          gamesWonTeam2: result.gamesWonTeam2,
          winnerId,
          status: result.finished ? 'COMPLETED' : 'ONGOING',
          version: { increment: 1 },
        },
      });
      if (updated.count !== 1) {
        throw new ConflictException(
          'Server version өөрчлөгдсөн; offline sync дахин шалгах шаардлагатай.',
        );
      }
      const saved = await transaction.match.findUnique({
        where: { id: matchId },
      });
      const response = { state: 'SYNCED', match: saved };
      await transaction.offlineSyncReceipt.create({
        data: {
          matchId,
          userId: scorerId,
          requestId: input.requestId,
          response,
        },
      });
      return response;
    });
  }

  async updateOnlineScore(
    matchId: string,
    scorerId: string,
    input: OnlineScoreDto,
  ) {
    const result = this.validateResult(input);
    return this.serializable(async (transaction) => {
      const match = await this.requireMatch(transaction, matchId);
      if (match.status === 'CONFLICT_PENDING') {
        throw new ConflictException(
          'Conflict шийдэгдэх хүртэл оноо өөрчлөх боломжгүй.',
        );
      }
      if (
        match.status === 'COMPLETED' ||
        match.status === 'FINISHED' ||
        input.baseVersion !== match.version
      ) {
        throw new ConflictException(
          'Match өөрчлөгдсөн тул оноог дахин ачаална уу.',
        );
      }
      await this.requireLease(transaction, matchId, scorerId, input.deviceId);
      const winnerId = result.finished
        ? result.gamesWonTeam1 > result.gamesWonTeam2
          ? match.team1Id
          : match.team2Id
        : null;
      const updated = await transaction.match.updateMany({
        where: {
          id: matchId,
          version: input.baseVersion,
          status: { not: 'CONFLICT_PENDING' },
        },
        data: {
          gamesWonTeam1: result.gamesWonTeam1,
          gamesWonTeam2: result.gamesWonTeam2,
          winnerId,
          status: result.finished ? 'COMPLETED' : 'ONGOING',
          version: { increment: 1 },
        },
      });
      if (updated.count !== 1) {
        throw new ConflictException(
          'Match зэрэг өөрчлөгдсөн тул оноог дахин ачаална уу.',
        );
      }
      return {
        state: 'SYNCED',
        match: await transaction.match.findUnique({ where: { id: matchId } }),
      };
    });
  }

  async getPendingOfflineConflicts() {
    return this.prisma.offlineScoreConflict.findMany({
      where: { resolvedAt: null },
      orderBy: { createdAt: 'asc' },
      include: {
        match: { include: { team1: true, team2: true, tournament: true } },
        scorer: { select: { id: true, name: true, email: true } },
      },
    });
  }

  async getOfflineConflictStatus(
    matchId: string,
    conflictId: string,
    userId: string,
    role: string,
  ) {
    const conflict = await this.prisma.offlineScoreConflict.findFirst({
      where: { id: conflictId, matchId },
      include: { audit: true },
    });
    if (!conflict) {
      throw new NotFoundException('Offline conflict олдсонгүй.');
    }
    if (role !== 'ADMIN' && conflict.scorerId !== userId) {
      throw new ForbiddenException('Энэ conflict өөр хэрэглэгчид хамаарна.');
    }
    if (!conflict.resolvedAt || !conflict.audit) {
      return { state: 'CONFLICT_PENDING', conflictId };
    }
    return {
      state: 'RESOLVED',
      conflictId,
      authoritativeResult: conflict.audit.adminSelectedAuthoritativeResult,
      decisionDateTime: conflict.audit.decisionDateTime,
    };
  }

  async resolveOfflineConflict(
    matchId: string,
    adminId: string,
    choice: 'OFFLINE' | 'SERVER',
    explanation: string,
  ) {
    if (!explanation.trim()) {
      throw new BadRequestException('Admin-ийн тайлбар заавал шаардлагатай.');
    }
    return this.serializable(async (transaction) => {
      const match = await this.requireMatch(transaction, matchId);
      const conflict = await transaction.offlineScoreConflict.findFirst({
        where: { matchId, resolvedAt: null },
      });
      if (!conflict || match.status !== 'CONFLICT_PENDING') {
        throw new ConflictException('Шийдвэрлэх хүлээгдэж буй conflict алга.');
      }
      const selectedJson =
        choice === 'OFFLINE'
          ? conflict.originalOfflineResult
          : conflict.originalServerResult;
      const selected = readScoreResult(selectedJson);
      const score1 = selected.gamesWonTeam1;
      const score2 = selected.gamesWonTeam2;
      const winnerId =
        score1 === score2
          ? null
          : score1 > score2
            ? match.team1Id
            : match.team2Id;
      const updated = await transaction.match.updateMany({
        where: {
          id: matchId,
          version: match.version,
          status: 'CONFLICT_PENDING',
        },
        data: {
          gamesWonTeam1: score1,
          gamesWonTeam2: score2,
          winnerId,
          status: 'COMPLETED',
          version: { increment: 1 },
        },
      });
      if (updated.count !== 1) {
        throw new ConflictException(
          'Match зэрэг өөрчлөгдсөн тул conflict шийдвэрийг дахин шалгана уу.',
        );
      }
      const decidedAt = new Date();
      await transaction.offlineScoreConflict.update({
        where: { id: conflict.id },
        data: {
          resolvedAt: decidedAt,
          adminId,
          selectedResult: jsonResult(selected),
          explanation: explanation.trim(),
        },
      });
      await transaction.offlineScoreAudit.create({
        data: {
          matchId,
          conflictId: conflict.id,
          originalOfflineResult: jsonResult(
            readScoreResult(conflict.originalOfflineResult),
          ),
          originalServerResult: jsonResult(
            readScoreResult(conflict.originalServerResult),
          ),
          adminSelectedAuthoritativeResult: jsonResult(selected),
          adminId,
          decisionDateTime: decidedAt,
          mandatoryExplanation: explanation.trim(),
        },
      });
      await transaction.scorerLease.deleteMany({ where: { matchId } });
      return {
        state: 'RESOLVED',
        match: await transaction.match.findUnique({ where: { id: matchId } }),
      };
    });
  }

  // 1. Шинэ тоглолт үүсгэх (Хуваарь гаргах)
  async createMatch(data: {
    tournamentId: string;
    team1Id: string;
    team2Id: string;
  }) {
    return this.prisma.match.create({
      data: {
        tournamentId: data.tournamentId,
        team1Id: data.team1Id,
        team2Id: data.team2Id,
        status: 'PENDING', // Эхлээгүй
      },
      include: {
        team1: true,
        team2: true,
      },
    });
  }

  // 2. Тухайн тэмцээний бүх тоглолтуудыг харах
  async getMatchesByTournament(tournamentId: string) {
    return this.prisma.match.findMany({
      where: { tournamentId },
      include: {
        team1: true,
        team2: true,
      },
    });
  }

  // 3. Тоглолтын үр дүн / оноо шинэчлэх
  async updateMatchScore(
    matchId: string,
    data: {
      gamesWonTeam1: number;
      gamesWonTeam2: number;
      status: string;
      deviceId: string;
    },
    userId: string,
  ) {
    return this.serializable(async (transaction) => {
      const match = await this.requireMatch(transaction, matchId);
      if (match.status === 'CONFLICT_PENDING') {
        throw new ConflictException(
          'Conflict шийдэгдэх хүртэл оноо өөрчлөх боломжгүй.',
        );
      }
      if (match.status === 'COMPLETED' || match.status === 'FINISHED') {
        throw new ConflictException(
          'Дууссан тоглолтын оноог өөрчлөх боломжгүй.',
        );
      }
      if (
        !Number.isInteger(data.gamesWonTeam1) ||
        data.gamesWonTeam1 < 0 ||
        !Number.isInteger(data.gamesWonTeam2) ||
        data.gamesWonTeam2 < 0 ||
        !['ONGOING', 'COMPLETED'].includes(data.status)
      ) {
        throw new BadRequestException('Онооны мэдээлэл буруу байна.');
      }
      await this.requireLease(transaction, matchId, userId, data.deviceId);
      const update = await transaction.match.updateMany({
        where: {
          id: matchId,
          version: match.version,
          status: { not: 'CONFLICT_PENDING' },
        },
        data: {
          gamesWonTeam1: data.gamesWonTeam1,
          gamesWonTeam2: data.gamesWonTeam2,
          winnerId:
            data.status === 'COMPLETED'
              ? data.gamesWonTeam1 > data.gamesWonTeam2
                ? match.team1Id
                : match.team2Id
              : null,
          status: data.status,
          version: { increment: 1 },
        },
      });
      if (update.count !== 1) {
        throw new ConflictException(
          'Тоглолт зэрэг өөрчлөгдсөн тул оноог дахин шалгана уу.',
        );
      }
      return transaction.match.findUnique({ where: { id: matchId } });
    });
  }
  /**
   * Тоглолтын үр дүнг оруулах болон шинэчлэх, мөн ялагчийг дараагийн шат руу автоматаар дэвшүүлэх
   */
  async updateMatchResult(
    matchId: string,
    gamesWonTeam1: number,
    gamesWonTeam2: number,
    scoreHistory: any,
  ) {
    if (
      !Number.isInteger(gamesWonTeam1) ||
      gamesWonTeam1 < 0 ||
      !Number.isInteger(gamesWonTeam2) ||
      gamesWonTeam2 < 0 ||
      gamesWonTeam1 === gamesWonTeam2
    ) {
      throw new BadRequestException(
        'Дууссан тоглолтын оноо хүчинтэй байх ёстой.',
      );
    }

    return this.serializable(async (transaction) => {
      const match = await this.requireMatch(transaction, matchId);
      if (
        match.status === 'CONFLICT_PENDING' ||
        match.status === 'COMPLETED' ||
        match.status === 'FINISHED'
      ) {
        throw new ConflictException(
          'Энэ төлөвт тоглолтын үр дүнг өөрчлөх боломжгүй.',
        );
      }

      const winnerId =
        gamesWonTeam1 > gamesWonTeam2 ? match.team1Id : match.team2Id;
      if (!winnerId) {
        throw new BadRequestException('Тоглолтын ялагч тодорхойгүй байна.');
      }
      const updatedCount = await transaction.match.updateMany({
        where: {
          id: matchId,
          version: match.version,
          status: { not: 'CONFLICT_PENDING' },
        },
        data: {
          gamesWonTeam1,
          gamesWonTeam2,
          scoreHistory,
          status: 'FINISHED',
          winnerId,
          version: { increment: 1 },
        },
      });
      if (updatedCount.count !== 1) {
        throw new ConflictException(
          'Тоглолт зэрэг өөрчлөгдсөн тул үр дүнг дахин шалгана уу.',
        );
      }
      if (match.stage !== 'GROUP' && match.stage !== 'FINAL') {
        await this.advanceWinnerToNextStage(
          transaction,
          match.tournamentId,
          match.stage,
          matchId,
          winnerId,
        );
      }
      return {
        message:
          'Тоглолтын үр дүн амжилттай хадгалагдаж, дараагийн шат руу дэвшлээ!',
        match: await transaction.match.findUnique({ where: { id: matchId } }),
      };
    });
  }

  /**
   * Ялагч багийг дараагийн шатны тоглолтын сул суудалд байрлуулах туслах метод
   */
  private async advanceWinnerToNextStage(
    transaction: Prisma.TransactionClient,
    tournamentId: string,
    currentStage: string,
    currentMatchId: string,
    winnerId: string,
  ) {
    // Дараагийн шатыг тодорхойлох
    let nextStage = '';
    if (currentStage === 'QUARTER_FINAL') {
      nextStage = 'SEMI_FINAL';
    } else if (currentStage === 'SEMI_FINAL') {
      nextStage = 'FINAL';
    } else if (currentStage === 'PLAYOFF') {
      nextStage = 'SEMI_FINAL';
    }

    if (!nextStage) return;

    // Тухайн шатны бүх тоглолтуудыг үүссэн дарааллаар нь татаж авах
    const currentStageMatches = await transaction.match.findMany({
      where: { tournamentId, stage: currentStage },
      orderBy: { createdAt: 'asc' },
    });

    const matchIndex = currentStageMatches.findIndex(
      (m) => m.id === currentMatchId,
    );
    if (matchIndex === -1) return;

    // Дараагийн шатны тоглолтуудыг татаж авах
    const nextStageMatches = await transaction.match.findMany({
      where: { tournamentId, stage: nextStage },
      orderBy: { createdAt: 'asc' },
    });

    // Хоёр тоглолт нийлж дараагийн шатны нэг тоглолт руу орно (Жишээ нь: 0, 1 дүгээр тоглолтын ялагч дараагийн шатны 0 дэх тоглолтод орно)
    const targetMatchIndex = Math.floor(matchIndex / 2);
    const targetMatch = nextStageMatches[targetMatchIndex];

    if (targetMatch) {
      // Тэгш индекстэй бол team1Id, сондгой индекстэй бол team2Id-д ялагчийн ID-г бичих
      const isTeam1 = matchIndex % 2 === 0;

      const teamSlot = isTeam1 ? 'team1Id' : 'team2Id';
      const existingTeamId = isTeam1
        ? targetMatch.team1Id
        : targetMatch.team2Id;
      if (existingTeamId && existingTeamId !== winnerId) {
        throw new ConflictException(
          'Дараагийн шатны тоглолтын байр өөр багт эзлэгдсэн байна.',
        );
      }
      if (existingTeamId !== winnerId) {
        const updated = await transaction.match.updateMany({
          where: {
            id: targetMatch.id,
            version: targetMatch.version,
            status: { not: 'CONFLICT_PENDING' },
            [teamSlot]: null,
          },
          data: {
            [teamSlot]: winnerId,
            version: { increment: 1 },
          },
        });
        if (updated.count !== 1) {
          throw new ConflictException(
            'Дараагийн шатны тоглолт зөрчилтэй эсвэл зэрэг өөрчлөгдсөн байна.',
          );
        }
      }
    }
  }
  /**
   * Тоглолтын корт болон эхлэх цагийг оноох / шинэчлэх
   */
  async updateMatchSchedule(
    matchId: string,
    courtNumber?: number,
    startTime?: Date,
  ) {
    const match = await this.prisma.match.findUnique({
      where: { id: matchId },
    });

    if (!match) {
      throw new NotFoundException('Тоглолт олдсонгүй.');
    }
    if (match.status === 'CONFLICT_PENDING') {
      throw new ConflictException(
        'Conflict шийдэгдэх хүртэл хуваарь өөрчлөх боломжгүй.',
      );
    }

    const updated = await this.prisma.match.updateMany({
      where: {
        id: matchId,
        version: match.version,
        status: { not: 'CONFLICT_PENDING' },
      },
      data: {
        courtNumber:
          courtNumber !== undefined ? courtNumber : match.courtNumber,
        startTime: startTime !== undefined ? startTime : match.startTime,
        version: { increment: 1 },
      },
    });
    if (updated.count !== 1) {
      throw new ConflictException(
        'Match зөрчилтэй төлөвт шилжсэн тул хуваарийг дахин ачаална уу.',
      );
    }
    const updatedMatch = await this.prisma.match.findUnique({
      where: { id: matchId },
    });

    return {
      message: 'Тоглолтын хуваарь амжилттай шинэчлэгдлээ!',
      match: updatedMatch,
    };
  }
}
