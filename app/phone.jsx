// Phone frame + status bar + reusable bits.
const StatusBar = ({ dark }) => {
  const c = dark ? 'rgba(255,255,255,.92)' : '#1A2620';
  return (
    <div className="statusbar" style={{ color: c }}>
      <span className="sb-time">9:41</span>
      <span className="sb-right">
        <svg width="17" height="11" viewBox="0 0 17 11" fill="none"><rect x="0" y="6" width="3" height="5" rx="1" fill={c}/><rect x="4.5" y="4" width="3" height="7" rx="1" fill={c}/><rect x="9" y="2" width="3" height="9" rx="1" fill={c}/><rect x="13.5" y="0" width="3" height="11" rx="1" fill={c}/></svg>
        <svg width="16" height="11" viewBox="0 0 16 11" fill="none"><path d="M8 2.2c2 0 3.8.8 5.1 2L14.4 2.9C12.7 1.3 10.5.4 8 .4S3.3 1.3 1.6 2.9L2.9 4.2C4.2 3 6 2.2 8 2.2Z" fill={c}/><path d="M8 5.6c1.1 0 2.1.4 2.8 1.2l1.3-1.3A6 6 0 0 0 8 3.8a6 6 0 0 0-4.1 1.7l1.3 1.3A3.9 3.9 0 0 1 8 5.6Z" fill={c}/><circle cx="8" cy="9" r="1.6" fill={c}/></svg>
        <svg width="25" height="12" viewBox="0 0 25 12" fill="none"><rect x="1" y="1" width="20" height="10" rx="2.8" stroke={c} strokeOpacity="0.5" strokeWidth="1"/><rect x="2.5" y="2.5" width="16" height="7" rx="1.6" fill={c}/><rect x="22.5" y="4" width="1.6" height="4" rx="0.8" fill={c} fillOpacity="0.5"/></svg>
      </span>
    </div>
  );
};

const PhoneFrame = ({ children, label, darkStatus }) => (
  <div className="phone-col">
    <div className="phone">
      <div className="phone-screen">
        <StatusBar dark={darkStatus} />
        <div className="island" />
        {children}
      </div>
    </div>
    {label && <div className="phone-label">{label}</div>}
  </div>
);

// A self-contained interactive phone that holds its own screen state.
const InteractivePhone = ({ start = 0, label }) => {
  const [screen, setScreen] = React.useState(start);
  const screens = window.SCREENS;
  const Cur = screens[screen].comp;
  const darkStatus = screens[screen].dark;
  return (
    <PhoneFrame label={label} darkStatus={darkStatus}>
      <Cur go={setScreen} />
    </PhoneFrame>
  );
};

window.StatusBar = StatusBar;
window.PhoneFrame = PhoneFrame;
window.InteractivePhone = InteractivePhone;
