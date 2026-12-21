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

### `entrypoint.sh`

Die [`pywb/entrypoint.sh`](pywb/entrypoint.sh) ist der Startpunkt des pywb-Containers und führt beim Containerstart folgende Aufgaben aus:

- Erstellt bei Bedarf die Collections `SPD`, `Gewerkschaften` und `Sonstige`.
- Kopiert die angepassten HTML-Templates aus `/opt/pywb-templates` nach `/app/data/templates`.
- Durchsucht `/app/imports` regelmäßig nach neuen `.warc`-, `.warc.gz`- und `.wacz`-Dateien.
- Ordnet Dateien anhand ihres Verzeichnisnamens den passenden Collections zu; unbekannte oder nicht zugeordnete Dateien gehen in `Sonstige`.
- Importiert neue Dateien mit `wb-manager add` und merkt bereits importierte Dateien in `/app/data/.auto-imported-warcs.txt` vor, damit sie nicht erneut importiert werden.
- Startet pywb anschließend auf Port `8080` mit `wayback -p 8080`.

Das Scanintervall beträgt standardmäßig 30 Sekunden und kann mit der Umgebungsvariable `AUTO_IMPORT_INTERVAL_SECONDS` angepasst werden.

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
