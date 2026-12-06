# King County Parcel Map

Static Leaflet app (no build, no backend) that queries King County's public ArcGIS
`KingCo_PropertyInfo` MapServer live from the browser (CORS is open).

Run: `python3 -m http.server 8765` then open http://localhost:8765/

- Layer 2 (Parcels): address, PIN, lot size, appraised land/improvement value, zoning, use.
- Layer 3 (Sales, last 3 yrs): price, buyer, seller.
- Owner of record is not in the map service; the panel links to the Assessor's eReal Property page.

## Deploying

Same pattern as the `911-map` project: Docker Compose behind the shared Traefik
reverse proxy on the VPS, deployed by pushing to a `deploy` git remote.

- `Dockerfile` — runs the checks (`test` stage), then serves `index.html` and `vendor/` with nginx.
- `docker-compose.yml` — joins the external `web` network; Traefik labels route `${DOMAIN}` to it with a Let's Encrypt cert.
- `justfile` — `just check` (in Docker), `just push-deploy`, and on the VPS `just up` / `down` / `logs`.
- `/version.txt` on the running site shows which commit is deployed.

On the VPS: create `.env` from `.env.example` with `DOMAIN` set, point that
name's DNS at the VPS, then `just up`. From your laptop, add the `deploy`
remote once, and afterwards `just push-deploy`.
