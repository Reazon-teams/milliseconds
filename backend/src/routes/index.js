'use strict';
const express = require('express');
const router = express.Router();

const tour = require('../services/tourService');
const weather = require('../services/weatherService');
const geofence = require('../services/geofenceService');
const course = require('../services/courseService');
const gemini = require('../services/geminiService');
const { config } = require('../config');

const ok = (res, data) => res.json({ ok: true, data });
const fail = (res, e) => {
  console.error('[api error]', e.message);
  const code = e.code === 'NO_SERVICE_KEY' ? 200 : 502;
  res.status(code).json({ ok: false, error: e.message, code: e.code || 'UPSTREAM' });
};

router.get('/health', (req, res) =>
  ok(res, {
    status: 'up',
    serviceKey: !!config.dataGoKr.serviceKey,
    gemini: gemini.isEnabled(),
    time: new Date().toISOString(),
  })
);

// ── 관광공사 ──────────────────────────────────────────
router.get('/tour/nearby', async (req, res) => {
  try {
    const { lat, lng, radius, type } = req.query;
    if (!lat || !lng) return res.status(400).json({ ok: false, error: 'lat,lng 필요' });
    const r = await tour.nearby({
      lat: Number(lat),
      lng: Number(lng),
      radius: radius ? Number(radius) : undefined,
      type,
    });
    ok(res, r && r.fallback ? { fallback: true, items: r.data } : { items: r });
  } catch (e) {
    fail(res, e);
  }
});

router.get('/tour/search', async (req, res) => {
  try {
    const r = await tour.search({ keyword: req.query.keyword });
    ok(res, r && r.fallback ? { fallback: true, items: r.data } : { items: r });
  } catch (e) {
    fail(res, e);
  }
});

router.get('/tour/detail', async (req, res) => {
  try {
    if (!req.query.contentId) return res.status(400).json({ ok: false, error: 'contentId 필요' });
    const r = await tour.detail({ contentId: req.query.contentId });
    ok(res, r && r.fallback ? { fallback: true, place: r.data } : { place: r });
  } catch (e) {
    fail(res, e);
  }
});

// ── 날씨 ──────────────────────────────────────────────
router.get('/weather', async (req, res) => {
  try {
    const { lat, lng } = req.query;
    if (!lat || !lng) return res.status(400).json({ ok: false, error: 'lat,lng 필요' });
    const r = await weather.current({ lat: Number(lat), lng: Number(lng) });
    ok(res, r && r.fallback ? { fallback: true, weather: r.data } : { weather: r });
  } catch (e) {
    fail(res, e);
  }
});

// ── 위수지역 ──────────────────────────────────────────
router.get('/geofence', async (req, res) => {
  try {
    const { lat, lng, radiusKm, region } = req.query;
    const r = await geofence.resolve({
      lat: lat ? Number(lat) : undefined,
      lng: lng ? Number(lng) : undefined,
      radiusKm: radiusKm ? Number(radiusKm) : undefined,
      region,
    });
    ok(res, r);
  } catch (e) {
    fail(res, e);
  }
});

// ── 코스 추천(핵심) ───────────────────────────────────
router.post('/course/recommend', async (req, res) => {
  try {
    const r = await course.recommend(req.body || {});
    ok(res, r);
  } catch (e) {
    fail(res, e);
  }
});

// ── 복귀 경로(간이 역산) ──────────────────────────────
router.get('/return-route', (req, res) => {
  const returnTime = req.query.returnTime || '21:00';
  const travelMin = Number(req.query.travelMin) || 35;
  const [h, m] = returnTime.split(':').map(Number);
  const dep = new Date();
  dep.setHours(h, m - travelMin, 0, 0);
  const now = new Date();
  const remainSec = Math.max(0, Math.floor((dep - now) / 1000));
  ok(res, {
    returnTime,
    travelMin,
    departBy: `${String(dep.getHours()).padStart(2, '0')}:${String(dep.getMinutes()).padStart(2, '0')}`,
    remainSec,
    legs: [
      { name: '현재 위치', delta: '출발', kind: 'now' },
      { name: '버스 환승', delta: '+8분', kind: 'mid' },
      { name: '부대 정문', delta: `+${travelMin}분`, kind: 'end' },
    ],
  });
});

module.exports = router;
