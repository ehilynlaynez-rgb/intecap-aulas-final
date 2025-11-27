
import express from 'express';
import cors from 'cors';
import path from 'path';
import { fileURLToPath } from 'url';
import mysql from 'mysql2/promise';
import dotenv from 'dotenv';
import bcrypt from 'bcrypt';
import { createServer } from 'http';
import { Server as SocketIOServer } from 'socket.io';

dotenv.config();
let ioRef = null;
function notify(type, payloadObj){
  const payload = JSON.stringify(payloadObj||{});
  if (ioRef) {
    try {
      ioRef.emit('notification', {
        type,
        ...(payloadObj || {}),
        created_at: new Date().toISOString()
      });
    } catch (e) {
      console.error('Error emitiendo notificación Socket.IO', e);
    }
  }
  return run(`INSERT INTO notifications (type,payload) VALUES (?,?)`, [type, payload]);
}

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const PORT = process.env.PORT || 3000;
const ORIGIN = process.env.ORIGIN || `http://localhost:${PORT}`;

// ---- App setup
const app = express();
app.use(cors({ origin: ORIGIN, credentials: true }));
app.use(express.json({ limit: '10mb' }));
app.use(express.static(__dirname));

// HTTP + Socket.IO server
const httpServer = createServer(app);
const io = new SocketIOServer(httpServer, {
  cors: { origin: ORIGIN, methods: ['GET','POST'] }
});
ioRef = io;

io.on('connection', (socket) => {
  console.log('Cliente conectado a Socket.IO');
});

// ---- DB helpers
const pool = mysql.createPool({
  host: process.env.DB_HOST,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
});

async function run(sql, params = []) {
  const [result] = await pool.execute(sql, params);
  return result;
}
async function all(sql, params = []) {
  const [rows] = await pool.execute(sql, params);
  return rows;
}
async function get(sql, params = []) {
  const [rows] = await pool.execute(sql, params);
  return rows[0] || null;
}

// ---- Init schema (idempotent)
async function init(){
  // Crear tablas en MySQL si no existen
  await run(`CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL
  ) ENGINE=InnoDB`);

  await run(`CREATE TABLE IF NOT EXISTS rooms (
    id INT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    module VARCHAR(100) NOT NULL,
    color VARCHAR(20) DEFAULT '#22c55e',
    is_occupied TINYINT(1) DEFAULT 0,
    occupied_by_user_id INT NULL,
    FOREIGN KEY (occupied_by_user_id) REFERENCES users(id)
  ) ENGINE=InnoDB`);

  await run(`CREATE TABLE IF NOT EXISTS resources (
    id INT PRIMARY KEY,
    room_id INT NOT NULL,
    type VARCHAR(100) NOT NULL,
    code TEXT NOT NULL,
    status VARCHAR(50) DEFAULT 'Libre',
    origin_room_id INT NULL,
    FOREIGN KEY (room_id) REFERENCES rooms(id)
  ) ENGINE=InnoDB`);

  await run(`CREATE TABLE IF NOT EXISTS reservations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    room_id INT NOT NULL,
    user_id INT NOT NULL,
    start DATETIME NOT NULL,
    end DATETIME NOT NULL,
    status VARCHAR(50) DEFAULT 'activa',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES rooms(id),
    FOREIGN KEY (user_id) REFERENCES users(id)
  ) ENGINE=InnoDB`);

    id INT AUTO_INCREMENT PRIMARY KEY,
    type VARCHAR(50) NOT NULL,
    payload TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
  ) ENGINE=InnoDB`);

  await run(`CREATE TABLE IF NOT EXISTS damages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    resource_id INT NOT NULL,
    description TEXT NOT NULL,
    photo TEXT,
    status VARCHAR(50) DEFAULT 'reportado',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (resource_id) REFERENCES resources(id)
  ) ENGINE=InnoDB`);

  // seed default admin si no existe (por si la base está vacía)
  const admin = await get(`SELECT * FROM users WHERE email=?`, ['admin@intecap.gt']);
  if(!admin){
    const hash = await bcrypt.hash('Admin123!', 10);
    await run(`INSERT INTO users (name,email,password,role) VALUES (?,?,?,?)`, ['Administrador','admin@intecap.gt',hash,'admin']);
  }
}


await init();

// ---- Auth: Option A (name,email,password,role)
// NOTE: We support plain-text legacy rows too (will be upgraded on successful login).
app.post('/api/register', async (req,res) => {
  try{
    const { name, email, password, role='instructor' } = req.body || {};
    if(!name || !email || !password){
      return res.status(400).json({ ok:false, error:'Faltan datos' });
    }
    const exists = await get(`SELECT id FROM users WHERE email=?`, [email]);
    if(exists) return res.status(400).json({ ok:false, error:'Este correo ya está registrado' });
    const hash = await bcrypt.hash(password, 10);
    const r = await run(`INSERT INTO users (name,email,password,role) VALUES (?,?,?,?)`, [name, email, hash, role]);
    const user = { id: r.insertId, name, email, role };
    res.json({ ok:true, user });
  }catch(e){
    res.status(500).json({ ok:false, error: e.message });
  }
});

app.post('/api/login', async (req,res) => {
  try{
    const { email, password } = req.body || {};
    if(!email || !password) return res.status(400).json({ ok:false, error:'Faltan datos' });
    const u = await get(`SELECT * FROM users WHERE email=?`, [email]);
    if(!u) return res.status(400).json({ ok:false, error:'Usuario no encontrado' });

    let ok = false;
    if(String(u.password || '').startsWith('$2')){
      ok = await bcrypt.compare(password, u.password);
    }else{
      // legacy plain text
      ok = password === u.password;
      if(ok){
        // upgrade to hashed
        const hash = await bcrypt.hash(password, 10);
        await run(`UPDATE users SET password=? WHERE id=?`, [hash, u.id]);
      }
    }
    if(!ok) return res.status(400).json({ ok:false, error:'Contraseña incorrecta' });

    const user = { id: u.id, name: u.name, email: u.email, role: u.role };
    res.json({ ok:true, user });
  }catch(e){
    res.status(500).json({ ok:false, error:e.message });
  }
});

// ---- Spanish-compatible endpoints for dashboard/room
app.get('/api/aulas', async (req,res) => {
  try{
    const rows = await all(`SELECT id, name, module, color, is_occupied FROM rooms ORDER BY id`);
    const aulas = rows.map(r => ({ id: r.id, nombre: r.name, modulo: r.module, color: r.color, color: r.color,
      estado: r.is_occupied ? 'Ocupada' : 'Libre'
    }));
    res.json(aulas);
  }catch(e){
    res.status(500).json({error:e.message});
  }
});

app.get('/api/aulas/:id/recursos', async (req,res) => {
  try{
    const id = Number(req.params.id);
    const rows = await all(`SELECT type, code, status FROM resources WHERE room_id=?`, [id]);
    // Expand rows that have multiple codes separated by newlines
    const out = [];
    for(const r of rows){
      if(r.code && r.code.includes('\n')){
        r.code.split(/\r?\n/).map(s => s.trim()).filter(Boolean).forEach(code => {
          out.push({ tipo: r.type, codigo: code, estado: r.status });
        });
      }else{
        out.push({ tipo: r.type, codigo: r.code || '', estado: r.status });
      }
    }
    res.json(out);
  }catch(e){
    res.status(500).json({error:e.message});
  }
});

// ---- Damage report (compatible)
app.post('/api/danios', async (req,res) => {
  try{
    const { recurso_id, descripcion, foto } = req.body || {};
    if(!recurso_id || !descripcion) return res.status(400).json({error:'Faltan datos'});
    await run(`INSERT INTO damages (resource_id, description, photo) VALUES (?,?,?)`, [recurso_id, descripcion, foto || null]);
    await notify('danio', { recurso_id, descripcion });

    res.json({ ok:true });
  }catch(e){
    res.status(500).json({error:e.message});
  }
});



// ---- Admin: crear/eliminar aulas
app.post('/api/aulas', async (req,res)=>{
  try{
    const { nombre, modulo, color = '#22c55e' } = req.body || {};
    if(!nombre || !modulo) return res.status(400).json({error:'Faltan datos'});
    const r = await run(`INSERT INTO rooms (name,module,color) VALUES (?,?,?)`, [nombre, modulo, color]);
    res.json({ ok:true, id: r.insertId });
    await notify('crear_aula', { id: r.insertId, name: nombre, module: modulo, color });

  }catch(e){ res.status(500).json({error:e.message}); }
});
app.delete('/api/aulas/:id', async (req,res)=>{
  try{
    const id = Number(req.params.id);
    await run(`DELETE FROM resources WHERE room_id=?`, [id]);
    await run(`DELETE FROM rooms WHERE id=?`, [id]);
    res.json({ok:true});
  }catch(e){ res.status(500).json({error:e.message}); }
});

// ---- Admin: agregar recursos
app.post('/api/recursos', async (req,res)=>{
  try{
    const { aula_id, tipo, codigo } = req.body || {};
    if(!aula_id || !tipo || !codigo) return res.status(400).json({error:'Faltan datos'});
    const r = await run(`INSERT INTO resources (room_id, type, code, status) VALUES (?,?,?,?)`, [aula_id, tipo, codigo, 'Libre']);
    res.json({ ok:true, id: r.insertId });
    await notify('crear_recurso', { id: r.insertId, room_id: aula_id, type: tipo, code: codigo });

  }catch(e){ res.status(500).json({error:e.message}); }
});

// ---- Reservas + notificaciones
app.post('/api/reservas', async (req,res)=>{
  try{
    const { room_id, user_id, start, end } = req.body || {};
    if(!room_id || !user_id || !start || !end) return res.status(400).json({error:'Faltan datos'});

    const r = await run(
      `INSERT INTO reservations (room_id,user_id,start,end,status) VALUES (?,?,?,?,?)`,
      [room_id,user_id,start,end,'activa']
    );

    await run(`UPDATE rooms SET is_occupied=1 WHERE id=?`, [room_id]);

    const roomRows = await all(`SELECT name FROM rooms WHERE id=?`, [room_id]);
    const userRows = await all(`SELECT name FROM users WHERE id=?`, [user_id]);
    const roomName = roomRows && roomRows[0] ? roomRows[0].name : '';
    const userName = userRows && userRows[0] ? userRows[0].name : '';

    await notify('reserva', {
      room_id,
      room_name: roomName,
      user_id,
      user_name: userName,
      start,
      end
    });

    if (ioRef) {
      try{
        ioRef.emit('reserva_creada', {
          room_id,
          room_name: roomName,
          user_id,
          user_name: userName,
          start,
          end
        });
      }catch(e){
        console.error('Error emitiendo evento reserva_creada', e);
      }
    }

    res.json({ ok:true, id: r.insertId });
  }catch(e){ res.status(500).json({error:e.message}); }
});
// ---- Préstamos (marca color de origen mediante origin_room_id)
app.post('/api/prestamos', async (req,res)=>{

  try{
    const { from_room_id, to_room_id, resource_code } = req.body || {};
    if(!from_room_id || !to_room_id || !resource_code) return res.status(400).json({error:'Faltan datos'});
    // Move resource by updating its room_id but keep origin via origin_room_id if empty
    const resRow = await all(`SELECT id, room_id, origin_room_id FROM resources WHERE code=?`, [resource_code]);
    if(!resRow.length) return res.status(404).json({error:'Recurso no encontrado'});
    const r0 = resRow[0];
    const origin = r0.origin_room_id || r0.room_id;
    await run(`UPDATE resources SET room_id=?, origin_room_id=? WHERE id=?`, [to_room_id, origin, r0.id]);
    res.json({ ok:true });
  }catch(e){ res.status(500).json({error:e.message}); }
});

// ---- Notificaciones (filtradas por rol)
app.get('/api/notificaciones', async (req,res)=>{
  try{
    const role = (req.query.role||'').toLowerCase();
    const rows = await all(`SELECT id,type,payload,created_at FROM notifications ORDER BY id DESC LIMIT 50`);
    const filt = rows.filter(n => {
      if(role==='admin') return true; // admin sees all
      if(role==='tecnico') return n.type==='danio' || n.type==='reserva';
      // instructor
      return n.type==='reserva';
    });

// ---- Actividad del usuario (solo sus reservas)
app.get('/api/actividad', async (req,res)=>{
  try{
    const userId = parseInt(req.query.user_id || '0', 10);
    if(!userId) return res.json([]);
    const rows = await all(`SELECT id,type,payload,created_at FROM notifications WHERE type='reserva' ORDER BY id DESC LIMIT 50`);
    const out = [];
    for (const n of rows) {
      let payload = {};
      try{ payload = JSON.parse(n.payload || '{}'); }catch{}
      if (payload.user_id !== userId) continue;
      out.push({
        id: n.id,
        room_name: payload.room_name || '',
        room_id: payload.room_id || null,
        start: payload.start || null,
        created_at: n.created_at
      });
    }
    res.json(out);
  }catch(e){ res.status(500).json({error:e.message}); }
});

    res.json(filt);
  }catch(e){ res.status(500).json({error:e.message}); }
});



// ---- Reserva activa por aula
app.get('/api/aulas/:id/reserva_activa', async (req,res)=>{
  try{
    const id = parseInt(req.params.id);
    const nowIso = new Date().toISOString();
    const row = await all(`SELECT r.id,u.name as usuario,r.start,r.end 
                            FROM reservations r 
                            LEFT JOIN users u ON u.id=r.user_id
                            WHERE r.room_id=? AND r.status='activa' AND r.end >= ?
                            ORDER BY r.id DESC LIMIT 1`, [id, nowIso]);
    if(row && row[0]){
      res.json({ activa:true, por: row[0].usuario || 'Usuario', inicio: row[0].start, fin: row[0].end });
    }else{
      res.json({ activa:false });
    }
  }catch(e){ res.status(500).json({error:e.message}); }
});


// ---- Fallback to index
app.get('/', (req,res)=>{
  res.sendFile(path.join(__dirname, 'index.html'));
});
app.get('*', (req,res)=>{
  res.sendFile(path.join(__dirname, 'index.html'));
});

httpServer.listen(PORT, ()=> console.log(`Servidor corriendo en ${PORT}`));