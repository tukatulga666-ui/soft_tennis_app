import { IsUUID } from 'class-validator';

export class CreateMatchDto {
  @IsUUID()
  tournamentId: string;

  @IsUUID()
  team1Id: string;

  @IsUUID()
  team2Id: string;
}
