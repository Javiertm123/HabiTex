# 🏢 HabiTex - Sistema de Gestión de Condominios

Sistema integral para administración de condominios en Bolivia.

## 📋 Descripción

HabiTex permite:
- ✅ Gestión financiera transparente
- 💳 Pagos con comprobantes (manual + Mercado Pago)
- 📊 Dashboard comunitario con estadísticas anónimas
- ⚙️ Panel administrativo completo
- 📸 Upload de comprobantes con cámara/galería

## 🛠️ Stack Tecnológico

**Backend:**
- C# / .NET 8
- ASP.NET Core Web API
- Entity Framework Core
- Azure SQL Database

**Frontend:**
- Flutter 3.24+
- Material Design 3
- Provider para gestión de estado

## 📦 Estructura del Proyecto
```
HabiTex/
├── backend/         # API REST en C#
├── frontend/        # App móvil Flutter
└── README.md        # Este archivo
```

## 🚀 Inicio Rápido

### Backend
```bash
cd backend
dotnet restore
dotnet ef database update
dotnet run
```

### Frontend
```bash
cd frontend
flutter pub get
flutter run
```

## ⚙️ Configuración

### Backend
1. Navega a `backend/`
2. Copia `appsettings.Template.json` a `appsettings.json`:
```bash
   copy appsettings.Template.json appsettings.json
```
3. Edita `appsettings.json` con tus credenciales reales:
   - Connection String de Azure SQL
   - JWT Secret Key
4. **NUNCA** subas `appsettings.json` a GitHub

### Frontend
1. Navega a `frontend/`
2. Ejecuta `flutter pub get`
3. Configura las URLs de tu API en `lib/config/`

## 📝 Estado del Proyecto

🚧 En desarrollo activo

## 👤 Autor

Javier - HabiTex Development

## 📄 Licencia

Privado - Todos los derechos reservados
