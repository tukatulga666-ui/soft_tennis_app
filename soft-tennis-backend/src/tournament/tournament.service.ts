import {
  BadRequestException,
  ConflictException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateTournamentDto } from './dto/create-tournament.dto';
import { publicUserSelect } from '../common/public-user.select';

@Injectable()
export class TournamentService {
  constructor(private prisma: PrismaService) {}

  /**
   * 1. Шинэ тэмцээн үүсгэх
   */
  async create(dto: CreateTournamentDto) {
    return this.prisma.tournament.create({
      data: {
        title: dto.title,
        type: dto.type,
        maxGames: dto.maxGames ?? 7,
        startDate: new Date(dto.startDate),
        endDate: dto.endDate ? new Date(dto.endDate) : null,
      },
    });
  }

  /**
   * 2. Бүх тэмцээнийг жагсааж харах
   */
  async findAll() {
    return this.prisma.tournament.findMany({
      include: {
        teams: true,
        matches: true,
      },
    });
  }

  /**
   * 3. Тэмцээнийг ID-аар нь дэлгэрэнгүй харах
   */
  async findOne(id: string) {
    return this.prisma.tournament.findUnique({
      where: { id },
      include: {
        teams: {
          include: {
            members: {
              include: { user: { select: publicUserSelect } },
            },
          },
        },
        matches: true,
      },
    });
  }

  /**
   * 4. Багуудыг сугалаагаар хэсгүүдэд хуваарилах
   */
  async drawGroups(tournamentId: string, groupNames: string[]) {
    const teams = await this.prisma.team.findMany({
      where: { tournamentId },
    });

    if (teams.length === 0) {
      throw new NotFoundException('Тэмцээнд бүртгэлтэй баг олдсонгүй.');
    }

    const shuffledTeams = [...teams].sort(() => Math.random() - 0.5);

    let groupIndex = 0;
    const updatePromises = shuffledTeams.map((team) => {
      const targetGroup = groupNames[groupIndex % groupNames.length];
      groupIndex++;

      return this.prisma.team.update({
        where: { id: team.id },
        data: { groupName: targetGroup },
      });
    });

    await Promise.all(updatePromises);

    return {
      message: 'Багуудыг амжилттай сугалаагаар хэсгүүдэд хуваариллаа!',
      totalTeams: teams.length,
      groups: groupNames,
    };
  }

  /**
   * 5. Тэмцээний төлөвийг шинэчлэх
   */
  async updateStatus(id: string, status: string) {
    const validStatuses = ['UPCOMING', 'ONGOING', 'COMPLETED'];
    if (!validStatuses.includes(status)) {
      throw new BadRequestException(
        'Тэмцээний төлөв зөвхөн UPCOMING, ONGOING, эсвэл COMPLETED байх ёстой.',
      );
    }

    return this.prisma.tournament.update({
      where: { id },
      data: { status },
    });
  }

  /**
   * 6. Тухайн тэмцээний группийн шатны багуудын хүснэгт, эрэмбийг тооцоолох
   */
  async getGroupStandings(tournamentId: string) {
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
      include: { teams: true },
    });

    if (!tournament) {
      throw new NotFoundException('Тэмцээн олдсонгүй');
    }

    // ЗӨВХӨН хэсгийн шатны дууссан тоглолтуудыг шүүж авах
    const finishedMatches = await this.prisma.match.findMany({
      where: {
        tournamentId,
        stage: 'GROUP',
        status: 'COMPLETED',
      },
    });

    const standingsMap = new Map<string, {
      teamId: string;
      teamName: string;
      groupName: string;
      played: number;
      won: number;
      lost: number;
      gamesWon: number;
      gamesLost: number;
      gameDiff: number;
    }>();

    tournament.teams.forEach((team) => {
      standingsMap.set(team.id, {
        teamId: team.id,
        teamName: team.name ?? 'Unknown',
        groupName: team.groupName || 'Unassigned',
        played: 0,
        won: 0,
        lost: 0,
        gamesWon: 0,
        gamesLost: 0,
        gameDiff: 0,
      });
    });

    finishedMatches.forEach((match) => {
      if (!match.team1Id || !match.team2Id) return;

      const team1 = standingsMap.get(match.team1Id);
      const team2 = standingsMap.get(match.team2Id);

      if (team1 && team2) {
        team1.played += 1;
        team2.played += 1;

        team1.gamesWon += match.gamesWonTeam1;
        team1.gamesLost += match.gamesWonTeam2;
        team2.gamesWon += match.gamesWonTeam2;
        team2.gamesLost += match.gamesWonTeam1;

        if (match.winnerId && match.winnerId === team1.teamId) {
          team1.won += 1;
          team2.lost += 1;
        } else if (match.winnerId && match.winnerId === team2.teamId) {
          team2.won += 1;
          team1.lost += 1;
        }
      }
    });

    standingsMap.forEach((stats) => {
      stats.gameDiff = stats.gamesWon - stats.gamesLost;
    });

    const standings = Array.from(standingsMap.values()).sort((a, b) => {
      if (b.won !== a.won) return b.won - a.won;
      return b.gameDiff - a.gameDiff;
    });

    return {
      message: 'Группийн хүснэгт амжилттай тооцоологдлоо.',
      standings,
    };
  }

  /**
   * 7. Группийн шатны үр дүнг үндэслэн хасагдах шатны тоглолтуудыг үүсгэх
   */
  async generatePlayoffMatches(tournamentId: string) {
    const standingsData = await this.getGroupStandings(tournamentId);
    const standings = standingsData.standings;

    if (standings.length < 4) {
      throw new BadRequestException(
        'Хасагдах шат эхлүүлэхэд хангалттай баг байхгүй байна (Дор хаяж 4 баг шаардлагатай).',
      );
    }

    const stageToCreate = standings.length >= 8 ? 'QUARTER_FINAL' : 'SEMI_FINAL';

    const existingMatches = await this.prisma.match.findMany({
      where: { tournamentId, stage: stageToCreate },
    });

    if (existingMatches.length > 0) {
      throw new ConflictException(
        `Энэ тэмцээний ${stageToCreate} шат аль хэдийн үүссэн байна.`,
      );
    }

    const playoffPairs: [string, string][] = [];
    if (stageToCreate === 'SEMI_FINAL' && standings.length >= 4) {
      playoffPairs.push([standings[0].teamId, standings[3].teamId]);
      playoffPairs.push([standings[1].teamId, standings[2].teamId]);
    } else if (stageToCreate === 'QUARTER_FINAL' && standings.length >= 8) {
      playoffPairs.push([standings[0].teamId, standings[7].teamId]);
      playoffPairs.push([standings[3].teamId, standings[4].teamId]);
      playoffPairs.push([standings[1].teamId, standings[6].teamId]);
      playoffPairs.push([standings[2].teamId, standings[5].teamId]);
    }

    const createdMatches = [];
    for (const pair of playoffPairs) {
      const newMatch = await this.prisma.match.create({
        data: {
          tournamentId,
          stage: stageToCreate,
          team1Id: pair[0],
          team2Id: pair[1],
          status: 'PENDING',
        },
      });
      createdMatches.push(newMatch);
    }

    return {
      message: `${stageToCreate} шатны тоглолтууд амжилттай үүсгэгдлээ!`,
      matches: createdMatches,
    };
  }
  async getTournamentStandings(id: string) {
    // Тухайн тэмцээний хүснэгт / standings мэдээллийг буцаах логик
    // Жишээ нь Prisma ашиглаж байгаа бол:
    return this.prisma.match.findMany({
      where: { tournamentId: id },
      include: { team1: true, team2: true },
    });
  }
}