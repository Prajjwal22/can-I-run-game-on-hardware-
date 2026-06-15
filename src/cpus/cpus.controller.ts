import { Controller, Get, Param, Query } from '@nestjs/common';
import { CpusService } from './cpus.service';

@Controller('cpus')
export class CpusController {
  constructor(private readonly cpusService: CpusService) {}

  @Get()
  async getAll(@Query('q') query?: string, @Query('take') take?: string) {
    return this.cpusService.getAll(query, take);
  }

  @Get(':slug')
  async getOne(@Param('slug') slug: string) {
    return this.cpusService.getBySlug(slug);
  }
}
