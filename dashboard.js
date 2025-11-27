document.addEventListener('DOMContentLoaded', async () => {
  const user = JSON.parse(localStorage.getItem('user') || '{}');
  const role = user.role || user.rol || '';
  const name = user.name || user.nombre || 'Usuario';

  if (!user || !role) {
    location.href = '/';
    return;
  }

  const who = document.getElementById('who');
  if (who) who.textContent = `${name} · ${role}`;

  const socket = window.io ? window.io() : null;

  const adminLink = document.getElementById('adminLink');
  if (adminLink && role === 'admin') adminLink.classList.remove('hidden');

  const logout = document.getElementById('logout');
  if (logout) logout.onclick = () => { localStorage.clear(); location.href = '/'; };

async function enrichReservaEstado(aulas){
  const tasks = aulas.map(async a=>{ 
    try{
      const r = await fetch(`/api/aulas/${a.id}/reserva_activa`);
      const j = await r.json();
      const el = document.querySelector(`.aula-card[data-id="${a.id}"] .estado`);
      if(j && j.activa && el){
        const end = new Date(j.fin || j.end || Date.now()).toLocaleTimeString();
        el.innerHTML = `<span class="bg-clip-text text-transparent bg-gradient-to-r from-cyan-400 via-cyan-300 to-sky-400">Reservada por ${j.por||'Usuario'} hasta ${end}</span>`;
      }
    }catch(e){}
  });
  await Promise.allSettled(tasks);
}
  async function loadAulas() {
    const res = await fetch('/api/aulas');
    const aulas = await res.json();

    const container =
      document.getElementById('aulasContainer') ||
      document.getElementById('croquisAulas') ||
      document.querySelector('.aulas-container') ||
      document.querySelector('.croquis-container');

    if (!container) return;

    container.innerHTML = aulas.map(a => `
      <div class="aula-card cursor-pointer border border-slate-700 rounded-xl p-4 hover:bg-slate-800/50 transition" data-id="${a.id}">
        <div class="flex items-center gap-2">
          <span class="inline-block w-3 h-3 rounded-full" style="background:${a.color || '#22c55e'}"></span>
          <h3 class="font-semibold">${a.nombre}</h3>
        </div>
        <p class="text-sm text-slate-400">${a.modulo}</p>
        <p class="${a.estado === 'Libre' ? 'text-emerald-400' : 'text-rose-400'} mt-1 estado">${a.estado}</p>
      </div>
    `).join('');

    await enrichReservaEstado(aulas);
    container.querySelectorAll('.aula-card').forEach(el => {
      el.addEventListener('click', () => {
        location.href = '/room.html?id=' + el.dataset.id;
      });
    });
  }

  const bell = document.getElementById('notifBell');
  const panel = document.getElementById('notifPanel');
  const dot = document.getElementById('notifDot');
  const list = document.getElementById('notifList');
  const closeBtn = document.getElementById('notifClose');

  function togglePanel(forceClose) {
    if (!panel) return;
    if (forceClose) panel.classList.add('hidden');
    else panel.classList.toggle('hidden');
  }

  if (bell) bell.addEventListener('click', () => togglePanel());
  if (closeBtn) closeBtn.addEventListener('click', () => togglePanel(true));

  async function loadNotifs() {
    const r = await fetch('/api/notificaciones?role=' + encodeURIComponent(role));
    const data = await r.json();

    if (Array.isArray(data) && data.length > 0) dot?.classList.remove('hidden');

    if (list) {
      list.innerHTML = data.map(n => {
        let p = {};
        try { p = JSON.parse(n.payload || '{}'); } catch {}

        const when = new Date(n.created_at || Date.now()).toLocaleString();

        let text = '';
        if (n.type === 'reserva') {
          text = `Reserva registrada`;
        } else if (n.type === 'danio') {
          text = `Reporte de daño enviado`;
        } else {
          text = n.type;
        }

        return `
          <div class="rounded-xl border border-slate-700 bg-slate-800/50 p-2">
            <div>${text}</div>
            <div class="text-xs text-slate-400">${when}</div>
          </div>
        `;
      }).join('');
    }
  }

  async function loadActividad() {
    const feed = document.getElementById('feed');
    if (!feed || !user || !user.id) return;
    try{
      const r = await fetch(`/api/actividad?user_id=${encodeURIComponent(user.id)}`);
      const data = await r.json();
      if (!Array.isArray(data) || !data.length) {
        feed.innerHTML = '<p class="text-sm text-slate-400">Sin actividad registrada.</p>';
        return;
      }
      feed.innerHTML = data.map(item => {
        const when = new Date(item.start || item.created_at || Date.now());
        const fecha = when.toLocaleDateString();
        const hora = when.toLocaleTimeString([], {hour:'2-digit', minute:'2-digit'});
        const aula = item.room_name || `Aula ${item.room_id||''}`;
        return `
          <div class="rounded-xl border border-slate-700 bg-slate-800/50 p-2">
            <div>Reservaste el aula <span class="text-cyan-300 font-semibold">${aula}</span> a las <span class="font-semibold">${hora}</span></div>
            <div class="text-xs text-slate-400 mt-1">${fecha}</div>
          </div>
        `;
      }).join('');
    }catch(e){
      console.error(e);
    }
  }

  if (socket) {
    socket.on('reserva_creada', (data)=>{
      if (!data) return;
      const { room_id, user_id: ownerId } = data;
      if (room_id) {
        enrichReservaEstado([{ id: room_id }]);
      }
      if (user && user.id && ownerId === user.id) {
        loadActividad();
      }
    });
  }

  loadAulas();
  loadNotifs();
  loadActividad();
  setInterval(loadAulas, 10000);
  setInterval(loadNotifs, 10000);
  setInterval(loadActividad, 15000);
});

