import { IsDateString, IsInt, IsOptional, Min } from 'class-validator';

export class UpdateMatchScheduleDto {
  @IsOptional()
  @IsInt()
  @Min(1)
  courtNumber?: number;

  @IsOptional()
  @IsDateString()
  startTime?: string;
}
