import {
  IsEmail,
  IsEnum,
  IsNotEmpty,
  IsString,
  MaxLength,
  MinLength,
} from 'class-validator';
import { Gender } from '@prisma/client';

export class RegisterDto {
  @IsEmail()
  email: string;

  @IsString()
  @MinLength(8, { message: 'Нууц үг хамгийн багадаа 8 тэмдэгттэй байх ёстой' })
  @MaxLength(128)
  password: string;

  @IsString()
  @IsNotEmpty()
  name: string;

  @IsEnum(Gender)
  gender: Gender;
}