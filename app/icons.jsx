// Minimal line-icon set (Lucide-style strokes) for a clean military UI.
const Icon = ({ name, size = 22, stroke = 1.8, color = 'currentColor', style }) => {
  const common = {
    width: size, height: size, viewBox: '0 0 24 24', fill: 'none',
    stroke: color, strokeWidth: stroke, strokeLinecap: 'round',
    strokeLinejoin: 'round', style,
  };
  const paths = {
    clock: <><circle cx="12" cy="12" r="9" /><path d="M12 7v5l3 2" /></>,
    pin: <><path d="M12 21s7-5.2 7-11a7 7 0 1 0-14 0c0 5.8 7 11 7 11Z" /><circle cx="12" cy="10" r="2.6" /></>,
    users: <><circle cx="9" cy="8" r="3.2" /><path d="M3.5 19a5.5 5.5 0 0 1 11 0" /><path d="M16 5.2a3.2 3.2 0 0 1 0 6.1" /><path d="M17.5 13.6A5.5 5.5 0 0 1 20.5 19" /></>,
    user: <><circle cx="12" cy="8" r="3.4" /><path d="M5 20a7 7 0 0 1 14 0" /></>,
    heart: <path d="M12 20s-7-4.6-7-9.6A4 4 0 0 1 12 7a4 4 0 0 1 7-1.6 4 4 0 0 1 0 2c0 5-7 9.6-7 9.6Z" />,
    utensils: <><path d="M7 3v8m0 0a2.5 2.5 0 0 0 0-5M7 11v10M5 3v3.5M9 3v3.5" /><path d="M17 3c-1.6 0-2.5 2-2.5 4.5S15.4 12 17 12v9" /></>,
    coffee: <><path d="M4 9h12v4a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5V9Z" /><path d="M16 10h2.5a2.5 2.5 0 0 1 0 5H16" /><path d="M7 3.5v2M11 3.5v2" /></>,
    tree: <><path d="M12 22v-5" /><path d="M12 17c-3.5 0-6-2.2-6-5.3 0-1.2.5-2.3 1.3-3.1C7 6.2 7 4.4 8.4 3.4 9.3 2.7 10.6 2.5 12 2.5s2.7.2 3.6.9C17 4.4 17 6.2 16.7 8.6c.8.8 1.3 1.9 1.3 3.1 0 3.1-2.5 5.3-6 5.3Z" /></>,
    cloud: <><path d="M7 18a4 4 0 0 1-.5-7.97A5 5 0 0 1 16 9.5a3.5 3.5 0 0 1 .5 6.97" /></>,
    sun: <><circle cx="12" cy="12" r="4" /><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4" /></>,
    won: <><path d="M4 7l2.5 10L9.5 9l2.5 8 3-8 2.5 8L20 7" /><path d="M3 11h18" /></>,
    tag: <><path d="M3 12.5V5a2 2 0 0 1 2-2h7.5L21 11.5a2 2 0 0 1 0 2.8l-6.7 6.7a2 2 0 0 1-2.8 0L3 12.5Z" /><circle cx="8.5" cy="8.5" r="1.3" /></>,
    star: <path d="M12 3.5l2.6 5.3 5.9.9-4.3 4.1 1 5.8L12 16.9 6.8 19.6l1-5.8L3.5 9.7l5.9-.9L12 3.5Z" />,
    alert: <><path d="M12 3l9 16H3L12 3Z" /><path d="M12 10v4M12 17h.01" /></>,
    bus: <><rect x="4" y="4" width="16" height="13" rx="2.5" /><path d="M4 11h16" /><circle cx="8" cy="20" r="1.4" /><circle cx="16" cy="20" r="1.4" /><path d="M7 17v2M17 17v2" /></>,
    walk: <><circle cx="13" cy="4.5" r="1.6" /><path d="M11 9l3-1 2 3 2.5 1M11 9l-1.5 4 2 2 .5 5M9.5 13l-2 4" /></>,
    nav: <path d="M3 11l18-7-7 18-2.5-7.5L3 11Z" />,
    chevronRight: <path d="M9 6l6 6-6 6" />,
    chevronLeft: <path d="M15 6l-6 6 6 6" />,
    plus: <path d="M12 5v14M5 12h14" />,
    check: <path d="M5 12.5l4.5 4.5L19 7" />,
    sparkle: <><path d="M12 3l1.8 5.2L19 10l-5.2 1.8L12 17l-1.8-5.2L5 10l5.2-1.8L12 3Z" /><path d="M19 16l.7 2 2 .7-2 .7-.7 2-.7-2-2-.7 2-.7.7-2Z" /></>,
    shield: <><path d="M12 3l7 2.5v5c0 4.7-3 8.4-7 10-4-1.6-7-5.3-7-10v-5L12 3Z" /><path d="M9 12l2 2 4-4" /></>,
    target: <><circle cx="12" cy="12" r="8.5" /><circle cx="12" cy="12" r="4.5" /><circle cx="12" cy="12" r="1" /></>,
    filter: <path d="M3 5h18l-7 8v5l-4 2v-7L3 5Z" />,
    map: <><path d="M9 4 4 6v14l5-2 6 2 5-2V4l-5 2-6-2Z" /><path d="M9 4v14M15 6v14" /></>,
    info: <><circle cx="12" cy="12" r="9" /><path d="M12 11v5M12 8h.01" /></>,
    medal: <><circle cx="12" cy="14" r="5" /><path d="M9 9.5 7 3h10l-2 6.5" /><path d="M12 12.2l.9 1.6 1.8.2-1.3 1.2.4 1.7-1.8-.9-1.8.9.4-1.7-1.3-1.2 1.8-.2.9-1.6Z" fill={color} stroke="none" /></>,
  };
  return <svg {...common}>{paths[name] || null}</svg>;
};

window.Icon = Icon;
