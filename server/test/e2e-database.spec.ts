import { e2eDatabaseUrl } from './e2e-database.js';

describe('e2eDatabaseUrl', () => {
  it('개발 DB 이름 끝에 _e2e를 붙이고 나머지(계정·호스트·schema)는 그대로 둔다', () => {
    expect(
      e2eDatabaseUrl(
        'postgresql://esel:esel_dev@localhost:5432/esel?schema=public',
      ),
    ).toBe('postgresql://esel:esel_dev@localhost:5432/esel_e2e?schema=public');
  });

  it('이미 _e2e인 주소는 그대로 둔다(테스트 파일마다 불려도 esel_e2e_e2e가 되지 않음)', () => {
    const url = 'postgresql://esel:esel_dev@localhost:5432/esel_e2e';
    expect(e2eDatabaseUrl(url)).toBe(url);
  });

  it('DB 이름에 영문·숫자·_ 말고 다른 글자가 있으면 멈춘다(SQL에 이름을 넣기 때문)', () => {
    expect(() =>
      e2eDatabaseUrl('postgresql://esel@localhost:5432/esel%22%3B'),
    ).toThrow(/영문·숫자·_/);
  });
});
