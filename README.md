# Sky Guardians Docker Stack

**Purpose:** Production deployment of the Sky Guardians game client (Phase 2: Input & Accessibility Foundation)

## Service

- **sky-guardians**: React/Three.js web app compiled and served via nginx

## What's Inside

- Vite-built React SPA with full input system (KBM, gamepad, touch HOTAS)
- Nginx reverse proxy with gzip compression and SPA routing
- Health checks every 30 seconds
- Resource limits: 0.5 CPU, 256 MB memory max

## Networking

- **Network:** `proxy` (shared with Traefik and other apps)
- **Port (internal):** 80
- **External domain:** `skyguard.vectorhost.net`
- **TLS:** Auto-provisioned via Let's Encrypt DNS-01 (Cloudflare)

## How to Start

```bash
cd /home/msn0624c/docker/apps/stacks/sky-guardians
docker-compose up -d
```

## How to Rebuild Image

```bash
# Full rebuild from source (pulls latest code)
docker-compose build --no-cache sky-guardians

# Then restart
docker-compose up -d
```

## Accessing

- **Desktop:** https://skyguard.vectorhost.net
- **Mobile (on vectorhost.net LAN):** https://skyguard.vectorhost.net (works on mobile data via Traefik public edge)

## Logs

```bash
docker logs sky-guardians -f
```

## Troubleshooting

### Build fails with permission error
- Ensure `/home/msn0624c/docker/projects/sky-guardians` exists and is readable
- Check Dockerfile context path

### Container starts but 404 on routes
- Nginx SPA routing (try_files) should redirect all routes to index.html
- Check `nginx.conf` is mounted correctly: `docker inspect sky-guardians | grep Mounts`

### Traefik can't reach container
- Verify `proxy` network exists: `docker network ls | grep proxy`
- Check container joined proxy: `docker inspect sky-guardians | grep Networks`
- Traefik labels must match: `traefik.docker.network=proxy`

## Notes

- The Dockerfile builds from the monorepo root to resolve dependencies correctly
- Static assets (JS/CSS with hash) are cached for 1 year
- HTML files are not cached (Cache-Control: no-cache)
- All HTTP traffic is redirected to HTTPS by Traefik
- Service Worker disabled in dev mode (localhost security policy)
