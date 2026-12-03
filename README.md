# DDNet server — ARM64 (Ampere / Oracle Cloud A1)

Native **linux/arm64** DDNet server image. The popular `ich777/ddnetserver` image is **amd64-only**, which causes `exec format error` on ARM hosts or slow QEMU emulation.

This repo builds [DDNet](https://github.com/ddnet/ddnet) from source in Docker and publishes to GHCR.

## Image

| Tag | Description |
| --- | --- |
| `ghcr.io/adenmgb/ddnetarm:latest` | Latest ARM64 server build |
| `ghcr.io/adenmgb/ddnetarm:arm64` | Same, explicit architecture tag |

## Migrating from `ich777/ddnetserver`

```bash
docker compose down
docker rmi ich777/ddnetserver:latest  # if present
docker ps -a   # confirm ddnet-server is gone
```

## Run on your ARM64 host

1. **Config** — create `serverfiles/autoexec.cfg` (copy from the example) and set ownership for UID 1000:

   ```bash
   git clone https://github.com/AdenMGB/ddnetarm.git
   cd ddnetarm
   cp serverfiles/autoexec.cfg.example serverfiles/autoexec.cfg
   # edit passwords and sv_name
   mkdir -p serverfiles/maps
   chown -R 1000:1000 serverfiles   # Linux only
   ```

2. **Pull image** — public package, or log in to GHCR if private:

   ```bash
   echo "$GHCR_TOKEN" | docker login ghcr.io -u AdenMGB --password-stdin
   ```

3. **Start**:

   ```bash
   docker compose up -d
   docker logs -f ddnet-server
   ```

   Expect `running on 0.0.0.0:8303` with **no** platform mismatch warning.

## Build locally (no GHCR)

```bash
docker compose -f docker-compose.build.yml up -d --build
```

First build compiles DDNet on your Ampere CPU (several minutes in CI; ~2–5 min on a strong Ampere core). DDNet requires **Rust** and **libpng** even for server-only builds.

## CI

[`.github/workflows/build-arm64.yml`](.github/workflows/build-arm64.yml) runs on `ubuntu-24.04-arm`, pushes to `ghcr.io/adenmgb/ddnetarm`.

After the first successful run, set the package to **Public** under **GitHub → Packages** if you want unauthenticated `docker pull`.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `exec format error` | You pulled an amd64 image; use this repo’s image or `docker compose.build.yml` |
| Permission errors on config | `chown -R 1000:1000 serverfiles` |
| Custom maps | Drop `.map` files in `serverfiles/maps/` |