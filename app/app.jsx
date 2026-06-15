// Screen registry (index order = flow order)
window.SCREENS = [
  { comp: window.HomeScreen, dark: true, label: '① 홈 · 온보딩' },
  { comp: window.SetupScreen, dark: false, label: '② 외출 설정' },
  { comp: window.CourseScreen, dark: false, label: '③ 코스 추천' },
  { comp: window.DetailScreen, dark: true, label: '④ 장소 상세' },
  { comp: window.ReturnScreen, dark: false, label: '⑤ 복귀 알림' },
];

const App = () => {
  return (
    <div className="canvas">
      <header className="canvas-head">
        <div className="ch-kicker"><span className="ch-dot" /> TIME-SAFE LOCAL TOUR PLANNER</div>
        <h1 className="ch-title">타임-세이프 로컬 투어 플래너</h1>
        <p className="ch-desc">군 장병 · 면회객 전용 스마트 외출 코스 플래너 — 복귀 시간 역산 · 위수지역 · 바가지요금 차단 · 날씨 연동</p>
        <p className="ch-hint">각 화면은 실제로 동작합니다. 버튼을 눌러 화면을 이동해 보세요.</p>
      </header>
      <div className="gallery">
        {window.SCREENS.map((s, i) => (
          <window.InteractivePhone key={i} start={i} label={s.label} />
        ))}
      </div>
      <footer className="canvas-foot">5개 핵심 화면 · 홈 · 외출설정 · 코스추천 · 장소상세 · 복귀알림</footer>
    </div>
  );
};

ReactDOM.createRoot(document.getElementById('root')).render(<App />);
