import http  from 'k6/http';
import ws    from 'k6/ws';
import { check, sleep } from 'k6';
import { Trend, Rate }  from 'k6/metrics';

const feedTime = new Trend('feed_load_ms');
const wsErrors = new Rate('ws_errors');

export const options = {
  scenarios: {
    feed: {
      executor: 'ramping-vus',
      stages: [
        { duration: '2m', target: 500  },
        { duration: '5m', target: 1000 },
        { duration: '2m', target: 0    },
      ],
      exec: 'feedTest',
    },
    chat: {
      executor: 'constant-vus',
      vus: 200, duration: '5m',
      exec: 'chatTest', startTime: '2m',
    },
  },
  thresholds: {
    http_req_duration: ['p(95)<2000'],
    http_req_failed:   ['rate<0.01'],
    ws_errors:         ['rate<0.05'],
    feed_load_ms:      ['p(90)<1500'],
  },
};

const BASE = __ENV.BASE_URL || 'https://staging-api.novax.app';
const WS   = __ENV.WS_URL   || 'wss://staging-ws.novax.app';

export function feedTest() {
  const login = http.post(`${BASE}/api/v1/auth/login`,
    JSON.stringify({ identifier: 'loadtest@novax.test', password: 'Test@123456' }),
    { headers: { 'Content-Type': 'application/json' } });
  if (login.status !== 200) { sleep(2); return; }

  const token   = login.json('accessToken');
  const headers = { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' };
  const start   = Date.now();
  const feed    = http.get(`${BASE}/api/v1/feed?page=1&limit=20`, { headers });
  feedTime.add(Date.now() - start);
  check(feed, { 'feed 200': r => r.status === 200, 'has data': r => r.json('data')?.length > 0 });
  sleep(2);
}

export function chatTest() {
  const login = http.post(`${BASE}/api/v1/auth/login`,
    JSON.stringify({ identifier: 'loadtest2@novax.test', password: 'Test@123456' }),
    { headers: { 'Content-Type': 'application/json' } });
  if (login.status !== 200) { sleep(5); return; }
  const token = login.json('accessToken');

  const res = ws.connect(`${WS}?token=${token}`, {}, socket => {
    socket.on('open',  () => socket.send(JSON.stringify({ event: 'chat:join', data: { chatId: 'test-room' } })));
    socket.on('error', () => wsErrors.add(1));
    let i = 0;
    const iv = socket.setInterval(() => {
      if (i++ >= 5) { socket.clearInterval(iv); return; }
      socket.send(JSON.stringify({ event: 'message:send', data: { chatId: 'test-room', content: `msg ${i}` } }));
    }, 3000);
    socket.setTimeout(() => socket.close(), 30000);
  });
  check(res, { 'WS connected': r => r && r.status === 101 });
  sleep(5);
}
