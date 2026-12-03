"""Esel icon set generator: 24x24 grid, 1.75 stroke, round caps and joins.
Writes docs/design-system/icons/*.svg, icons.json and a contact sheet."""
import json, os, sys

OUT = sys.argv[1]
SHEET = sys.argv[2]
os.makedirs(OUT, exist_ok=True)

S = 'fill="none" stroke="currentColor" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"'
F = 'fill="currentColor"'

def p(d, extra=''): return f'<path d="{d}" {extra}/>'
def c(cx, cy, r, extra=''): return f'<circle cx="{cx}" cy="{cy}" r="{r}" {extra}/>'
def r(x, y, w, h, rx, extra=''): return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" {extra}/>'

HOUSE = 'M4 10.5 12 4l8 6.5V19a1 1 0 0 1-1 1h-4.5v-5.5h-5V20H5a1 1 0 0 1-1-1z'
PAL = 'M12 3.6a8.4 8.4 0 1 0 0 16.8c1.1 0 1.8-.7 1.8-1.6 0-1-.9-1.4-.9-2.4 0-1 .8-1.6 1.8-1.6h2.1c2 0 3.7-1.6 3.7-3.7C20.5 7 16.7 3.6 12 3.6z'
HEART = 'M12 20.2s-7.2-4.4-9.3-8.8C1.2 8.3 3 4.7 6.7 4.7c2.2 0 3.9 1.2 5.3 3 1.4-1.8 3.1-3 5.3-3 3.7 0 5.5 3.6 4 6.7-2.1 4.4-9.3 8.8-9.3 8.8z'
BM = 'M6.5 4h11v16l-5.5-3.9L6.5 20z'
LOCK_SHACKLE = 'M8 10.5V8a4 4 0 0 1 8 0v2.5'
HOOK = 'M9.6 5.8a2.3 2.3 0 1 1 3.2 2.1c-.5.2-.8.6-.8 1.1v.6'

def dots_hole(x, y, rr=1.2):
    return f'M{x + rr} {y}a{rr} {rr} 0 1 1-{2 * rr} 0 {rr} {rr} 0 0 1 {2 * rr} 0z'

# name: (body, group, label, replaces)
ICONS = {
  # navigation (tab bar)
  'home':        (f'<g {S}>{p(HOUSE)}</g>', '탭바', '홈', ['home_outlined']),
  'home-fill':   (f'<g {S}>{p(HOUSE, F)}</g>', '탭바', '홈 (선택)', []),
  'gallery':     (f'<g {S}>{r(4,4,7,9,1)}{r(13,4,7,5,1)}{r(4,15,7,5,1)}{r(13,11,7,9,1)}</g>', '탭바', '갤러리 피드', ['grid_view_outlined']),
  'gallery-fill':(f'<g {S}>{r(4,4,7,9,1,F)}{r(13,4,7,5,1,F)}{r(4,15,7,5,1,F)}{r(13,11,7,9,1,F)}</g>', '탭바', '갤러리 피드 (선택)', []),
  'register':    (f'<g {S}>{p(HOOK)}{p("M12 9.6 3.8 15.3c-.7.5-.4 1.5.5 1.5h9.2")}{p("M18 13.5v6M15 16.5h6")}</g>', '탭바', '옷 등록', ['add (탭바)']),
  'palette':     (f'<g {S}>{p(PAL)}</g><g {F}>{c(7.8,11,1.2)}{c(10.6,7.4,1.2)}{c(15,7.6,1.2)}</g>', '탭바', '색상 변경', []),
  'palette-fill':(f'<path d="{PAL} {dots_hole(7.8,11)} {dots_hole(10.6,7.4)} {dots_hole(15,7.6)}" fill="currentColor" fill-rule="evenodd" stroke="currentColor" stroke-width="1.75" stroke-linejoin="round"/>', '탭바', '색상 변경 (선택)', []),
  'me':          (f'<g {S}>{c(12,8.5,3.6)}{p("M5 20c.8-3.6 3.6-5.6 7-5.6s6.2 2 7 5.6")}</g>', '탭바', '내 정보', ['person_outline']),
  'me-fill':     (f'<g {S}>{c(12,8.5,3.6,F)}{p("M5 20c.8-3.6 3.6-5.6 7-5.6s6.2 2 7 5.6z", F)}</g>', '탭바', '내 정보 (선택)', []),
  # reactions
  'heart':       (f'<g {S}>{p(HEART)}</g>', '반응', '좋아요', ['favorite_border']),
  'heart-fill':  (f'<g {S}>{p(HEART, F)}</g>', '반응', '좋아요 (누름)', ['favorite']),
  'save':        (f'<g {S}>{p(BM)}</g>', '반응', '저장', ['bookmark_border']),
  'save-fill':   (f'<g {S}>{p(BM, F)}</g>', '반응', '저장 (누름)', ['bookmark']),
  'comment':     (f'<g {S}>{p("M12 4.6c4.6 0 8 3 8 6.9s-3.4 6.9-8 6.9c-1 0-2-.1-2.9-.4L5 19.4l1.2-3.3C4.8 14.8 4 13.2 4 11.5c0-3.9 3.4-6.9 8-6.9z")}</g>', '반응', '한 줄', ['chat_bubble_outline']),
  'share':       (f'<g {S}>{p("M12 4v11M8 8l4-4 4 4M5 13v6h14v-6")}</g>', '반응', '공유', ['ios_share', 'share_outlined']),
  'people':      (f'<g {S}>{c(9,8.5,3.2)}{p("M3 19.5c.7-3.2 3.1-5 6-5s5.3 1.8 6 5")}{c(16.5,9.5,2.5)}{p("M16.2 14.6c2.4 0 4.3 1.5 4.9 4.4")}</g>', '반응', '구독 · 친구', ['people_outline']),
  'person-add':  (f'<g {S}>{c(10,8.5,3.4)}{p("M3.5 20c.8-3.5 3.4-5.4 6.5-5.4s5.7 1.9 6.5 5.4")}{p("M18.5 8v6M15.5 11h6")}</g>', '반응', '친구 추가', ['person_add_outlined']),
  # direction
  'back':        (f'<g {S}>{p("M15 5l-7 7 7 7")}</g>', '방향', '뒤로', ['arrow_back_ios_new', 'chevron_left', 'arrow_back']),
  'forward':     (f'<g {S}>{p("M9 5l7 7-7 7")}</g>', '방향', '다음 · 들어가기', ['chevron_right', 'arrow_forward_ios', 'arrow_forward']),
  'up':          (f'<g {S}>{p("M5 15l7-7 7 7")}</g>', '방향', '펼치기 · 위', ['keyboard_arrow_up']),
  'down':        (f'<g {S}>{p("M5 9l7 7 7-7")}</g>', '방향', '접기 · 아래', []),
  'to-top':      (f'<g {S}>{p("M12 19V6M6 11l6-6 6 6")}{p("M5 3.5h14")}</g>', '방향', '맨 위로', ['arrow_upward']),
  'close':       (f'<g {S}>{p("M6 6l12 12M18 6 6 18")}</g>', '방향', '닫기', ['close']),
  'expand':      (f'<g {S}>{p("M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5")}</g>', '방향', '크게 보기', ['fullscreen']),
  # actions
  'plus':        (f'<g {S}>{p("M12 5v14M5 12h14")}</g>', '동작', '더하기', ['add']),
  'check':       (f'<g {S}>{p("M5 12.5l4.5 4.5L19 7.5")}</g>', '동작', '확인', ['check']),
  'check-circle':(f'<g {S}>{c(12,12,8.5)}{p("M8 12.3l2.8 2.8L16.2 9.6")}</g>', '동작', '완료', []),
  'check-circle-fill': ('<defs><mask id="m"><rect width="24" height="24" fill="#fff"/><path d="M8 12.3l2.8 2.8L16.2 9.6" fill="none" stroke="#000" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round"/></mask></defs>' + c(12,12,9.4,'fill="currentColor" mask="url(#m)"'), '동작', '완료 (채움)', ['check_circle_rounded']),
  'radio':       (f'<g {S}>{c(12,12,8.5)}</g>', '동작', '고르기', ['radio_button_unchecked']),
  'radio-on':    (f'<g {S}>{c(12,12,8.5)}</g>{c(12,12,4.5,F)}', '동작', '고름', ['radio_button_checked']),
  'search':      (f'<g {S}>{c(11,11,6.2)}{p("M15.6 15.6 20 20")}</g>', '동작', '찾기', []),
  'more':        (f'<g {F}>{c(6,12,1.5)}{c(12,12,1.5)}{c(18,12,1.5)}</g>', '동작', '더보기', ['more_horiz']),
  'menu':        (f'<g {S}>{p("M4 7h16M4 12h16M4 17h16")}</g>', '동작', '메뉴', ['menu']),
  'edit':        (f'<g {S}>{p("M4 20h4L19 9a2.8 2.8 0 0 0-4-4L4 16z")}{p("M13.5 6.5l4 4")}</g>', '동작', '고치기', ['edit_outlined']),
  'trash':       (f'<g {S}>{p("M4.5 6.5h15M9.5 6.5v-2h5v2M6.5 6.5l.8 13a1 1 0 0 0 1 .9h7.4a1 1 0 0 0 1-.9l.8-13M10 10.5v6M14 10.5v6")}</g>', '동작', '지우기', ['delete_outline']),
  'copy':        (f'<g {S}>{r(8.5,8.5,11,11,2)}{p("M15.5 8.5V6A1.5 1.5 0 0 0 14 4.5H6A1.5 1.5 0 0 0 4.5 6v8A1.5 1.5 0 0 0 6 15.5h2.5")}</g>', '동작', '복사', ['copy']),
  'link':        (f'<g {S}>{p("M10 14a4 4 0 0 0 5.7 0l3-3a4 4 0 0 0-5.7-5.7l-1 1")}{p("M14 10a4 4 0 0 0-5.7 0l-3 3a4 4 0 0 0 5.7 5.7l1-1")}</g>', '동작', '링크', ['link_rounded']),
  'undo':        (f'<g {S}>{p("M9 14 4 9l5-5")}{p("M4 9h10.5a5.5 5.5 0 0 1 0 11H11")}</g>', '동작', '되돌리기', ['undo']),
  'refresh':     (f'<g {S}>{p("M4.5 11a7.5 7.5 0 0 1 13.4-3.6L20 9.5M20 4.5v5h-5")}{p("M19.5 13a7.5 7.5 0 0 1-13.4 3.6L4 14.5M4 19.5v-5h5")}</g>', '동작', '다시 불러오기', ['refresh']),
  'sliders':     (f'<g {S}>{p("M4 7h9M17 7h3M4 17h3M11 17h9")}{c(15,7,2)}{c(9,17,2)}</g>', '동작', '조정', ['tune']),
  'tap':         (f'<g {S}>{p("M9.5 12.5V7a1.5 1.5 0 0 1 3 0v5")}{p("M12.5 11.2a1.5 1.5 0 0 1 3 0v1")}{p("M15.5 11.8a1.5 1.5 0 0 1 3 0v3.4c0 3-2.2 5.3-5.2 5.3h-1.2c-1.7 0-3.1-.8-4-2.1l-2.6-3.8a1.4 1.4 0 0 1 2.2-1.7l1.3 1.6")}{p("M6.5 7a4.5 4.5 0 0 1 9 0")}</g>', '동작', '눌러서 조정', ['touch_app_outlined']),
  # media
  'camera':      (f'<g {S}>{p("M3.5 8.5h3.4L8.7 6h6.6l1.8 2.5h3.4V19h-17z")}{c(12,13.4,3.4)}</g>', '사진', '사진 찍기', ['camera_alt_outlined']),
  'camera-plus': (f'<g {S}>{p("M3.5 9.5h3.2L8.4 7h5.8")}{p("M20.5 12.5V20h-17V9.5")}{c(11.5,14.4,3.2)}{p("M18.5 3.5v6M15.5 6.5h6")}</g>', '사진', '사진 더하기', ['add_a_photo_outlined']),
  'photo':       (f'<g {S}>{r(3.5,4.5,17,15,2)}{c(9,10,1.8)}{p("M3.5 17l5-4.5 4 3.5 3-2.5 5 4")}</g>', '사진', '사진 고르기', ['photo_library_outlined', 'photo_outlined']),
  'play':        (p('M7.5 5.2v13.6c0 .8.9 1.3 1.6.9l10.8-6.8c.6-.4.6-1.3 0-1.7L9.1 4.3c-.7-.4-1.6.1-1.6.9z', F), '사진', '재생', []),
  'pause':       (f'<g {F}>{r(6.5,4.5,3.8,15,1.2)}{r(13.7,4.5,3.8,15,1.2)}</g>', '사진', '멈춤', []),
  'hanger':      (f'<g {S}>{p(HOOK)}{p("M12 9.6 3.8 15.3c-.7.5-.4 1.5.5 1.5h15.4c.9 0 1.2-1 .5-1.5z")}</g>', '사진', '착용 정보', ['checkroom']),
  'calendar':    (f'<g {S}>{r(4,5.5,16,15,2)}{p("M4 10h16M8.5 3.5v4M15.5 3.5v4")}</g>', '사진', '색 달력', ['calendar_today_outlined']),
  # status and safety
  'lock':        (f'<g {S}>{r(5,10.5,14,10,2.2)}{p(LOCK_SHACKLE)}</g>', '상태', '잠김', ['lock_outline']),
  'lock-fill':   (f'<g {S}>{r(5,10.5,14,10,2.2,F)}{p(LOCK_SHACKLE)}</g>', '상태', '잠김 (작은 표시)', ['lock']),
  'eye':         (f'<g {S}>{p("M2.5 12s3.5-6.5 9.5-6.5S21.5 12 21.5 12s-3.5 6.5-9.5 6.5S2.5 12 2.5 12z")}{c(12,12,3)}</g>', '상태', '보이기', ['visibility']),
  'eye-off':     (f'<g {S}>{p("M2.5 12s3.5-6.5 9.5-6.5S21.5 12 21.5 12s-3.5 6.5-9.5 6.5S2.5 12 2.5 12z")}{c(12,12,3)}{p("M4 4l16 16")}</g>', '상태', '숨기기', ['visibility_off']),
  'info':        (f'<g {S}>{c(12,12,8.5)}{p("M12 11v5.5")}</g>{c(12,7.9,1.1,F)}', '상태', '안내', ['info_outline']),
  'bell':        (f'<g {S}>{p("M6.5 16.5V11a5.5 5.5 0 0 1 11 0v5.5l1.5 2h-14z")}{p("M10 20.5a2 2 0 0 0 4 0")}</g>', '상태', '알림', ['notifications_outlined']),
  'shield':      (f'<g {S}>{p("M12 3.5 19 6.5v5c0 4.4-3 7.7-7 9-4-1.3-7-4.6-7-9v-5z")}</g>', '상태', '개인정보', ['shield_outlined']),
  'flag':        (f'<g {S}>{p("M5.5 21V4.5")}{p("M5.5 5h11l-2.2 4 2.2 4h-11")}</g>', '상태', '신고', ['flag_outlined']),
  'block':       (f'<g {S}>{c(12,12,8.5)}{p("M6 6l12 12")}</g>', '상태', '차단', ['block_outlined']),
  'mail':        (f'<g {S}>{r(3.5,5.5,17,13,2)}{p("M4.5 7.5 12 13l7.5-5.5")}</g>', '상태', '이메일', ['mail_outline']),
  'device':      (f'<g {S}>{r(7,3.5,10,17,2)}{p("M11 17.5h2")}</g>', '상태', '이 기기', ['phone_android']),
}

manifest = []
for name, (body, group, label, repl) in ICONS.items():
    svg = f'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">{body}</svg>\n'
    with open(os.path.join(OUT, f'esel-{name}.svg'), 'w', encoding='utf-8') as fh:
        fh.write(svg)
    manifest.append({'name': name, 'file': f'icons/esel-{name}.svg', 'group': group, 'label': label, 'replaces': repl})

with open(os.path.join(OUT, '..', 'icons.json'), 'w', encoding='utf-8') as fh:
    json.dump({'grid': 24, 'stroke': 1.75, 'cap': 'round', 'join': 'round', 'color': 'currentColor',
               'note': '선택된 상태에서만 -fill 변형을 쓴다. Apple 로그인 버튼의 Apple 로고는 이 세트가 아닌 Apple 공식 로고를 쓴다.',
               'icons': manifest}, fh, ensure_ascii=False, indent=1)

# contact sheet (dark + light, 24 and 48 px)
SV = '<svg viewBox="0 0 24 24">'
cells = ''.join('<figure><div class="ic">' + SV + b + '</svg></div><div class="big">' + SV + b + '</svg></div><figcaption>' + n + '<br><span>' + l + '</span></figcaption></figure>' for n, (b, g, l, _) in ICONS.items())
html = f'''<!doctype html><meta charset="utf-8"><title>Esel icons</title>
<style>body{{margin:0;font:12px system-ui;background:#121211;color:#F2F1EB}} .grid{{display:grid;grid-template-columns:repeat(10,1fr);gap:0}}
figure{{margin:0;padding:10px 4px;border:1px solid rgba(242,241,235,.1);display:grid;justify-items:center;gap:6px}} .ic svg{{width:24px;height:24px}} .big svg{{width:48px;height:48px}}
figcaption{{text-align:center;color:#C4C3BB}} figcaption span{{color:#9A9991}} .light{{background:#F9F9FB;color:#292A27}} .light figure{{border-color:#E0E1DC}} .light figcaption{{color:#55574F}}</style>
<div class="grid">{cells}</div><div class="grid light">{cells}</div>'''
with open(SHEET, 'w', encoding='utf-8') as fh:
    fh.write(html)
print(len(ICONS), 'icons')
