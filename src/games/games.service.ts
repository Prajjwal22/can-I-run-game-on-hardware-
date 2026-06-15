import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class GamesService {
  constructor(private readonly prisma: PrismaService) {}

  async getAll(query?: string, take?: string) {
    const where: Prisma.GameWhereInput = query
      ? {
          OR: [
            { name: { contains: query, mode: 'insensitive' } },
            { slug: { contains: query, mode: 'insensitive' } },
            { developerName: { contains: query, mode: 'insensitive' } },
            { publisherName: { contains: query, mode: 'insensitive' } },
          ],
        }
      : {};

    return this.prisma.game.findMany({
      where,
      take: this.parseTake(take),
      orderBy: [{ releaseDate: 'desc' }, { name: 'asc' }],
      include: {
        requirements: {
          include: {
            cpu: true,
            gpu: true,
            source: true,
          },
        },
      },
    });
  }

  async getBySlug(slug: string) {
    return this.prisma.game.findUnique({
      where: { slug },
      include: {
        requirements: {
          orderBy: { tier: 'asc' },
          include: {
            cpu: true,
            gpu: true,
            source: true,
          },
        },
        benchmarks: {
          take: 20,
          orderBy: { createdAt: 'desc' },
          include: {
            gpu: true,
            cpu: true,
            benchmarkRun: {
              include: {
                source: true,
              },
            },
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
