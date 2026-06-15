'use strict';

/**
 * 위경도(WGS84) → 기상청 격자(nx, ny) 변환.
 * 기상청 단기예보 LCC DFS 공식(공식 샘플과 동일).
 */
function latLngToGrid(lat, lon) {
  const RE = 6371.00877; // 지구 반경(km)
  const GRID = 5.0; // 격자 간격(km)
  const SLAT1 = 30.0;
  const SLAT2 = 60.0;
  const OLON = 126.0;
  const OLAT = 38.0;
  const XO = 43;
  const YO = 136;
  const DEGRAD = Math.PI / 180.0;

  const re = RE / GRID;
  const slat1 = SLAT1 * DEGRAD;
  const slat2 = SLAT2 * DEGRAD;
  const olon = OLON * DEGRAD;
  const olat = OLAT * DEGRAD;

  let sn =
    Math.tan(Math.PI * 0.25 + slat2 * 0.5) /
    Math.tan(Math.PI * 0.25 + slat1 * 0.5);
  sn = Math.log(Math.cos(slat1) / Math.cos(slat2)) / Math.log(sn);
  let sf = Math.tan(Math.PI * 0.25 + slat1 * 0.5);
  sf = (Math.pow(sf, sn) * Math.cos(slat1)) / sn;
  let ro = Math.tan(Math.PI * 0.25 + olat * 0.5);
  ro = (re * sf) / Math.pow(ro, sn);

  let ra = Math.tan(Math.PI * 0.25 + lat * DEGRAD * 0.5);
  ra = (re * sf) / Math.pow(ra, sn);
  let theta = lon * DEGRAD - olon;
  if (theta > Math.PI) theta -= 2.0 * Math.PI;
  if (theta < -Math.PI) theta += 2.0 * Math.PI;
  theta *= sn;

  const nx = Math.floor(ra * Math.sin(theta) + XO + 0.5);
  const ny = Math.floor(ro - ra * Math.cos(theta) + YO + 0.5);
  return { nx, ny };
}

/**
 * 단기예보 base_date/base_time 계산.
 * 발표시각(0200,0500,0800,1100,1400,1700,2000,2300) 중 현재보다 앞선 가장 가까운 시각.
 * 발표 후 약 10분 뒤 제공되므로 안전하게 -45분 보정.
 */
function nearestBaseDateTime(now = new Date()) {
  const slots = [2, 5, 8, 11, 14, 17, 20, 23];
  const d = new Date(now.getTime() - 45 * 60 * 1000); // 45분 보정
  let hour = d.getHours();
  let baseHour = slots[0];
  let useYesterday = false;
  const past = slots.filter((s) => s <= hour);
  if (past.length === 0) {
    baseHour = slots[slots.length - 1];
    useYesterday = true;
  } else {
    baseHour = past[past.length - 1];
  }
  const target = new Date(d);
  if (useYesterday) target.setDate(target.getDate() - 1);
  const yyyy = target.getFullYear();
  const mm = String(target.getMonth() + 1).padStart(2, '0');
  const dd = String(target.getDate()).padStart(2, '0');
  return {
    base_date: `${yyyy}${mm}${dd}`,
    base_time: `${String(baseHour).padStart(2, '0')}00`,
  };
}

module.exports = { latLngToGrid, nearestBaseDateTime };
