'use strict';
const { callPublicApi } = require('../lib/publicApi');
const { cached } = require('../lib/cache');
const { config } = require('../config');
const { sampleNarasarang } = require('../data/sampleFallback');

/**
 * 병무청 나라사랑가게(군 제휴 할인 업소) 조회.
 *
 * ⚠ 기관별 오퍼레이션 경로/필드명이 달라 .env(NARASARANG_BASE/OP)로 주입해야 합니다.
 *    비어 있으면 샘플 데이터로 동작합니다.
 *
 * 반환: placeId 또는 업소명으로 매칭 가능한 { byId, byName } 딕셔너리.
 */
async function load({ region } = {}) {
  if (!config.narasarang.base || !config.narasarang.op || !config.dataGoKr.serviceKey) {
    return { fallback: true, byId: sampleNarasarang, byName: {} };
  }
  const key = `narasarang:${region || 'all'}`;
  return cached(key, async () => {
    const items = await callPublicApi(config.narasarang.base, config.narasarang.op, {
      numOfRows: 1000,
      ...(region ? { region } : {}),
    });
    const byName = {};
    for (const it of items) {
      // 실제 필드명에 맞춰 조정하세요(예: it.shopNm, it.dcRt 등).
      const name = it.shopNm || it.bizesNm || it.name;
      if (!name) continue;
      byName[name.trim()] = {
        discount: Number(it.dcRt || it.discountRate || 10) || 10,
        label: '나라사랑가게',
        note: `군인 할인`,
      };
    }
    return { byId: {}, byName };
  });
}

/** place 목록에 할인 정보 부착 */
function enrich(places, dict) {
  return places.map((p) => {
    const hit = dict.byId?.[p.id] || dict.byName?.[p.name];
    return hit ? { ...p, narasarang: hit } : p;
  });
}

module.exports = { load, enrich };
