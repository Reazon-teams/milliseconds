'use strict';

/**
 * 공공 API 키/오퍼레이션이 아직 없을 때 서버가 죽지 않고 동작하도록 하는 샘플 데이터.
 * 실제 응답 형태로 정규화된 객체(서비스가 반환하는 모양)와 동일하게 맞춰둠.
 * (강원 춘천 기준 — UI 시안과 일치)
 */

const samplePlaces = [
  {
    id: '2733967',
    name: '강촌 로컬 한정식',
    category: '음식점',
    contentTypeId: 39,
    addr: '강원특별자치도 춘천시 남산면 강촌로',
    lat: 37.8128,
    lng: 127.6098,
    image: '',
    tel: '',
    indoor: true,
    theme: '한식',
  },
  {
    id: '2733012',
    name: '레이크뷰 카페',
    category: '음식점',
    contentTypeId: 39,
    addr: '강원특별자치도 춘천시 서면 박사로',
    lat: 37.8901,
    lng: 127.7012,
    image: '',
    tel: '',
    indoor: true,
    theme: '카페',
  },
  {
    id: '125266',
    name: '춘천 국립공원(삼악산)',
    category: '관광지',
    contentTypeId: 12,
    addr: '강원특별자치도 춘천시 삼악산로',
    lat: 37.8553,
    lng: 127.6411,
    image: '',
    tel: '',
    indoor: false,
    theme: '자연',
  },
  {
    id: '129311',
    name: '소양강 스카이워크',
    category: '관광지',
    contentTypeId: 12,
    addr: '강원특별자치도 춘천시 영서로',
    lat: 37.8916,
    lng: 127.7269,
    image: '',
    tel: '',
    indoor: false,
    theme: '경관',
  },
];

// 나라사랑가게(군 할인 제휴) — placeId로 매칭
const sampleNarasarang = {
  '2733967': { discount: 10, label: '나라사랑가게', note: '군인 10% 할인' },
};

// 물가/착한가격업소 인증 — placeId로 매칭
const samplePrices = {
  '2733967': { avgPrice: 12000, goodPrice: true, source: '착한가격업소' },
  '2733012': { avgPrice: 7000, goodPrice: false, source: '강원물가정보' },
  '125266': { avgPrice: 0, goodPrice: false, source: '무료' },
  '129311': { avgPrice: 3000, goodPrice: true, source: '착한가격업소' },
};

const sampleWeather = {
  tempC: 21,
  sky: '맑음', // 맑음 / 구름많음 / 흐림
  rain: '없음', // 없음 / 비 / 비/눈 / 눈 / 소나기
  pop: 10, // 강수확률 %
  recommend: 'outdoor', // outdoor | indoor
};

// 위수지역 기준점(부대/훈련장) — 데모용 임의 좌표
const sampleGeofence = {
  centerLat: 37.8813,
  centerLng: 127.7298,
  radiusKm: 10,
  label: '춘천 인근(데모 지오펜스)',
};

module.exports = {
  samplePlaces,
  sampleNarasarang,
  samplePrices,
  sampleWeather,
  sampleGeofence,
};
