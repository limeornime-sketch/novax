import { Controller, Get } from '@nestjs/common';
import { ApiTags }          from '@nestjs/swagger';

@ApiTags('health')
@Controller('health')
export class HealthController {
  @Get()
  check() {
    return { status: 'ok', timestamp: new Date().toISOString(), uptime: Math.floor(process.uptime()), version: process.env.npm_package_version ?? '1.0.0' };
  }
  @Get('ready')
  ready() {
    return { status: 'ok', services: { api: 'up', timestamp: new Date().toISOString() } };
  }
}
