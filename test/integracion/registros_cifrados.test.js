const { app, request, crearUsuario, con, cerrar, limpiar } = require('./ayudas');

let u;

beforeAll(async () => {
  u = await crearUsuario('nivel');
  await request(app).put('/api/pacientes/pn').set(con(u)).send({ cifrados: { nombre_cifrado: 'x' } });
});
afterAll(async () => { await limpiar(); await cerrar(); });

const put = (ruta, cuerpo) => request(app).put(`/api/pacientes/pn/${ruta}`).set(con(u)).send(cuerpo);

describe('nivel de alerta en la columna enum', () => {
  test('un registro nuevo guarda el nivel en claro', async () => {
    const r = await put('registros/n1', {
      fecha: '2026-11-07T10:00:00.000Z', nivelAlerta: 'critico', cifrados: { datos_cifrados: 'AAA' },
    });
    expect(r.status).toBe(200);
    expect(r.body.nivelAlerta).toBe('critico');
    expect(r.body.fecha).toBe('2026-11-07T10:00:00.000Z');
  });

  test('al reescribir un registro antiguo se quita el nivel cifrado', async () => {
    await put('registros/v1', { nivelAlerta: null, cifrados: { nivel_alerta_cifrado: 'BBB' } });
    const r = await put('registros/v1', { nivelAlerta: 'alerta', cifrados: { nivel_alerta_cifrado: null } });
    expect(r.body.nivelAlerta).toBe('alerta');
    expect(r.body.cifrados.nivel_alerta_cifrado).toBeUndefined();
  });
});
