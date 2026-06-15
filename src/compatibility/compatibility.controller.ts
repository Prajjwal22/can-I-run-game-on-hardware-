import { Controller, Get, Query } from '@nestjs/common';
import { CompatibilityService } from './compatibility.service';

@Controller('compatibility')
export class CompatibilityController {
  constructor(private readonly compatibilityService: CompatibilityService) {}

  @Get('check')
  async check(
    @Query('gameSlug') gameSlug: string,
    @Query('gpuSlug') gpuSlug: string,
    @Query('cpuSlug') cpuSlug?: string,
    @Query('ramGB') ramGB?: string,
    @Query('resolution') resolution?: string,
    @Query('graphicsPreset') graphicsPreset?: string,
  ) {
    return this.compatibilityService.check({
      gameSlug,
      gpuSlug,
      cpuSlug,
      ramGB,
      resolution,
      graphicsPreset,
    });
  }

  @Get('snapshots')
  async getSnapshots(@Query('gameSlug') gameSlug?: string, @Query('take') take?: string) {
    return this.compatibilityService.getSnapshots(gameSlug, take);
  }
}
