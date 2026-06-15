import { Module } from '@nestjs/common';
import { CpusController } from './cpus.controller';
import { CpusService } from './cpus.service';

@Module({
  controllers: [CpusController],
  providers: [CpusService],
})
export class CpusModule {}
