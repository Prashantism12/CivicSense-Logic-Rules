/**
 * CivicSense Landing Page JS
 */

// Nav scroll effect
window.addEventListener('scroll', () => {
  const nav = document.getElementById('mainNav');
  nav?.classList.toggle('scrolled', window.scrollY > 20);
});

// Smooth scroll for anchor links
document.querySelectorAll('a[href^="#"]').forEach(a => {
  a.addEventListener('click', e => {
    e.preventDefault();
    const target = document.querySelector(a.getAttribute('href'));
    if (target) target.scrollIntoView({ behavior: 'smooth', block: 'start' });
    if (window.innerWidth < 768) document.getElementById('mobileMenu')?.classList.remove('open');
  });
});

function toggleMobileMenu() {
  document.getElementById('mobileMenu')?.classList.toggle('open');
}

// Particle system
function createParticles() {
  const container = document.getElementById('particles');
  if (!container) return;
  for (let i = 0; i < 20; i++) {
    const p = document.createElement('div');
    const size = Math.random() * 6 + 2;
    p.className = 'particle';
    p.style.cssText = `
      width:${size}px; height:${size}px;
      left:${Math.random()*100}%;
      animation-duration:${Math.random()*20+15}s;
      animation-delay:${Math.random()*20}s;
    `;
    container.appendChild(p);
  }
}
createParticles();

// Live feed auto-scroll animation
function animateFeed() {
  const feed = document.getElementById('liveFeed');
  if (!feed) return;
  const items = [
    { icon: '🚧', title: 'Road Damage', loc: 'Anand Nagar', status: 'pending', label: 'Pending' },
    { icon: '🗑️', title: 'Garbage Pile', loc: 'Bellandur', status: 'resolved', label: 'Done' },
    { icon: '💧', title: 'Water Leak', loc: 'Tarihal', status: 'assigned', label: 'Assigned' },
    { icon: '💡', title: 'Street Light Out', loc: 'Navalur', status: 'inprogress', label: 'Active' },
    { icon: '🚰', title: 'Drain Blocked', loc: 'Gopankoppa', status: 'pending', label: 'Pending' },
  ];
  let idx = 0;
  setInterval(() => {
    const item = items[idx % items.length];
    const el = document.createElement('div');
    el.className = 'feed-item';
    el.style.animation = 'slideInRight 0.3s ease';
    el.innerHTML = `
      <div class="feed-icon">${item.icon}</div>
      <div class="feed-info">
        <div class="feed-title">${item.title}</div>
        <div class="feed-meta">${item.loc} · just now</div>
      </div>
      <span class="badge badge-${item.status}" style="font-size:0.6rem;">${item.label}</span>
    `;
    feed.insertBefore(el, feed.firstChild);
    if (feed.children.length > 4) feed.removeChild(feed.lastChild);
    idx++;
  }, 4000);
}
animateFeed();

// Public Map
function initPublicMap() {
  const mapEl = document.getElementById('publicMap');
  if (!mapEl || typeof L === 'undefined') return;

  const map = L.map('publicMap', { zoomControl: true, scrollWheelZoom: false }).setView([15.41, 75.07], 12);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '© OpenStreetMap',
    maxZoom: 18
  }).addTo(map);

  const complaints = [
    { lat: 15.41, lng: 75.07, type: 'Road Damage', status: 'pending', color: '#EF4444', ward: 'Central' },
    { lat: 12.9352, lng: 77.6245, type: 'Garbage', status: 'resolved', color: '#10B981', ward: 'Keshwapur' },
    { lat: 12.9698, lng: 77.7500, type: 'Street Light', status: 'inprogress', color: '#8B5CF6', ward: 'Saptapur' },
    { lat: 13.0297, lng: 77.5847, type: 'Water Leak', status: 'pending', color: '#EF4444', ward: 'Mantur Road' },
    { lat: 12.9120, lng: 77.6446, type: 'Drainage', status: 'resolved', color: '#10B981', ward: 'BTM' },
    { lat: 12.9141, lng: 77.5832, type: 'Pothole', status: 'inprogress', color: '#8B5CF6', ward: 'Anand Nagar' },
    { lat: 12.9850, lng: 77.5533, type: 'Garbage', status: 'pending', color: '#EF4444', ward: 'Dajiban Peth' },
    { lat: 12.9556, lng: 77.7000, type: 'Road', status: 'resolved', color: '#10B981', ward: 'Tarihal' },
    { lat: 13.0012, lng: 75.0765, type: 'Water', status: 'pending', color: '#EF4444', ward: 'Hebballi' },
    { lat: 12.9259, lng: 77.6762, type: 'Street Light', status: 'inprogress', color: '#8B5CF6', ward: 'Saidapur' },
  ];

  complaints.forEach(c => {
    const marker = L.circleMarker([c.lat, c.lng], {
      radius: 10, fillColor: c.color, color: 'white',
      weight: 2, opacity: 1, fillOpacity: 0.85
    }).addTo(map);
    marker.bindPopup(`
      <div style="font-family:Inter,sans-serif;min-width:160px;">
        <div style="font-weight:700;font-size:0.9rem;margin-bottom:4px;">${c.type}</div>
        <div style="font-size:0.75rem;color:#666;margin-bottom:6px;">📍 ${c.ward}</div>
        <span style="background:${c.color};color:white;padding:2px 8px;border-radius:999px;font-size:0.7rem;font-weight:600;text-transform:uppercase;">${c.status}</span>
      </div>
    `);
  });
}

window.addEventListener('load', initPublicMap);

// Chatbot
function toggleChatbot() {
  const panel = document.getElementById('chatbotPanel');
  panel?.classList.toggle('open');
  if (panel?.classList.contains('open')) {
    document.getElementById('chatInput')?.focus();
    document.getElementById('chatbotBtn').querySelector('.chatbot-badge').style.display = 'none';
  }
}

const botResponses = {
  'report': 'Great! Let me help you report an issue. <a href="/CivicSense/citizen/report" style="color:#1E6FBF;font-weight:600;">Click here to open the report form</a> — I\'ll pre-fill it for you! 📋',
  'pothole': 'I see you have a road damage issue! This goes to the <strong>Roads Department (HDMC)</strong>. <a href="/CivicSense/citizen/report?category=ROAD_DAMAGE" style="color:#1E6FBF;font-weight:600;">Start your report →</a>',
  'garbage': 'Garbage issue detected! Routing to <strong>Solid Waste Management</strong> department. <a href="/CivicSense/citizen/report?category=GARBAGE" style="color:#1E6FBF;font-weight:600;">Report now →</a>',
  'track': 'Enter your Complaint ID below and I\'ll check its status for you!<br><input type="text" placeholder="e.g. CS-2025-0123" style="margin-top:8px;padding:6px 10px;border:1px solid #e5e7eb;border-radius:8px;font-size:0.8rem;width:100%;" onkeydown="if(event.key===\'Enter\')trackComplaintFromChat(this.value)">',
  'streetlight': 'Street light issue! This goes to <strong>HESCOM / Street Lighting Department</strong>. <a href="/CivicSense/citizen/report?category=STREET_LIGHT" style="color:#1E6FBF;font-weight:600;">File report →</a>',
  'water': 'Water problem detected! Routing to <strong>HDMC Water Works (Water Supply Department)</strong>. <a href="/CivicSense/citizen/report?category=WATER_LEAKAGE" style="color:#1E6FBF;font-weight:600;">Report now →</a>',
  'default': 'I understand you have a civic issue. Can you tell me more — what type of problem is it? (Road, Water, Garbage, Street Light, Drainage?) I\'ll route it to the right department instantly! 🏙️'
};

function chatOption(text) {
  document.getElementById('chatInput').value = text;
  sendChat();
}

function sendChat() {
  const input = document.getElementById('chatInput');
  const msg   = input?.value?.trim();
  if (!msg) return;

  const messages = document.getElementById('chatMessages');
  const userBubble = document.createElement('div');
  userBubble.className = 'user-msg';
  userBubble.textContent = msg;
  messages.appendChild(userBubble);
  input.value = '';

  // Show typing
  const typing = document.createElement('div');
  typing.className = 'bot-msg';
  typing.innerHTML = '<span class="animate-pulse">●●●</span>';
  messages.appendChild(typing);
  messages.scrollTop = messages.scrollHeight;

  setTimeout(() => {
    typing.remove();
    const lower = msg.toLowerCase();
    let response = botResponses.default;
    for (const [key, val] of Object.entries(botResponses)) {
      if (lower.includes(key)) { response = val; break; }
    }
    const botBubble = document.createElement('div');
    botBubble.className = 'bot-msg';
    botBubble.innerHTML = response;
    messages.appendChild(botBubble);
    messages.scrollTop = messages.scrollHeight;
  }, 1000);
}

function trackComplaintFromChat(id) {
  if (id) window.location.href = `/CivicSense/public/track?id=${id}`;
}
