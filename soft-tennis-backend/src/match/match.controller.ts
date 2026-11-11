import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { Request } from 'express';
import { MatchService } from './match.service';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '../auth/roles.guard';
import { Roles } from '../auth/roles.decorator';
import { Public } from '../common/decorators/public.decorator';
import { CreateMatchDto } from './dto/create-match.dto';
import { UpdateMatchScheduleDto } from './dto/update-match-schedule.dto';
import {
  OfflineSyncDto,
  OnlineScoreDto,
  MatchScoreDto,
  ResolveOfflineConflictDto,
  ScorerLeaseDto,
  ScorerTakeoverDto,
  OfflineSyncCheckDto,
} from './dto/offline-scoring.dto';

interface AuthenticatedRequest extends Request {
  user: { userId: string; role: string };
}

@Controller('matches')
export class MatchController {
  constructor(private readonly matchService: MatchService) {}

  // 1. Тоглолт үүсгэх (Зөвхөн ADMIN)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post()
  create(@Body() body: CreateMatchDto) {
    return this.matchService.createMatch(body);
  }

  // 2. Tухайн тэмцээний тоглолтуудыг харах (Бүх хүнд нээлттэй)
  @Public()
  @Get('tournament/:tournamentId')
  getByTournament(@Param('tournamentId', ParseUUIDPipe) tournamentId: string) {
    return this.matchService.getMatchesByTournament(tournamentId);
  }

  @Get('offline-conflicts/pending')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  getPendingOfflineConflicts() {
    return this.matchService.getPendingOfflineConflicts();
  }

  @Get('referees')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  getReferees() {
    return this.matchService.getReferees();
  }

  @Get(':id')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN', 'REFEREE')
  getMatch(@Param('id', ParseUUIDPipe) id: string) {
    return this.matchService.getMatch(id);
  }

  @Post(':id/scorer-lease')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REFEREE')
  claimScorerLease(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: ScorerLeaseDto,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.matchService.claimScorerLease(
      id,
      request.user.userId,
      body.deviceId,
    );
  }

  @Delete(':id/scorer-lease')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REFEREE')
  releaseScorerLease(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: ScorerLeaseDto,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.matchService.releaseScorerLease(
      id,
      request.user.userId,
      body.deviceId,
    );
  }

  @Post(':id/scorer-lease/takeover')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  takeoverScorerLease(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: ScorerTakeoverDto,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.matchService.takeoverScorerLease(id, request.user.userId, body);
  }

  @Post(':id/offline-sync/check')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REFEREE')
  checkOfflineSync(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: OfflineSyncCheckDto,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.matchService.checkOfflineSync(id, request.user.userId, body);
  }

  @Post(':id/offline-sync')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REFEREE')
  syncOfflineScore(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: OfflineSyncDto,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.matchService.syncOfflineScore(id, request.user.userId, body);
  }

  @Post(':id/online-score')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('REFEREE')
  updateOnlineScore(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: OnlineScoreDto,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.matchService.updateOnlineScore(id, request.user.userId, body);
  }

  @Get(':id/offline-conflicts/:conflictId/status')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN', 'REFEREE')
  getOfflineConflictStatus(
    @Param('id', ParseUUIDPipe) id: string,
    @Param('conflictId', ParseUUIDPipe) conflictId: string,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.matchService.getOfflineConflictStatus(
      id,
      conflictId,
      request.user.userId,
      request.user.role,
    );
  }

  @Post(':id/offline-conflicts/resolve')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  resolveOfflineConflict(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: ResolveOfflineConflictDto,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.matchService.resolveOfflineConflict(
      id,
      request.user.userId,
      body.choice,
      body.explanation,
    );
  }

  // 3. Тоглолтын оноо шинэчлэх (ADMIN болон REFEREE)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN', 'REFEREE')
  @Patch(':id/score')
  updateScore(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: MatchScoreDto,
    @Req() request: AuthenticatedRequest,
  ) {
    return this.matchService.updateMatchScore(id, body, request.user.userId);
  }

  // 4. Тоглолтын цаг / талбарын хуваарь өөрчлөх (Зөвхөн ADMIN)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Patch(':id/schedule')
  async updateSchedule(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: UpdateMatchScheduleDto,
  ) {
    const startTimeDate = body.startTime ? new Date(body.startTime) : undefined;
    return this.matchService.updateMatchSchedule(
      id,
      body.courtNumber,
      startTimeDate,
    );
  }
}
