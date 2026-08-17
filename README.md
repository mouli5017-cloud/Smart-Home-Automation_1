# SmartHomeAutomation

An industrial-grade Smart Home Automation System built with Python, Django, MQTT, WebSocket, and AI-powered analytics. Control and monitor home appliances through a modern web dashboard with real-time sensor data, voice commands, energy monitoring, and intelligent automation.

## Features

| Module | Description |
|---|---|
| **Authentication** | JWT-based login/register, role-based access (admin/user) |
| **Dashboard** | Device status, sensor charts, energy graphs, WebSocket real-time view |
| **Device Management** | CRUD for lights, fans, locks, thermostats, outlets, speakers, curtains |
| **Sensor Monitoring** | Temperature, humidity, gas, motion, light, sound, air quality |
| **Smart Scheduling** | Cron-based and one-time schedules for device automation |
| **Energy Monitoring** | Per-device kWh tracking, cost calculation, usage analytics |
| **Voice Control** | Keyword-based intent detection, parameter extraction by regex |
| **AI Analytics** | Energy prediction (linear regression), anomaly detection, smart insights |
| **Notifications** | In-app alerts with severity levels (info/warning/error/critical) |
| **Activity Logs** | Complete audit trail of all system actions |
| **MQTT Integration** | Real-time device communication via paho-mqtt |
| **WebSocket** | Live push for device status, sensor readings, energy, notifications |
| **API Docs** | OpenAPI 3 / Swagger UI / ReDoc via drf-spectacular |

## Tech Stack

- **Backend**: Python 3.13+, Django 5.1, Django REST Framework 3.15
- **Frontend**: HTML5, CSS3, Bootstrap 5, JavaScript (vanilla), Chart.js
- **Database**: SQLite (dev) / PostgreSQL 16 (prod)
- **IoT Protocol**: MQTT (paho-mqtt), WebSocket (Django Channels)
- **Auth**: JWT (djangorestframework-simplejwt)
- **Async**: Celery + Redis (optional)
- **API Docs**: drf-spectacular (OpenAPI 3, Swagger, ReDoc)
- **Deployment**: Docker, Docker Compose, GitHub Actions CI/CD
- **Hardware**: Raspberry Pi, Arduino, ESP32 (simulator included)

## Architecture

```
┌──────────────────────────────────────────────────────────────────┐
│                Web Dashboard (Bootstrap 5 · Chart.js)              │
│            HTML · CSS · JS · WebSocket Client (live push)          │
└────────────┬─────────────────────────────────┬────────────────────┘
             │ HTTP/HTTPS                       │ WebSocket (channels)
┌────────────▼──────────────────────────────────▼────────────────────┐
│                    ASGI Server (Uvicorn / Daphne)                   │
│         ProtocolTypeRouter ─ HTTP → Django · WS → Consumer          │
└──────────────────────┬─────────────────────────────────────────────┘
                       │
┌──────────────────────▼─────────────────────────────────────────────┐
│                     REST API (Django REST Framework)                 │
│               JWT Auth · Pagination · Filtering · CORS               │
│       drf-spectacular → OpenAPI 3 Schema → Swagger / ReDoc           │
└──────────────────────┬─────────────────────────────────────────────┘
                       │
┌──────────────────────▼─────────────────────────────────────────────┐
│                  Service Layer · Business Logic                      │
│           Repository Pattern · Clean Architecture · SOLID             │
└────┬───────────────────────┬───────────────────────┬────────────────┘
     │                       │                       │
┌────▼──────────┐   ┌───────▼───────────┐   ┌───────▼────────────────┐
│  Domain Models │   │  MQTT (paho-mqtt) │   │  Celery · Redis        │
│  SQLite/PG     │   │  Pub/Sub/Signals  │   │  Async tasks, cache    │
└────────────────┘   └───────┬───────────┘   └────────────────────────┘
                             │ MQTT Protocol
                    ┌────────▼────────────────┐
                    │  IoT Devices / Simulator │
                    │  scripts/simulate_iot.py │
                    └─────────────────────────┘
```

## Project Structure

```
SmartHomeAutomation/
├── app/
│   ├── authentication/   # User registration, login, profile, password reset
│   ├── dashboard/        # Dashboard API, web UI, real-time WebSocket page
│   ├── devices/          # Device/room CRUD, schedules, notifications, energy, voice
│   ├── sensors/          # Sensor reading CRUD, stats, time-range queries
│   ├── mqtt/             # MQTT client, handlers, signals, management command
│   ├── analytics/        # ML predictions, usage patterns, anomaly detection, insights
│   ├── ws/               # WebSocket consumer, routing, broadcast helpers
│   ├── api/              # Pagination, exception handler, envelope response
│   ├── models/           # Domain models (User, Device, Sensor, Schedule, ...)
│   ├── services/         # Cross-cutting business logic
│   ├── voice/            # Voice command intent detection
│   ├── security/         # Auth backends, request logging middleware
│   ├── utils/            # Logger, constants, context processors
│   └── config/           # Django settings, WSGI, ASGI, URLs
├── scripts/
│   └── simulate_iot.py   # IoT device simulator (MQTT publisher)
├── templates/            # Django templates (Bootstrap 5) across all modules
├── static/               # CSS, JS, images (incl. websocket.js client)
├── media/                # User-uploaded content
├── logs/                 # Application logs
├── tests/                # Unit and integration tests
├── docs/                 # Documentation
├── docker/               # Docker entrypoint, mosquitto config
├── .github/workflows/    # GitHub Actions CI/CD pipeline
├── Dockerfile            # Multi-stage Docker build
├── docker-compose.yml    # Full stack: web, db, mqtt, redis, celery
├── pyproject.toml        # Ruff lint config, coverage config
├── manage.py             # Django CLI entry point
├── requirements.txt      # Python dependencies
├── .env.example          # Environment template
└── README.md
```

## Quick Start

### Prerequisites

- Python 3.12+
- Virtual environment (recommended)
- (Optional) Docker & Docker Compose

### Local Development

```bash
# Clone the repository
git clone <repository-url> && cd SmartHomeAutomation

# Create and activate virtual environment
python -m venv venv
# Windows:
venv\Scripts\activate
# Linux/Mac:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Copy environment file
cp .env.example .env

# Run migrations
python manage.py migrate

# Create superuser
python manage.py createsuperuser

# Start development server
python manage.py runserver 0.0.0.0:8000
```

The application will be available at `http://localhost:8000`.

### Docker Deployment

```bash
# Build and start all services
docker compose up -d

# Apply migrations
docker compose exec web python manage.py migrate

# Create superuser
docker compose exec web python manage.py createsuperuser

# Access at http://localhost:8000
```

### Running Tests

```bash
python manage.py test --verbosity=1
# 113 tests pass
```

### IoT Simulator

Simulate MQTT devices for development and demos:

```bash
# Start Mosquitto broker (or use docker-compose)
docker compose up -d mqtt

# Run simulator (5 rooms, 3 devices each, publish every 5s)
python scripts/simulate_iot.py

# Single burst
python scripts/simulate_iot.py --once

# Custom topology
python scripts/simulate_iot.py --rooms 8 --devices 4 --interval 3
```

## API Documentation

Interactive API docs are available when the server is running:

| URL | Description |
|---|---|
| `/api/schema/` | OpenAPI 3 schema (JSON) |
| `/api/docs/` | Swagger UI |
| `/api/redoc/` | ReDoc |

## API Endpoints

### Authentication
| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/v1/auth/token/` | Obtain JWT access + refresh tokens |
| POST | `/api/v1/auth/token/refresh/` | Refresh access token |
| POST | `/api/v1/auth/register/` | Register new user |
| GET/PUT | `/api/v1/auth/profile/` | Get/update profile |
| POST | `/api/v1/auth/change-password/` | Change password (authenticated) |
| POST | `/api/v1/auth/password-reset/` | Request password reset |
| POST | `/api/v1/auth/password-reset/confirm/` | Confirm password reset |
| POST | `/api/v1/auth/logout/` | Logout (blacklist refresh token) |

### Dashboard
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/v1/dashboard/overview/` | Aggregated stats (devices, rooms, sensors, ...) |
| GET | `/realtime/` | WebSocket real-time dashboard page |

### Devices & Rooms
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/v1/devices/` | List/create devices |
| GET/PUT/DELETE | `/api/v1/devices/{id}/` | Retrieve/update/delete device |
| POST | `/api/v1/devices/{id}/control/` | Control device (on/off/toggle) |
| GET/POST | `/api/v1/devices/rooms/` | List/create rooms |
| GET/PUT/DELETE | `/api/v1/devices/rooms/{id}/` | Retrieve/update/delete room |

### Sensors
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/v1/sensors/` | List/create sensor readings |
| GET/PUT/DELETE | `/api/v1/sensors/{id}/` | Retrieve/update/delete |
| GET | `/api/v1/sensors/stats/` | Sensor statistics |
| POST | `/api/v1/sensors/record/` | Record sensor data point |

### Schedules
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/v1/schedules/` | List/create schedules |
| GET/PUT/DELETE | `/api/v1/schedules/{id}/` | Retrieve/update/delete |

### Notifications
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/v1/notifications/` | List/create notifications |
| GET | `/api/v1/notifications/unread-count/` | Unread notification count |
| POST | `/api/v1/notifications/{id}/read/` | Mark single as read |
| POST | `/api/v1/notifications/mark-read/` | Mark batch as read |
| POST | `/api/v1/notifications/mark-all-read/` | Mark all as read |

### Energy
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/v1/energy/` | List/create energy records |
| GET/PUT/DELETE | `/api/v1/energy/{id}/` | Retrieve/update/delete |
| GET | `/api/v1/energy/summary/` | Aggregated totals and averages |
| GET | `/api/v1/energy/daily/` | Daily consumption totals (30-day) |

### MQTT
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/v1/mqtt/status/` | Broker connection status |
| POST | `/api/v1/mqtt/connect/` | Connect to broker |
| POST | `/api/v1/mqtt/disconnect/` | Disconnect from broker |
| POST | `/api/v1/mqtt/publish/` | Publish message to topic |

### Voice
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/api/v1/voice/commands/` | List/create voice commands |
| GET/DELETE | `/api/v1/voice/commands/{id}/` | Retrieve/delete command |
| POST | `/api/v1/voice/process/` | Process voice command text |

### Analytics
| Method | Endpoint | Description |
|---|---|---|
| GET | `/api/v1/analytics/energy-prediction/` | 7-day energy forecast (linear regression) |
| GET | `/api/v1/analytics/usage-patterns/` | Peak hours, top devices, room breakdown |
| GET | `/api/v1/analytics/anomalies/` | Anomaly detection (sensor + energy) |
| GET | `/api/v1/analytics/insights/` | Smart recommendations |
| GET | `/api/v1/analytics/dashboard/` | Combined analytics dashboard |

### Health
| Method | Endpoint | Description |
|---|---|---|
| GET | `/health/` | Service health check |

## WebSocket

The system supports real-time push via WebSocket (Django Channels).

### Connect

```javascript
const ws = new WebSocket('ws://localhost:8000/ws/{namespace}/');
```

Namespaces: `devices`, `sensors`, `energy`, `notifications`, `voice`, `analytics`.

### Authenticate

```json
{"type": "authenticate", "token": "<jwt_access_token>"}
```

### Events

| Type | Payload |
|---|---|
| `device_update` | `{device_id, status, is_online, ...}` |
| `sensor_update` | `{sensor_id, sensor_type, value, unit, room_id}` |
| `energy_update` | `{record_id, device_id, kwh, cost}` |
| `notification_update` | `{notification_id, title, message, notification_type}` |
| `voice_update` | `{command_id, intent, is_successful}` |

A JavaScript client library is available at `static/js/websocket.js`.

## Hardware Setup

### Raspberry Pi

```bash
# Install Mosquitto MQTT broker
sudo apt update && sudo apt install -y mosquitto mosquitto-clients

# Install Python dependencies
pip install paho-mqtt RPi.GPIO

# Run the MQTT bridge
python app/mqtt/bridge.py
```

### ESP32 / Arduino

Flash your device to connect sensors and actuators via MQTT to the topics defined in `app/utils/constants.py`.

## CI/CD

The included GitHub Actions workflow (`.github/workflows/ci.yml`) runs:

1. **Lint** — Ruff, Bandit security scan
2. **Test** — Matrix (Python 3.12, 3.13) with coverage
3. **Docker** — Build and push to GHCR
4. **Deploy** — SSH deployment via appleboy/ssh-action

## License

MIT License — see [LICENSE](LICENSE) for details.
