'use strict';
const { callPublicApi } = require('../lib/publicApi');
const { cached } = require('../lib/cache');
const { latLngToGrid, nearestBaseDateTime } = require('../lib/grid');
const { config } = require('../config');
const { sampleWeather } = require('../data/sampleFallback');

const SKY = { 1: '맑음', 3: '구름많음', 4: '흐림' };
const PTY = { 0: '없음', 1: '비', 2: '비/눈', 3: '눈', 4: '소나기' };

/**
 * 위경도 기준 현재 시각 단기예보 요약.
 * 반환: { tempC, sky, rain, pop, recommend }
 */
async function current({ lat, lng }) {
  const { nx, ny } = latLngToGrid(lat, lng);
  const { base_date, base_time } = nearestBaseDateTime();
  const key = `weather:${nx},${ny}:${base_date}:${base_time}`;
  try {
    return await cached(
      key,
      async () => {
        const items = await callPublicApi(config.weather.base, 'getVilageFcst', {
          base_date,
          base_time,
          nx,
          ny,
          numOfRows: 300,
        });
        // 가장 이른 예보 시각의 값들을 추출
        const byCat = {};
        let firstFcst = null;
        for (const it of items) {
          const stamp = `${it.fcstDate}${it.fcstTime}`;
          if (firstFcst === null) firstFcst = stamp;
          if (stamp !== firstFcst) continue;
          byCat[it.category] = it.fcstValue;
        }
        const tempC = Number(byCat.TMP ?? byCat.T1H ?? NaN);
        const skyCode = Number(byCat.SKY ?? 1);
        const ptyCode = Number(byCat.PTY ?? 0);
        const pop = Number(byCat.POP ?? 0);
        const rain = PTY[ptyCode] || '없음';
        const indoor = ptyCode !== 0 || pop >= 60 || tempC >= 33 || tempC <= -5;
        return {
          tempC: Number.isFinite(tempC) ? tempC : null,
          sky: SKY[skyCode] || '맑음',
          rain,
          pop,
          recommend: indoor ? 'indoor' : 'outdoor',
        };
      },
      60 * 30
    );
  } catch (e) {
    if (e.code === 'NO_SERVICE_KEY') return { fallback: true, data: sampleWeather };
    throw e;
  }
}

module.exports = { current };
