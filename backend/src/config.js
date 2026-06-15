'use strict';
require('dotenv').config();

/** 환경설정 한 곳 모음. 누락된 키는 서버 기동 시 경고만 출력하고 폴백으로 동작. */
const config = {
  port: Number(process.env.PORT) || 4000,
  corsOrigins: (process.env.CORS_ORIGINS || '')
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean),

  dataGoKr: {
    serviceKey: process.env.DATA_GO_KR_SERVICE_KEY || '',
  },
  tour: {
    base: process.env.TOUR_BASE || 'http://apis.data.go.kr/B551011/KorService1',
    appName: process.env.TOUR_APP_NAME || 'TimeSafePlanner',
  },
  weather: {
    base:
      process.env.WEATHER_BASE ||
      'http://apis.data.go.kr/1360000/VilageFcstInfoService_2.0',
  },
  narasarang: { base: process.env.NARASARANG_BASE || '', op: process.env.NARASARANG_OP || '' },
  price: { base: process.env.PRICE_BASE || '', op: process.env.PRICE_OP || '' },
  goodprice: { base: process.env.GOODPRICE_BASE || '', op: process.env.GOODPRICE_OP || '' },
  geofence: { base: process.env.GEOFENCE_BASE || '', op: process.env.GEOFENCE_OP || '' },

  gemini: {
    apiKey: process.env.GEMINI_API_KEY || '',
    model: process.env.GEMINI_MODEL || 'gemini-2.0-flash',
  },

  cacheTtlSec: 60 * 30, // 30분
};

/** 기동 시 어떤 기능이 실데이터/폴백으로 도는지 한눈에 알려줌. */
function logStatus() {
  const ok = (v) => (v ? '✓ 실데이터' : '· 폴백/비활성');
  console.log('──────────────────────────────────────────────');
  console.log(' 타임-세이프 플래너 백엔드 — 연동 상태');
  console.log('  공공데이터 인증키 :', ok(config.dataGoKr.serviceKey));
  console.log('  관광공사 TourAPI  :', ok(config.dataGoKr.serviceKey && config.tour.base));
  console.log('  기상청 단기예보    :', ok(config.dataGoKr.serviceKey && config.weather.base));
  console.log('  나라사랑가게      :', ok(config.dataGoKr.serviceKey && config.narasarang.base));
  console.log('  물가/착한가격     :', ok(config.dataGoKr.serviceKey && (config.price.base || config.goodprice.base)));
  console.log('  위수지역 기준점    :', ok(config.dataGoKr.serviceKey && config.geofence.base));
  console.log('  Gemini 큐레이션   :', ok(config.gemini.apiKey));
  console.log('──────────────────────────────────────────────');
}

module.exports = { config, logStatus };
