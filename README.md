# ntfy Self-Hosted with Cloudflare Tunnel

Self-hosted ntfy notification server accessible via Cloudflare Tunnel.

## Prerequisites

1. A Cloudflare account with Zero Trust enabled
2. A domain managed by Cloudflare
3. Coolify installed on your VPS

## Setup Instructions

### 1. Create Cloudflare Tunnel

1. Go to [Cloudflare Zero Trust](https://one.dash.cloudflare.com/) > Networks > Tunnels
2. Click "Create a tunnel"
3. Select "Cloudflared" connector and give it a name (e.g., "ntfy-tunnel")
4. Copy the tunnel token (keep this for step 3)
5. Add a public hostname:
   - **Subdomain**: `ntfy` (or your preference)
   - **Domain**: Select your domain
   - **Service**: `http://ntfy:80`
   - **Additional settings**: Enable "WebSocket"
6. Save the tunnel

### 2. Deploy in Coolify

1. In Coolify, create a new project or use existing
2. Add a new resource > "Docker Compose"
3. Connect your Git repository or paste this repository URL
4. Configure the deployment:
   - **Branch**: `main`
   - **Docker Compose Location**: `docker-compose.yml`

### 3. Set Environment Variables

In Coolify, add this environment variable:

```
CLOUDFLARED_TUNNEL_TOKEN=your_tunnel_token_here
```

Replace `your_tunnel_token_here` with the token from Step 1.

### 4. Update Domain Configuration

Before deploying, update `ntfy-config/server.yml` and change:

```yaml
base-url: "https://ntfy.yashakula.com"
```

To your actual domain:

```yaml
base-url: "https://ntfy.yourdomain.com"
```

Commit this change to your repository.

### 5. Deploy

Click "Deploy" in Coolify. Your ntfy server will be accessible at `https://ntfy.yourdomain.com`

## Usage

### Send a Notification

```bash
curl -d "Hello World" https://ntfy.yourdomain.com/mytopic
```

### Subscribe

- **Web**: Visit `https://ntfy.yourdomain.com`
- **Mobile**: Download ntfy app ([iOS](https://apps.apple.com/us/app/ntfy/id1625396347) / [Android](https://play.google.com/store/apps/details?id=io.heckel.ntfy))
- **CLI**: `curl -N https://ntfy.yourdomain.com/mytopic/sse`

## Optional: Add Authentication

To add user authentication, exec into the ntfy container in Coolify:

```bash
# Add a user
ntfy user add myusername

# Add admin user
ntfy user add --role=admin adminuser

# Grant topic access
ntfy access myusername mytopic write
```

Then update `ntfy-config/server.yml` to require auth:

```yaml
auth-default-access: "deny-all"
```

## Troubleshooting

- **Check logs in Coolify** for both ntfy and cloudflared containers
- **Verify tunnel is active** in Cloudflare Zero Trust dashboard
- **Check WebSocket is enabled** in Cloudflare Tunnel public hostname settings
- **Ensure base-url matches your domain** in `ntfy-config/server.yml`

## Documentation

- [ntfy Documentation](https://docs.ntfy.sh)
- [Cloudflare Tunnel Docs](https://developers.cloudflare.com/cloudflare-one/connections/connect-apps/)
- [Coolify Documentation](https://coolify.io/docs)
