import { Injectable, UnauthorizedException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { RegisterDto } from './dto/register.dto';
import { LoginDto } from './dto/login.dto';
import * as bcrypt from 'bcrypt';
import { JwtService } from '@nestjs/jwt';

@Injectable()
export class AuthService {
  constructor(
    private prisma: PrismaService,
    private jwtService: JwtService,
  ) {}

  // Бүртгүүлэх
  async register(dto: RegisterDto) {
    const existingUser = await this.prisma.user.findUnique({
      where: { email: dto.email },
    });

    if (existingUser) {
      throw new BadRequestException('Энэ имэйл хаяг аль хэдийн бүртгэгдсэн байна.');
    }

    // Нууц үгийг hash хийх
    const hashedPassword = await bcrypt.hash(dto.password, 10);

    const user = await this.prisma.user.create({
      data: {
        email: dto.email,
        password: hashedPassword,
        name: dto.name,
        gender: dto.gender,
        role: 'USER',
      },
    });

    return {
      message: 'Хэрэглэгч амжилттай бүртгэгдлээ!',
      userId: user.id,
      email: user.email,
      role: user.role,
    };
  }

  // Нэвтрэх
  async login(dto: LoginDto) {
    const user = await this.prisma.user.findUnique({
      where: { email: dto.email },
    });

    if (!user) {
      throw new UnauthorizedException('Имэйл эсвэл нууц үг буруу байна.');
    }

    // Нууц үг таарч байгаа эсэхийг шалгах
    const isPasswordValid = await bcrypt.compare(dto.password, user.password);
    if (!isPasswordValid) {
      throw new UnauthorizedException('Имэйл эсвэл нууц үг буруу байна.');
    }

    // JWT Token дотор хэрэглэгчийн ID болон Role-ийг шингээж өгөх
    const payload = { sub: user.id };
    const token = this.jwtService.sign(payload);

    return {
      message: 'Амжилттай нэвтэрлээ!',
      accessToken: token,
      userId: user.id,
      role: user.role,
    };
  }
}