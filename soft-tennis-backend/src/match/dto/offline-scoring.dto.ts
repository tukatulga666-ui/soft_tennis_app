import {
  IsInt,
  IsBoolean,
  IsIn,
  IsNotEmpty,
  MaxLength,
  IsOptional,
  IsString,
  Min,
} from 'class-validator';

export class OfflineResultDto {
  @IsInt()
  @Min(0)
  gamesWonTeam1: number;

  @IsInt()
  @Min(0)
  gamesWonTeam2: number;

  @IsInt()
  @Min(0)
  baseVersion: number;

  @IsString()
  @IsNotEmpty()
  deviceId: string;

  @IsBoolean()
  finished: boolean;
}

export class OfflineSyncCheckDto extends OfflineResultDto {
  @IsOptional()
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  requestId?: string;
}

export class OfflineSyncDto extends OfflineResultDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(100)
  requestId: string;
}

export class OnlineScoreDto extends OfflineResultDto {}

export class MatchScoreDto {
  @IsInt()
  @Min(0)
  gamesWonTeam1: number;

  @IsInt()
  @Min(0)
  gamesWonTeam2: number;

  @IsIn(['ONGOING', 'COMPLETED'])
  status: string;

  @IsString()
  @IsNotEmpty()
  deviceId: string;
}

export class ScorerLeaseDto {
  @IsString()
  @IsNotEmpty()
  deviceId: string;
}

export class ScorerTakeoverDto {
  @IsString()
  @IsNotEmpty()
  newScorerId: string;

  @IsString()
  @IsNotEmpty()
  explanation: string;
}

export class ResolveOfflineConflictDto {
  @IsString()
  @IsIn(['OFFLINE', 'SERVER'])
  choice: 'OFFLINE' | 'SERVER';

  @IsString()
  @IsNotEmpty()
  explanation: string;
}
