import { IsIn } from 'class-validator';

export class UpdateStatusDto {
  @IsIn(['UPCOMING', 'ONGOING', 'COMPLETED'])
  status: string;
}
