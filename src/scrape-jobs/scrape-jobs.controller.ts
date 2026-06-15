import { Controller, Get, Param, Query } from '@nestjs/common';
import { ScrapeJobsService } from './scrape-jobs.service';

@Controller('scrape-jobs')
export class ScrapeJobsController {
  constructor(private readonly scrapeJobsService: ScrapeJobsService) {}

  @Get()
  async getAll(@Query('status') status?: string, @Query('take') take?: string) {
    return this.scrapeJobsService.getAll(status, take);
  }

  @Get(':id')
  async getOne(@Param('id') id: string) {
    return this.scrapeJobsService.getById(id);
  }
}
