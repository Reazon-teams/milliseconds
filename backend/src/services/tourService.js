'use strict';
const { callPublicApi } = require('../lib/publicApi');
const { cached } = require('../lib/cache');
const { config } = require('../config');
const { samplePlaces } = require('../data/sampleFallback');

const CT = { 음식점: 39, 관광지: 12, 문화시설: 14, 숙박: 32, 레포츠: 28, 쇼핑: 38 };

/** 관광공사 item → 앱 표준 Place로 정규화 */
function normalize(it) {
  const ctid = Number(it.contenttypeid) || 0;
  const indoorTypes = [14, 32, 38, 39]; // 문화시설/숙박/쇼핑/음식점 = 실내 가정
  return {
    id: String(it.contentid || ''),
    name: it.title || '',
    category:
      Object.keys(CT).find((k) => CT[k] === ctid) || (it.cat1 ? '관광지' : ''),
    contentTypeId: ctid,
    addr: [it.addr1, it.addr2].filter(Boolean).join(' '),
    lat: Number(it.mapy) || null,
    lng: Number(it.mapx) || null,
    image: it.firstimage || it.firstimage2 || '',
    tel: it.tel || '',
    indoor: indoorTypes.includes(ctid),
    theme: it.cat3 || '',
    dist: it.dist ? Number(it.dist) : null, // m
  };
}

/**
 * 위치 기반 주변 관광/음식/숙박 조회.
 * @param {{lat:number,lng:number,radius?:number,type?:string,rows?:number}} p
 */
async function nearby({ lat, lng, radius = 10000, type, rows = 20 }) {
  const contentTypeId = type ? CT[type] : undefined;
  const key = `tour:nearby:${lat},${lng}:${radius}:${contentTypeId || 'all'}:${rows}`;
  try {
    return await cached(key, async () => {
      const items = await callPublicApi(config.tour.base, 'locationBasedList1', {
        MobileOS: 'ETC',
        MobileApp: config.tour.appName,
        mapX: lng,
        mapY: lat,
        radius,
        arrange: 'E', // 거리순
        numOfRows: rows,
        ...(contentTypeId ? { contentTypeId } : {}),
      });
      return items.map(normalize).filter((p) => p.lat && p.lng);
    });
  } catch (e) {
    if (e.code === 'NO_SERVICE_KEY') return { fallback: true, data: samplePlaces };
    throw e;
  }
}

/** 키워드 검색 */
async function search({ keyword, rows = 20 }) {
  const key = `tour:search:${keyword}:${rows}`;
  try {
    return await cached(key, async () => {
      const items = await callPublicApi(config.tour.base, 'searchKeyword1', {
        MobileOS: 'ETC',
        MobileApp: config.tour.appName,
        keyword,
        numOfRows: rows,
        arrange: 'O',
      });
      return items.map(normalize);
    });
  } catch (e) {
    if (e.code === 'NO_SERVICE_KEY')
      return { fallback: true, data: samplePlaces.filter((p) => p.name.includes(keyword || '')) };
    throw e;
  }
}

/** 상세(공통정보) — 개요/이미지 */
async function detail({ contentId }) {
  const key = `tour:detail:${contentId}`;
  try {
    return await cached(key, async () => {
      const items = await callPublicApi(config.tour.base, 'detailCommon1', {
        MobileOS: 'ETC',
        MobileApp: config.tour.appName,
        contentId,
        defaultYN: 'Y',
        firstImageYN: 'Y',
        addrinfoYN: 'Y',
        overviewYN: 'Y',
      });
      const it = items[0] || {};
      return {
        id: String(it.contentid || contentId),
        name: it.title || '',
        overview: it.overview || '',
        image: it.firstimage || '',
        addr: [it.addr1, it.addr2].filter(Boolean).join(' '),
        tel: it.tel || '',
        homepage: it.homepage || '',
      };
    });
  } catch (e) {
    if (e.code === 'NO_SERVICE_KEY') {
      const s = samplePlaces.find((p) => p.id === String(contentId)) || samplePlaces[0];
      return { fallback: true, data: { ...s, overview: '샘플 개요입니다. 관광공사 API 키 연결 시 실데이터로 대체됩니다.' } };
    }
    throw e;
  }
}

module.exports = { nearby, search, detail, CT };
