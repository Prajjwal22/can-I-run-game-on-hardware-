import { Injectable } from '@nestjs/common';
import { ScrapeJobStatus } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class ScrapeJobsService {
  constructor(private readonly prisma: PrismaService) {}

  async getAll(status?: string, take?: string) {
    return this.prisma.scrapeJob.findMany({
      where: this.isScrapeJobStatus(status) ? { status } : {},
      take: this.parseTake(take),
      orderBy: { createdAt: 'desc' },
      include: {
        source: true,
        _count: {
          select: {
            logs: true,
            runs: true,
          },
        },
      },
    });
  }

  async getById(id: string) {
    return this.prisma.scrapeJob.findUnique({
      where: { id },
      include: {
        source: true,
        runs: {
          include: {
            source: true,
          },
        },
        logs: {
          orderBy: { createdAt: 'asc' },
        },
      },
    });
  }

  private isScrapeJobStatus(status?: string): status is ScrapeJobStatus {
    return !!status && Object.values(ScrapeJobStatus).includes(status as ScrapeJobStatus);
  }

  private parseTake(take?: string) {
    const parsed = Number(take);
    if (!Number.isFinite(parsed) || parsed <= 0) {
      return 50;
    }

    return Math.min(parsed, 100);
  }
}
