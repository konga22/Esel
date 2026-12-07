import { ApiProperty } from '@nestjs/swagger';

export class ShareLinkDto {
  @ApiProperty({ example: 'Y7Xq2_uP4r6q8x...' })
  token: string;

  @ApiProperty({ example: '/api/share-links/Y7Xq2_uP4r6q8x...' })
  path: string;

  @ApiProperty({
    example: '/api/share-links/Y7Xq2_uP4r6q8x.../page',
    description:
      '앱 없는 사람이 브라우저로 여는 표지 페이지 경로. 앱이 서버 주소를 앞에 붙여 공유한다.',
  })
  webPath: string;

  @ApiProperty({ format: 'date-time' })
  createdAt: string;
}
