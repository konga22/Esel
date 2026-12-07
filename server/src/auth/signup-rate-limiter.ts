import { Injectable } from '@nestjs/common';
import { AppException } from '../common/app-exception.js';

const WINDOW_MS = 60_000;
const MAX_ATTEMPTS = 5;

interface AttemptWindow {
  count: number;
  startedAt: number;
}

/** 외부 서비스 없이 한 서버 프로세스 안에서 가입 폭주를 완화한다. */
@Injectable()
export class SignupRateLimiter {
  private readonly attempts = new Map<string, AttemptWindow>();
  private lastSweptAt = 0;

  consume(key: string, now = Date.now()): void {
    // 가입은 이메일마다 기록이 생기고, 성공해도 지울 일이 없다.
    // 그래서 1분이 지난 기록을 주기적으로 지우지 않으면 서버 메모리에 계속 쌓인다.
    this.sweepExpired(now);
    const current = this.attempts.get(key);
    if (!current || now - current.startedAt >= WINDOW_MS) {
      this.attempts.set(key, { count: 1, startedAt: now });
      return;
    }
    if (current.count >= MAX_ATTEMPTS) {
      throw new AppException('RATE_LIMITED');
    }
    current.count += 1;
  }

  /** 지금 기억하고 있는 이메일 수. 테스트에서 오래된 기록이 지워졌는지 확인할 때 쓴다. */
  trackedKeyCount(): number {
    return this.attempts.size;
  }

  /**
   * 1분이 지난 기록을 지운다. 요청마다 전체를 훑으면 느려지므로 1분에 한 번만 훑는다.
   * 그래서 메모리에는 많아야 "최근 2분 동안 가입을 시도한 이메일"만 남는다.
   */
  private sweepExpired(now: number): void {
    if (now - this.lastSweptAt < WINDOW_MS) return;
    this.lastSweptAt = now;
    for (const [key, window] of this.attempts) {
      if (now - window.startedAt >= WINDOW_MS) this.attempts.delete(key);
    }
  }
}
