import { Module }                from '@nestjs/common';
import { ConfigModule, ConfigService } from '@nestjs/config';
import { TypeOrmModule }         from '@nestjs/typeorm';
import { MongooseModule }        from '@nestjs/mongoose';
import { BullModule }            from '@nestjs/bull';
import { ScheduleModule }        from '@nestjs/schedule';
import { EventEmitterModule }    from '@nestjs/event-emitter';
import { ThrottlerModule }       from '@nestjs/throttler';
import { AuthModule }            from './modules/auth/auth.module';
import { UsersModule }           from './modules/users/users.module';
import { FeedModule }            from './modules/feed/feed.module';
import { ChatModule }            from './modules/chat/chat.module';
import { StoriesModule }         from './modules/stories/stories.module';
import { ServersModule }         from './modules/servers/servers.module';
import { SnapsModule }           from './modules/snaps/snaps.module';
import { NotificationsModule }   from './modules/notifications/notifications.module';
import { SearchModule }          from './modules/search/search.module';
import { MediaModule }           from './modules/media/media.module';
import { WalletModule }          from './modules/wallet/wallet.module';
import { ModerationModule }      from './modules/moderation/moderation.module';
import { HealthModule }          from './health/health.module';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true, cache: true }),
    TypeOrmModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (c: ConfigService) => ({
        type: 'postgres',
        host: c.get('DB_HOST','localhost'), port: c.get<number>('DB_PORT',5432),
        username: c.get('DB_USER','novax'), password: c.get('DB_PASSWORD'),
        database: c.get('DB_NAME','novax_db'),
        entities: [__dirname + '/**/*.entity{.ts,.js}'],
        migrations: ['dist/migrations/*.js'],
        migrationsRun: true, synchronize: false,
        ssl: c.get('NODE_ENV')==='production' ? { rejectUnauthorized: true } : false,
        poolSize: 20,
      }),
    }),
    MongooseModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (c: ConfigService) => ({ uri: c.get('MONGODB_URI'), connectionName: 'chat' }),
    }),
    BullModule.forRootAsync({
      inject: [ConfigService],
      useFactory: (c: ConfigService) => ({
        redis: { host: c.get('REDIS_HOST','localhost'), port: c.get<number>('REDIS_PORT',6379), password: c.get('REDIS_PASSWORD') },
        defaultJobOptions: { removeOnComplete: 100, attempts: 3, backoff: { type: 'exponential', delay: 1000 } },
      }),
    }),
    ThrottlerModule.forRoot([{ name:'short',ttl:1000,limit:10 },{ name:'long',ttl:60000,limit:1000 }]),
    ScheduleModule.forRoot(),
    EventEmitterModule.forRoot({ wildcard: true }),
    AuthModule, UsersModule, FeedModule, ChatModule, StoriesModule,
    ServersModule, SnapsModule, NotificationsModule, SearchModule,
    MediaModule, WalletModule, ModerationModule, HealthModule,
  ],
})
export class AppModule {}
