'use strict';
const NodeCache = require('node-cache');
const { config } = require('../config');

const cache = new NodeCache({ stdTTL: config.cacheTtlSec, checkperiod: 120 });

/** key로 캐시 조회, 없으면 producer() 실행 후 저장. */
async function cached(key, producer, ttl) {
  const hit = cache.get(key);
  if (hit !== undefined) return hit;
  const value = await producer();
  cache.set(key, value, ttl);
  return value;
}

module.exports = { cache, cached };
