# Mitmproxy + Spring Boot - Proyecto Ejemplo

Este proyecto es un **ejemplo práctico** de cómo usar [mitmproxy](https://mitmproxy.org/) como proxy inverso para interceptar y modificar respuestas HTTP en tiempo real, sin necesidad de reiniciar servicios.

## Descripción General

El proyecto consta de dos componentes:

1. **Backend Spring Boot**: Un servicio de login muy simple que expone un endpoint `/api/login` que valida credenciales.
2. **Reverse Proxy (mitmweb)**: Un proxy inverso que captura todas las peticiones al backend y puede modificar sus respuestas dinámicamente.

## Estructura del Proyecto

```
.
├── README.md                      # Este archivo
├── start-backend.sh               # Script para iniciar el backend
├── stop-backend.sh                # Script para detener el backend
├── start-mitmweb.sh               # Script para iniciar mitmweb
├── stop-mitmweb.sh                # Script para detener mitmweb
│
├── backend/                       # Backend Spring Boot
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/example/login/
│   │   │   │   ├── LoginApplication.java
│   │   │   │   ├── controller/LoginController.java
│   │   │   │   └── dto/LoginRequest.java
│   │   │   └── resources/application.properties
│   │   └── test/
│   │       ├── java/karate/LoginE2ETest.java
│   │       └── resources/karate/login/login.feature
│   ├── Dockerfile
│   └── pom.xml
│
└── addons/                        # Scripts de mitmproxy
    └── fake_login_response.py      # Addon para interceptar/modificar respuestas
```

## Requisitos Previos

- **Docker**: Para ejecutar el backend en un contenedor
- **mitmproxy**: Instalable con `brew install mitmproxy` (en macOS)
- **curl** o **Postman**: Para hacer peticiones de prueba

## Guía de Uso

### 1. Iniciar el Backend

```bash
./start-backend.sh
```

El backend estará disponible en `http://127.0.0.1:8080` y acepta peticiones POST a `/api/login`.

**Prueba directa sin proxy:**
```bash
curl -i -X POST http://127.0.0.1:8080/api/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin"}'
```

Respuesta esperada: `HTTP/1.1 200 OK` con `{"message":"Login exitoso"}`

### 2. Iniciar mitmweb (sin addon)

```bash
./start-mitmweb.sh
```

El proxy estará disponible en:
- **Proxy**: `http://127.0.0.1:8081`
- **Web UI**: `http://127.0.0.1:8082`

**Prueba a través del proxy:**
```bash
curl -i -X POST http://127.0.0.1:8081/api/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin"}'
```

La respuesta será idéntica a la del backend, ya que el proxy solo reenvía las peticiones.

### 3. Iniciar mitmweb **con addon** para modificar respuestas

```bash
./stop-mitmweb.sh
MITM_ADDON_SCRIPT="$PWD/addons/fake_login_response.py" ./start-mitmweb.sh
```

Ahora el proxy ejecutará el script `fake_login_response.py`, que intercepta todas las peticiones POST a `/api/login` y modifica la respuesta.

**Prueba con el addon:**
```bash
curl -i -X POST http://127.0.0.1:8081/api/login \
  -H "Content-Type: application/json" \
  -d '{"username":"wrong","password":"wrong"}'
```

Respuesta modificada por el addon: `HTTP/1.1 200 OK` con `{"message":"todo locooooo"}` (sin reiniciar el proxy)

## Configuración del Addon

El archivo `addons/fake_login_response.py` es un script Python que se ejecuta en mitmproxy. Puedes modificarlo en cualquier momento y los cambios tendrán efecto **inmediatamente** en las siguientes peticiones.

### Ejemplo: Modificar fake_login_response.py

```python
from mitmproxy import http

def response(flow: http.HTTPFlow) -> None:
    if flow.request.method != "POST":
        return

    if flow.request.path != "/api/login":
        return

    # Modificar la respuesta
    flow.response.status_code = 200
    flow.response.reason = "OK"
    flow.response.headers["Content-Type"] = "application/json"
    flow.response.text = '{"message":"Respuesta modificada"}'
```

**Sin necesidad de reiniciar mitmweb**, la próxima petición usará el nuevo script.

## Ejecutar Pruebas

### Pruebas Karate (Backend)

Requieren que el backend esté corriendo:

```bash
cd backend
BACKEND_URL=http://127.0.0.1:8080 mvn test
```

## Detener Servicios

Para detener el backend:
```bash
./stop-backend.sh
```

Para detener mitmweb:
```bash
./stop-mitmweb.sh
```

## Casos de Uso

Este proyecto es útil para:

- **Testing**: Simular diferentes respuestas del servidor sin modificar el backend.
- **Desarrollo**: Interceptar y modificar respuestas en tiempo real durante el desarrollo.
- **Debugging**: Inspeccionar todas las peticiones y respuestas HTTP.
- **Mocking**: Reemplazar respuestas reales con datos de prueba.
- **Enseñanza**: Entender cómo funcionan los proxies inversos y la interceptación HTTP.

## Variables de Entorno

Puedes personalizar los puertos y el comportamiento del proxy:

```bash
# Cambiar puertos del proxy
MITM_LISTEN_PORT=8083 MITM_WEB_PORT=8084 ./start-mitmweb.sh

# Usar un addon diferente
MITM_ADDON_SCRIPT="$PWD/addons/otro_addon.py" ./start-mitmweb.sh

# Cambiar el host de escucha
MITM_LISTEN_HOST=0.0.0.0 ./start-mitmweb.sh
```

## Documentación

- [Mitmproxy Documentation](https://docs.mitmproxy.org/)
- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [Karate Testing Framework](https://karatelabs.github.io/karate/)

## Licencia

Este proyecto es un ejemplo educativo y puede ser usado libremente.
# mitmproxy-test
