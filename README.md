# OnCuidar

Aplicación móvil de apoyo para cuidadores de niños, niñas y adolescentes con cáncer que continúan su tratamiento en el hogar. Desarrollada como proyecto de título de **Ingeniería Civil en Informática** en la **Universidad del Bío-Bío**, en colaboración con la Escuela de Enfermería de la misma universidad.

**Descarga:** [parra.chillan.ubiobio.cl/oncuidar](https://parra.chillan.ubiobio.cl/oncuidar/)

## Qué permite hacer

- **Registro clínico:** Anotar signos vitales, síntomas de la escala ESAS-r y observaciones diarias. Cada valoración se clasifica al instante según su nivel de alerta.
- **Historial clínico:** Consultar la evolución del paciente y exportarla en **PDF** o **Excel** para presentarla en cada control médico.
- **Recordatorios:** Programar avisos para medicamentos, mediciones y citas.
- **Biblioteca educativa:** Acceder a guías, infografías y videos elaborados junto a Enfermería, disponibles incluso sin conexión a internet.
- **Orientación:** Resolver dudas mediante un asistente de orientación y una sección de preguntas frecuentes.
- **Gestión multipaciente:** Llevar el seguimiento de uno o más pacientes desde una misma cuenta, con la información de cada uno separada y protegida.

> OnCuidar es una herramienta de acompañamiento y registro. No diagnostica ni indica tratamientos. Ante una alerta, orienta a contactar al equipo de salud o acudir a urgencias.

## Tecnologías

| Capa | Tecnología |
| :--- | :--- |
| **Aplicación móvil** | Flutter y Dart (Android e iOS) |
| **API** | Node.js y Express |
| **Base de datos** | PostgreSQL |
| **Despliegue** | Docker Compose o Podman, con nginx |
| **Monitoreo** | Prometheus, Alertmanager y Grafana |
| **Integración continua** | GitHub Actions |

## Seguridad

Los datos personales y clínicos que identifican al cuidador o al paciente se cifran en el teléfono antes de enviarse. El servidor almacena solo información cifrada y rechaza cualquier dato clínico que llegue sin cifrar. Además, las contraseñas se guardan mediante *hash* y la comunicación con el servidor se realiza por HTTPS.

## Estructura del repositorio

```text
├── lib/
│   ├── caracteristicas/   # Módulos funcionales de la aplicación
│   ├── nucleo/            # Servicios transversales y soporte sin conexión
│   └── compartido/        # Componentes visuales reutilizables
├── backend/               # API REST
├── database/              # Esquema de la base de datos
├── monitoreo/             # Configuración de métricas y alertas
├── test/                  # Pruebas automatizadas
└── docs/                  # Documentación del despliegue
```

## Cómo ejecutarlo

1. Copiar `.env.ejemplo` como `.env` y cambiar las claves.
2. Levantar el servidor y ejecutar la aplicación:

```bash
docker compose up -d --build
flutter pub get
flutter run
```

Para probarla en un teléfono físico se indica la IP del computador:

```bash
flutter run --dart-define=API_URL=http://IP-DEL-PC:8080/api
```

Para generar el APK:

```bash
flutter build apk --release --dart-define=API_URL=https://SERVIDOR/ruta/api
```

Los videos de la biblioteca no están en el repositorio por su tamaño. Se copian manualmente en `backend/archivos/videos`.

## Pruebas

```bash
flutter test
docker compose -f docker-compose.pruebas.yml up -d
cd backend && npm install && npm test
```

Las pruebas abarcan los niveles **unitario**, **de widgets**, **de integración**, **de sistema**, **de aceptación**, **de caos** y **de despliegue**. El detalle de cada uno está en [`test/README.md`](test/README.md).

## Despliegue

Cada cambio integrado en `main` pasa por **GitHub Actions**, que ejecuta las pruebas, compila los instaladores para Android e iOS y publica la imagen actualizada de la API. Luego, el servidor de la universidad detecta la nueva versión y se actualiza de forma automática. El proceso completo está descrito en [`docs/despliegue.md`](docs/despliegue.md).

## Equipo

- **Katalina Antonia Ramírez Jiménez**
- **María Ignacia Zapata Fica**
