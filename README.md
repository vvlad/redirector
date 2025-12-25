# Redirector

A lightweight Sinatra-based HTTP redirect service that transforms host headers and performs 301 redirects. This service is particularly useful for handling OAuth callbacks and redirecting traffic from one domain pattern to another.

## Overview

This application intercepts HTTP requests and performs pattern-based host header transformations, then redirects the client to the new URL with a 301 (Moved Permanently) status code. It's designed to work seamlessly with reverse proxies like Traefik.

## Requirements

- Ruby 3.2+ (if running locally)
- Docker (for containerized deployment)

## Configuration

The application is configured via environment variables:

### Required Environment Variables

- `HOST_HEADER_TRANSFORM`: The transformation pattern in the format `s/old_host/new_host/`
  - `old_host`: The domain pattern to match and replace
  - `new_host`: The replacement domain pattern

### Example

```bash
HOST_HEADER_TRANSFORM=s/.test.verestiuc.com/.test/
```

This configuration will transform:

- `auth.test.verestiuc.com` → `auth.test`
- `api.test.verestiuc.com` → `api.test`

## Installation

### Using Docker Compose (Recommended)

1. Clone the repository:

```bash
git clone <repository-url>
cd redirector
```

2. Update the `docker-compose.yml` with your configuration:

```yaml
environment:
  - RACK_ENV=production
  - HOST_HEADER_TRANSFORM=s/old-domain.com/new-domain.com/
```

3. Start the service:

```bash
docker-compose up -d
```

### Using Docker

Build and run the container:

```bash
docker build -t redirector .
docker run -d \
  -p 3000:3000 \
  -e HOST_HEADER_TRANSFORM=s/.old.domain.com/.new.domain.com/ \
  redirector
```

### Local Development

1. Install dependencies:

```bash
bundle install
```

2. Set the environment variable:

```bash
export HOST_HEADER_TRANSFORM=s/.old.domain.com/.new.domain.com/
```

3. Run the application:

```bash
bundle exec puma -p 3000
```

## Usage

Once running, the service will:

1. Accept incoming HTTP requests on port 3000
2. Check if the request's host header matches the pattern defined in `HOST_HEADER_TRANSFORM`
3. Transform the host according to the pattern
4. Redirect to the new URL with a 301 status code
5. Preserve the original path and query parameters

### Example Flow

**Configuration:**

```
HOST_HEADER_TRANSFORM=s/.staging.example.com/.local/
```

**Incoming Request:**

```
GET http://auth.staging.example.com/callback?code=abc123
```

**Redirect Response:**

```
HTTP/1.1 301 Moved Permanently
Location: http://auth.local/callback?code=abc123
```

## Integration with Traefik

The `docker-compose.yml` includes example Traefik labels for automatic service discovery:

```yaml
labels:
  traefik.enable: "true"
  traefik.http.routers.projects.rule: "HostRegexp(`.+.test.verestiuc.com`)"
  traefik.http.routers.projects.entrypoints: https,http
  traefik.http.routers.projects.tls.certresolver: letsencrypt
  traefik.http.services.projects.loadbalancer.server.port: "3000"
```

Adjust these labels according to your Traefik configuration.

## Error Handling

- **Invalid Configuration**: If `HOST_HEADER_TRANSFORM` is not in the correct format, the application will exit with an error message after a 10-second delay.
- **Host Mismatch**: If the incoming request's host doesn't match the old host pattern, the service returns a 404 Not Found response.

## Development

The project structure:

```
.
├── app.rb              # Main application logic
├── config.ru           # Rack configuration
├── Gemfile             # Ruby dependencies
├── Dockerfile          # Docker image definition
├── docker-compose.yml  # Docker Compose configuration
└── README.md           # This file
```

### Dependencies

- **sinatra**: Web application framework
- **puma**: High-performance web server

## Security Notes

- The application disables Rack protection middleware in production mode for maximum compatibility with reverse proxies
- Always use HTTPS in production environments
- Configure your reverse proxy (e.g., Traefik) to handle SSL/TLS termination
