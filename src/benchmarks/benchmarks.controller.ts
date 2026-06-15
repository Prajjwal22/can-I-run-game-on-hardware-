import { Controller, Get, Query } from '@nestjs/common';
import { BenchmarksService } from './benchmarks.service';

@Controller('benchmarks')
export class BenchmarksController {
  constructor(private readonly benchmarksService: BenchmarksService) {}

  @Get('sources')
  async getSources() {
    return this.benchmarksService.getSources();
  }

  @Get('runs')
  async getRuns(@Query('sourceSlug') sourceSlug?: string) {
    return this.benchmarksService.getRuns(sourceSlug);
  }

  @Get('game-gpu')
  async getGameGpuBenchmarks(
    @Query('gameSlug') gameSlug?: string,
    @Query('gpuSlug') gpuSlug?: string,
    @Query('take') take?: string,
  ) {
    return this.benchmarksService.getGameGpuBenchmarks(gameSlug, gpuSlug, take);
  }
}
