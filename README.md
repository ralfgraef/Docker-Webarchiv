# Docker-Webarchiv (pywb + Browsertrix Crawler)

Diese Umgebung stellt bereit:

- **pywb** unter `http://localhost:8080`
- pywb mit angepasster Startseite (Layout + Baumnavigation inkl. `SPD` und `Sonstige`)
- **Browsertrix Crawler** als drei optionale Compose-Profile:
  - `crawler-spd`
  - `crawler-gewerkschaften`
  - `crawler-sonstige`

Beim Start von pywb werden automatisch diese Collections angelegt:

- `SPD`
- `Gewerkschaften`
- `Sonstige`

Zusätzlich läuft ein **Auto-Import-Workflow** im pywb-Container:

- Neue Dateien unter `data/crawls/` werden alle 30 Sekunden erkannt
- Unterstützte Formate: `.warc`, `.warc.gz`, `.wacz`
- Mapping der Collection erfolgt über den Verzeichnisnamen:
  - `data/crawls/SPD/` → `SPD`
  - `data/crawls/Gewerkschaften/` → `Gewerkschaften`
  - `data/crawls/Sonstige/` → `Sonstige`
  - ohne passendes Verzeichnis → `Sonstige`

## Start

```bash
docker compose up -d pywb
```

Danach ist pywb erreichbar unter:

- `http://localhost:8080`

Hinweis bei bestehenden Setups: Nach Änderungen am pywb-Image einmal neu bauen:

```bash
docker compose build pywb
docker compose up -d pywb
```

## Browsertrix-Crawl ausführen

Es gibt jetzt drei getrennte Configs:

- `browsertrix/crawl-config-spd.yaml`
- `browsertrix/crawl-config-gewerkschaften.yaml`
- `browsertrix/crawl-config-sonstige.yaml`

Crawler starten (je Collection):

```bash
docker compose --profile crawler-spd up --abort-on-container-exit browsertrix-crawler-spd
```

```bash
docker compose --profile crawler-gewerkschaften up --abort-on-container-exit browsertrix-crawler-gewerkschaften
```

```bash
docker compose --profile crawler-sonstige up --abort-on-container-exit browsertrix-crawler-sonstige
```

Die erzeugten WARCs landen unter:

- `data/crawls/`

Empfohlenes Ziel für Auto-Import:

- `data/crawls/SPD/`
- `data/crawls/Gewerkschaften/`
- `data/crawls/Sonstige/`

## Manueller Import (optional)

Beispiel für manuellen Import in `SPD`:

```bash
docker compose exec pywb wb-manager add SPD /app/imports/<deine-datei>.warc.gz
docker compose restart pywb
```

Für die anderen Collections analog:

- `Gewerkschaften`
- `Sonstige`
