import { ForbiddenException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { MatchService } from './match.service';

describe('MatchService offline scoring', () => {
  let service: MatchService;
  let transaction: {
    match: { findUnique: jest.Mock; updateMany: jest.Mock };
    scorerLease: { findUnique: jest.Mock; deleteMany: jest.Mock };
    scorerTakeoverAudit: { findFirst: jest.Mock };
    offlineScoreConflict: {
      findFirst: jest.Mock;
      create: jest.Mock;
      update: jest.Mock;
    };
    offlineSyncReceipt: { findUnique: jest.Mock; create: jest.Mock };
    offlineScoreAudit: { create: jest.Mock };
  };
  let prisma: { $transaction: jest.Mock };

  const match = {
    id: 'match-1',
    version: 4,
    status: 'ONGOING',
    gamesWonTeam1: 2,
    gamesWonTeam2: 1,
    team1Id: 'team-1',
    team2Id: 'team-2',
  };

  beforeEach(() => {
    transaction = {
      match: {
        findUnique: jest.fn().mockResolvedValue(match),
        updateMany: jest.fn().mockResolvedValue({ count: 1 }),
      },
      scorerLease: {
        findUnique: jest.fn().mockResolvedValue({
          matchId: 'match-1',
          userId: 'referee-1',
          deviceId: 'device-1',
        }),
        deleteMany: jest.fn(),
      },
      scorerTakeoverAudit: { findFirst: jest.fn().mockResolvedValue(null) },
      offlineScoreConflict: {
        findFirst: jest.fn().mockResolvedValue(null),
        create: jest.fn().mockResolvedValue({ id: 'conflict-1' }),
        update: jest.fn(),
      },
      offlineSyncReceipt: {
        findUnique: jest.fn().mockResolvedValue(null),
        create: jest.fn(),
      },
      offlineScoreAudit: { create: jest.fn() },
    };
    prisma = {
      $transaction: jest.fn((work: (tx: typeof transaction) => unknown) =>
        work(transaction),
      ),
    };
    service = new MatchService(prisma as unknown as PrismaService);
  });

  it('records an idempotent retry receipt and applies a matching version only once', async () => {
    const savedMatch = { ...match, version: 5, gamesWonTeam1: 3 };
    transaction.match.findUnique
      .mockResolvedValueOnce(match)
      .mockResolvedValueOnce(savedMatch);
    transaction.offlineSyncReceipt.create.mockImplementation(
      async ({ data }: { data: Record<string, unknown> }) => {
        transaction.offlineSyncReceipt.findUnique.mockResolvedValue({
          ...data,
        });
        return data;
      },
    );

    const input = {
      deviceId: 'device-1',
      baseVersion: 4,
      gamesWonTeam1: 3,
      gamesWonTeam2: 1,
      finished: false,
      requestId: 'request-1',
    };
    const first = await service.syncOfflineScore('match-1', 'referee-1', input);
    const retry = await service.syncOfflineScore('match-1', 'referee-1', input);

    expect(first).toEqual({ state: 'SYNCED', match: savedMatch });
    expect(retry).toEqual(first);
    expect(transaction.match.updateMany).toHaveBeenCalledTimes(1);
    expect(transaction.offlineSyncReceipt.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          matchId: 'match-1',
          userId: 'referee-1',
          requestId: 'request-1',
        }),
      }),
    );
  });

  it('does not allow another device to create an offline conflict', async () => {
    transaction.scorerLease.findUnique.mockResolvedValue({
      matchId: 'match-1',
      userId: 'referee-1',
      deviceId: 'current-device',
    });

    await expect(
      service.checkOfflineSync('match-1', 'referee-1', {
        deviceId: 'other-device',
        baseVersion: 1,
        gamesWonTeam1: 3,
        gamesWonTeam2: 1,
        finished: false,
      }),
    ).rejects.toBeInstanceOf(ForbiddenException);
    expect(transaction.offlineScoreConflict.create).not.toHaveBeenCalled();
  });

  it('records both results when the active scorer has a stale version', async () => {
    transaction.match.findUnique.mockResolvedValue({
      ...match,
      version: 5,
    });

    const response = await service.checkOfflineSync('match-1', 'referee-1', {
      deviceId: 'device-1',
      baseVersion: 4,
      gamesWonTeam1: 4,
      gamesWonTeam2: 1,
      finished: true,
    });

    expect(response).toEqual({
      state: 'CONFLICT_PENDING',
      conflictId: 'conflict-1',
    });
    expect(transaction.offlineScoreConflict.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          originalOfflineResult: {
            gamesWonTeam1: 4,
            gamesWonTeam2: 1,
            finished: true,
          },
          originalServerResult: {
            gamesWonTeam1: 2,
            gamesWonTeam2: 1,
            finished: false,
          },
        }),
      }),
    );
    expect(transaction.match.updateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          status: 'CONFLICT_PENDING',
          version: { increment: 1 },
        }),
      }),
    );
  });

  it('turns a former scorer device upload into a conflict after admin takeover', async () => {
    transaction.scorerLease.findUnique.mockResolvedValue({
      matchId: 'match-1',
      userId: 'referee-2',
      deviceId: 'new-device',
    });
    transaction.scorerTakeoverAudit.findFirst.mockResolvedValue({
      id: 'takeover-1',
    });

    const response = await service.checkOfflineSync('match-1', 'referee-1', {
      deviceId: 'device-1',
      baseVersion: 4,
      gamesWonTeam1: 3,
      gamesWonTeam2: 1,
      finished: false,
    });

    expect(response).toEqual({
      state: 'CONFLICT_PENDING',
      conflictId: 'conflict-1',
    });
    expect(transaction.match.updateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ status: 'CONFLICT_PENDING' }),
      }),
    );
  });

  it('stores the three distinct result values and mandatory explanation in the audit', async () => {
    const pendingMatch = {
      ...match,
      status: 'CONFLICT_PENDING',
      version: 5,
    };
    const conflict = {
      id: 'conflict-1',
      originalOfflineResult: {
        gamesWonTeam1: 3,
        gamesWonTeam2: 1,
        finished: true,
      },
      originalServerResult: {
        gamesWonTeam1: 1,
        gamesWonTeam2: 1,
        finished: false,
      },
    };
    transaction.match.findUnique
      .mockResolvedValueOnce(pendingMatch)
      .mockResolvedValueOnce({
        ...pendingMatch,
        status: 'COMPLETED',
        version: 6,
      });
    transaction.offlineScoreConflict.findFirst.mockResolvedValue(conflict);

    await service.resolveOfflineConflict(
      'match-1',
      'admin-1',
      'SERVER',
      'Server score was observed by the court official.',
    );

    expect(transaction.match.updateMany).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          gamesWonTeam1: 1,
          gamesWonTeam2: 1,
          winnerId: null,
          status: 'COMPLETED',
        }),
      }),
    );
    expect(transaction.offlineScoreAudit.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({
          matchId: 'match-1',
          originalOfflineResult: conflict.originalOfflineResult,
          originalServerResult: conflict.originalServerResult,
          adminSelectedAuthoritativeResult: conflict.originalServerResult,
          adminId: 'admin-1',
          mandatoryExplanation:
            'Server score was observed by the court official.',
        }),
      }),
    );
    expect(transaction.scorerLease.deleteMany).toHaveBeenCalledWith({
      where: { matchId: 'match-1' },
    });
  });
});
