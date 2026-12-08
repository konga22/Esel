import { Body, Controller, Get, Param, Post, Res } from '@nestjs/common';
import {
  ApiBadRequestResponse,
  ApiBearerAuth,
  ApiCreatedResponse,
  ApiNotFoundResponse,
  ApiOperation,
  ApiOkResponse,
  ApiProduces,
  ApiTags,
  ApiUnauthorizedResponse,
  ApiUnprocessableEntityResponse,
} from '@nestjs/swagger';
import type { Response } from 'express';
import type { AuthUser } from '../auth/auth-user.js';
import { CurrentUser } from '../auth/current-user.decorator.js';
import { OptionalCurrentUser } from '../auth/optional-current-user.decorator.js';
import { Public } from '../common/public.decorator.js';
import { CreateShareLinkDto } from './dto/create-share-link.dto.js';
import { ShareLinkDto } from './dto/share-link.dto.js';
import { SharedIssuePublicDto } from './dto/shared-issue-public.dto.js';
import { SHARE_PAGE_HEADERS } from './share-page.render.js';
import { ShareService } from './share.service.js';

@ApiTags('share')
@ApiBearerAuth()
@Controller('share-links')
export class ShareController {
  constructor(private readonly shareService: ShareService) {}

  @Public()
  @Get(':token')
  @ApiOperation({ summary: '공유 링크 열기' })
  @ApiOkResponse({ type: SharedIssuePublicDto })
  @ApiNotFoundResponse({ description: 'NOT_FOUND' })
  open(
    @OptionalCurrentUser() user: AuthUser | null,
    @Param('token') token: string,
  ): Promise<SharedIssuePublicDto> {
    return this.shareService.open(user?.id ?? null, token);
  }

  @Public()
  @Get(':token/page')
  @ApiOperation({
    summary: '앱 없는 사람이 여는 공유 표지 웹 페이지(읽기 전용 HTML)',
  })
  @ApiProduces('text/html')
  @ApiOkResponse({
    description: 'SharedIssueHtml: 사진·사인·호수·색·한 줄로 그린 표지',
    schema: { type: 'string' },
  })
  @ApiNotFoundResponse({
    description: 'NOT_FOUND: JSON이 아니라 "볼 수 없는 표지예요" HTML',
  })
  async page(
    @Param('token') token: string,
    @Res() response: Response,
  ): Promise<void> {
    const page = await this.shareService.page(token);
    response.status(page.status).set(SHARE_PAGE_HEADERS).send(page.html);
  }

  @Post()
  @ApiOperation({ summary: '공개된 표지·공동 트윈의 공유 링크 만들기' })
  @ApiCreatedResponse({ type: ShareLinkDto })
  @ApiBadRequestResponse({ description: 'VALIDATION' })
  @ApiUnauthorizedResponse({ description: 'AUTH_REQUIRED 또는 TOKEN_EXPIRED' })
  @ApiNotFoundResponse({ description: 'NOT_FOUND' })
  @ApiUnprocessableEntityResponse({ description: 'SHARE_NOT_PUBLIC' })
  create(
    @CurrentUser() user: AuthUser,
    @Body() input: CreateShareLinkDto,
  ): Promise<ShareLinkDto> {
    return this.shareService.create(user.id, input);
  }
}
