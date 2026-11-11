import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { CreateTeamDto } from './dto/create-team.dto';
import { publicUserSelect } from '../common/public-user.select';

@Injectable()
export class TeamService {
  constructor(private readonly prisma: PrismaService) {}

  // 1. Баг бүртгэх (Төрөл бүрийн хүйс болон тооны хязгаарлалттай)
  async create(createTeamDto: CreateTeamDto) {
    const { name, tournamentId, userIds } = createTeamDto;

    // Тэмцээн байгаа эсэхийг шалгах
    const tournament = await this.prisma.tournament.findUnique({
      where: { id: tournamentId },
    });

    if (!tournament) {
      throw new NotFoundException('Тэмцээн олдсонгүй!');
    }

    // Оролцох гэж буй хэрэглэгчдийг хүйсийн хамт татаж авах
    const users = await this.prisma.user.findMany({
      where: { id: { in: userIds } },
    });

    if (users.length !== userIds.length) {
      throw new BadRequestException('Зарим хэрэглэгч системд олдсонгүй!');
    }

    // Эрэгтэй болон эмэгтэй гишүүдийн тоог тоолох
    const maleCount = users.filter((u) => u.gender === 'MALE').length;
    const femaleCount = users.filter((u) => u.gender === 'FEMALE').length;
    const totalCount = users.length;

    // Тэмцээний төрлөөр нь дүрэм шалгах
    switch (tournament.type) {
      case 'MENS_SINGLES':
        if (totalCount !== 1 || maleCount !== 1) {
          throw new BadRequestException('Эрэгтэй ганцаарчилсан төрөлд яг 1 эрэгтэй гишүүн байх ёстой!');
        }
        break;

      case 'WOMENS_SINGLES':
        if (totalCount !== 1 || femaleCount !== 1) {
          throw new BadRequestException('Эмэгтэй ганцаарчилсан төрөлд яг 1 эмэгтэй гишүүн байх ёстой!');
        }
        break;

      case 'MENS_DOUBLES':
        if (totalCount !== 2 || maleCount !== 2) {
          throw new BadRequestException('Эрэгтэй хос төрөлд яг 2 эрэгтэй гишүүн байх ёстой!');
        }
        break;

      case 'WOMENS_DOUBLES':
        if (totalCount !== 2 || femaleCount !== 2) {
          throw new BadRequestException('Эмэгтэй хос төрөлд яг 2 эмэгтэй гишүүн байх ёстой!');
        }
        break;

      case 'MIXED_DOUBLES':
        if (totalCount !== 2 || maleCount !== 1 || femaleCount !== 1) {
          throw new BadRequestException('Холимог хос төрөлд яг 1 эрэгтэй, 1 эмэгтэй гишүүн байх ёстой!');
        }
        break;

      case 'MENS_TEAM':
        if (totalCount < 3 || totalCount > 6 || maleCount !== totalCount) {
          throw new BadRequestException('Эрэгтэй багийн төрөлд 3-6 гишүүн байх бөгөөд бүгд эрэгтэй байх ёстой!');
        }
        break;

      case 'WOMENS_TEAM':
        if (totalCount < 3 || totalCount > 6 || femaleCount !== totalCount) {
          throw new BadRequestException('Эмэгтэй багийн төрөлд 3-6 гишүүн байх бөгөөд бүгд эмэгтэй байх ёстой!');
        }
        break;

      case 'MIXED_TEAM':
        if (totalCount !== 6 || maleCount !== 3 || femaleCount !== 3) {
          throw new BadRequestException('Холимог багийн төрөлд яг 6 гишүүн (3 эрэгтэй, 3 эмэгтэй) байх ёстой!');
        }
        break;

      default:
        throw new BadRequestException('Тэмцээний төрөл тодорхойгүй байна!');
    }

    // Дүрэм зөрчөөгүй бол багийг гишүүдийн хамт үүсгэх
    return this.prisma.team.create({
      data: {
        name,
        tournamentId,
        members: {
          create: userIds.map((userId) => ({
            userId,
          })),
        },
      },
      include: {
        members: {
          include: {
            user: { select: publicUserSelect },
          },
        },
      },
    });
  }

  // 2. Тухайн тэмцээний бүх багуудыг авах
  async findByTournament(tournamentId: string) {
    return this.prisma.team.findMany({
      where: { tournamentId },
      include: {
        members: {
          include: {
            user: { select: publicUserSelect },
          },
        },
      },
    });
  }

  // 3. Үүссэн баг руу шинэ гишүүн (тоглогч) нэмэх
  async addMemberToTeam(teamId: string, userId: string) {
    const team = await this.prisma.team.findUnique({
      where: { id: teamId },
    });

    if (!team) {
      throw new NotFoundException('Баг олдсонгүй!');
    }

    return this.prisma.teamMember.create({
      data: {
        teamId,
        userId,
      },
      include: {
        user: { select: publicUserSelect },
      },
    });
  }

  // 4. Тухайн багийн бүх гишүүдийн жагсаалтыг авах
  async getTeamMembers(teamId: string) {
    const team = await this.prisma.team.findUnique({
      where: { id: teamId },
    });

    if (!team) {
      throw new NotFoundException('Баг олдсонгүй!');
    }

    return this.prisma.teamMember.findMany({
      where: { teamId },
      include: {
        user: { select: publicUserSelect },
      },
    });
  }
  // Сугалааны дагуу багийг тодорхой хэсэгт оноох (Жишээ нь: A, B, C)
  async assignGroup(teamId: string, groupName: string) {
    const team = await this.prisma.team.findUnique({
      where: { id: teamId },
    });

    if (!team) {
      throw new NotFoundException('Баг олдсонгүй!');
    }

    return this.prisma.team.update({
      where: { id: teamId },
      data: { groupName }, // Сугалаагаар таарсан хэсгийн нэрийг хадгалах
    });
  }
}