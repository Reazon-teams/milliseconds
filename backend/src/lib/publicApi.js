'use strict';
const axios = require('axios');
const { config } = require('../config');

/**
 * data.go.kr 공통 호출 래퍼.
 * - serviceKey 자동 부착
 * - JSON 강제(_type/dataType)
 * - 표준 응답 봉투(response.header.resultCode / body.items.item) 파싱
 * 반환: 항상 배열(item 목록). 실패 시 throw.
 */
async function callPublicApi(baseUrl, operation, params = {}) {
  if (!config.dataGoKr.serviceKey) {
    const err = new Error('NO_SERVICE_KEY');
    err.code = 'NO_SERVICE_KEY';
    throw err;
  }
  const url = `${baseUrl.replace(/\/$/, '')}/${operation}`;
  const query = {
    serviceKey: config.dataGoKr.serviceKey, // axios가 인코딩. Decoding 키를 넣을 것.
    _type: 'json',
    dataType: 'JSON',
    numOfRows: 30,
    pageNo: 1,
    ...params,
  };

  const { data } = await axios.get(url, {
    params: query,
    timeout: 8000,
    // serviceKey의 특수문자(+, /)가 깨지지 않도록 표준 인코딩 사용.
    paramsSerializer: (p) =>
      Object.entries(p)
        .map(([k, v]) => `${k}=${encodeURIComponent(v)}`)
        .join('&'),
  });

  // data.go.kr가 키 오류 시 XML(문자열)로 응답하는 경우가 잦음.
  if (typeof data === 'string') {
    throw new Error('PUBLIC_API_NON_JSON: ' + data.slice(0, 200));
  }

  const header = data?.response?.header;
  if (header && header.resultCode && header.resultCode !== '00') {
    throw new Error(`PUBLIC_API_${header.resultCode}: ${header.resultMsg || ''}`);
  }

  const items = data?.response?.body?.items?.item;
  if (!items) return [];
  return Array.isArray(items) ? items : [items];
}

module.exports = { callPublicApi };
