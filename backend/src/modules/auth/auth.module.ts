import { Module }          from '@nestjs/common';
import { JwtModule }        from '@nestjs/jwt';
import { PassportModule }   from '@nestjs/passport';
import { ConfigService }    from '@nestjs/config';
// Full implementation: AuthService, TokenService, SessionService, TwoFactorService
// Strategies: JWT, Google, Apple, Local
// Guards: JwtAuthGuard, WsJwtGuard
// See conversation Part 3 for complete code
@Module({
  imports: [
    PassportModule.register({ defaultStrategy: 'jwt' }),
    JwtModule.registerAsync({
      inject: [ConfigService],
      useFactory: (c: ConfigService) => ({
        secret: c.getOrThrow('JWT_ACCESS_SECRET'),
        signOptions: { expiresIn: '15m' },
      }),
    }),
  ],
  controllers: [],
  providers: [],
  exports: [JwtModule],
})
export class AuthModule {}
