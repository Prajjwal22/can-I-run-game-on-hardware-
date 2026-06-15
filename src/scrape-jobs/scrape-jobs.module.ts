import { Module } from '@nestjs/common';
import { ScrapeJobsController } from './scrape-jobs.controller';
import { ScrapeJobsService } from './scrape-jobs.service';

@Module({
  controllers: [ScrapeJobsController],
  providers: [ScrapeJobsService],
})
export class ScrapeJobsModule {}
