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
import { TeamService } from './team.service';
import { CreateTeamDto } from './dto/create-team.dto';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '../auth/roles.guard';
import { Roles } from '../auth/roles.decorator';
import { Public } from '../common/decorators/public.decorator';
import { AddMemberDto } from './dto/add-member.dto';
import { AssignGroupDto } from './dto/assign-group.dto';

@Controller('teams')
export class TeamController {
  constructor(private readonly teamService: TeamService) {}

  // 1. Баг үүсгэх (Зөвхөн ADMIN)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post()
  create(@Body() createTeamDto: CreateTeamDto) {
    return this.teamService.create(createTeamDto);
  }

  // 2. Тэмцээний багуудыг авах (Бүх хүнд нээлттэй)
  @Public()
  @Get('tournament/:tournamentId')
  findByTournament(@Param('tournamentId', ParseUUIDPipe) tournamentId: string) {
    return this.teamService.findByTournament(tournamentId);
  }

  // 3. Одоо байгаа багт гишүүн нэмэх (Зөвхөн ADMIN)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Post(':teamId/members')
  addMember(
    @Param('teamId', ParseUUIDPipe) teamId: string,
    @Body() body: AddMemberDto,
  ) {
    return this.teamService.addMemberToTeam(teamId, body.userId);
  }

  // 4. Тухайн багийн гишүүдийг харах (Бүх хүнд нээлттэй)
  @Public()
  @Get(':teamId/members')
  getMembers(@Param('teamId', ParseUUIDPipe) teamId: string) {
    return this.teamService.getTeamMembers(teamId);
  }

  // 5. Багийг тодорхой хэсэгт хуваарилах (Сугалаагаар) (Зөвхөн ADMIN)
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('ADMIN')
  @Patch(':teamId/group')
  assignGroup(
    @Param('teamId', ParseUUIDPipe) teamId: string,
    @Body() body: AssignGroupDto,
  ) {
    return this.teamService.assignGroup(teamId, body.groupName);
  }
}