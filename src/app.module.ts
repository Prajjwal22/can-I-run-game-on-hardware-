import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { BenchmarksModule } from './benchmarks/benchmarks.module';
import { CompatibilityModule } from './compatibility/compatibility.module';
import { CpusModule } from './cpus/cpus.module';
import { GamesModule } from './games/games.module';
import { GpuModule } from './gpu/gpu.module';
import { PrismaModule } from './prisma/prisma.module';
import { ScrapeJobsModule } from './scrape-jobs/scrape-jobs.module';

@Module({
  imports: [
    PrismaModule,
    GpuModule,
    CpusModule,
    GamesModule,
    BenchmarksModule,
    CompatibilityModule,
    ScrapeJobsModule,
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
