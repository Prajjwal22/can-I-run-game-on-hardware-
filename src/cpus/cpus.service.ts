import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class CpusService {
  constructor(private readonly prisma: PrismaService) {}

  async getAll(query?: string, take?: string) {
    const where: Prisma.CpuWhereInput = query
      ? {
          OR: [
            { name: { contains: query, mode: 'insensitive' } },
            { slug: { contains: query, mode: 'insensitive' } },
            { manufacturer: { contains: query, mode: 'insensitive' } },
          ],
        }
      : {};

    return this.prisma.cpu.findMany({
      where,
      take: this.parseTake(take),
      orderBy: [{ performanceRank: 'asc' }, { name: 'asc' }],
    });
  }

  async getBySlug(slug: string) {
    return this.prisma.cpu.findUnique({
      where: { slug },
      include: {
        benchmarks: {
          take: 10,
          orderBy: { createdAt: 'desc' },
          include: {
            game: true,
            gpu: true,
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
