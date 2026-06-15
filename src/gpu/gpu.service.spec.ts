import { Test, TestingModule } from '@nestjs/testing';
import { GpuService } from './gpu.service';
import { PrismaService } from '../prisma/prisma.service';

describe('GpuService', () => {
  let service: GpuService;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        GpuService,
        {
          provide: PrismaService,
          useValue: {
            gpu: {
              findMany: jest.fn(),
              findUnique: jest.fn(),
            },
          },
        },
      ],
    }).compile();

    service = module.get<GpuService>(GpuService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });
});
