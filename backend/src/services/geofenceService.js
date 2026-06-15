'use strict';
const { callPublicApi } = require('../lib/publicApi');
const { cached } = require('../lib/cache');
const { config } = require('../config');
const { sampleGeofence } = require('../data/sampleFallback');

/**
 * 위수지역 기준점(입영부대/예비군 훈련장 위치)을 받아 지오펜스를 정의.
 *
 * 보안상 부대 위치를 직접 노출하지 않으므로, 클라이언트가 보낸 "사용자 설정 중심점"을
 * 우선 사용하고, 기준 데이터는 반경/유효성 검증 보조용으로만 사용합니다.
 *
 * ⚠ GEOFENCE_BASE/OP 미설정 시 샘플 좌표 사용.
 * @param {{lat?:number,lng?:number,radiusKm?:number,region?:string}} p
 */
async function resolve({ lat, lng, radiusKm = 10, region } = {}) {
  // 사용자가 직접 중심점을 지정했으면 그대로 지오펜스 생성(권장 흐름).
  if (lat != null && lng != null) {
    return {
      centerLat: Number(lat),
      centerLng: Number(lng),
      radiusKm: Number(radiusKm) || 10,
      label: '사용자 설정 반경',
      source: 'user',
    };
  }

  if (!config.geofence.base || !config.geofence.op || !config.dataGoKr.serviceKey) {
    return { ...sampleGeofence, radiusKm: Number(radiusKm) || sampleGeofence.radiusKm, fallback: true };
  }

  const key = `geofence:${region || 'all'}`;
  return cached(key, async () => {
    const items = await callPublicApi(config.geofence.base, config.geofence.op, {
      numOfRows: 500,
      ...(region ? { region } : {}),
    });
    const first = items[0] || {};
    return {
      centerLat: Number(first.lat || first.la || sampleGeofence.centerLat),
      centerLng: Number(first.lng || first.lo || sampleGeofence.centerLng),
      radiusKm: Number(radiusKm) || 10,
      label: '기준점 기반 반경',
      source: 'public',
    };
  });
}

/** 하버사인 거리(km) */
function distanceKm(aLat, aLng, bLat, bLng) {
  const R = 6371;
  const dLat = ((bLat - aLat) * Math.PI) / 180;
  const dLng = ((bLng - aLng) * Math.PI) / 180;
  const s =
    Math.sin(dLat / 2) ** 2 +
    Math.cos((aLat * Math.PI) / 180) *
      Math.cos((bLat * Math.PI) / 180) *
      Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(s), Math.sqrt(1 - s));
}

/** 지오펜스 안의 장소만 필터 */
function withinFence(places, fence) {
  return places.filter((p) => {
    if (p.lat == null || p.lng == null) return false;
    return distanceKm(fence.centerLat, fence.centerLng, p.lat, p.lng) <= fence.radiusKm;
  });
}

module.exports = { resolve, distanceKm, withinFence };
