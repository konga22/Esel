import {
  canShowOnWeb,
  escapeHtml,
  formatServiceDate,
  renderSharedIssuePage,
  renderUnavailablePage,
  SharePageIssue,
} from './share-page.render.js';

const MEDIA_ID = '6f1c2a5e-2b0a-4c1d-9f3e-1a2b3c4d5e6f';

function issue(overrides: Partial<SharePageIssue> = {}): SharePageIssue {
  return {
    masthead: 'selin',
    issueNumber: 12,
    serviceDate: '2026-10-18',
    caption: '세이지 니트에 흰 바지',
    color: { nameKo: '세이지', nameEn: 'Sage', hex: '#A8B5A0' },
    media: { id: MEDIA_ID, width: 1080, height: 1440 },
    ...overrides,
  };
}

describe('공유 표지 페이지 HTML', () => {
  it('escapeHtml: HTML 특수문자 다섯 개를 모두 바꾼다', () => {
    expect(escapeHtml(`<a href="x" title='y'>&</a>`)).toBe(
      '&lt;a href=&quot;x&quot; title=&#39;y&#39;&gt;&amp;&lt;/a&gt;',
    );
  });

  it('formatServiceDate: 2026-10-18 → 2026.10.18, 모양이 다르면 빈 글자', () => {
    expect(formatServiceDate('2026-10-18')).toBe('2026.10.18');
    expect(formatServiceDate('<script>')).toBe('');
  });

  it('표지: 사진·사인·호수·날짜·색·한 줄을 그린다', () => {
    const html = renderSharedIssuePage(issue());
    expect(html).toContain(`src="/api/media/${MEDIA_ID}?size=original"`);
    expect(html).toContain('width="1080" height="1440"');
    expect(html).toContain('<h1>selin</h1>');
    expect(html).toContain('No.12 · 2026.10.18');
    expect(html).toContain('세이지');
    expect(html).toContain('background:#A8B5A0');
    expect(html).toContain('<figcaption>세이지 니트에 흰 바지</figcaption>');
  });

  it('사용자가 쓴 글자는 스크립트로 실행되지 않게 바꾼다', () => {
    const html = renderSharedIssuePage(
      issue({
        masthead: '"><img src=x onerror=alert(1)>',
        caption: '<script>alert(1)</script>',
      }),
    );
    expect(html).not.toContain('<script');
    expect(html).not.toContain('<img src=x');
    expect(html).toContain('&lt;script&gt;alert(1)&lt;/script&gt;');
  });

  it('색 값·사진 ID·크기 모양이 이상하면 그 값을 넣지 않는다', () => {
    const html = renderSharedIssuePage(
      issue({
        color: { nameKo: '세이지', nameEn: 'Sage', hex: 'red;}</style>' },
        media: { id: 'not-a-uuid"', width: null, height: null },
      }),
    );
    expect(html).not.toContain('red;}');
    expect(html).toContain('background:#9A9991');
    expect(html).not.toContain('<img');
    expect(html).not.toContain('width="');
  });

  it('스크립트·외부 글꼴·외부 주소 없이 noindex를 단다', () => {
    for (const html of [
      renderSharedIssuePage(issue()),
      renderUnavailablePage(),
    ]) {
      expect(html).not.toMatch(/<script|<link|@import|https?:\/\//i);
      expect(html).toContain(
        '<meta name="robots" content="noindex, nofollow">',
      );
    }
  });

  it('볼 수 없는 페이지는 이유를 말하지 않는 같은 안내다', () => {
    const html = renderUnavailablePage();
    expect(html).toContain('볼 수 없는 표지예요');
    expect(html).not.toMatch(/잠긴|삭제|트윈/);
  });

  it('canShowOnWeb(P15): 사인 뒤로 표지만 웹에서 보여 주지 않는다', () => {
    expect(canShowOnWeb({ faceCrop: 'BEHIND_LOGO' })).toBe(false);
    expect(canShowOnWeb({ faceCrop: 'ORIGINAL' })).toBe(true);
    expect(canShowOnWeb({ faceCrop: 'BELOW_NECK' })).toBe(true);
  });
});
