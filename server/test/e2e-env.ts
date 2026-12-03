import { useE2eDatabase } from './e2e-database.js';

// vitest setupFiles: 테스트 파일마다 앱을 띄우기 전에 DATABASE_URL을 e2e 전용 DB로 바꾼다.
// Nest ConfigModule은 .env보다 이미 있는 환경변수를 먼저 쓰므로 앱도 이 DB에 붙는다.
useE2eDatabase();
