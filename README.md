# Stackflow

Stackflow es un cliente Flutter para la API REST de biblioteca **Atrium**.
Proporciona una interfaz Android en español para explorar un catálogo
bibliotecario, gestionar préstamos y consultar o editar la política de la
biblioteca según el rol del usuario autenticado.

La app sigue una estructura de Clean Architecture + MVVM organizada por
funcionalidades. Las entidades de dominio son independientes del formato JSON de
Atrium; los modelos de la capa `data/` de cada funcionalidad analizan los DTO de
Atrium y los convierten en entidades de dominio.

## Qué hace la aplicación

### Autenticación y sesión

- Inicia sesión contra `POST /auth/login`.
- Crea una cuenta de miembro mediante `POST /auth/register` y luego inicia
  sesión automáticamente con el nuevo miembro.
- Restaura una sesión guardada leyendo el token bearer del almacenamiento seguro
  y validándolo con `GET /me`.
- Borra la sesión guardada cuando expiró o cuando Atrium devuelve `401`.
- Cierra sesión mediante `POST /auth/logout` y borra las credenciales locales.
- Adjunta el token bearer a las solicitudes autenticadas con un interceptor de
  Dio.

En modo real, el token y su vencimiento se guardan con
`flutter_secure_storage`. Las copias de seguridad de Android están
deshabilitadas para que las credenciales cifradas no se restauren sin la clave
del dispositivo.

### Roles

Atrium expone tres roles, y Stackflow adapta su UI a cada uno:

| Capacidad | Miembro | Bibliotecario | Administrador |
|---|---:|---:|---:|
| Explorar el catálogo y los detalles de los libros | Sí | Sí | Sí |
| Crear un préstamo para sí mismos | Sí | No | No |
| Crear un préstamo para un miembro activo | No | Sí | Sí |
| Ver su propio historial de préstamos | Sí | Sí | Sí |
| Ver y filtrar todos los préstamos | No | Sí | Sí |
| Devolver o renovar su propio préstamo | Sí | Sí | Sí |
| Devolver o renovar el préstamo de cualquier miembro | No | Sí | Sí |
| Ver la configuración de la biblioteca | Sí | Sí | Sí |
| Editar la configuración de la biblioteca | No | No | Sí |

La búsqueda de miembros del personal usa el endpoint `GET /members`, reservado a
bibliotecarios y administradores. El endpoint `GET /users`, solo para
administradores, no lo usa este cliente.

### Inicio

La pantalla de inicio muestra:

- Un saludo y un resumen de la biblioteca según el rol.
- Accesos directos al catálogo y a préstamos.
- Indicaciones específicas para el personal para registrar un préstamo o revisar
  la circulación.
- Un diseño adaptable con una barra de navegación inferior en pantallas
  estrechas y un riel de navegación en pantallas anchas.

### Catálogo

- Carga el catálogo desde Atrium por páginas y lo muestra como una cuadrícula
  con búsqueda.
- Busca localmente por título, subtítulo o ISBN.
- Muestra los detalles del libro y la disponibilidad de ejemplares.
- Muestra portadas remotas del campo `cover_url` de Atrium.
- Usa una portada degradada generada como respaldo cuando falta una URL de
  portada o la imagen falla al cargar.
- Admite actualización por arrastre.

### Préstamos

Los miembros ven sus propios préstamos activos, vencidos e históricos.
Bibliotecarios y administradores ven la actividad de circulación de todos los
miembros.

- Filtrar préstamos por **activo**, **vencido** o **historial**.
- El personal también puede filtrar por miembro.
- Registrar un préstamo:
  - Los miembros registran un préstamo para sí mismos.
  - El personal registra un préstamo para un miembro activo y elige un ejemplar
    disponible.
- Abrir los detalles del préstamo para ver el libro, el ejemplar, el prestatario,
  la fecha de vencimiento y el estado.
- Devolver un préstamo cuando el usuario actual es el dueño o es personal.
- Renovar un préstamo activo y no vencido cuando el usuario es el dueño o es
  personal.

La creación de préstamos, la carga de detalles, las devoluciones, las
renovaciones y la selección de miembros usan las rutas de préstamos y miembros
de Atrium.

### Perfil y configuración

- Muestra el nombre, email, rol y estado de la cuenta actual.
- Muestra la política de circulación de la biblioteca.
- Miembros y bibliotecarios ven la configuración en solo lectura.
- Los administradores pueden actualizar la política completa:
  - período de préstamo
  - máximo de préstamos activos
  - máximo de renovaciones
  - período de renovación
  - multa por día en unidades menores de moneda
  - expiración de reservas
  - código de moneda

La configuración se actualiza con el endpoint `PUT /settings`, solo para
administradores.

## Pantallas y rutas

Las pantallas de autenticación viven fuera del shell principal. El shell
autenticado tiene cuatro ramas: Inicio, Libros, Préstamos y Perfil.

```text
/sign-in
/sign-up
/home
/books
/books/:bookId
/loans
/loans/new
/loans/:loanId
/profile
/profile/settings
```

Los usuarios no autenticados se redirigen a `/sign-in`. Los usuarios
autenticados que abren una ruta pública de autenticación se redirigen a `/home`.

## Arquitectura

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/          # configuración de go_router y shell adaptable
│   └── providers/       # raíz de composición y selección de repositorios
├── core/
│   ├── errors/          # excepciones de la app y mensajes de error
│   ├── network/         # cliente Dio, endpoints, interceptor de auth, errores
│   ├── storage/         # almacenamiento seguro del token
│   ├── theme/           # colores, tipografía, tema, sombras
│   ├── utils/           # utilidades de formato compartidas
│   └── widgets/         # componentes de UI compartidos
└── features/
    ├── auth/
    ├── books/
    ├── home/
    ├── loans/
    └── profile/
```

Cada funcionalidad se divide en:

- `data/`: repositorios de Atrium, repositorios y fuentes de datos simulados, y
  modelos JSON.
- `domain/`: entidades, interfaces de repositorio y casos de uso.
- `presentation/`: pantallas, widgets y view models `ChangeNotifier`.

Las dependencias apuntan hacia adentro: presentación depende de dominio, datos
implementa las interfaces de dominio y la raíz de composición en `app/providers`
conecta todo. `core` contiene infraestructura transversal y UI compartida.

### Paquetes principales

| Paquete | Propósito |
|---|---|
| `provider` | Inyección de dependencias y estado de view models |
| `go_router` | Redirecciones de autenticación y navegación del shell |
| `dio` | Cliente HTTP e interceptor de autenticación |
| `flutter_secure_storage` | Persistencia del token bearer y su vencimiento |
| `google_fonts` | Tipografía de la app |

## Configuración

Stackflow lee configuración en tiempo de compilación mediante `--dart-define`.
Cambiarla requiere recompilar o reiniciar la app.

| Ajuste | Valor predeterminado | Propósito |
|---|---|---|
| `STACKFLOW_USE_FAKE_REPOSITORIES` | `true` | Usar repositorios simulados en memoria en lugar de Atrium |
| `ATRIUM_BASE_URL` | `http://localhost:8080` | URL base de la API de Atrium |
| `ATRIUM_INTEGRATION_TESTS` | `false` | Habilitar pruebas opcionales de endpoints en vivo |
| `ATRIUM_TEST_EMAIL` | sin definir | Email para la prueba de integración autenticada |
| `ATRIUM_TEST_PASSWORD` | sin definir | Contraseña para la prueba de integración autenticada |

### Modo simulado

El modo simulado es el predeterminado y está pensado para desarrollar la
interfaz sin el backend:

```sh
flutter run
```

Los repositorios simulados proporcionan autenticación, catálogo, préstamos y
datos de perfil en memoria. No se requiere PostgreSQL ni un servidor Atrium.

Comportamiento de la autenticación simulada:

- Cualquier email y contraseña funcionan salvo los casos de fallo deliberados.
- Un email que termina en `@error.dev`, o la contraseña `wrongpassword`, produce
  un error de autenticación.
- Un email cuya parte local empieza con `admin` inicia sesión como
  administrador.
- Un email cuya parte local empieza con `librarian` inicia sesión como
  bibliotecario.
- Cualquier otro email inicia sesión como miembro.
- Las sesiones simuladas no se persisten entre lanzamientos de la app.

### Modo real

El modo real usa los repositorios de Atrium:

```sh
flutter run \
  --dart-define=STACKFLOW_USE_FAKE_REPOSITORIES=false \
  --dart-define=ATRIUM_BASE_URL=http://<host>:8080
```

`ATRIUM_BASE_URL` usa `http://localhost:8080` por defecto. La URL debe ser
accesible desde el dispositivo donde corre la app.

Para desarrollo local en Android:

- Emulador: usa `http://10.0.2.2:8080` para llegar a la máquina host.
- Dispositivo físico: usa una dirección del host accesible por red, o una URL
  HTTPS expuesta por un proxy inverso.
- Las compilaciones de producción deben usar una URL HTTPS de Atrium.

El cliente usa un tiempo de espera de conexión, recepción y envío de 15 segundos.
Las respuestas de error de Atrium se analizan desde la estructura de error JSON
de la API y se muestran como mensajes en español.

## Ejecutar la app

Requisitos:

- Flutter con Dart `^3.13.7`.
- Android SDK y un emulador o dispositivo Android físico.
- Una instancia de Atrium en ejecución para el modo real.

Instala las dependencias y ejecuta el modo simulado:

```sh
flutter pub get
flutter run
```

Ejecutar contra Atrium:

```sh
flutter run \
  --dart-define=STACKFLOW_USE_FAKE_REPOSITORIES=false \
  --dart-define=ATRIUM_BASE_URL=http://<host>:8080
```

## Compilar un APK de producción

Compila un APK de producción con la URL de Atrium incorporada en la app:

```sh
flutter build apk --release \
  --dart-define=STACKFLOW_USE_FAKE_REPOSITORIES=false \
  --dart-define=ATRIUM_BASE_URL=https://<host>
```

El APK se escribe en:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Instálalo en un dispositivo conectado:

```sh
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

El manifiesto principal de Android incluye el permiso `INTERNET`, de modo que
las compilaciones de producción pueden acceder a Atrium y a las portadas remotas.

La configuración actual de Gradle firma las compilaciones de producción con la
clave de depuración. Eso alcanza para pruebas locales, pero no es apto para
distribuir en Play Store.

## Pruebas

Ejecuta el análisis estático y la suite de pruebas unitarias y de widgets:

```sh
flutter analyze lib test
flutter test
```

La suite predeterminada cubre modelos, entidades de dominio, view models y
widgets. No necesita Atrium, PostgreSQL ni acceso a red.

Las pruebas de endpoints en vivo son opcionales y de solo lectura. Se omiten a
menos que se habiliten explícitamente. La prueba autenticada además requiere una
cuenta de Atrium existente con datos de prueba:

```sh
ATRIUM_TEST_EMAIL=reader@example.com \
ATRIUM_TEST_PASSWORD='your-test-password' \
flutter test \
  --dart-define=ATRIUM_INTEGRATION_TESTS=true \
  --dart-define=ATRIUM_BASE_URL=http://localhost:8080 \
  test/integration/atrium_endpoints_test.dart
```

La prueba de salud llama a `/healthz`. La prueba autenticada lee `/me`, `/books`,
los detalles y ejemplares del libro cuando están disponibles, `/loans`,
`/settings` y `/members` para cuentas de personal, y luego cierra sesión. No crea
ni modifica datos de catálogo, préstamos, usuarios o configuración.

## Superficie de la API de Atrium

| Área | Endpoints usados |
|---|---|
| Autenticación | `POST /auth/login`, `POST /auth/register`, `POST /auth/logout`, `GET /me` |
| Libros | `GET /books`, `GET /books/{id}`, `GET /books/{id}/copies`, `GET /copies/{id}` |
| Préstamos | `GET /loans`, `GET /loans/{id}`, `POST /loans`, `POST /loans/{id}/return`, `POST /loans/{id}/renew` |
| Miembros | `GET /members` (solo bibliotecarios/administradores) |
| Configuración | `GET /settings`, `PUT /settings` (solo administradores) |
| Salud | `GET /healthz` (solo prueba de integración) |

Los listados de catálogo, ejemplares y préstamos se paginan internamente en los
repositorios. La UI actualmente carga el catálogo y el historial de préstamos en
memoria para que la búsqueda y el filtrado sigan siendo ágiles con el conjunto
de datos actual.

## Manejo de errores

- La estructura de error JSON de Atrium se convierte en `AtriumApiException`.
- `401` produce un mensaje de sesión expirada y borra una sesión guardada
  inválida durante la restauración.
- `403` produce un mensaje de permisos.
- Los fallos de conexión y tiempo de espera producen un mensaje de “no se pudo
  conectar con Atrium”.
- Los errores inesperados usan un mensaje genérico en español como respaldo.
- Las portadas faltantes o que fallan usan la portada degradada generada como
  respaldo.
- Los resultados vacíos de catálogo o préstamos usan pantallas de estado vacío
  dedicadas.

## No expuesto en este cliente

Las siguientes capacidades de Atrium no tienen pantalla, ruta, método de
repositorio ni llamada a endpoint en el código actual de Stackflow:

- **Reservas:** no hay funcionalidad de reservas ni uso de la API de reservas.
- **Multas/pagos:** no hay funcionalidad de multas ni uso de la API de multas.
- **Gestión de usuarios por administradores:** `ApiEndpoints` declara las rutas
  `/users`, pero ningún repositorio, view model, pantalla o ruta las usa.
- **Gestión de catálogo y ejemplares:** no hay UI de gestión de catálogo ni
  llamadas CRUD de libros/ejemplares. El cliente lee libros y ejemplares; los
  cambios de estado de ejemplares ocurren solo a través de los flujos de
  circulación. La constante del endpoint `/copies/{id}/status` no se usa.
- **Edición de perfil/cambios de contraseña:** la pantalla de perfil es de solo
  lectura; no hay llamadas de actualización ni de cambio de contraseña.
- **Caché sin conexión/sincronización en segundo plano:** no hay capa de caché
  local ni de sincronización.
- **Actualizaciones parciales con PATCH:** el cliente no hace solicitudes
  `PATCH`. La configuración de la biblioteca usa reemplazo completo con
  `PUT /settings`.

La tabla de la API anterior lista solo los endpoints que el cliente llama
realmente, no toda la API de Atrium.

## Solución de problemas

- **No se puede acceder a Atrium desde el emulador Android:** `localhost` se
  refiere al propio emulador. Usa `http://10.0.2.2:8080`.
- **No se puede acceder a Atrium desde un dispositivo físico:** usa una
  dirección del host accesible desde el teléfono, no el `localhost` de la
  máquina de desarrollo.
- **Respuestas `401`:** la sesión expiró. Inicia sesión de nuevo.
- **`403` en miembros o configuración:** la cuenta autenticada no tiene el rol
  de bibliotecario o administrador requerido.
- **El catálogo está vacío:** verifica que Atrium esté en ejecución y tenga
  libros cargados.
- **Faltan portadas:** la app usa la portada generada como respaldo cuando
  `cover_url` está ausente o la imagen remota falla.
