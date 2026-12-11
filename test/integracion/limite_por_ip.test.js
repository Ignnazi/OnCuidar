const { app, request, cerrar } = require('./ayudas');
const config = require('../../backend/src/config');

const limiteOriginal = config.limiteAuth;
const limiteIpOriginal = config.limiteAuthIp;
afterAll(async () => {
  config.limiteAuth = limiteOriginal;
  config.limiteAuthIp = limiteIpOriginal;
  await cerrar();
});

const intentar = (ip, correo = 'nadie@prueba.cl') => request(app).post('/api/auth/login')
  .set('X-Forwarded-For', ip)
  .send({ correo, contrasena: 'incorrecta' });

describe('límite de intentos detrás del proxy', () => {
  test('cuenta por cuenta y por la IP real que agrega el proxy, no una sola para todos', async () => {
    config.limiteAuth = 100000;
    config.limiteAuthIp = 2;
    await intentar('203.0.113.1', 'a@prueba.cl');
    await intentar('203.0.113.1', 'b@prueba.cl');
    expect((await intentar('203.0.113.1', 'c@prueba.cl')).status).toBe(429);
    expect((await intentar('203.0.113.2', 'c@prueba.cl')).status).not.toBe(429);

    config.limiteAuth = 2;
    config.limiteAuthIp = 100000;
    await intentar('203.0.113.3', 'misma@prueba.cl');
    await intentar('203.0.113.3', 'misma@prueba.cl');
    expect((await intentar('203.0.113.4', 'Misma@prueba.cl')).status).toBe(429);
    expect((await intentar('203.0.113.3', 'otra@prueba.cl')).status).not.toBe(429);
  });

  test('un X-Forwarded-For inventado por el cliente no salta el límite', async () => {
    config.limiteAuth = 100000;
    config.limiteAuthIp = 2;
    const conCabeceraFalsa = (falsa, correo) => request(app).post('/api/auth/login')
      .set('X-Forwarded-For', `${falsa}, 203.0.113.9`)
      .send({ correo, contrasena: 'incorrecta' });
    await conCabeceraFalsa('198.51.100.1', 'd@prueba.cl');
    await conCabeceraFalsa('198.51.100.2', 'e@prueba.cl');
    expect((await conCabeceraFalsa('198.51.100.3', 'f@prueba.cl')).status).toBe(429);
  });
});
