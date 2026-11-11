import { INestApplication } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Test, TestingModule } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types';
import { AppModule } from './../src/app.module';
import { configureApp } from './../src/configure-app';
import { PrismaService } from './../src/prisma/prisma.service';
import { TournamentService } from './../src/tournament/tournament.service';

describe('Application security (e2e)', () => {
  let app: INestApplication<App>;
  const userId = 'c28fb9d8-6ed0-41d4-8e38-248a11e3d342';
  const prisma = {
    user: {
      findUnique: jest.fn(),
      create: jest.fn(),
    },
  };
  const tournaments = {
    create: jest.fn().mockResolvedValue({ id: 'created-tournament' }),
    findAll: jest.fn().mockResolvedValue([]),
  };

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(PrismaService)
      .useValue(prisma)
      .overrideProvider(TournamentService)
      .useValue(tournaments)
      .compile();

    app = moduleFixture.createNestApplication({ bodyParser: false });
    configureApp(app);
    await app.init();
  });

  beforeEach(() => {
    jest.clearAllMocks();
  });

  it('serves health and public read routes without authentication', async () => {
    await request(app.getHttpServer())
      .get('/')
      .expect(200)
      .expect('Hello World!');
    await request(app.getHttpServer())
      .get('/health')
      .expect(200)
      .expect({ status: 'ok' });

    await request(app.getHttpServer()).get('/tournaments').expect(200, []);
  });

  it('rejects role escalation and malformed registration requests', async () => {
    const escalated = await request(app.getHttpServer())
      .post('/auth/register')
      .send({
        email: 'athlete@example.mn',
        password: 'secure-password',
        name: 'Test Athlete',
        gender: 'MALE',
        role: 'ADMIN',
      })
      .expect(400);

    expect(Array.isArray(escalated.body.message)).toBe(true);
    expect(prisma.user.create).not.toHaveBeenCalled();

    await request(app.getHttpServer())
      .post('/auth/register')
      .send({ email: 'bad-email', password: 'short', name: '', gender: 'X' })
      .expect(400);
  });

  it('creates public registrations as USER and does not return the password', async () => {
    prisma.user.findUnique.mockResolvedValue(null);
    prisma.user.create.mockResolvedValue({
      id: userId,
      email: 'athlete@example.mn',
      role: 'USER',
    });

    const response = await request(app.getHttpServer())
      .post('/auth/register')
      .send({
        email: 'athlete@example.mn',
        password: 'secure-password',
        name: 'Test Athlete',
        gender: 'MALE',
      })
      .expect(201);

    expect(prisma.user.create).toHaveBeenCalledWith(
      expect.objectContaining({
        data: expect.objectContaining({ role: 'USER' }),
      }),
    );
    expect(JSON.stringify(response.body)).not.toContain('password');
  });

  it('denies protected writes to anonymous and non-admin users', async () => {
    const body = {
      title: 'Phase 0 test',
      type: 'MENS_SINGLES',
      startDate: '2026-12-01T00:00:00.000Z',
    };

    await request(app.getHttpServer())
      .post('/tournaments')
      .send(body)
      .expect(401);

    prisma.user.findUnique.mockResolvedValue({
      id: userId,
      email: 'user@example.mn',
      role: 'USER',
    });
    const token = app.get(JwtService).sign({ sub: userId, role: 'ADMIN' });

    await request(app.getHttpServer())
      .post('/tournaments')
      .set('Authorization', `Bearer ${token}`)
      .send(body)
      .expect(403);

    prisma.user.findUnique.mockResolvedValue({
      id: userId,
      email: 'referee@example.mn',
      role: 'REFEREE',
    });
    await request(app.getHttpServer())
      .post('/tournaments')
      .set('Authorization', `Bearer ${token}`)
      .send(body)
      .expect(403);

    prisma.user.findUnique.mockResolvedValue({
      id: userId,
      email: 'admin@example.mn',
      role: 'ADMIN',
    });
    await request(app.getHttpServer())
      .post('/tournaments')
      .set('Authorization', `Bearer ${token}`)
      .send(body)
      .expect(201);
  });

  it('rejects a disallowed browser origin', async () => {
    const response = await request(app.getHttpServer())
      .options('/health')
      .set('Origin', 'https://untrusted.example')
      .set('Access-Control-Request-Method', 'GET')
      .expect(404);

    expect(response.headers['access-control-allow-origin']).toBeUndefined();
  });

  it('allows a configured development origin during preflight', async () => {
    const response = await request(app.getHttpServer())
      .options('/health')
      .set('Origin', 'http://localhost:63436')
      .set('Access-Control-Request-Method', 'GET')
      .expect(204);

    expect(response.headers['access-control-allow-origin']).toBe(
      'http://localhost:63436',
    );
  });

  it('limits login attempts per IP and normalized email', async () => {
    prisma.user.findUnique.mockResolvedValue(null);
    for (let attempt = 0; attempt < 5; attempt += 1) {
      await request(app.getHttpServer())
        .post('/auth/login')
        .send({ email: 'missing@example.mn', password: 'not-a-password' })
        .expect(401);
    }

    await request(app.getHttpServer())
      .post('/auth/login')
      .send({ email: 'MISSING@example.mn', password: 'not-a-password' })
      .expect(429);

    await request(app.getHttpServer())
      .post('/auth/login')
      .send({ email: 'another@example.mn', password: 'not-a-password' })
      .expect(401);
  });
});
