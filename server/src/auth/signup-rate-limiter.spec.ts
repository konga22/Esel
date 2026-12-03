import { AppException } from '../common/app-exception.js';
import { SignupRateLimiter } from './signup-rate-limiter.js';

describe('SignupRateLimiter', () => {
  it('1분 안의 여섯 번째 같은 이메일 요청을 막는다', () => {
    const limiter = new SignupRateLimiter();
    for (let count = 0; count < 5; count += 1) {
      expect(() => limiter.consume('me@example.com', 1_000)).not.toThrow();
    }
    expect(() => limiter.consume('me@example.com', 1_000)).toThrow(
      AppException,
    );
  });

  it('1분이 지나면 다시 요청할 수 있다', () => {
    const limiter = new SignupRateLimiter();
    for (let count = 0; count < 5; count += 1) {
      limiter.consume('me@example.com', 1_000);
    }
    expect(() => limiter.consume('me@example.com', 61_000)).not.toThrow();
  });
  it('1분이 지난 기록은 다음 요청 때 메모리에서 지운다', () => {
    const limiter = new SignupRateLimiter();
    for (let index = 0; index < 100; index += 1) {
      limiter.consume(`user${index}@example.com`, 1_000);
    }
    expect(limiter.trackedKeyCount()).toBe(100);

    limiter.consume('late@example.com', 61_000);

    expect(limiter.trackedKeyCount()).toBe(1);
  });

  it('아직 1분이 안 된 기록은 지우지 않고 제한도 그대로 유지한다', () => {
    const limiter = new SignupRateLimiter();
    limiter.consume('old@example.com', 1_000);
    limiter.consume('recent@example.com', 30_000);

    limiter.consume('late@example.com', 61_000);

    expect(limiter.trackedKeyCount()).toBe(2);
    for (let attempt = 0; attempt < 4; attempt += 1) {
      limiter.consume('recent@example.com', 61_000);
    }
    expect(() => limiter.consume('recent@example.com', 61_000)).toThrow(
      AppException,
    );
  });

  it('훑기는 1분에 한 번만 해서, 그 사이에 만료된 기록은 다음 훑기 때 지운다', () => {
    const limiter = new SignupRateLimiter();
    limiter.consume('first@example.com', 0);
    limiter.consume('second@example.com', 30_000);

    // 61초: 첫 훑기. first만 만료라 지운다.
    limiter.consume('third@example.com', 61_000);
    expect(limiter.trackedKeyCount()).toBe(2);

    // 100초: second도 만료지만 지난 훑기에서 1분이 안 지나 아직 남아 있다.
    limiter.consume('fourth@example.com', 100_000);
    expect(limiter.trackedKeyCount()).toBe(3);

    // 121초: 다시 훑는다. second(30초)와 third(61초)가 만료라 지운다.
    limiter.consume('fifth@example.com', 121_000);
    expect(limiter.trackedKeyCount()).toBe(2);
  });
});
