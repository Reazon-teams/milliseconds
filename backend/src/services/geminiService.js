'use strict';
const { GoogleGenerativeAI } = require('@google/generative-ai');
const { config } = require('../config');

let model = null;
if (config.gemini.apiKey) {
  const genAI = new GoogleGenerativeAI(config.gemini.apiKey);
  model = genAI.getGenerativeModel({
    model: config.gemini.model,
    generationConfig: { responseMimeType: 'application/json', temperature: 0.6 },
  });
}

const isEnabled = () => !!model;

/**
 * 후보 장소 + 상황(동행자/시간/날씨)을 받아 코스 순서 + 추천 이유를 생성.
 * 반환: { order: [placeId...], reasons: { placeId: '이유' }, summary: '한줄요약' }
 * 실패/비활성 시 null 반환 → 호출측이 규칙 기반으로 폴백.
 */
async function curate({ candidates, companion, weather, durationMin, returnTime }) {
  if (!model) return null;

  const slim = candidates.map((p) => ({
    id: p.id,
    name: p.name,
    category: p.category,
    indoor: p.indoor,
    theme: p.theme,
    distM: p.dist ?? null,
    narasarang: !!p.narasarang,
    goodPrice: !!(p.price && p.price.goodPrice),
    avgPrice: p.price?.avgPrice ?? null,
  }));

  const prompt = `당신은 군 장병과 면회객을 위한 '타임-세이프 로컬 투어 플래너'의 코스 큐레이터입니다.
복귀 시간 안에 무리 없이 즐길 수 있는 동선을 설계하세요. 다음 규칙을 지키세요:
- 동행자(${companion})에 맞춰 분위기를 조정: 가족/연인=분위기 좋은 로컬 맛집·경관 중심, 동기=가성비·오락 중심, 혼자=효율적 단순 동선.
- 날씨가 '실내 권장(${weather.recommend === 'indoor'})'이면 실내 장소를 우선.
- 나라사랑가게·착한가격업소를 우선 배치(실질 할인/바가지 방지).
- 총 가용시간 약 ${durationMin}분, 복귀시각 ${returnTime}. 이동·체류를 고려해 3~4곳으로 압축.
- 각 장소 추천 이유는 한국어 한 문장(40자 내외).

후보 장소(JSON):
${JSON.stringify(slim)}

반드시 아래 JSON 스키마로만 답하세요:
{"order": ["placeId", ...], "reasons": {"placeId": "이유"}, "summary": "코스 한줄요약"}`;

  try {
    const res = await model.generateContent(prompt);
    const text = res.response.text();
    const parsed = JSON.parse(text);
    if (!Array.isArray(parsed.order)) return null;
    return parsed;
  } catch (e) {
    console.warn('[gemini] curate 실패 → 규칙 기반 폴백:', e.message);
    return null;
  }
}

module.exports = { curate, isEnabled };
