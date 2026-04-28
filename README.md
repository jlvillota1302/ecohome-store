# EcoHome Store

Proyecto multiplataforma con **Backend (Node.js + Express + PostgreSQL + JWT + Socket.IO)**, **Frontend Web (React)** y **App Móvil (Flutter)**.

Incluye:

- Autenticación con JWT
- Gestión de productos (CRUD)
- Chat en tiempo real
- Persistencia en PostgreSQL
- Trazabilidad por usuario creador
- Contador dinámico por usuario

---

# Pasos de instalación

## 1. Clonar el proyecto

```bash
git clone https://github.com/TU_USUARIO/ecohome-store.git
cd ecohome-store
2. Instalar Backend
cd backend
npm install
3. Instalar Frontend Web
cd ../web-react
npm install
4. Instalar App Flutter
cd ../mobile-flutter
flutter pub get
Variables de entorno

Crear archivo:

/backend/.env

Contenido:

PORT=3000

DB_HOST=127.0.0.1
DB_PORT=5433
DB_USER=admin
DB_PASSWORD=admin123
DB_NAME=ecohome

JWT_SECRET=ecohome_super_secret
Cómo correr backend, web y mobile
Backend
cd backend
npm run dev

Servidor esperado:

http://localhost:3000
Frontend Web (React)
cd web-react
npm run dev

URL esperada:

http://localhost:5173
App Flutter

Ir al proyecto Flutter:

cd mobile-flutter

Instalar dependencias:

flutter pub get

Ejecutar en Chrome:

flutter run -d chrome
Configuración Flutter

Editar:

lib/config.dart

Contenido:

const String baseUrl = 'http://localhost:3000';
const String socketUrl = 'http://localhost:3000';

Si usas celular físico, reemplaza localhost por la IP local del PC.

Credenciales de prueba (admin / cliente)
Administrador
email: admin1@ecohome.com
password: 123456
Cliente
email: cliente1@ecohome.com
password: 123456
Usuario adicional
email: arturo@ecohome.com
password: 123456
Rutas principales
Auth
Registro
POST /auth/signup

Body:

{
  "username": "nuevo",
  "email": "nuevo@ecohome.com",
  "password": "123456",
  "role": "client"
}
Login
POST /auth/login

Body:

{
  "email": "admin1@ecohome.com",
  "password": "123456"
}
Productos
Obtener todos
GET /products
Authorization: Bearer TOKEN
Obtener por ID
GET /products/:id
Authorization: Bearer TOKEN
Crear producto
POST /products
Authorization: Bearer TOKEN

Body:

{
  "name": "Silla ecológica",
  "price": 120
}
Actualizar producto
PUT /products/:id
Authorization: Bearer TOKEN
Eliminar producto
DELETE /products/:id
Authorization: Bearer TOKEN
Estadísticas usuario
Contador dinámico
GET /users/me/stats
Authorization: Bearer TOKEN

Respuesta esperada:

{
  "id": 1,
  "username": "admin1",
  "productsCount": 5
}
Eventos Socket.IO
Cliente → Servidor
Enviar mensaje
new-message

Payload:

{
  "text": "Hola equipo"
}
Servidor → Cliente
Historial inicial
messages

Envía últimos 10 mensajes.

Nuevo mensaje en tiempo real
new-message

Broadcast a todos los clientes conectados.

Notas finales
El backend es único para web y móvil.
JWT se reutiliza en React y Flutter.
Productos y mensajes persisten en PostgreSQL.
Contraseñas protegidas con bcrypt.
Rutas protegidas con token.