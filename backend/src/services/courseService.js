'use strict';
const tour = require('./tourService');
const weatherSvc = require('./weatherService');
const narasarang = require('./narasarangService');
const price = require('./priceService');
const geofence = require('./geofenceService');
const gemini = require('./geminiService');

/** 서비스 반환이 {fallback,data} 형태면 풀어줌 */
const unwrap = (r) => (r && r.fallback ? r.data : r);

/**
 * 코스 추천 오케스트레이션.
 * 1) 지오펜스 결정 → 2) 관광공사 주변 조회 → 3) 펜스 필터
 * 4) 나라사랑/가격 융합 → 5) 날씨 조회 → 6) Gemini(또는 규칙) 큐레이션
 *
 * @param {{lat,lng,radiusKm,companion,durationMin,returnTime,filter,region}} req
 */
async function recommend(req) {
  const {
    lat,
    lng,
    radiusKm = 10,
    companion = '가족',
    durationMin = 360,
    returnTime = '21:00',
    filter = 'AI 추천',
    region,
  } = req;

  const fence = await geofence.resolve({ lat, lng, radiusKm, region });

  // 후보 수집: 음식점 + 관광지
  const [food, spots] = await Promise.all([
    tour.nearby({ lat: fence.centerLat, lng: fence.centerLng, radius: fence.radiusKm * 1000, type: '음식점', rows: 15 }),
    tour.nearby({ lat: fence.centerLat, lng: fence.centerLng, radius: fence.radiusKm * 1000, type: '관광지', rows: 15 }),
  ]);
  let candidates = [...unwrap(food), ...unwrap(spots)];
  candidates = geofence.withinFence(candidates, fence);

  // 데이터 융합
  const [naraDict, priceDict, weather] = await Promise.all([
    narasarang.load({ region }),
    price.load({ region }),
    weatherSvc.current({ lat: fence.centerLat, lng: fence.centerLng }),
  ]);
  candidates = narasarang.enrich(candidates, naraDict);
  candidates = price.enrich(candidates, priceDict);
  const wx = unwrap(weather);

  // 필터 적용
  candidates = applyFilter(candidates, filter, wx);

  // 큐레이션
  let ordered;
  let summary = '';
  let reasons = {};
  const ai = await gemini.curate({ candidates, companion, weather: wx, durationMin, returnTime });
  if (ai) {
    const byId = Object.fromEntries(candidates.map((p) => [p.id, p]));
    ordered = ai.order.map((id) => byId[id]).filter(Boolean).slice(0, 4);
    reasons = ai.reasons || {};
    summary = ai.summary || '';
  } else {
    ordered = ruleOrder(candidates, companion, wx).slice(0, 3);
    summary = `${companion} 동행 · ${wx.recommend === 'indoor' ? '실내 위주' : '실외 포함'} 추천 코스`;
  }

  // 코스 메타: 총 소요시간 추정(체류 60분 + 이동 가정)
  const stops = ordered.map((p, i) => ({
    seq: i + 1,
    ...p,
    reason: reasons[p.id] || defaultReason(p, companion),
    stayMin: p.contentTypeId === 39 ? 60 : 90,
  }));
  const totalMin = stops.reduce((a, s) => a + s.stayMin, 0) + stops.length * 12;

  return {
    fence,
    weather: wx,
    companion,
    aiCurated: !!ai,
    summary,
    totalMin,
    departBy: computeDepartBy(returnTime, 35), // 부대까지 35분 가정
    stops,
  };
}

function applyFilter(list, filter, wx) {
  switch (filter) {
    case '맛집 중심':
      return list.filter((p) => p.contentTypeId === 39);
    case '가성비':
      return list.filter((p) => p.narasarang || p.price?.goodPrice || (p.price?.avgPrice ?? 99999) <= 10000);
    case '실내':
      return list.filter((p) => p.indoor);
    case 'AI 추천':
    default:
      // 날씨가 실내권장이면 실외 비중 축소
      return wx.recommend === 'indoor' ? list.filter((p) => p.indoor || p.contentTypeId === 12) : list;
  }
}

function score(p, companion) {
  let s = 0;
  if (p.narasarang) s += 30;
  if (p.price?.goodPrice) s += 20;
  if (companion === '동기' && (p.narasarang || (p.price?.avgPrice ?? 99999) <= 9000)) s += 15;
  if ((companion === '가족' || companion === '연인') && p.theme && /카페|경관|자연/.test(p.theme)) s += 15;
  if (p.dist != null) s += Math.max(0, 10 - p.dist / 1000); // 가까울수록 가점
  return s;
}

function ruleOrder(list, companion, wx) {
  const sorted = [...list].sort((a, b) => score(b, companion) - score(a, companion));
  // 식사 1곳은 포함되도록 보정
  const hasFood = sorted.slice(0, 3).some((p) => p.contentTypeId === 39);
  if (!hasFood) {
    const food = sorted.find((p) => p.contentTypeId === 39);
    if (food) {
      const rest = sorted.filter((p) => p.id !== food.id);
      return [food, ...rest];
    }
  }
  return sorted;
}

function defaultReason(p, companion) {
  if (p.narasarang) return '나라사랑가게 — 군인 할인이 적용돼요';
  if (p.price?.goodPrice) return '착한가격업소로 바가지 걱정이 없어요';
  if (p.contentTypeId === 39) return `${companion} 동행에 어울리는 로컬 맛집이에요`;
  return '동선상 들르기 좋은 가까운 장소예요';
}

/** "21:00" - 35분 → 복귀 출발 권장시각 */
function computeDepartBy(returnTime, travelMin) {
  const [h, m] = returnTime.split(':').map(Number);
  const d = new Date();
  d.setHours(h, m - travelMin, 0, 0);
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
}

module.exports = { recommend };
