import { execSync } from 'node:child_process';
import { config } from 'dotenv';
import { Client } from 'pg';

// e2e 테스트 전용 DB.
// 개발 DB(DATABASE_URL, 보통 esel)에는 docker compose의 seed가 넣은 시연 데이터가 있다.
// 테스트가 그 DB를 같이 쓰면 "다른 게시물이 없다"고 가정하는 테스트가 깨지고,
// 테스트가 만든 데이터가 시연 화면에 섞일 수도 있다. 그래서 e2e는 이름 끝에 _e2e를 붙인
// 별도 DB(예: esel_e2e)만 쓴다. 이 DB는 실행할 때마다 지우고 새로 만든다.

const SUFFIX = '_e2e';
const SAFE_NAME = /^[A-Za-z0-9_]+$/;

/** 개발 DB 주소에서 e2e 전용 DB 주소를 만든다. 이미 _e2e이면 그대로 둔다(여러 번 불려도 같은 값). */
export function e2eDatabaseUrl(databaseUrl: string): string {
  const url = new URL(databaseUrl);
  const name = decodeURIComponent(url.pathname.replace(/^\//, ''));
  if (!SAFE_NAME.test(name)) {
    throw new Error(
      `DATABASE_URL의 DB 이름 "${name}"은 영문·숫자·_만 쓸 수 있어요.`,
    );
  }
  if (!name.endsWith(SUFFIX)) url.pathname = `/${name}${SUFFIX}`;
  return url.toString();
}

/** .env와 환경변수에서 개발 DB 주소를 읽어 e2e 주소로 바꾼다. */
export function useE2eDatabase(): string {
  config({ quiet: true });
  const source = process.env.DATABASE_URL;
  if (!source) throw new Error('DATABASE_URL 환경변수가 없어요.');
  const target = e2eDatabaseUrl(source);
  process.env.DATABASE_URL = target;
  return target;
}

/**
 * vitest globalSetup: 테스트 파일이 돌기 전에 한 번 실행된다.
 * e2e DB를 지우고 다시 만든 뒤 migration을 적용한다. 개발 DB는 건드리지 않는다.
 */
export default async function setup(): Promise<void> {
  const target = new URL(useE2eDatabase());
  const name = target.pathname.slice(1);
  // 안전장치: 이름이 _e2e로 끝나는 DB만 지운다.
  if (!name.endsWith(SUFFIX) || !SAFE_NAME.test(name)) {
    throw new Error(`e2e DB가 아닌 "${name}"은 지우지 않아요.`);
  }

  // DB를 만들고 지우는 일은 그 DB 밖에서 해야 해서 관리용 postgres DB에 접속한다.
  const admin = new URL(target);
  admin.pathname = '/postgres';
  admin.search = '';
  const client = new Client({ connectionString: admin.toString() });
  try {
    await client.connect();
  } catch (error) {
    throw new Error(
      `e2e 테스트용 PostgreSQL(${admin.host})에 접속하지 못했어요. ` +
        'Docker Desktop을 켜고 `docker compose up -d postgres`를 먼저 실행하세요.',
      { cause: error },
    );
  }
  try {
    await client.query(`DROP DATABASE IF EXISTS "${name}" WITH (FORCE)`);
    await client.query(`CREATE DATABASE "${name}"`);
  } finally {
    await client.end();
  }

  execSync('npx prisma migrate deploy', {
    env: { ...process.env, DATABASE_URL: target.toString() },
    stdio: 'pipe',
  });
}
