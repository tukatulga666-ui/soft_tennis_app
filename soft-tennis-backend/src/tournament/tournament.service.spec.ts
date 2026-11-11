import { Test, TestingModule } from '@nestjs/testing';
import { TournamentService } from './tournament.service';
import { PrismaService } from '../prisma/prisma.service';
import { publicUserSelect } from '../common/public-user.select';

describe('TournamentService', () => {
  let service: TournamentService;
  const prisma = {
    tournament: {
      findUnique: jest.fn(),
    },
  };

  beforeEach(async () => {
    jest.clearAllMocks();
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        TournamentService,
        { provide: PrismaService, useValue: prisma },
      ],
    }).compile();

    service = module.get<TournamentService>(TournamentService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  it('only selects public user fields in tournament details', async () => {
    prisma.tournament.findUnique.mockResolvedValue(null);

    await service.findOne('tournament-id');

    expect(prisma.tournament.findUnique).toHaveBeenCalledWith({
      where: { id: 'tournament-id' },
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
  });
});
