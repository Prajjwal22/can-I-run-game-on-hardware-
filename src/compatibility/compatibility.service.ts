import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { CompatibilityVerdict, RequirementTier } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

type CheckInput = {
  gameSlug?: string;
  gpuSlug?: string;
  cpuSlug?: string;
  ramGB?: string;
  resolution?: string;
  graphicsPreset?: string;
};

@Injectable()
export class CompatibilityService {
  constructor(private readonly prisma: PrismaService) {}

  async check(input: CheckInput) {
    if (!input.gameSlug || !input.gpuSlug) {
      throw new BadRequestException('gameSlug and gpuSlug are required');
    }

    const [game, gpu, cpu] = await Promise.all([
      this.prisma.game.findUnique({
        where: { slug: input.gameSlug },
        include: { requirements: true },
      }),
      this.prisma.gpu.findUnique({ where: { slug: input.gpuSlug } }),
      input.cpuSlug ? this.prisma.cpu.findUnique({ where: { slug: input.cpuSlug } }) : null,
    ]);

    if (!game) {
      throw new NotFoundException('Game not found');
    }

    if (!gpu) {
      throw new NotFoundException('GPU not found');
    }

    const ramGB = this.parseOptionalNumber(input.ramGB);
    const bestBenchmark = await this.prisma.gameGpuBenchmark.findFirst({
      where: {
        gameId: game.id,
        gpuId: gpu.id,
        ...(cpu ? { cpuId: cpu.id } : {}),
        ...(input.resolution ? { resolution: input.resolution } : {}),
        ...(input.graphicsPreset ? { graphicsPreset: input.graphicsPreset } : {}),
      },
      orderBy: { createdAt: 'desc' },
    });

    const verdict = this.estimateVerdict(game.requirements, gpu.id, cpu?.id, ramGB);

    return this.prisma.compatibilitySnapshot.create({
      data: {
        gameId: game.id,
        gpuId: gpu.id,
        cpuId: cpu?.id,
        generatedFromBenchmarkId: bestBenchmark?.id,
        ramGB,
        resolution: input.resolution,
        graphicsPreset: input.graphicsPreset,
        verdict,
        estimatedFps: bestBenchmark?.averageFps,
        notes: bestBenchmark
          ? 'Verdict includes the freshest matching benchmark.'
          : 'Verdict is estimated from normalized game requirements.',
        inputSnapshot: input,
      },
      include: {
        game: true,
        gpu: true,
        cpu: true,
        generatedFromBenchmark: true,
      },
    });
  }

  async getSnapshots(gameSlug?: string, take?: string) {
    return this.prisma.compatibilitySnapshot.findMany({
      where: gameSlug ? { game: { slug: gameSlug } } : {},
      take: this.parseTake(take),
      orderBy: { createdAt: 'desc' },
      include: {
        game: true,
        gpu: true,
        cpu: true,
      },
    });
  }

  private estimateVerdict(
    requirements: Array<{
      tier: RequirementTier;
      gpuId: string | null;
      cpuId: string | null;
      ramGB: number | null;
    }>,
    gpuId: string,
    cpuId?: string,
    ramGB?: number,
  ) {
    const recommended = requirements.find((requirement) => requirement.tier === 'RECOMMENDED');
    const minimum = requirements.find((requirement) => requirement.tier === 'MINIMUM');

    if (this.matchesRequirement(recommended, gpuId, cpuId, ramGB)) {
      return CompatibilityVerdict.RECOMMENDED;
    }

    if (this.matchesRequirement(minimum, gpuId, cpuId, ramGB)) {
      return CompatibilityVerdict.MINIMUM;
    }

    return requirements.length ? CompatibilityVerdict.BELOW_MINIMUM : CompatibilityVerdict.UNKNOWN;
  }

  private matchesRequirement(
    requirement:
      | {
          gpuId: string | null;
          cpuId: string | null;
          ramGB: number | null;
        }
      | undefined,
    gpuId: string,
    cpuId?: string,
    ramGB?: number,
  ) {
    if (!requirement) {
      return false;
    }

    const gpuMatches = !requirement.gpuId || requirement.gpuId === gpuId;
    const cpuMatches = !requirement.cpuId || requirement.cpuId === cpuId;
    const ramMatches = !requirement.ramGB || (ramGB ?? 0) >= requirement.ramGB;

    return gpuMatches && cpuMatches && ramMatches;
  }

  private parseOptionalNumber(value?: string) {
    const parsed = Number(value);
    return Number.isFinite(parsed) && parsed > 0 ? parsed : undefined;
  }

  private parseTake(take?: string) {
    const parsed = Number(take);
    if (!Number.isFinite(parsed) || parsed <= 0) {
      return 50;
    }

    return Math.min(parsed, 100);
  }
}
