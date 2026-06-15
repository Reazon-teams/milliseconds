'use strict';
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const { config, logStatus } = require('./config');
const api = require('./routes');

const app = express();

// CORS — 개발 편의를 위해 origin 목록이 비어 있으면 전체 허용.
app.use(
  cors({
    origin: (origin, cb) => {
      if (!origin || config.corsOrigins.length === 0) return cb(null, true);
      return cb(null, config.corsOrigins.includes(origin));
    },
  })
);
app.use(express.json());
app.use(morgan('dev'));

app.get('/', (req, res) =>
  res.json({ name: '타임-세이프 플래너 API', docs: '/api/health' })
);
app.use('/api', api);

app.use((req, res) => res.status(404).json({ ok: false, error: 'NOT_FOUND' }));

app.listen(config.port, () => {
  logStatus();
  console.log(`▶ 서버 실행: http://localhost:${config.port}`);
  console.log(`  헬스체크 : http://localhost:${config.port}/api/health`);
});
