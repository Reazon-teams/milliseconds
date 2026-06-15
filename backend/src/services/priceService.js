'use strict';
const { callPublicApi } = require('../lib/publicApi');
const { cached } = require('../lib/cache');
const { config } = require('../config');
const { samplePrices } = require('../data/sampleFallback');

/**
 * 물가정보 + 착한가격업소 융합.
 *
 * ⚠ PRICE_BASE/OP(지자체 물가), GOODPRICE_BASE/OP(행안부 착한가격업소)를 .env로 주입.
 *    비어 있으면 샘플 데이터로 동작합니다.
 *
 * 반환: { byId, byName } — { avgPrice, goodPrice, source }
 */
async function load({ region } = {}) {
  const hasGood = config.goodprice.base && config.goodprice.op;
  const hasPrice = config.price.base && config.price.op;
  if ((!hasGood && !hasPrice) || !config.dataGoKr.serviceKey) {
    return { fallback: true, byId: samplePrices, byName: {} };
  }

  const key = `price:${region || 'all'}`;
  return cached(key, async () => {
    const byName = {};

    if (hasGood) {
      const goods = await callPublicApi(config.goodprice.base, config.goodprice.op, {
        numOfRows: 1000,
        ...(region ? { region } : {}),
      });
      for (const it of goods) {
        const name = (it.bizesNm || it.shopNm || it.name || '').trim();
        if (!name) continue;
        byName[name] = { ...(byName[name] || {}), goodPrice: true, source: '착한가격업소' };
      }
    }

    if (hasPrice) {
      const prices = await callPublicApi(config.price.base, config.price.op, {
        numOfRows: 1000,
        ...(region ? { region } : {}),
      });
      for (const it of prices) {
        const name = (it.bizesNm || it.shopNm || it.name || '').trim();
        const avg = Number(it.price || it.avgPrice || it.amount || 0) || null;
        if (!name) continue;
        byName[name] = { ...(byName[name] || {}), avgPrice: avg, source: byName[name]?.source || '물가정보' };
      }
    }

    return { byId: {}, byName };
  });
}

function enrich(places, dict) {
  return places.map((p) => {
    const hit = dict.byId?.[p.id] || dict.byName?.[p.name];
    return hit ? { ...p, price: hit } : p;
  });
}

module.exports = { load, enrich };
