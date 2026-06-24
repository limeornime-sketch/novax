import { IoAdapter }        from '@nestjs/platform-socket.io';
import { ServerOptions }    from 'socket.io';
import { createAdapter }    from '@socket.io/redis-adapter';
import { createClient }     from 'redis';
import { INestApplication } from '@nestjs/common';

export class RedisIoAdapter extends IoAdapter {
  private adapterConstructor: ReturnType<typeof createAdapter>;

  constructor(private readonly app: INestApplication) { super(app); }

  async connectToRedis() {
    const url = process.env.REDIS_URL ?? `redis://:${process.env.REDIS_PASSWORD}@${process.env.REDIS_HOST ?? 'localhost'}:${process.env.REDIS_PORT ?? 6379}`;
    const pub = createClient({ url });
    const sub = pub.duplicate();
    await Promise.all([pub.connect(), sub.connect()]);
    this.adapterConstructor = createAdapter(pub, sub);
    console.log('✅ Redis WS Adapter — Horizontal scaling enabled');
  }

  createIOServer(port: number, options?: ServerOptions) {
    const server = super.createIOServer(port, {
      ...options,
      cors: { origin: (process.env.CORS_ORIGINS ?? '').split(','), credentials: true },
      pingTimeout: 60000, pingInterval: 25000,
      transports: ['websocket', 'polling'],
    });
    server.adapter(this.adapterConstructor);
    return server;
  }
}
