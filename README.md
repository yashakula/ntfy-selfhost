# ntfy Self-Hosted Setup

Self-hosted [ntfy](https://ntfy.sh) server with Cloudflare Tunnel for secure, external access.

## Features

- ntfy server for push notifications
- Cloudflare Tunnel integration for secure domain access
- Access control with admin and user accounts
- Docker Compose deployment

## Quick Start

1. Clone the repository:
```bash
git clone git@github.com:yashakula/ntfy-selfhost.git
cd ntfy-selfhost
```

2. Run the setup script:
```bash
./ntfy-cloudflared-setup.sh
```

3. Access your ntfy instance at: **https://ntfy.yashakula.com**

## Configuration

### Access Control

Two user accounts are configured:

- **Admin**: `kngpn` - Full access to all topics
- **User**: `claude-code` - Write-only access to `claude-code` topic

Anonymous access is disabled (`deny-all`).

### Cloudflare Tunnel

The tunnel forwards `https://ntfy.yashakula.com` to `http://ntfy:80` with:
- WebSocket support enabled (for real-time notifications)
- Idle connection timeout: 90 seconds
- Keepalive interval: 45 seconds (configured in ntfy)

## Usage

### Send Notification

```bash
# As admin (can publish to any topic)
curl -u kngpn:PASSWORD \
  https://ntfy.yashakula.com/topic-name \
  -d "Your message"

# With custom title and priority
curl -u kngpn:PASSWORD \
  https://ntfy.yashakula.com/topic-name \
  -H "Title: Alert" \
  -H "Priority: high" \
  -d "Important message"
```

### Subscribe to Notifications

**Web UI**: https://ntfy.yashakula.com

**Mobile App**: Download from [App Store](https://apps.apple.com/us/app/ntfy/id1625396347) or [Play Store](https://play.google.com/store/apps/details?id=io.heckel.ntfy)

**CLI (streaming)**:
```bash
curl -u kngpn:PASSWORD -N https://ntfy.yashakula.com/topic-name/sse
```

## Docker Commands

```bash
# Start services
docker-compose up -d

# View logs
docker-compose logs -f

# Restart services
docker-compose restart

# Stop services
docker-compose down
```

## User Management

```bash
# Add new user
docker exec ntfy ntfy user add USERNAME

# Add admin user
docker exec ntfy ntfy user add --role=admin USERNAME

# Grant topic access
docker exec ntfy ntfy access USERNAME TOPIC PERMISSION

# List all access rules
docker exec ntfy ntfy access
```

## Files

- `docker-compose.yml` - Service definitions
- `ntfy-config/server.yml` - ntfy server configuration
- `ntfy-cloudflared-setup.sh` - Initial setup script
- `.env` - Environment variables (not in git, contains secrets)

## Documentation

- [ntfy Documentation](https://docs.ntfy.sh)
- [Cloudflare Tunnel Docs](https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/)

---

Generated with [Claude Code](https://claude.com/claude-code)
