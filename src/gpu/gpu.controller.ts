import { Controller, Get, Param, Query } from '@nestjs/common';
import { GpuService } from './gpu.service';

@Controller('gpus')
export class GpuController {
  constructor(private readonly gpuService: GpuService) {}

  @Get()
  async getAll(@Query('q') query?: string, @Query('take') take?: string) {
    return this.gpuService.getAll(query, take);
  }

  @Get(':slug')
  async getOne(@Param('slug') slug: string) {
    return this.gpuService.getBySlug(slug);
  }
}
