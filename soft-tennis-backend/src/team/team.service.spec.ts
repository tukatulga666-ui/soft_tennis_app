import { Test, TestingModule } from '@nestjs/testing';
import { TeamService } from './team.service';
import { PrismaService } from '../prisma/prisma.service';
import { publicUserSelect } from '../common/public-user.select';

describe('TeamService', () => {
  let service: TeamService;
  const prisma = {
    team: {
      findMany: jest.fn(),
    },
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        TeamService,
        { provide: PrismaService, useValue: prisma },
      ],
    }).compile();

    service = module.get<TeamService>(TeamService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  it('only selects public user fields for team members', async () => {
    prisma.team.findMany.mockResolvedValue([]);

    await service.findByTournament('tournament-id');

    expect(prisma.team.findMany).toHaveBeenCalledWith({
      where: { tournamentId: 'tournament-id' },
      include: {
        members: {
          include: {
            user: { select: publicUserSelect },
          },
        },
      },
    });
    expect(publicUserSelect).not.toHaveProperty('password');
  });
});
