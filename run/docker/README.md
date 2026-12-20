# Docker (`docker run`)

← [Back to run/README](../README.md) · [Compose](../docker-compose/README.md).

Run the published image without Compose. Examples use **[pgwd](https://github.com/hrodrig/pgwd) v1.3.0** on GHCR (**distroless**; no shell in the container): Postgres monitoring, optional Slack/Loki, and (when configured) SQLite history, HTTP **`/metrics`**, hysteresis — see **upstream** docs. Configure with **environment variables** (or a **mounted config file** and **`PGWD_CONFIG`**).

```bash
docker run -d \
  --name pgwd \
  -e PGWD_DB_URL='postgres://user:pass@host:5432/dbname?sslmode=disable' \
  -e PGWD_INTERVAL=60 \
  ghcr.io/hrodrig/pgwd:v1.3.0
```

Replace **`PGWD_DB_URL`** with a real URL. Optional: **`PGWD_CLIENT`**, **`PGWD_DRY_RUN=true`** for a safe first run, **`PGWD_NOTIFICATIONS_SLACK_WEBHOOK`**, **`PGWD_NOTIFICATIONS_LOKI_URL`**, etc. — see the upstream **[README](https://github.com/hrodrig/pgwd/blob/main/README.md)**.

Use an image tag that exists on GHCR ([releases](https://github.com/hrodrig/pgwd/releases)); match **`PGWD_VERSION`** in **[`run/common/.env.example`](../common/.env.example)**.

The default **`docker run`** examples above do not publish HTTP. If you add **`-e PGWD_HTTP_LISTEN`** / **`-p`**, patch the Linux host kernel for **[CVE-2026-98432](https://nvd.nist.gov/vuln/detail/CVE-2026-98432)** ([README notes](../../README.md#linux-kernel-and-mptcp-cve-2026-98432)).

**Check:** `docker logs pgwd` (or `docker logs -f pgwd`) — look for lines with **`total=`** / **`active=`** / **`max_connections=`** when the DB is reachable.

**Remove:**

```bash
docker stop pgwd && docker rm pgwd
```

**Compose vs `docker run`:** different layouts may apply for other releases. For Compose with **[`run/common/.env.example`](../common/.env.example)**, use **[`run/docker-compose/minimal`](../docker-compose/minimal/README.md)**. This **`docker run`** section tracks **v1.3.0** as the default documented tag; pin another **`PGWD_VERSION`** if needed.

For **Compose-based** setups, use **[`run/docker-compose/README.md`](../docker-compose/README.md)**.

### One-shot container (no daemon)

For a **single run** then exit (e.g. from **cron** on the host), use **`--rm`** and **`PGWD_INTERVAL=0`**.

```bash
docker run --rm \
  -e PGWD_INTERVAL=0 \
  -e PGWD_DB_URL='postgres://user:pass@host:5432/dbname?sslmode=disable' \
  ghcr.io/hrodrig/pgwd:v1.3.0
```

Add notifier env vars as needed. Same **cron / one-shot** ideas as **[standalone](../standalone/README.md#cron--one-shot-no-daemon)**.

---

**[↑ Back to run/README](../README.md)**
