import { NestFactory }       from '@nestjs/core';
import { ValidationPipe }    from '@nestjs/common';
import { SwaggerModule, DocumentBuilder } from '@nestjs/swagger';
import { RedisIoAdapter }    from './adapters/redis-io.adapter';
import { AppModule }         from './app.module';
import { HttpExceptionFilter } from './common/filters/http-exception.filter';
import * as compression      from 'compression';
import helmet                from 'helmet';
import rateLimit             from 'express-rate-limit';

async function bootstrap() {
  const app = await NestFactory.create(AppModule, { cors: false });
  app.use(helmet({ contentSecurityPolicy: false, crossOriginEmbedderPolicy: false }));
  app.enableCors({
    origin:      (process.env.CORS_ORIGINS ?? 'http://localhost:3000').split(','),
    methods:     ['GET','POST','PUT','PATCH','DELETE','OPTIONS'],
    credentials: true,
  });
  app.use('/api/v1/auth/', rateLimit({ windowMs: 15*60*1000, max: 20 }));
  app.use('/api/',         rateLimit({ windowMs:    60*1000, max: 300 }));
  app.use(compression());
  app.setGlobalPrefix('api/v1');
  app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true, forbidNonWhitelisted: true }));
  app.useGlobalFilters(new HttpExceptionFilter());

  const redisAdapter = new RedisIoAdapter(app);
  await redisAdapter.connectToRedis();
  app.useWebSocketAdapter(redisAdapter);

  if (process.env.NODE_ENV !== 'production') {
    const cfg = new DocumentBuilder()
      .setTitle('Novax API').setDescription('Novax Social OS — Full API').setVersion('1.0')
      .addBearerAuth({ type:'http', scheme:'bearer', bearerFormat:'JWT' }, 'JWT-Auth')
      .addTag('auth','Authentication').addTag('feed','Feed & Posts')
      .addTag('chat','Instant Messaging').addTag('stories','Stories')
      .addTag('servers','Community Servers').addTag('snaps','Ephemeral Snaps')
      .addTag('notifications','Notifications').addTag('search','Search')
      .addTag('health','Health Check').build();
    SwaggerModule.setup('api/docs', app, SwaggerModule.createDocument(app, cfg));
  }

  await app.listen(process.env.PORT ?? 3000);
  console.log(`🚀 Novax running on port ${process.env.PORT ?? 3000} [${process.env.NODE_ENV}]`);
  console.log(`📖 Swagger: http://localhost:${process.env.PORT ?? 3000}/api/docs`);
}
bootstrap().catch(err => { console.error('Fatal:', err); process.exit(1); });
