import { IsString, IsOptional, IsArray, IsUUID } from 'class-validator';

export class CreateTeamDto { // <-- 'export' гэсэн үг заавал байх ёстой
  @IsString()
  @IsOptional()
  name?: string;

  @IsUUID()
  tournamentId: string;

  @IsArray()
  @IsUUID('4', { each: true })
  userIds: string[];
}