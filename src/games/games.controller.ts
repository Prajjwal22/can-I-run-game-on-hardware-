import { Controller, Get, Param, Query } from '@nestjs/common';
import { GamesService } from './games.service';

@Controller('games')
export class GamesController {
  constructor(private readonly gamesService: GamesService) {}

  @Get()
  async getAll(@Query('q') query?: string, @Query('take') take?: string) {
    return this.gamesService.getAll(query, take);
  }

  @Get(':slug')
  async getOne(@Param('slug') slug: string) {
    return this.gamesService.getBySlug(slug);
  }
}
