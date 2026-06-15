// ── 3. Course Recommendation ───────────────────────────────
const CourseScreen = ({ go }) => {
  const [filter, setFilter] = React.useState('AI 추천');
  const filters = ['AI 추천', '맛집 중심', '가성비', '실내'];
  const stops = [
    { n: 1, name: '강촌 로컬 한정식', meta: '0.8km · 도보 10분', icon: 'utensils', tag: '나라사랑가게', price: '₩12,000', tagType: 'green' },
    { n: 2, name: '레이크뷰 카페', meta: '1.2km · 버스 3분', icon: 'coffee', tag: '뷰맛집', price: '₩7,000', tagType: 'amber' },
    { n: 3, name: '춘천 국립공원', meta: '2.1km · 버스 6분', icon: 'tree', tag: '실외', price: '무료', tagType: 'plain' },
  ];
  return (
    <div className="scr course">
      <Header title="추천 코스" onBack={() => go(1)} right={<span className="badge-dur"><Icon name="clock" size={13} /> 총 6시간 14분</span>} />
      <div className="filter-row">
        {filters.map((f) => (
          <button key={f} className={'fchip' + (filter === f ? ' on' : '')} onClick={() => setFilter(f)}>
            {f === 'AI 추천' && <Icon name="sparkle" size={13} color={filter === f ? '#fff' : 'var(--green-600)'} />} {f}
          </button>
        ))}
      </div>
      <div className="scr-body timeline">
        {stops.map((s, i) => (
          <div key={s.n} className="tl-item">
            <div className="tl-rail">
              <div className="tl-node">{s.n}</div>
              {i < stops.length - 1 && <div className="tl-line" />}
            </div>
            <button className="stop-card" onClick={() => go(3)}>
              <span className="stop-ic"><Icon name={s.icon} size={20} color="var(--green-600)" /></span>
              <span className="stop-main">
                <span className="stop-name">{s.name}</span>
                <span className="stop-meta">{s.meta}</span>
                <span className="stop-tags">
                  <span className={'mini-tag ' + s.tagType}>{s.tag}</span>
                  <span className="stop-price">{s.price}</span>
                </span>
              </span>
              <Icon name="chevronRight" size={18} color="var(--ink-faint)" />
            </button>
          </div>
        ))}
        <div className="return-note">
          <span><Icon name="alert" size={15} color="var(--amber)" /> 복귀 출발 권장</span>
          <b>19:30 출발</b>
        </div>
      </div>
      <div className="scr-cta">
        <button className="btn btn-accent full" onClick={() => go(4)}><Icon name="check" size={18} /> 이 코스로 시작하기</button>
      </div>
    </div>
  );
};

// ── 4. Place Detail ────────────────────────────────────────
const DetailScreen = ({ go }) => {
  const info = [
    { v: '~60분', k: '예상 체류' },
    { v: '도보 10분', k: '현재 위치 기준' },
    { v: '여유', k: '대기 없음' },
  ];
  return (
    <div className="scr detail">
      <div className="detail-hero">
        <Placeholder label="대표 이미지" h={230} rounded={0} />
        <button className="hero-back" onClick={() => go(2)}><Icon name="chevronLeft" size={20} color="#fff" /></button>
        <span className="hero-badge"><Icon name="medal" size={13} /> 군인 10% 할인</span>
      </div>
      <div className="detail-sheet">
        <div className="d-tags">
          <span className="mini-tag plain">한식</span>
          <span className="mini-tag green">나라사랑가게</span>
        </div>
        <h2 className="d-title">강촌 로컬 한정식</h2>
        <div className="d-rate">
          <Icon name="star" size={15} color="var(--amber)" />
          <b>4.8</b><span className="d-rate-c">(127개 평가)</span>
        </div>
        <div className="d-info">
          {info.map((x) => (
            <div key={x.k} className="d-info-cell">
              <span className="d-info-v">{x.v}</span>
              <span className="d-info-k">{x.k}</span>
            </div>
          ))}
        </div>
        <div className="price-box">
          <div>
            <span className="price-cap">1인 평균 가격</span>
            <span className="price-sub"><Icon name="shield" size={13} color="var(--green-600)" /> 착한가격업소 인증</span>
          </div>
          <span className="price-val">₩12,000</span>
        </div>
      </div>
      <div className="scr-cta">
        <button className="btn btn-accent full" onClick={() => go(2)}><Icon name="plus" size={18} /> 내 코스에 추가</button>
      </div>
    </div>
  );
};

// ── 5. Return Alert ────────────────────────────────────────
const ReturnScreen = ({ go }) => {
  const [secs, setSecs] = React.useState(1 * 3600 + 24 * 60 + 38);
  React.useEffect(() => {
    const t = setInterval(() => setSecs((s) => (s > 0 ? s - 1 : 0)), 1000);
    return () => clearInterval(t);
  }, []);
  const hh = String(Math.floor(secs / 3600)).padStart(2, '0');
  const mm = String(Math.floor((secs % 3600) / 60)).padStart(2, '0');
  const ss = String(secs % 60).padStart(2, '0');
  const route = [
    { dot: 'now', name: '현재 위치 (춘천 시내)', t: '출발' },
    { dot: 'mid', name: '춘천역 버스 환승', t: '+8분' },
    { dot: 'end', name: '부대 정문', t: '+35분' },
  ];
  return (
    <div className="scr return">
      <Header title="복귀 알림" onBack={() => go(2)} />
      <div className="scr-body">
        <div className="alert-card">
          <span className="alert-ic"><Icon name="alert" size={24} color="#fff" /></span>
          <h2 className="alert-title">복귀 출발 시간입니다</h2>
          <p className="alert-sub">부대까지 35분 소요 예상 · 지금 출발하면<br />안전하게 복귀할 수 있어요</p>
          <div className="count">
            {[['시', hh], ['분', mm], ['초', ss]].map(([lb, v], i) => (
              <React.Fragment key={lb}>
                {i > 0 && <span className="count-sep">:</span>}
                <span className="count-unit"><span className="count-v">{v}</span><span className="count-lb">{lb}</span></span>
              </React.Fragment>
            ))}
          </div>
          <button className="btn btn-accent full" onClick={() => go(2)}><Icon name="nav" size={17} /> 귀대 경로 안내</button>
        </div>
        <SectionLabel icon="bus" accent>추천 귀대 경로</SectionLabel>
        <div className="route-card">
          {route.map((r, i) => (
            <div key={r.name} className="route-item">
              <div className="route-rail">
                <span className={'route-dot ' + r.dot} />
                {i < route.length - 1 && <span className="route-line" />}
              </div>
              <span className="route-name">{r.name}</span>
              <span className={'route-t' + (r.dot === 'now' ? ' start' : '')}>{r.t}</span>
            </div>
          ))}
        </div>
      </div>
    </div>
  );
};

window.CourseScreen = CourseScreen;
window.DetailScreen = DetailScreen;
window.ReturnScreen = ReturnScreen;
