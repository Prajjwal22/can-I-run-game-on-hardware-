import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class BenchmarksService {
  constructor(private readonly prisma: PrismaService) {}

  async getSources() {
    return this.prisma.benchmarkSource.findMany({
      orderBy: { name: 'asc' },
    });
  }

  async getRuns(sourceSlug?: string) {
    return this.prisma.benchmarkRun.findMany({
      where: sourceSlug ? { source: { slug: sourceSlug } } : {},
      take: 50,
      orderBy: { capturedAt: 'desc' },
      include: {
        source: true,
        scrapeJob: true,
      },
    });
  }

  async getGameGpuBenchmarks(gameSlug?: string, gpuSlug?: string, take?: string) {
    const where: Prisma.GameGpuBenchmarkWhereInput = {
      ...(gameSlug ? { game: { slug: gameSlug } } : {}),
      ...(gpuSlug ? { gpu: { slug: gpuSlug } } : {}),
    };

    return this.prisma.gameGpuBenchmark.findMany({
      where,
      take: this.parseTake(take),
      orderBy: { createdAt: 'desc' },
      include: {
        game: true,
        gpu: true,
        cpu: true,
        benchmarkRun: {
          include: {
            source: true,
          },
        },
      },
    });
  }

  private parseTake(take?: string) {
    const parsed = Number(take);
    if (!Number.isFinite(parsed) || parsed <= 0) {
      return 50;
    }

    return Math.min(parsed, 100);
  }
}
