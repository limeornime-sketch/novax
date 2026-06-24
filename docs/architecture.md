# Novax Architecture

## Overview
Novax is a Social OS combining multiple platforms into one.

## Stack
- **Mobile**: Kotlin + Jetpack Compose + Clean Architecture (MVVM)
- **Backend**: NestJS Microservices + TypeScript
- **Database**: PostgreSQL (main) + MongoDB (chat) + Redis (cache/sessions)
- **Messaging**: RabbitMQ (async events) + Socket.IO (realtime)
- **Storage**: AWS S3 + CloudFront CDN
- **DevOps**: Docker + Kubernetes + Prometheus + Grafana

## Security
- E2EE via Signal Protocol
- Android Keystore for key storage
- JWT with 15min access + 30day refresh rotation
- HTTP-only cookies for refresh tokens
- Rate limiting + Helmet + CORS
