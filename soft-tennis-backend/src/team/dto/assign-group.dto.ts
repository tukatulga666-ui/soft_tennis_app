import { IsNotEmpty, IsString, MaxLength } from 'class-validator';

export class AssignGroupDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(40)
  groupName: string;
}
