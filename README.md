<div align="center">

# 🌐 Novax — Social OS

**منصة اجتماعية شاملة | Android + NestJS + PostgreSQL + Redis + Docker + K8s**

[![Android](https://img.shields.io/badge/Android-Kotlin%20Compose-3DDC84?logo=android&logoColor=white)](/)
[![Backend](https://img.shields.io/badge/Backend-NestJS-E0234E?logo=nestjs&logoColor=white)](/)
[![DB](https://img.shields.io/badge/DB-PostgreSQL%20%7C%20MongoDB%20%7C%20Redis-336791?logo=postgresql)](/)
[![Docker](https://img.shields.io/badge/DevOps-Docker%20%7C%20K8s-2496ED?logo=docker)](/)

</div>

---

## ✨ المميزات الكاملة

| # | الميزة | التقنية |
|---|--------|---------|
| 1 | 📰 Feed اجتماعي | Paging3 + Redis Cache |
| 2 | 💬 دردشة E2EE فورية | Signal Protocol + Socket.IO |
| 3 | 📹 مكالمات فيديو جماعية | Jitsi Meet SDK + WebRTC SFU |
| 4 | 👻 Snaps عابرة | Auto-delete + Screenshot Alert |
| 5 | 📖 قصص 24 ساعة | CameraX + ML Kit Face Filters |
| 6 | 🏠 خوادم مجتمعية | Discord-like + Roles + Channels |
| 7 | 🔔 إشعارات فورية | Firebase FCM |
| 8 | 💰 محفظة رقمية | Novax Coins Economy |
| 9 | 🔍 بحث متقدم | pg_trgm + Elasticsearch |
| 10 | 🛡️ إشراف ذكي | AWS Rekognition + ClamAV |

---

## 🏗️ البنية المعمارية

```
novax/
├── 📱 android/           Kotlin + Jetpack Compose + Clean Architecture
│   └── app/src/main/java/com/novax/app/
│       ├── data/         Room + Retrofit + Socket.IO
│       ├── domain/       UseCases + Models
│       └── presentation/ Screens + ViewModels (MVVM + MVI)
├── ⚙️  backend/           NestJS Microservices (TypeScript)
│   └── src/modules/      auth, feed, chat, stories, servers, snaps...
├── 🐳 docker/            Docker Compose (14 services)
├── ☸️  k8s/               Kubernetes (HPA + Ingress + Zero Downtime)
├── 🗄️  database/          PostgreSQL Schema (20 tables + triggers)
├── 📊 monitoring/        Prometheus + Grafana + ELK Stack
└── 🧪 tests/             Unit + Integration + Load (k6)
```

---

## 🚀 تشغيل سريع (5 دقائق)

### المتطلبات
- Docker & Docker Compose 24+
- Node.js 20+
- Android Studio Hedgehog+ (للموبايل)

### الخطوات
```bash
# 1. استنساخ
git clone https://github.com/limeornime-sketch/novax.git
cd novax

# 2. إعداد المتغيرات
cp backend/.env.example backend/.env
# عدّل القيم في backend/.env

# 3. تشغيل كل الخدمات
docker compose -f docker/docker-compose.yml up -d

# 4. تحقق من الصحة
curl http://localhost:3000/api/v1/health
```

### الروابط بعد التشغيل
| الخدمة | الرابط |
|--------|--------|
| 🔌 API | http://localhost:3000 |
| 📖 Swagger | http://localhost:3000/api/docs |
| 📊 Grafana | http://localhost:3100 |
| 🐰 RabbitMQ | http://localhost:15672 |

---

## 📱 Android

```bash
cd android
./gradlew assembleDebug
# أو افتح في Android Studio
```

---

## 🔒 الأمان

- ✅ **E2EE** — Signal Protocol (الخادم لا يقرأ الرسائل)
- ✅ **Android Keystore** — مفاتيح التشفير محمية بالجهاز
- ✅ **JWT Rotation** — Access 15min + Refresh 30days  
- ✅ **HTTP-only Cookies** — محمية من XSS
- ✅ **Rate Limiting** — حماية من DDoS
- ✅ **ClamAV** — فحص الملفات المرفوعة

---

## 🧪 الاختبارات

```bash
cd backend
npm run test:unit        # Unit Tests
npm run test:integration # Integration Tests
k6 run tests/load/main.js # Load Test (1000 users)
```

---

## 📖 التوثيق الكامل

- [قاعدة البيانات](database/schema.sql)
- [Docker Compose](docker/docker-compose.yml)
- [Kubernetes](k8s/)
- [CI/CD Pipeline](.github/workflows/)

---

<div align="center">
Built with ❤️ — Novax Team 2025
</div>
