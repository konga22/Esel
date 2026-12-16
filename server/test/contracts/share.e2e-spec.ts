import { INestApplication } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { App } from 'supertest/types.js';
import { PrismaService } from '../../src/prisma/prisma.service.js';
import { serviceDate } from '../../src/common/service-date.js';
import { createTestApp } from '../create-app.js';

describe('DEV-18 공유', () => {
  let app: INestApplication<App>;
  let prisma: PrismaService;
  let mastheadSequence = 0;
  let timeZone: string;

  beforeAll(async () => {
    app = await createTestApp();
    prisma = app.get(PrismaService);
    timeZone = app.get(ConfigService).getOrThrow<string>('SERVICE_TIME_ZONE');
    await cleanup();
  });
  afterEach(cleanup);
  afterAll(async () => app.close());

  async function cleanup() {
    await prisma.issue.deleteMany({
      where: { author: { email: { endsWith: '@share.e2e.test' } } },
    });
    await prisma.twin.deleteMany({
      where: {
        participations: {
          some: { user: { email: { endsWith: '@share.e2e.test' } } },
        },
      },
    });
    await prisma.user.deleteMany({
      where: { email: { endsWith: '@share.e2e.test' } },
    });
  }

  async function signup(label: string) {
    const response = await request(app.getHttpServer())
      .post('/api/auth/email/signup')
      .send({
        email: `${label}-${randomUUID()}@share.e2e.test`,
        password: 'correct horse battery staple',
      })
      .expect(201);
    const user = {
      id: response.body.userId as string,
      token: response.body.accessToken as string,
      masthead: `share${String.fromCharCode(97 + mastheadSequence++)}`,
    };
    await prisma.profile.create({
      data: { userId: user.id, masthead: user.masthead },
    });
    return user;
  }

  async function issue(
    userId: string,
    options: {
      date: Date;
      colorId?: string;
      publishedAt?: Date;
      issueNumber?: number;
    },
  ) {
    const media = await prisma.mediaAsset.create({
      data: {
        ownerId: userId,
        storageKey: `share/${randomUUID()}`,
        status: 'READY',
        mimeType: 'image/jpeg',
        sizeBytes: 24,
      },
    });
    return prisma.issue.create({
      data: {
        authorId: userId,
        serviceDate: options.date,
        issueNumber: options.issueNumber ?? 1,
        colorId: options.colorId ?? 'sage',
        mediaId: media.id,
        caption: '공유할 표지',
        faceCrop: 'ORIGINAL',
        paintStroke: false,
        publishedAt: options.publishedAt,
      },
    });
  }

  const pastIssue = (userId: string) =>
    issue(userId, { date: new Date('2020-01-01T00:00:00.000Z') });

  const auth = (token: string) => ({ Authorization: `Bearer ${token}` });

  it('POST /api/share-links: 공개된 표지·공동 트윈의 공유 링크 만들기 → 201', async () => {
    const owner = await signup('owner');
    const issue = await pastIssue(owner.id);
    const response = await request(app.getHttpServer())
      .post('/api/share-links')
      .set(auth(owner.token))
      .send({ issueId: issue.id })
      .expect(201);
    expect(response.body).toEqual({
      token: expect.any(String),
      path: `/api/share-links/${response.body.token}`,
      webPath: `/api/share-links/${response.body.token}/page`,
      createdAt: expect.any(String),
    });
    expect(JSON.stringify(response.body)).not.toMatch(
      /userId|issueId|twinId|Count|rank/,
    );
  });

  it('POST /api/share-links: 로그인 없이 부르면 → 401 AUTH_REQUIRED', async () => {
    const response = await request(app.getHttpServer())
      .post('/api/share-links')
      .send({ issueId: randomUUID() })
      .expect(401);
    expect(response.body.error.code).toBe('AUTH_REQUIRED');
  });

  it('POST /api/share-links: 보낸 값의 형식이 맞지 않아요 → 400 VALIDATION', async () => {
    const owner = await signup('invalid');
    for (const body of [
      {},
      { issueId: 'bad' },
      { issueId: randomUUID(), twinId: randomUUID() },
    ]) {
      const response = await request(app.getHttpServer())
        .post('/api/share-links')
        .set(auth(owner.token))
        .send(body)
        .expect(400);
      expect(response.body.error.code).toBe('VALIDATION');
    }
  });

  it('POST /api/share-links: 없거나 나에게 잠긴 표지·트윈 → 404 NOT_FOUND', async () => {
    const owner = await signup('missing');
    const response = await request(app.getHttpServer())
      .post('/api/share-links')
      .set(auth(owner.token))
      .send({ issueId: randomUUID() })
      .expect(404);
    expect(response.body.error.code).toBe('NOT_FOUND');
  });

  it('POST /api/share-links: 공개된 표지만 공유할 수 있어요 → 422 SHARE_NOT_PUBLIC', async () => {
    const owner = await signup('private-twin');
    const twin = await prisma.twin.create({
      data: {
        serviceDate: new Date('2020-01-01T00:00:00.000Z'),
        participations: {
          create: {
            userId: owner.id,
            serviceDate: new Date('2020-01-01T00:00:00.000Z'),
            role: 'INVITER',
          },
        },
      },
    });
    const response = await request(app.getHttpServer())
      .post('/api/share-links')
      .set(auth(owner.token))
      .send({ twinId: twin.id })
      .expect(422);
    expect(response.body.error.code).toBe('SHARE_NOT_PUBLIC');
  });

  it('GET /api/share-links/:token: 공유 링크 열기(열 때도 공개 권한 다시 검사) → 200', async () => {
    const owner = await signup('open-owner');
    const target = await pastIssue(owner.id);
    const created = await request(app.getHttpServer())
      .post('/api/share-links')
      .set(auth(owner.token))
      .send({ issueId: target.id })
      .expect(201);
    const response = await request(app.getHttpServer())
      .get(`/api/share-links/${created.body.token}`)
      .expect(200);
    expect(response.body).toMatchObject({
      kind: 'ISSUE',
      issue: { masthead: owner.masthead, caption: '공유할 표지' },
      twin: null,
    });
    expect(JSON.stringify(response.body)).not.toMatch(
      /userId|likeCount|scrapCount|lineCount|rank/,
    );
  });

  it('GET /api/share-links/:token: 없거나 지운 링크, 또는 이제 볼 수 없는 표지 → 404 NOT_FOUND', async () => {
    const response = await request(app.getHttpServer())
      .get('/api/share-links/not-a-link')
      .expect(404);
    expect(response.body.error.code).toBe('NOT_FOUND');
  });

  it('합격 기준(P01): 로그인한 사람이 링크를 열면 그 사람 기준으로 같은 색 잠금을 다시 검사해, 잠긴 표지면 404', async () => {
    const reader = await signup('locked-reader');
    const today = await request(app.getHttpServer())
      .get('/api/today')
      .set(auth(reader.token))
      .expect(200);
    const colorId = today.body.candidates[0].id as string;
    const date = new Date(`${serviceDate(new Date(), timeZone)}T00:00:00.000Z`);
    let oldest: Awaited<ReturnType<typeof issue>> | null = null;
    let oldestOwner: Awaited<ReturnType<typeof signup>> | null = null;
    for (let index = 0; index < 4; index += 1) {
      const author = await signup(`locked-author-${index}`);
      const created = await issue(author.id, {
        date,
        colorId,
        publishedAt: new Date(10_000 + index),
      });
      if (index === 0) {
        oldest = created;
        oldestOwner = author;
      }
    }
    const link = await request(app.getHttpServer())
      .post('/api/share-links')
      .set(auth(oldestOwner!.token))
      .send({ issueId: oldest!.id })
      .expect(201);
    const response = await request(app.getHttpServer())
      .get(`/api/share-links/${link.body.token}`)
      .set(auth(reader.token))
      .expect(404);
    expect(response.body.error.code).toBe('NOT_FOUND');
  });
  // share.page · 접근: public · 응답: SharedIssueHtml(HTML 문자열) · 계약: P01, P02, P18
  // 2026-12-02 서버 담당 결정: 주소 A안, 링크는 서버가 webPath를 내려주고 앱이 앞부분을 붙임, 이번 범위는 표지만.
  async function shareIssue(ownerToken: string, issueId: string) {
    const response = await request(app.getHttpServer())
      .post('/api/share-links')
      .set(auth(ownerToken))
      .send({ issueId })
      .expect(201);
    return response.body.token as string;
  }

  const openPage = (token: string, status: number) =>
    request(app.getHttpServer())
      .get(`/api/share-links/${token}/page`)
      .expect(status);

  it('GET /api/share-links/:token/page: 지난 날짜의 공개 표지를 사진·사인·호수·색·한 줄로 그린 HTML → 200', async () => {
    const owner = await signup('page-owner');
    const target = await issue(owner.id, {
      date: new Date('2020-01-02T00:00:00.000Z'),
      issueNumber: 7,
    });
    const token = await shareIssue(owner.token, target.id);
    const response = await request(app.getHttpServer())
      .get(`/api/share-links/${token}/page`)
      .expect(200);
    expect(response.text).toContain(
      `src="/api/media/${target.mediaId}?size=original"`,
    );
    expect(response.text).toContain(`<h1>${owner.masthead}</h1>`);
    expect(response.text).toContain('No.7 · 2020.01.02');
    expect(response.text).toContain('세이지');
    expect(response.text).toContain('<figcaption>공유할 표지</figcaption>');
  });

  it('GET /api/share-links/:token/page: 없거나 지운 링크, 잠긴 표지, 비로그인의 오늘 표지 → 404 NOT_FOUND', async () => {
    await openPage('not-a-link', 404);

    const owner = await signup('page-gone');
    const deleted = await pastIssue(owner.id);
    const deletedToken = await shareIssue(owner.token, deleted.id);
    await prisma.issue.update({
      where: { id: deleted.id },
      data: { deletedAt: new Date() },
    });
    await openPage(deletedToken, 404);

    const todayOwner = await signup('page-today');
    const today = await issue(todayOwner.id, {
      date: new Date(`${serviceDate(new Date(), timeZone)}T00:00:00.000Z`),
      publishedAt: new Date(),
    });
    const todayToken = await shareIssue(todayOwner.token, today.id);
    await openPage(todayToken, 404);
  });

  it('GET /api/share-links/:token/page: 트윈 공유 링크(이번 범위는 표지만) → 404 NOT_FOUND', async () => {
    const owner = await signup('page-twin');
    const date = new Date('2020-01-01T00:00:00.000Z');
    const media = await prisma.mediaAsset.create({
      data: {
        ownerId: owner.id,
        storageKey: `share/${randomUUID()}`,
        status: 'READY',
        mimeType: 'image/jpeg',
        sizeBytes: 24,
      },
    });
    const twin = await prisma.twin.create({
      data: {
        serviceDate: date,
        status: 'ACCEPTED',
        publishedAt: date,
        participations: {
          create: {
            userId: owner.id,
            serviceDate: date,
            role: 'INVITER',
            post: { create: { mediaId: media.id, colorId: 'sage' } },
          },
        },
      },
    });
    const link = await request(app.getHttpServer())
      .post('/api/share-links')
      .set(auth(owner.token))
      .send({ twinId: twin.id })
      .expect(201);
    // JSON으로 열면 트윈이 보이지만, 웹 페이지는 이번 범위가 표지뿐이라 404다.
    await request(app.getHttpServer())
      .get(`/api/share-links/${link.body.token}`)
      .expect(200);
    await openPage(link.body.token, 404);
  });

  it('합격 기준(P15): 사인 뒤로 표지는 웹에서 얼굴이 드러날 수 있어 404, 그대로·목 아래 표지는 200', async () => {
    const owner = await signup('page-face');
    const pages: Record<string, number> = {};
    for (const [index, faceCrop] of (
      ['BEHIND_LOGO', 'ORIGINAL', 'BELOW_NECK'] as const
    ).entries()) {
      const target = await issue(owner.id, {
        date: new Date(`2020-02-0${index + 1}T00:00:00.000Z`),
        issueNumber: index + 1,
      });
      await prisma.issue.update({
        where: { id: target.id },
        data: { faceCrop },
      });
      const token = await shareIssue(owner.token, target.id);
      const response = await request(app.getHttpServer()).get(
        `/api/share-links/${token}/page`,
      );
      pages[faceCrop] = response.status;
      if (faceCrop === 'BEHIND_LOGO') {
        expect(response.text).toContain('볼 수 없는 표지예요');
        expect(response.text).not.toContain('/api/media/');
      }
    }
    expect(pages).toEqual({ BEHIND_LOGO: 404, ORIGINAL: 200, BELOW_NECK: 200 });
  });

  it('합격 기준: 볼 수 없는 링크는 JSON 오류가 아니라 "볼 수 없는 표지예요" HTML이고, 잠김·삭제를 구분하지 않음', async () => {
    const owner = await signup('page-same');
    const deleted = await pastIssue(owner.id);
    const deletedToken = await shareIssue(owner.token, deleted.id);
    await prisma.issue.update({
      where: { id: deleted.id },
      data: { deletedAt: new Date() },
    });
    const missing = await openPage('not-a-link', 404);
    const gone = await openPage(deletedToken, 404);
    expect(missing.headers['content-type']).toBe('text/html; charset=utf-8');
    expect(missing.text).toContain('볼 수 없는 표지예요');
    expect(missing.text).not.toContain('"error"');
    expect(gone.text).toBe(missing.text);
  });

  it('합격 기준(P18): 페이지 HTML에 반응 숫자(likeCount·scrapCount·lineCount·subscriberCount)와 사용자·호 내부 ID가 없음', async () => {
    const owner = await signup('page-p18');
    const target = await pastIssue(owner.id);
    const token = await shareIssue(owner.token, target.id);
    const response = await openPage(token, 200);
    expect(response.text).not.toMatch(
      /likeCount|scrapCount|lineCount|subscriberCount|좋아요|구독자/,
    );
    expect(response.text).not.toContain(owner.id);
    expect(response.text).not.toContain(target.id);
  });

  it('합격 기준: 캡션·제호의 HTML 특수문자는 이스케이프되어 스크립트로 실행되지 않음', async () => {
    const owner = await signup('page-escape');
    // 사인(제호)은 DB 제약이 영문·숫자만 받아서 특수문자를 넣을 수 없다. 사인의 이스케이프는 단위 테스트(share-page.render.spec.ts)가 확인한다.
    const target = await pastIssue(owner.id);
    await prisma.issue.update({
      where: { id: target.id },
      data: { caption: '<script>alert(1)</script> "x" & <b>' },
    });
    const token = await shareIssue(owner.token, target.id);
    const response = await openPage(token, 200);
    expect(response.text).not.toContain('<script');
    expect(response.text).not.toContain('<b>');
    expect(response.text).toContain('&lt;script&gt;alert(1)&lt;/script&gt;');
    expect(response.text).toContain('&quot;x&quot; &amp; &lt;b&gt;');
  });

  it('합격 기준: Content-Type text/html; charset=utf-8, Cache-Control private, no-store, robots noindex, 스크립트·외부 글꼴 없음', async () => {
    const owner = await signup('page-headers');
    const target = await pastIssue(owner.id);
    const token = await shareIssue(owner.token, target.id);
    for (const response of [
      await openPage(token, 200),
      await openPage('not-a-link', 404),
    ]) {
      expect(response.headers['content-type']).toBe('text/html; charset=utf-8');
      expect(response.headers['cache-control']).toBe('private, no-store');
      expect(response.headers['x-robots-tag']).toContain('noindex');
      expect(response.headers['content-security-policy']).toContain(
        "default-src 'none'",
      );
      expect(response.text).toContain(
        '<meta name="robots" content="noindex, nofollow">',
      );
      expect(response.text).not.toMatch(/<script|<link|@import|https?:\/\//i);
    }
  });

  it('합격 기준: 공유 링크를 만들면 응답에 webPath(/api/share-links/<token>/page)가 있고 기존 path도 그대로 있음', async () => {
    const owner = await signup('page-webpath');
    const target = await pastIssue(owner.id);
    const response = await request(app.getHttpServer())
      .post('/api/share-links')
      .set(auth(owner.token))
      .send({ issueId: target.id })
      .expect(201);
    expect(response.body.path).toBe(`/api/share-links/${response.body.token}`);
    expect(response.body.webPath).toBe(
      `/api/share-links/${response.body.token}/page`,
    );
  });
});
