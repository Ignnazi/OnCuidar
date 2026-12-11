const crypto = require('crypto');
const jwt = require('jsonwebtoken');
const config = require('./config');
const db = require('./db');
const { normalizarCorreo } = require('./validacion');

// Si la contrasena cambia, la huella cambia y los tokens anteriores dejan de servir
const huella = (contrasenaHash) => crypto.createHash('sha256').update(contrasenaHash).digest('hex').slice(0, 16);

function firmarToken(uid, contrasenaHash) {
  return jwt.sign({ sub: uid, v: huella(contrasenaHash) }, config.jwtSecreto, { algorithm: 'HS256', expiresIn: '30d' });
}

async function requiereToken(req, res, next) {
  const [tipo, token] = (req.headers.authorization || '').split(' ');
  if (tipo !== 'Bearer' || !token) return res.status(401).json({ error: 'Falta el token de acceso' });
  let datos;
  try {
    datos = jwt.verify(token, config.jwtSecreto, { algorithms: ['HS256'] });
  } catch {
    return res.status(401).json({ error: 'Token inválido o vencido' });
  }
  const { rows } = await db.consulta('SELECT contrasena_hash FROM usuarios WHERE id = $1', [datos.sub]);
  if (!rows[0] || datos.v !== huella(rows[0].contrasena_hash)) {
    return res.status(401).json({ error: 'Token inválido o vencido' });
  }
  req.uid = datos.sub;
  next();
}

function clavePorCuenta(req) {
  if (req.uid) return `u:${req.uid}`;
  const correo = req.body?.correo;
  if (typeof correo === 'string' && correo.trim()) return `c:${normalizarCorreo(correo)}`;
  const sesion = req.get('authorization');
  if (sesion) return `s:${crypto.createHash('sha256').update(sesion).digest('hex')}`;
  return `ip:${req.ip}`;
}

// Limite de intentos en memoria
function limitarIntentos({ clave = clavePorCuenta, limite = () => config.limiteAuth } = {}) {
  const contadores = new Map();
  let ultimaLimpieza = Date.now();
  return (req, res, next) => {
    const ahora = Date.now();
    // Se borran las claves vencidas para que el mapa no crezca sin fin
    if (ahora - ultimaLimpieza > config.ventanaAuthMs) {
      for (const [k, v] of contadores) if (v.vence < ahora) contadores.delete(k);
      ultimaLimpieza = ahora;
    }
    const k = clave(req);
    let c = contadores.get(k);
    if (!c || c.vence < ahora) {
      c = { cuenta: 0, vence: ahora + config.ventanaAuthMs };
      contadores.set(k, c);
    }
    c.cuenta += 1;
    if (c.cuenta > limite()) {
      return res.status(429).json({ error: 'Demasiados intentos, espera unos minutos' });
    }
    next();
  };
}

const limitarPorIp = () => limitarIntentos({ clave: (req) => req.ip, limite: () => config.limiteAuthIp });

// Solo al crear o cambiar la contrasena, el login no la revisa
const MIN_CONTRASENA = 8;

module.exports = { firmarToken, requiereToken, limitarIntentos, limitarPorIp, MIN_CONTRASENA };
