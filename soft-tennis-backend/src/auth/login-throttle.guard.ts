import {
  CanActivate,
  ExecutionContext,
  HttpException,
  HttpStatus,
  Injectable,
} from '@nestjs/common';
import { Request } from 'express';

@Injectable()
export class LoginThrottleGuard implements CanActivate {
  private readonly attempts = new Map<string, number[]>();
  private readonly windowMs = 60_000;
  private readonly maxAttempts = 5;

  canActivate(context: ExecutionContext): boolean {
    const request = context.switchToHttp().getRequest<Request>();
    const address = request.ip ?? request.socket.remoteAddress ?? 'unknown';
    const email =
      typeof request.body?.email === 'string'
        ? request.body.email.trim().toLowerCase()
        : '';
    const key = `${address}:${email}`;
    const cutoff = Date.now() - this.windowMs;

    for (const [storedKey, timestamps] of this.attempts) {
      const recent = timestamps.filter((timestamp) => timestamp > cutoff);
      if (recent.length === 0) {
        this.attempts.delete(storedKey);
      } else {
        this.attempts.set(storedKey, recent);
      }
    }

    const recentAttempts = this.attempts.get(key) ?? [];
    if (recentAttempts.length >= this.maxAttempts) {
      throw new HttpException(
        'Хэт олон удаа оролдлоо. Түр хүлээгээд дахин оролдоно уу.',
        HttpStatus.TOO_MANY_REQUESTS,
      );
    }
    recentAttempts.push(Date.now());
    this.attempts.set(key, recentAttempts);
    return true;
  }
}
