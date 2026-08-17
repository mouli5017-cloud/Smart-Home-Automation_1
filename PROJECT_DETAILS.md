# SmartHomeAutomation — Project Details

> A production-grade Smart Home Automation System with Django REST API, MQTT, WebSocket real-time push, AI analytics, voice control, Docker deployment, CI/CD, and an in-browser simulation engine.

---

## 1. Project Overview

**SmartHomeAutomation** is a full-stack IoT platform that provides:

- **REST API** for managing smart home devices, sensors, energy, schedules, notifications, and analytics
- **Real-time WebSocket push** for live device status, sensor readings, energy updates, and notifications
- **MQTT protocol bridge** for physical IoT device communication
- **AI-powered analytics** including energy prediction (linear regression), anomaly detection, and smart insights
- **Voice command processing** with keyword-based intent detection and regex parameter extraction
- **In-browser simulation engine** for development and demos without physical hardware
- **Docker Compose** orchestration for production deployment
- **CI/CD pipeline** via GitHub Actions (lint, test matrix, Docker build & push, SSH deploy)

---

## 2. Architecture

```
                    Web Dashboard (Bootstrap 5, Chart.js)
               HTML / CSS / JS / WebSocket Client / Simulator
                          |                       |
                   HTTP/HTTPS              WebSocket (Channels)
                          |                       |
                    ASGI Server (Uvicorn / Daphne)
              ProtocolTypeRouter -> HTTP -> Django, WS -> Consumer
                          |
                     REST API (Django REST Framework)
              JWT Auth / Pagination / Filtering / CORS / Envelopes
        drf-spectacular -> OpenAPI 3 Schema -> Swagger UI / ReDoc
                          |
                   Service Layer / Business Logic
          DeviceService / SensorService / EnergyService / ...
                          |
            --------------+--------------
            |             |             |
      Domain Models    MQTT (paho)   WebSocket Broadcast
      SQLite/PG        Pub/Sub       app/ws/ -> Channels
                           |
                    IoT Devices / Simulator
                    scripts/simulate_iot.py
```

### Data Flow Patterns

| Flow | Path |
|---|---|
| **REST API** | HTTP -> Django URL -> DRF ViewSet -> Serializer -> Service -> Model -> DB |
| **Web UI** | Browser -> Django View -> Template -> JS Fetch -> DRF -> DOM update |
| **WebSocket** | JS client -> ws://host/ws/{namespace}/ -> Consumer -> group_send -> all clients |
| **MQTT to DB** | Physical device -> MQTT broker -> paho client -> handlers -> DB -> WS broadcast |
| **Voice Command** | POST /voice/process/ -> VoiceCommandService -> intent detection -> device action |
| **Simulator** | SimulatorEngine (JS) -> CustomEvent sim-event -> Live Feed + widgets |

---

## 3. Features

| Module | Description |
|---|---|
| **Authentication** | JWT-based login/register, email auth, role-based access (admin/user) |
| **Dashboard** | Aggregated stats, animated counters, energy chart, live event feed |
| **Device Management** | CRUD for lights, fans, locks, thermostats, outlets, speakers, curtains |
| **Room Management** | CRUD for rooms with floor and zone metadata |
| **Sensor Monitoring** | Temperature, humidity, gas, motion, light, sound, air quality |
| **Smart Scheduling** | Cron-based recurring and one-time schedules with device actions |
| **Energy Monitoring** | Per-device kWh tracking, cost calculation, daily/hourly summaries |
| **Voice Control** | Keyword-based intent detection, regex parameter extraction |
| **AI Analytics** | Energy prediction (linear regression), anomaly detection, smart insights |
| **Notifications** | Severity levels (info/warning/error/critical), mark-read, unread badge |
| **Activity Logs** | Audit trail: who did what, when, to which entity |
| **MQTT Integration** | paho-mqtt client, device status/sensor/heartbeat handlers |
| **WebSocket Push** | Django Channels consumer, namespace routing, broadcast helpers |
| **In-Browser Simulator** | JS engine generating fake device/sensor/energy/voice events |
| **API Documentation** | OpenAPI 3 via drf-spectacular, Swagger UI, ReDoc |
| **IoT Firmware Simulator** | CLI Python script simulating MQTT devices |
| **UI Animations** | glow-pulse, breathe, fade-in-up, shimmer skeleton, ambient dots |
| **Dark Theme** | Bootstrap 5 dark theme across all pages |
| **Docker Deployment** | Multi-stage Docker, Docker Compose |
| **CI/CD Pipeline** | GitHub Actions: lint -> test matrix -> Docker -> SSH deploy |

---

## 4. Tech Stack

### Backend

| Technology | Version | Purpose |
|---|---|---|
| Python | 3.14 | Runtime |
| Django | 5.1 | Web framework |
| Django REST Framework | 3.15 | REST API |
| DRF SimpleJWT | 5.3 | JWT authentication |
| Django Channels | 4.2 | WebSocket support |
| channels-redis | 4.2 | Redis channel layer |
| Daphne | 4.1 | ASGI server |
| paho-mqtt | 2.1 | MQTT client |
| drf-spectacular | 0.30 | OpenAPI 3 schema |
| django-cors-headers | 4.3 | CORS |
| django-filter | 24.1 | Query filtering |
| python-dotenv | 1.0 | Environment variables |
| psycopg2-binary | 2.9 | PostgreSQL adapter |

### Frontend

| Technology | Purpose |
|---|---|
| Bootstrap 5.3 | UI framework (dark theme) |
| Bootstrap Icons | Icon library |
| Chart.js 4.4 | Charts and graphs |
| Vanilla JS | Dynamic behavior |
| WebSocket API | Real-time communication |

### DevOps

| Technology | Purpose |
|---|---|
| Docker / Docker Compose | Container orchestration |
| GitHub Actions | CI/CD pipeline |
| Mosquitto | MQTT broker |

---

## 5. Project Structure

```
SmartHomeAutomation/
|
+-- app/                              # Django project package
|   +-- config/                       # Project configuration
|   |   +-- settings.py              # Django settings (482 lines)
|   |   +-- urls.py                  # Root URL configuration (74 lines)
|   |   +-- wsgi.py / asgi.py        # WSGI / ASGI entry points
|   |
|   +-- authentication/              # User auth module (11 tests)
|   |   +-- views.py                 # LoginView, RegisterView, ProfileView
|   |   +-- serializers.py           # Login, Register, Profile serializers
|   |   +-- services.py              # AuthService
|   |   +-- urls.py                  # Auth API routes
|   |
|   +-- dashboard/                   # Dashboard module (5 tests)
|   |   +-- views.py                 # DashboardView, web views
|   |   +-- serializers.py           # DashboardSerializer
|   |   +-- services.py              # DashboardService
|   |   +-- urls.py                  # Dashboard routes
|   |
|   +-- devices/                     # Devices core module (18 tests)
|   |   +-- views.py                 # DeviceViewSet, energy/schedule/notification/voice web views
|   |   +-- serializers.py           # DeviceSerializer
|   |   +-- services.py              # DeviceService
|   |   +-- energy_services.py       # EnergyService
|   |   +-- schedule_services.py     # ScheduleService
|   |   +-- notification_services.py # NotificationService
|   |   +-- voice_services.py        # VoiceCommandService
|   |   +-- energy_urls.py           # Energy API routes
|   |   +-- schedule_urls.py         # Schedule API routes
|   |   +-- notification_urls.py     # Notification API routes
|   |   +-- voice_urls.py            # Voice API routes
|   |   +-- urls.py                  # Device API routes
|   |
|   +-- sensors/                     # Sensor module (13 tests)
|   |   +-- views.py                 # SensorViewSet, SensorDataViewSet
|   |   +-- serializers.py           # Sensor serializers
|   |   +-- services.py              # SensorService
|   |   +-- models.py                # Sensor model
|   |   +-- urls.py                  # Sensor API routes
|   |
|   +-- mqtt/                        # MQTT module (15 tests)
|   |   +-- client.py                # MqttClient (paho-mqtt singleton)
|   |   +-- handlers.py              # Device status, sensor, heartbeat handlers
|   |   +-- signals.py               # Signal -> WebSocket broadcast
|   |   +-- services.py              # MqttService
|   |   +-- serializers.py           # MQTT serializers
|   |   +-- views.py                 # MQTT API views
|   |   +-- urls.py                  # MQTT API routes
|   |   +-- management/commands/
|   |       +-- mqtt_start.py        # Management command to start MQTT client
|   |
|   +-- analytics/                   # AI Analytics module (13 tests)
|   |   +-- views.py                 # Prediction, Patterns, Anomalies, Insights views
|   |   +-- services.py              # AnalyticsService (regression, anomalies)
|   |   +-- serializers.py           # Analytics serializers
|   |   +-- urls.py                  # Analytics API routes
|   |
|   +-- voice/                       # Voice module (8 tests)
|   |   +-- views.py                 # Voice API views
|   |   +-- urls.py                  # Voice API routes
|   |
|   +-- ws/                          # WebSocket module
|   |   +-- consumers.py             # SmartHomeConsumer (JWT auth, groups)
|   |   +-- routing.py               # WebSocket URL routing
|   |   +-- broadcast.py             # Broadcast helper functions
|   |
|   +-- models/                      # Domain models
|   |   +-- base.py                  # BaseModel (UUID pk, soft-delete, timestamps)
|   |   +-- user.py                  # User (email auth, roles)
|   |   +-- room.py                  # Room (name, floor, zone)
|   |   +-- device.py                # Device (type, status, MQTT topic)
|   |   +-- schedule.py              # Schedule (cron, one-time)
|   |   +-- notification.py          # Notification (severity, read tracking)
|   |   +-- energy.py                # EnergyConsumption (kWh, cost)
|   |   +-- activity.py              # ActivityLog (audit trail)
|   |   +-- voice_command.py         # VoiceCommand (intent, parameters)
|   |
|   +-- security/                    # Security module
|   |   +-- backends.py              # Email-based auth backend
|   |   +-- middleware.py            # RequestLogMiddleware
|   |
|   +-- api/                         # API utilities
|   |   +-- renderers.py             # Custom JSON renderer
|   |   +-- pagination.py            # StandardPagination
|   |
|   +-- utils/                       # Shared utilities
|       +-- constants.py             # Enums (DeviceType, DeviceStatus, UserRole)
|       +-- context_processors.py    # Site settings template context
|       +-- logger.py                # Logging factory
|       +-- permissions.py           # Custom permissions
|       +-- validators.py            # Field validators
|
+-- templates/                       # Django templates (Bootstrap 5 dark theme)
|   +-- base.html                    # Base template (navbar, footer, ambient bg)
|   +-- auth/login.html              # Login page (AJAX, JWT storage)
|   +-- auth/register.html           # Register page (AJAX, validation)
|   +-- dashboard/home.html          # Dashboard (stats, charts, live feed)
|   +-- dashboard/realtime.html      # Real-time WebSocket dashboard
|   +-- devices/list.html            # Device list (cards, toggle buttons)
|   +-- devices/detail.html          # Device detail (info, control, sensor readings)
|   +-- devices/schedule_list.html   # Schedule list (table, badges)
|   +-- devices/energy_dashboard.html # Energy dashboard (stats, chart, table)
|   +-- sensors/list.html            # Sensor readings (filter, table, battery bar)
|   +-- analytics/dashboard.html     # Analytics (4 charts, anomalies, insights)
|   +-- notifications/list.html      # Notification list (severity icons)
|
+-- static/                          # Static files
|   +-- css/animations.css           # 248 lines of animation classes
|   +-- js/main.js                   # Core JS (400+ lines)
|   +-- js/websocket.js              # WebSocket client library
|   +-- js/simulator.js              # SimulatorEngine class
|
+-- scripts/
|   +-- simulate_iot.py              # CLI MQTT IoT simulator
|
+-- docker/
|   +-- entrypoint.sh                # Production container entry point
|   +-- mosquitto.conf               # Mosquitto MQTT broker config
|
+-- .github/workflows/ci.yml         # GitHub Actions CI/CD pipeline
+-- Dockerfile                       # Multi-stage Docker build
+-- docker-compose.yml               # Full stack orchestration
+-- requirements.txt                 # Python dependencies
+-- pyproject.toml                   # Ruff lint, coverage config
+-- .env.example                     # Environment template
+-- manage.py                        # Django CLI entry point
+-- start.bat                        # Windows one-click launcher

---

## 6. Domain Models

All models inherit from `BaseModel` which provides:
- `id`: `CharField(32)` — UUID hex primary key (auto-generated)
- `is_active`: `BooleanField` — soft-delete flag
- `created_at` / `updated_at`: auto timestamps
- `soft_delete()` method

### User (`app/models/user.py`)
| Field | Type | Description |
|---|---|---|
| `email` | `EmailField(unique)` | Login identifier |
| `full_name` | `CharField(255)` | Display name |
| `phone` | `CharField(20)` | Contact phone |
| `role` | `CharField(20)` | `admin` or `user` |
| `is_verified` | `BooleanField` | Email verified |
| `last_login_ip` | `GenericIPAddressField` | Last login IP |

### Room (`app/models/room.py`)
| Field | Type | Description |
|---|---|---|
| `name` | `CharField(100)` | Room name |
| `description` | `TextField` | Optional description |
| `floor` | `IntegerField(null)` | Floor number |
| `zone` | `CharField(50)` | Zone label |

### Device (`app/models/device.py`)
| Field | Type | Description |
|---|---|---|
| `name` | `CharField(200)` | Device name |
| `description` | `TextField` | Optional |
| `device_type` | `CharField(50)` | light, fan, ac, lock, thermostat, outlet, speaker, curtain |
| `room` | `ForeignKey(Room)` | Location |
| `status` | `CharField(20)` | on, off, standby, error |
| `is_online` | `BooleanField` | MQTT connected |
| `mqtt_topic` | `CharField(255)` | MQTT command topic |
| `firmware_version` | `CharField(50)` | Firmware version |
| `power_rating_watts` | `IntegerField` | Power rating |
| `metadata` | `JSONField` | Arbitrary data |
| `last_seen_at` | `DateTimeField(null)` | Last heartbeat |

### Sensor (`app/sensors/models.py`)
| Field | Type | Description |
|---|---|---|
| `device` | `ForeignKey(Device, null)` | Associated device |
| `room` | `ForeignKey(Room, null)` | Location |
| `sensor_type` | `CharField(50)` | temperature, humidity, gas, motion, light_level, smoke, pressure, sound, air_quality |
| `value` | `FloatField` | Reading value |
| `unit` | `CharField(20)` | Unit |
| `recorded_at` | `DateTimeField` | When taken |
| `is_anomaly` | `BooleanField` | Flagged anomaly |

### Schedule (`app/models/schedule.py`)
| Field | Type | Description |
|---|---|---|
| `name` | `CharField(200)` | Schedule name |
| `device` | `ForeignKey(Device)` | Target device |
| `action` | `CharField(20)` | on, off, toggle, set_value |
| `value` | `CharField(50, null)` | Value for set_value action |
| `cron_expression` | `CharField(100)` | Cron expression (recurring) |
| `scheduled_at` | `DateTimeField(null)` | One-time datetime |
| `is_recurring` | `BooleanField` | Recurring or one-time |
| `is_active` | `BooleanField` | Enabled/disabled |
| `last_run_at` | `DateTimeField(null)` | Last execution time |

### Notification (`app/models/notification.py`)
| Field | Type | Description |
|---|---|---|
| `user` | `ForeignKey(User)` | Recipient |
| `title` | `CharField(200)` | Title |
| `message` | `TextField` | Body |
| `severity` | `CharField(20)` | info, warning, error, critical |
| `notification_type` | `CharField(50)` | alert, system, security |
| `is_read` | `BooleanField` | Read status |
| `related_entity_type` / `related_entity_id` | CharField | Polymorphic relation |

### EnergyConsumption (`app/models/energy.py`)
| Field | Type | Description |
|---|---|---|
| `device` | `ForeignKey(Device)` | Associated device |
| `power_consumed_kwh` | `FloatField` | kWh consumed |
| `duration_minutes` | `IntegerField` | Duration |
| `cost` | `DecimalField` | Calculated cost |
| `currency` | `CharField(3)` | Currency code |
| `recorded_at` | `DateTimeField` | When recorded |

### ActivityLog (`app/models/activity.py`)
| Field | Type | Description |
|---|---|---|
| `user` | `ForeignKey(User, null)` | Actor |
| `action` | `CharField(50)` | Action name |
| `entity_type` / `entity_id` | CharField | Affected entity |
| `details` | `JSONField` | Extra context |

### VoiceCommand (`app/models/voice_command.py`)
| Field | Type | Description |
|---|---|---|
| `user` | `ForeignKey(User)` | Speaker |
| `command_text` | `TextField` | Raw text |
| `intent` | `CharField(50)` | Detected intent |
| `parameters` | `JSONField` | Extracted params |
| `confidence` | `FloatField` | Confidence score |
| `is_successful` | `BooleanField` | Execution result |
| `error_message` | `TextField` | Error details |

---

## 7. API Endpoints

### Authentication (`/api/v1/auth/`)
| Method | Endpoint | Description |
|---|---|---|
| POST | `/login/` | Login (returns JWT tokens) |
| POST | `/register/` | Register new user |
| POST | `/token/` | Obtain JWT pair |
| POST | `/token/refresh/` | Refresh access token |
| GET/PUT | `/profile/` | Get/update profile |
| POST | `/change-password/` | Change password |
| POST | `/password-reset/` | Request reset |
| POST | `/password-reset/confirm/` | Confirm reset |
| POST | `/logout/` | Logout (blacklist token) |

### Dashboard (`/api/v1/dashboard/`)
| Method | Endpoint | Description |
|---|---|---|
| GET | `/overview/` | Aggregated stats |

### Devices (`/api/v1/devices/`)
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/` | List/create devices |
| GET/PUT/DELETE | `/{id}/` | Retrieve/update/delete |
| POST | `/{id}/control/` | Control device |
| GET/POST | `/rooms/` | List/create rooms |
| GET/PUT/DELETE | `/rooms/{id}/` | Retrieve/update/delete room |

### Sensors (`/api/v1/sensors/`)
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/` | List/create sensor readings |
| GET/PUT/DELETE | `/{id}/` | Retrieve/update/delete |
| GET | `/stats/` | Sensor statistics |
| POST | `/record/` | Record sensor data |

### Schedules (`/api/v1/schedules/`)
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/` | List/create schedules |
| GET/PUT/DELETE | `/{id}/` | Retrieve/update/delete |

### Notifications (`/api/v1/notifications/`)
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/` | List/create |
| GET | `/unread-count/` | Unread count |
| POST | `/mark-read/` | Mark batch as read |

### Energy (`/api/v1/energy/`)
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/` | List/create |
| GET/PUT/DELETE | `/{id}/` | Retrieve/update/delete |
| GET | `/summary/` | Aggregated totals |
| GET | `/daily/` | Daily totals (30-day) |

### MQTT (`/api/v1/mqtt/`)
| Method | Endpoint | Description |
|---|---|---|
| GET | `/status/` | Connection status |
| POST | `/connect/` | Connect to broker |
| POST | `/disconnect/` | Disconnect |
| POST | `/publish/` | Publish message |

### Voice (`/api/v1/voice/`)
| Method | Endpoint | Description |
|---|---|---|
| GET/POST | `/` | List/create commands |
| GET/DELETE | `/{id}/` | Retrieve/delete |
| POST | `/process/` | Process voice text |

### Analytics (`/api/v1/analytics/`)
| Method | Endpoint | Description |
|---|---|---|
| GET | `/prediction/` | 7-day energy forecast |
| GET | `/patterns/` | Peak hours, top devices, room breakdown |
| GET | `/anomalies/` | Anomaly detection |
| GET | `/insights/` | Smart recommendations |

### Misc
| Method | Endpoint | Description |
|---|---|---|
| GET | `/health/` | Service health check |
| GET | `/api/schema/` | OpenAPI 3 schema (JSON) |
| GET | `/api/docs/` | Swagger UI |
| GET | `/api/redoc/` | ReDoc |

---

## 8. Web Pages

| URL | Template | Description |
|---|---|---|
| `/` | `dashboard/home.html` | Dashboard with animated counters, energy chart, live event feed |
| `/login/` | `auth/login.html` | Login form with AJAX JWT auth |
| `/register/` | `auth/register.html` | Registration form with validation |
| `/devices/` | `devices/list.html` | Device card grid with inline toggle |
| `/devices/web/<pk>/` | `devices/detail.html` | Device info + control + sensor readings |
| `/schedules/web/` | `devices/schedule_list.html` | Schedule table with badges |
| `/api/v1/sensors/web/` | `sensors/list.html` | Sensor readings with filter panel |
| `/api/v1/energy/web/` | `devices/energy_dashboard.html` | Energy stats, chart, daily table |
| `/api/v1/analytics/web/` | `analytics/dashboard.html` | 4 charts, anomalies, insights list |
| `/notifications/web/` | `notifications/list.html` | Notifications with mark-read |
| `/realtime/` | `dashboard/realtime.html` | Live WebSocket dashboard |

---

## 9. WebSocket Events

Connect to `ws://host:8000/ws/{namespace}/` where namespace: `devices`, `sensors`, `energy`, `notifications`, `voice`, `analytics`.

Authenticate: `{"type": "authenticate", "token": "<jwt>"}`

| Event Type | Payload |
|---|---|
| `device_update` | `{device_id, status, is_online, room_id}` |
| `sensor_update` | `{sensor_id, sensor_type, value, unit, room_id}` |
| `energy_update` | `{record_id, device_id, kwh, cost}` |
| `notification_update` | `{notification_id, title, message, severity}` |
| `voice_result` | `{command_id, intent, is_successful}` |

JS client library at `static/js/websocket.js`.

---

## 10. Background Simulator

In-browser (`static/js/simulator.js`) — `SimulatorEngine` class generates events every ~3.5s:

- **6 rooms**: Living Room, Kitchen, Master Bedroom, Bathroom, Garage, Garden
- **6 device types**: light, fan, ac, lock, thermostat, speaker
- Generates: device toggles, sensor readings, energy records, notifications, voice commands
- Fires `sim-event` CustomEvent consumed by the dashboard live feed

CLI MQTT simulator at `scripts/simulate_iot.py`:
```bash
python scripts/simulate_iot.py --rooms 5 --devices 3 --interval 5
python scripts/simulate_iot.py --once
```

---

## 11. MQTT Integration

- Client: `app/mqtt/client.py` — singleton pattern via paho-mqtt
- Start: `python manage.py mqtt_start`
- Topics: `smarthome/+/+/status`, `smarthome/+/+/data`, `smarthome/+/heartbeat`
- Handlers: device status, sensor data, heartbeat processing
- Signals: MQTT events broadcast via WebSocket
- Docker Mosquitto at `docker/mosquitto.conf`

---

## 12. AI Analytics

### Energy Prediction
- Linear regression on 7+ days of historical data
- Predicts next 24h consumption
- Returns trend direction and confidence level

### Usage Patterns
- Peak hours (hourly consumption aggregation)
- Top devices by consumption
- Room breakdown (doughnut chart)

### Anomaly Detection
- Sensor threshold breaches (temp > 50C, humidity > 90%, gas > 800ppm, etc.)
- Energy spikes (> 3 std deviations from mean)

### Smart Insights
- Pattern-based recommendations
- Conservation suggestions
- Anomaly alerts

---

## 13. Voice Control

Intent detection via keyword matching:

| Intent | Keywords | Parameters |
|---|---|---|
| `turn_on_light` | turn on, switch on | room, device |
| `turn_off_light` | turn off, switch off | room, device |
| `set_temperature` | set temperature, set temp | value (deg C) |
| `lock_door` | lock | room |
| `unlock_door` | unlock | room |
| `unknown` | (fallback) | — |

Parameter extraction via regex patterns.

---

## 14. Setup & Installation

### Local Development
```bash
git clone <repo> && cd SmartHomeAutomation
python -m venv venv
venv\Scripts\activate    # Windows
source venv/bin/activate  # Linux
pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver 0.0.0.0:8000
```

Open http://localhost:8000

### One-Click Windows
```
start.bat
```

---

## 15. Docker Deployment

```bash
docker compose up -d
docker compose exec web python manage.py migrate
docker compose exec web python manage.py createsuperuser
```

Services: web (Django), db (PostgreSQL 16), mqtt (Mosquitto), redis, celery_worker, celery_beat.

---

## 16. CI/CD Pipeline

GitHub Actions (`.github/workflows/ci.yml`):
1. **Lint** — Ruff + Bandit
2. **Test** — Matrix (Python 3.12, 3.13) with coverage
3. **Docker** — Build + push to GHCR
4. **Deploy** — SSH deploy (tagged releases)

---

## 17. Testing

| Module | Count |
|---|---|
| Authentication | 11 |
| Dashboard | 5 |
| Devices | 18 |
| Sensors | 13 |
| MQTT | 15 |
| Analytics | 13 |
| Voice | 8 |
| Schedules | 10 |
| Notifications | 9 |
| Energy | 11 |
| **Total** | **113** |

```bash
python manage.py test
```

---

## 18. Configuration Reference

| Setting | Default | Description |
|---|---|---|
| `DATABASES` | SQLite | PostgreSQL via DB_* env vars |
| `REST_FRAMEWORK` | JWT auth | SimpleJWT, pagination, JSON renderer |
| `CHANNEL_LAYERS` | In-memory | Redis channel layer |
| `SIMPLE_JWT` | 5min access, 1d refresh | Token lifetimes |
| `CORS_ALLOWED_ORIGINS` | localhost | CORS whitelist |

### Environment Variables
```
DJANGO_SECRET_KEY, DJANGO_DEBUG, DJANGO_ALLOWED_HOSTS
DB_NAME, DB_USER, DB_PASSWORD, DB_HOST, DB_PORT
REDIS_HOST, REDIS_PORT
MQTT_BROKER_HOST, MQTT_BROKER_PORT
CORS_ALLOWED_ORIGINS
```

---

## 19. API Response Format

### Success
```json
{"success": true, "data": {...}, "error": null}
```

### Error
```json
{"success": false, "data": null, "error": {"code": "...", "message": "...", "details": {...}}}
```

### Paginated List
```json
{"success": true, "data": {"count": 42, "page": 1, "page_size": 20, "total_pages": 3, "next": "...", "previous": null, "results": [...]}, "error": null}
```

---

## 20. License

MIT
```
