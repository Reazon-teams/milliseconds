// ── Shared UI bits ─────────────────────────────────────────
const Header = ({ title, onBack, right }) => (
  <div className="hdr">
    {onBack ? (
      <button className="hdr-btn" onClick={onBack} aria-label="back"><Icon name="chevronLeft" size={22} /></button>
    ) : <span className="hdr-btn" />}
    <div className="hdr-title">{title}</div>
    <div className="hdr-right">{right || <span className="hdr-btn" />}</div>
  </div>
);

const SectionLabel = ({ icon, children, accent }) => (
  <div className="sec-label">
    <Icon name={icon} size={17} color={accent ? 'var(--green-600)' : 'var(--ink-soft)'} />
    <span>{children}</span>
  </div>
);

const Placeholder = ({ label, h = 150, rounded = 18 }) => (
  <div className="ph" style={{ height: h, borderRadius: rounded }}>
    <span className="ph-tag">{label}</span>
  </div>
);

// ── 1. Home / Onboarding ───────────────────────────────────
const HomeScreen = ({ go }) => {
  const quick = [
    { icon: 'utensils', label: '맛집 찾기' },
    { icon: 'medal', label: '나라사랑가게' },
    { icon: 'sun', label: '날씨별 코스' },
    { icon: 'won', label: '가격 비교' },
  ];
  return (
    <div className="scr home">
      <div className="home-hero">
        <div className="brand"><Icon name="shield" size={15} /> TIME-SAFE PLANNER</div>
        <h1 className="home-title">완벽한 외출,<br />지금 시작하세요</h1>
        <p className="home-sub">복귀 시간 걱정 없이<br />최적의 코스를 자동으로 설계합니다</p>
        <div className="home-actions">
          <button className="btn btn-accent" onClick={() => go(1)}><Icon name="nav" size={18} /> 코스 만들기</button>
          <button className="btn btn-ghost-d"><Icon name="heart" size={17} /> 면회 오시나요?</button>
        </div>
      </div>
      <div className="home-quick">
        <div className="cap">빠른 시작</div>
        <div className="quick-grid">
          {quick.map((q) => (
            <button key={q.label} className="quick-tile">
              <span className="quick-ic"><Icon name={q.icon} size={20} color="var(--green-600)" /></span>
              <span className="quick-lb">{q.label}</span>
            </button>
          ))}
        </div>
      </div>
    </div>
  );
};

// ── 2. Outing Setup ────────────────────────────────────────
const SetupScreen = ({ go }) => {
  const [who, setWho] = React.useState('가족');
  const people = [
    { k: '가족', icon: 'users' }, { k: '연인', icon: 'heart' },
    { k: '동기', icon: 'user' }, { k: '혼자', icon: 'walk' },
  ];
  return (
    <div className="scr setup">
      <Header title="외출 정보 입력" onBack={() => go(0)} />
      <div className="scr-body">
        <SectionLabel icon="clock" accent>외출 시간 설정</SectionLabel>
        <div className="time-row">
          <div className="time-card">
            <span className="time-cap">외출 시작</span>
            <span className="time-val">14:00</span>
            <span className="time-sub">오늘 화요일</span>
          </div>
          <div className="time-link"><Icon name="chevronRight" size={16} color="var(--ink-faint)" /></div>
          <div className="time-card">
            <span className="time-cap">복귀 시간</span>
            <span className="time-val">21:00</span>
            <span className="time-sub warn">7시간 외출</span>
          </div>
        </div>

        <SectionLabel icon="pin" accent>위수지역 설정</SectionLabel>
        <div className="map-card">
          <Placeholder label="MAP · 이동 가능 반경" h={142} />
          <div className="map-foot"><Icon name="target" size={16} color="var(--green-600)" /> 이동 반경 <b>10km 이내</b>로 설정됨</div>
        </div>

        <SectionLabel icon="users" accent>동행자 선택</SectionLabel>
        <div className="chip-grid">
          {people.map((p) => (
            <button key={p.k} className={'chip-lg' + (who === p.k ? ' on' : '')} onClick={() => setWho(p.k)}>
              <Icon name={p.icon} size={17} color={who === p.k ? '#fff' : 'var(--ink-soft)'} /> {p.k}
            </button>
          ))}
        </div>
      </div>
      <div className="scr-cta">
        <button className="btn btn-accent full" onClick={() => go(2)}><Icon name="sparkle" size={18} /> 최적 코스 찾기</button>
      </div>
    </div>
  );
};

window.HomeScreen = HomeScreen;
window.SetupScreen = SetupScreen;
window.Header = Header;
window.SectionLabel = SectionLabel;
window.Placeholder = Placeholder;
