import { IsString, IsEnum, IsInt, IsOptional, IsDateString } from 'class-validator';
import { TournamentType } from '@prisma/client';

export class CreateTournamentDto {
  @IsString()
  title: string;

  @IsEnum(TournamentType)
  type: TournamentType;

  @IsInt()
  @IsOptional()
  maxGames?: number; // 3, 5, 7, эсвэл 9

  @IsDateString()
  startDate: string;

  @IsDateString()
  @IsOptional()
  endDate?: string;
}