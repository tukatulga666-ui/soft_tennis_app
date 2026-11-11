import { PrismaService } from './prisma.service';

describe('PrismaService', () => {
  it('connects during module initialization', async () => {
    const service = new PrismaService();
    const connect = jest.spyOn(service, '$connect').mockResolvedValue();
    const disconnect = jest
      .spyOn(service, '$disconnect')
      .mockResolvedValue();

    await service.onModuleInit();

    expect(connect).toHaveBeenCalledTimes(1);
    await service.$disconnect();
    expect(disconnect).toHaveBeenCalledTimes(1);
  });
});
