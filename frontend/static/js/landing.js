'use strict';

/* ── Nav scroll effect ── */
const nav = document.getElementById('mainNav');
window.addEventListener('scroll', () => {
  nav?.classList.toggle('scrolled', window.scrollY > 60);
}, { passive: true });

/* ── Mobile menu ── */
document.getElementById('mobileToggle')?.addEventListener('click', () => {
  document.getElementById('mobileMenu')?.classList.toggle('open');
});
document.querySelectorAll('.mobile-menu a').forEach(a => {
  a.addEventListener('click', () => document.getElementById('mobileMenu')?.classList.remove('open'));
});

/* ── Smooth scroll for nav links ── */
document.querySelectorAll('a[href^="#"]').forEach(a => {
  a.addEventListener('click', e => {
    const target = document.querySelector(a.getAttribute('href'));
    if (target) {
      e.preventDefault();
      target.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
  });
});

/* ── Particles ── */
function createParticles() {
  const container = document.getElementById('particles');
  if (!container) return;
  const colors = ['rgba(59,130,246,0.4)', 'rgba(245,158,11,0.3)', 'rgba(255,255,255,0.15)'];
  for (let i = 0; i < 30; i++) {
    const p = document.createElement('div');
    p.className = 'particle';
    const size = Math.random() * 4 + 2;
    p.style.cssText = `
      width:${size}px; height:${size}px;
      background:${colors[Math.floor(Math.random() * colors.length)]};
      left:${Math.random() * 100}%;
      animation-duration:${Math.random() * 15 + 10}s;
      animation-delay:${Math.random() * 10}s;`;
    container.appendChild(p);
  }
}
createParticles();

/* ── Live Feed in phone mockup ── */
const liveItems = [
  { cat: '🚧 Road Damage', title: 'Pothole on Vidyanagar 5th Main', badge: '⏳ Pending', badgeBg: '#FEF3C7', badgeColor: '#92400E', time: '2m ago' },
  { cat: '🗑️ Garbage', title: 'Overflow near Keshwapur park', badge: '🔧 Working', badgeBg: '#EDE9FE', badgeColor: '#6D28D9', time: '5m ago' },
  { cat: '💡 Street Light', title: 'Streetlight out near school', badge: '✅ Done', badgeBg: '#D1FAE5', badgeColor: '#065F46', time: '12m ago' },
  { cat: '💧 Water Leak', title: 'Pipeline burst on HSR Road', badge: '🔧 Working', badgeBg: '#EDE9FE', badgeColor: '#6D28D9', time: '18m ago' },
  { cat: '🚧 Road Damage', title: 'Broken divider on 100ft Road', badge: '⏳ Pending', badgeBg: '#FEF3C7', badgeColor: '#92400E', time: '31m ago' },
  { cat: '🚰 Drainage', title: 'Drain blocked near Gopankoppa', badge: '⏳ Pending', badgeBg: '#FEF3C7', badgeColor: '#92400E', time: '44m ago' },
];

function renderLiveFeed() {
  const feed = document.getElementById('liveFeed');
  if (!feed) return;
  let idx = 0;

  const addCard = () => {
    const item = liveItems[idx % liveItems.length];
    const card = document.createElement('div');
    card.className = 'live-card';
    card.style.opacity = '0';
    card.style.transform = 'translateY(-10px)';
    card.innerHTML = `
      <div class="live-card-cat">${item.cat}</div>
      <div class="live-card-title">${item.title}</div>
      <div class="live-card-meta">
        <span class="live-badge" style="background:${item.badgeBg};color:${item.badgeColor};">${item.badge}</span>
        <span class="live-time">${item.time}</span>
      </div>`;
    feed.insertBefore(card, feed.firstChild);
    setTimeout(() => { card.style.transition = 'all .4s ease'; card.style.opacity = '1'; card.style.transform = 'translateY(0)'; }, 10);
    if (feed.children.length > 3) {
      const last = feed.lastChild;
      last.style.opacity = '0'; last.style.transition = 'opacity .3s';
      setTimeout(() => last.remove(), 300);
    }
    idx++;
  };

  // Initial render
  for (let i = 2; i >= 0; i--) {
    const item = liveItems[i];
    const card = document.createElement('div');
    card.className = 'live-card';
    card.innerHTML = `<div class="live-card-cat">${item.cat}</div><div class="live-card-title">${item.title}</div><div class="live-card-meta"><span class="live-badge" style="background:${item.badgeBg};color:${item.badgeColor};">${item.badge}</span><span class="live-time">${item.time}</span></div>`;
    feed.appendChild(card);
  }

  setInterval(addCard, 2800);
}
renderLiveFeed();

/* ── Public Map ── */
function initPublicMap() {
  const mapEl = document.getElementById('publicMap');
  if (!mapEl || typeof L === 'undefined') return;

  const map = L.map('publicMap', { zoomControl: true }).setView([15.41, 75.07], 12);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '© <a href="https://openstreetmap.org">OpenStreetMap</a>'
  }).addTo(map);

  const makeIcon = (color, emoji) => L.divIcon({
    html: `<div style="width:28px;height:28px;background:${color};border-radius:50%;border:2px solid white;display:flex;align-items:center;justify-content:center;font-size:.75rem;box-shadow:0 2px 8px rgba(0,0,0,.3);">${emoji}</div>`,
    iconSize: [28, 28], iconAnchor: [14, 14], className: ''
  });

  const demoComplaints = [
    { lat: 15.41, lng: 77.6412, type: 'Road Damage', status: 'In Progress', color: '#8B5CF6', emoji: '🚧', ward: 'Vidyanagar' },
    { lat: 12.9352, lng: 77.6245, type: 'Garbage',     status: 'Pending',     color: '#EF4444', emoji: '🗑️', ward: 'Keshwapur' },
    { lat: 12.9082, lng: 77.6476, type: 'Street Light', status: 'Resolved',   color: '#10B981', emoji: '💡', ward: 'Gopankoppa' },
    { lat: 13.0298, lng: 75.0763, type: 'Water Leak',  status: 'Pending',     color: '#EF4444', emoji: '💧', ward: 'Mantur Road' },
    { lat: 12.9698, lng: 77.7500, type: 'Pothole',     status: 'Resolved',    color: '#10B981', emoji: '🚧', ward: 'Saptapur' },
    { lat: 12.9279, lng: 77.5610, type: 'Drainage',    status: 'In Progress', color: '#8B5CF6', emoji: '🚰', ward: 'Anand Nagar' },
    { lat: 13.0210, lng: 77.5690, type: 'Garbage',     status: 'Resolved',    color: '#10B981', emoji: '🗑️', ward: 'Hebballi' },
    { lat: 12.9615, lng: 77.6460, type: 'Road Damage', status: 'Pending',     color: '#EF4444', emoji: '🚧', ward: 'Saidapur' },
    { lat: 13.0550, lng: 75.0750, type: 'Street Light', status: 'Pending',    color: '#EF4444', emoji: '💡', ward: 'Mantur Road' },
    { lat: 12.9120, lng: 77.6310, type: 'Sanitation',  status: 'Resolved',    color: '#10B981', emoji: '🧹', ward: 'Gopankoppa' },
  ];

  demoComplaints.forEach(c => {
    L.marker([c.lat, c.lng], { icon: makeIcon(c.color, c.emoji) })
      .addTo(map)
      .bindPopup(`
        <div style="font-family:Inter,sans-serif;min-width:160px;">
          <div style="font-weight:700;font-size:.875rem;margin-bottom:4px;">${c.emoji} ${c.type}</div>
          <div style="font-size:.75rem;color:#6B7280;margin-bottom:6px;">📍 ${c.ward}</div>
          <div style="display:inline-flex;align-items:center;gap:4px;padding:2px 8px;background:${c.color}20;color:${c.color};border-radius:999px;font-size:.68rem;font-weight:600;">${c.status}</div>
        </div>`, { closeButton: false });
  });
}

window.addEventListener('load', initPublicMap);

/* ── Intersection Observer for scroll animations ── */
const io = new IntersectionObserver(entries => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      entry.target.classList.add('anim-up');
      io.unobserve(entry.target);
    }
  });
}, { threshold: 0.08, rootMargin: '0px 0px -40px 0px' });
document.querySelectorAll('[data-anim]').forEach(el => io.observe(el));

/* ── Animate category bars when in view ── */
const barObs = new IntersectionObserver(entries => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      entry.target.querySelectorAll('.cat-bar-fill').forEach(bar => {
        const w = bar.style.width;
        bar.style.width = '0';
        setTimeout(() => { bar.style.transition = 'width 1.2s ease'; bar.style.width = w; }, 100);
      });
      barObs.unobserve(entry.target);
    }
  });
}, { threshold: 0.3 });
document.querySelector('.cat-bars') && barObs.observe(document.querySelector('.cat-bars'));
