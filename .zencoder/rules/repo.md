---
description: Repository Information Overview
alwaysApply: true
---

# Yaman Hybrid Workshop Management System

## Repository Summary

Yaman Hybrid Workshop Management System is a comprehensive, production-ready solution for managing automotive workshops and technical services. It implements a complete 9-phase workflow using microservices architecture with Docker containerization. The system features real-time communication, AI-powered assistance, advanced analytics, and multi-role access control.

## Repository Structure

This is a **multi-project monorepo** containing:
- **frontend/**: Flutter mobile/web application
- **backend/services/**: Six independent microservices (Python/FastAPI)
- **database/**: PostgreSQL schema, migrations, and backup scripts
- **docs/**: Project documentation
- **nginx/**: API Gateway configuration

### Main Components
- **Frontend**: Cross-platform Flutter app supporting mobile, web, and desktop
- **User Management Service**: Authentication, authorization, and RBAC implementation
- **Service Catalog**: Service definitions and pricing management
- **Work Order Management**: Multi-phase workflow orchestration
- **Chat System**: Real-time team communication with WebSocket support
- **AI Chatbot**: OpenAI-powered diagnostic and support assistant
- **Reporting Service**: Analytics, KPIs, and report generation

## Projects

### Frontend Application

**Location**: `frontend/yaman_hybrid_flutter_app/`

#### Language & Runtime
**Language**: Dart  
**Framework**: Flutter 3.0+  
**SDK Version**: `>=3.9.0 <4.0.0`  
**Package Manager**: Pub

#### Dependencies

**Main Dependencies**:
- `riverpod: ^2.4.9` - Advanced state management
- `go_router: ^12.1.3` - Navigation and deep linking
- `dio: ^5.4.0` - HTTP client
- `hive: ^2.2.3`, `shared_preferences: ^2.2.2` - Local storage
- `flutter_secure_storage: ^9.0.0` - Secure credential storage
- `web_socket_channel: ^2.4.0` - WebSocket for real-time chat
- `local_auth: ^2.1.8` - Biometric authentication
- `provider: ^6.1.1` - Additional state management
- `jwt_decoder: ^2.0.1` - JWT token handling
- `file_picker: ^10.3.3`, `image_picker: ^1.0.4` - File and image handling
- `fl_chart: ^0.68.0` - Charts and analytics visualization
- `lottie: ^2.7.0` - Animations

**Development Dependencies**:
- `flutter_test` - Widget and integration testing
- `mockito: ^5.4.4` - Mocking framework
- `build_runner: ^2.4.7` - Code generation
- `flutter_launcher_icons: ^0.13.1` - Icon management
- `flutter_native_splash: ^2.3.2` - Splash screen

#### Build & Installation

```bash
# Install dependencies
flutter pub get

# Generate code (Hive, Riverpod, localization)
flutter pub run build_runner build

# Run on Chrome (web)
flutter run -d chrome

# Build for Android
flutter build apk --release

# Build for iOS
flutter build ios --release
```

#### Directory Structure
- `lib/features/`: Feature modules (auth, dashboard, work_orders, chat, reports, etc.)
- `lib/core/`: Core utilities, API clients, routing, providers, themes
- `lib/shared/`: Shared models, widgets, utilities
- `lib/l10n/`: Internationalization files (Arabic & English)
- `test/`: Unit, widget, and service tests

#### Testing

**Framework**: Flutter Test + Mockito  
**Test Location**: `test/` directory  
**Naming Convention**: `*_test.dart`  

**Run Tests**:

```bash
flutter test
flutter test --coverage
```

#### Entry Point
**Main Entry**: `lib/main.dart` - Initializes app with Riverpod providers, localization, and routing

---

### Backend Microservices

**Location**: `backend/services/`

#### Language & Runtime
**Language**: Python  
**Version**: 3.11  
**Framework**: FastAPI 0.104.1  
**ASGI Server**: Uvicorn 0.24.0  
**Database**: PostgreSQL 13-alpine

#### Common Dependencies (All Services)

**Core**:
- `fastapi==0.104.1` - Web framework
- `uvicorn[standard]==0.24.0` - ASGI server
- `sqlalchemy==2.0.23` - ORM
- `psycopg2-binary==2.9.9` - PostgreSQL adapter

**Authentication & Security**:
- `python-jose[cryptography]==3.3.0` - JWT handling
- `passlib[bcrypt]==1.7.4` - Password hashing
- `pydantic==2.5.0` - Data validation

**Testing & Development**:
- `pytest==7.4.3` - Testing framework
- `pytest-asyncio==0.21.1` - Async test support
- `pytest-cov==4.1.0` - Coverage reporting

#### Services Architecture

**Services Running on Dedicated Ports**:
- **User Management** (8001): Authentication, JWT, user profiles, RBAC
- **Service Catalog** (8002): Service definitions, categories, pricing
- **Work Order Management** (8003): Multi-phase order processing (phases 1-9)
- **Chat System** (8004): Real-time messaging, WebSocket connections
- **AI Chatbot** (8005): OpenAI integration, diagnostic assistance
- **Reporting** (8006): Analytics, KPI generation, report export

#### Build & Installation

```bash
# Build and start all services
cd backend
docker-compose up --build

# Backend services run with hot-reload in development
# Entry command in compose: uvicorn main:app --host 0.0.0.0 --port <PORT> --reload

# Individual service installation (example)
cd services/user_management
pip install -r requirements.txt
uvicorn main:app --reload
```

#### Docker Configuration

**All Services Use Base Image**: `python:3.11-slim`

**Dockerfile Pattern**:
- Install system dependencies (postgresql-client, build-essential)
- Install Python dependencies from `requirements.txt`
- Create non-root user for security
- Expose service-specific port (8001-8006)
- Health check endpoint: `/health`

**Docker Compose**:
- **Path**: `backend/docker-compose.yml`
- **Services**: PostgreSQL, 6 FastAPI services, Nginx gateway
- **Network**: `yaman_network` (internal bridge)
- **Volumes**: PostgreSQL data persistence, service code mounting
- **Environment**: Loaded from `.env` file

#### Configuration

**Environment Variables** (`.env`):
- `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD` - Database config
- `SECRET_KEY`, `ALGORITHM` - JWT configuration
- `ACCESS_TOKEN_EXPIRE_MINUTES` - Token expiration
- `OPENAI_API_KEY` - AI service key
- `BACKEND_CORS_ORIGINS` - CORS whitelist
- `ENVIRONMENT`, `DEBUG` - Runtime modes

#### Testing

**Framework**: Pytest with async support  
**Location**: `backend/services/<service>/tests/`  
**Run Tests**:

```bash
# All services
pytest

# With coverage
pytest --cov=. --cov-report=html

# Specific service
cd services/user_management
pytest
```

#### Entry Points
**Service Startup**: `services/<service>/main.py` - FastAPI app initialization and route registration

---

### Database

**Location**: `database/`

**Configuration**:
- **Engine**: PostgreSQL 13-alpine
- **Port**: 5433 (mapped from 5432)
- **Init Scripts**: `database/init-scripts/` - Auto-executed on container startup
- **Migrations**: Schema version control
- **Backups**: Automated backup and restore scripts in `database/backups/`

---

## API Gateway

**Type**: Nginx  
**Configuration**: `backend/nginx/`  
**Port**: 80 (reverse proxy to backend services)

---

## Setup & Installation

### Prerequisites
- Docker Desktop (Windows/Mac) or Docker + Docker Compose (Linux)
- Flutter SDK (for frontend development)
- Git

### Quick Start

**Windows**:
```bash
cd backend
setup-windows.bat
```

**Linux/macOS**:
```bash
cd backend
./setup-linux.sh
```

### Manual Backend Setup
```bash
cd backend
cp .env.example .env  # Configure environment
docker-compose up --build  # Start all services
```

### Manual Frontend Setup
```bash
cd frontend/yaman_hybrid_flutter_app
flutter pub get
flutter run -d chrome  # or -d android, -d ios
```

---

## Development Workflow

**Phases Implemented** (9/9 ✅):
1. ✅ Customer Reception & Initial Inspection
2. ✅ Sales & Customer Agreement
3. ✅ Work Order Execution
4. ✅ Quality Control & Final Inspection
5. ✅ Vehicle Handover & Delivery
6. ✅ AI Chatbot Support
7. ✅ Internal Communication
8. ✅ Reports & Analytics
9. ✅ RBAC & Permissions System

**Supported Roles**: Admin, Supervisor, Engineer, Sales, Customer

---

## Key Features
- Real-time team chat with file/image sharing
- WebSocket-based notifications
- JWT-based secure authentication
- Multi-language support (Arabic, English)
- Biometric login support
- Comprehensive analytics and reporting
- OpenAI-powered diagnostic assistant
- Cross-platform deployment (mobile, web, desktop)
