import {
  Body,
  Controller,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  UseGuards,
} from '@nestjs/common';
import { TournamentService } from './tournament.service';
import { CreateTournamentDto } from './dto/create-tournament.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '../auth/roles.guard';
import { Roles } from '../auth/roles.decorator';
import { Public } from '../common/decorators/public.decorator';
import { DrawGroupsDto } from './dto/draw-groups.dto';
import { UpdateStatusDto } from './dto/update-status.dto';

@Controller('tournaments')
export class TournamentController {
  constructor(private readonly tournamentService: TournamentService) {}

  // 1. Шинэ тэмцээн үүсгэх (Зөвхөн ADMIN)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post()
  create(@Body() createTournamentDto: CreateTournamentDto) {
    return this.tournamentService.create(createTournamentDto);
  }

  // 2. Жагсаалт харах (Бүх хүнд нээлттэй)
  @Public()
  @Get()
  findAll() {
    return this.tournamentService.findAll();
  }

  // 3. Ганц тэмцээн харах (Бүх хүнд нээлттэй)
  @Public()
  @Get(':id')
  findOne(@Param('id', ParseUUIDPipe) id: string) {
    return this.tournamentService.findOne(id);
  }

  // 4. Сугалаа явуулж хэсэгт хуваарилах (Зөвхөн ADMIN)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post(':id/draw-groups')
  drawGroups(
    @Param('id', ParseUUIDPipe) tournamentId: string,
    @Body() body: DrawGroupsDto,
  ) {
    return this.tournamentService.drawGroups(tournamentId, body.groups);
  }

  // 5. Тэмцээний төлөв шинэчлэх (Зөвхөн ADMIN)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Patch(':id/status')
  updateStatus(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: UpdateStatusDto,
  ) {
    return this.tournamentService.updateStatus(id, body.status);
  }

  // 6. Хасагдах шатны тоглолт үүсгэх (Зөвхөн ADMIN)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post(':id/playoffs')
  async generatePlayoffs(@Param('id', ParseUUIDPipe) id: string) {
    return this.tournamentService.generatePlayoffMatches(id);
  }

  // 7. Тэмцээний хэсгийн хүснэгт / лидербоард харах (Бүх хүнд нээлттэй)
  @Public()
  @Get(':id/standings')
  getStandings(@Param('id', ParseUUIDPipe) id: string) {
    return this.tournamentService.getTournamentStandings(id);
  }
}