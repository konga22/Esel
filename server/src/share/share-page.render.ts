import type { SharedIssueDto } from './dto/shared-issue-public.dto.js';

/**
 * 공유 표지 웹 페이지(GET /api/share-links/:token/page)의 HTML을 만드는 순수 함수들.
 * DB나 Nest에 기대지 않아서 단위 테스트로 바로 확인할 수 있다.
 *
 * 지키는 것
 * - P18: 반응 숫자(좋아요·스크랩·한 줄·구독자)와 사용자·호 내부 ID를 넣지 않는다. 받는 값부터 필요한 것만 고른다.
 * - 사용자가 쓴 글자(사인·한 줄)는 모두 escapeHtml을 거친다. 스크립트·외부 글꼴·외부 주소는 넣지 않는다.
 * - 사진은 서버가 이미 합성해 받은 것(얼굴 연출 반영본)을 그대로 보여 준다. 여기서 다시 자르거나 가리지 않는다.
 */

/** 페이지에 그리는 값만 모은 모양. SharedIssueDto에서 필요한 것만 골라 만든다. */
export type SharePageIssue = Pick<
  SharedIssueDto,
  'masthead' | 'issueNumber' | 'serviceDate' | 'caption'
> & {
  color: Pick<SharedIssueDto['color'], 'nameKo' | 'nameEn' | 'hex'>;
  media: Pick<SharedIssueDto['media'], 'id' | 'width' | 'height'>;
};

const UUID_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const HEX_PATTERN = /^#[0-9a-f]{6}$/i;
const DATE_PATTERN = /^(\d{4})-(\d{2})-(\d{2})$/;

/**
 * 웹 페이지로 보여 줘도 되는 표지인지(P15).
 * '사인 뒤로'(BEHIND_LOGO)는 사진에 합성되지 않고, 앱이 얼굴 위에 사인 글자를 겹쳐 그려서 가린다.
 * 웹은 앱과 같은 위치·글꼴로 사인을 그린다고 장담할 수 없어 얼굴이 드러날 수 있으므로 보여 주지 않는다.
 * 앱이 사인까지 사진에 합성해 올리게 되면 이 조건을 풀 수 있다.
 */
export function canShowOnWeb(issue: Pick<SharedIssueDto, 'faceCrop'>): boolean {
  return issue.faceCrop !== 'BEHIND_LOGO';
}

/** 페이지 응답에 함께 붙이는 헤더. 컨트롤러가 200·404 모두에 쓴다. */
export const SHARE_PAGE_HEADERS: Readonly<Record<string, string>> = {
  'Content-Type': 'text/html; charset=utf-8',
  'Cache-Control': 'private, no-store',
  'X-Robots-Tag': 'noindex, nofollow',
  // 이 페이지에 필요한 것만 허용한다: 같은 서버의 사진, 페이지 안의 style. 스크립트·외부 주소는 막는다.
  'Content-Security-Policy':
    "default-src 'none'; img-src 'self'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
  'Referrer-Policy': 'no-referrer',
};

/** HTML 특수문자 다섯 개를 글자 그대로 보이게 바꾼다. 본문과 속성 값 모두에 쓴다. */
export function escapeHtml(value: string): string {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

/** '2026-10-18' → '2026.10.18'. 모양이 다르면 빈 글자. */
export function formatServiceDate(serviceDate: string): string {
  const match = DATE_PATTERN.exec(serviceDate);
  return match ? `${match[1]}.${match[2]}.${match[3]}` : '';
}

/** 볼 수 있는 표지 페이지. */
export function renderSharedIssuePage(issue: SharePageIssue): string {
  const masthead = escapeHtml(issue.masthead);
  const caption = escapeHtml(issue.caption);
  const colorName = escapeHtml(issue.color.nameKo);
  const colorNameEn = escapeHtml(issue.color.nameEn);
  const swatch = HEX_PATTERN.test(issue.color.hex)
    ? issue.color.hex
    : '#9A9991';
  const issueNumber = Number.isSafeInteger(issue.issueNumber)
    ? issue.issueNumber
    : 0;
  const date = formatServiceDate(issue.serviceDate);
  const title = `${masthead} No.${issueNumber}`;
  const photo = UUID_PATTERN.test(issue.media.id)
    ? `<img src="/api/media/${issue.media.id}?size=original" alt="${masthead}의 ${issueNumber}호 표지 사진"${sizeAttributes(issue.media)}>`
    : '';

  return page(
    title,
    `<main class="sheet">
  <figure class="cover">
    ${photo}
    <div class="shade shade-top"></div>
    <div class="shade shade-bottom"></div>
    <header class="masthead">
      <h1>${masthead}</h1>
      <p class="issue">No.${issueNumber}${date ? ` · ${date}` : ''}</p>
    </header>
    ${caption ? `<figcaption>${caption}</figcaption>` : ''}
  </figure>
  <p class="paint"><span class="swatch" style="background:${swatch}"></span><span>${colorName}</span><span class="en">${colorNameEn}</span></p>
  <footer>Esel · 오늘의 색으로 입은 한 권의 잡지</footer>
</main>`,
  );
}

/** 볼 수 없는 링크(없음·지움·잠김·트윈)는 모두 같은 페이지로 답한다. 이유를 구분하지 않는다. */
export function renderUnavailablePage(): string {
  return page(
    '볼 수 없는 표지예요',
    `<main class="sheet empty">
  <h1>볼 수 없는 표지예요</h1>
  <p>링크가 없어졌거나 지금은 공개되지 않은 표지예요.</p>
  <footer>Esel</footer>
</main>`,
  );
}

function sizeAttributes(media: SharePageIssue['media']): string {
  const { width, height } = media;
  if (!Number.isSafeInteger(width) || !Number.isSafeInteger(height)) return '';
  if (!width || !height || width <= 0 || height <= 0) return '';
  return ` width="${width}" height="${height}"`;
}

function page(title: string, body: string): string {
  return `<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex, nofollow">
<meta name="referrer" content="no-referrer">
<title>${title} · Esel</title>
<style>${STYLE}</style>
</head>
<body>
${body}
</body>
</html>
`;
}

// 디자인 시스템(docs/design-system/DESIGN.md)의 암실 색을 쓴다. 외부 글꼴 없이 기기 글꼴만 쓴다.
const STYLE = `
*{box-sizing:border-box;margin:0}
html,body{background:#1E1E1C;color:#F2F1EB}
body{font-family:system-ui,-apple-system,"Apple SD Gothic Neo","Noto Sans KR",sans-serif;line-height:1.5;-webkit-text-size-adjust:100%}
.sheet{max-width:480px;margin:0 auto;padding:16px 16px 32px}
.cover{position:relative;aspect-ratio:3/4;overflow:hidden;border-radius:4px;background:#282826}
.cover img{position:absolute;inset:0;width:100%;height:100%;object-fit:cover}
.shade{position:absolute;left:0;right:0;pointer-events:none}
.shade-top{top:0;height:38%;background:linear-gradient(rgba(0,0,0,.62),rgba(0,0,0,0))}
.shade-bottom{bottom:0;height:40%;background:linear-gradient(rgba(0,0,0,0),rgba(0,0,0,.74))}
.masthead{position:absolute;top:0;left:0;right:0;padding:20px 20px 0}
.masthead h1{font-family:Georgia,"Times New Roman",serif;font-size:clamp(40px,14vw,64px);line-height:1;letter-spacing:-.01em;word-break:break-all}
.issue{margin-top:8px;font-size:15px;color:#F2F1EB}
figcaption{position:absolute;left:0;right:0;bottom:0;padding:0 20px 20px;font-size:17px;white-space:pre-line;overflow-wrap:anywhere}
.paint{display:flex;align-items:center;gap:10px;min-height:48px;margin-top:16px;font-size:16px}
.swatch{width:28px;height:28px;border-radius:50%;flex:none;box-shadow:inset 0 0 0 1px rgba(255,255,255,.18)}
.en{color:#C4C3BB}
footer{margin-top:24px;font-size:14px;color:#9A9991}
.empty{padding-top:30vh;text-align:center}
.empty h1{font-size:22px}
.empty p{margin-top:8px;color:#C4C3BB}
`;
