ELK Stack (Filebeat → Logstash → Elasticsearch → Kibana) — Local demo
=============================================================

สรุปสั้น ๆ (ภาษาไทย):
- ระบบนี้เป็นตัวอย่าง ELK stack รันด้วย Docker Compose บนเครื่อง Windows
- Filebeat จะอ่านไฟล์ตัวอย่าง `logs/app.log` และส่งไปที่ Logstash
- Logstash จะประมวลผล (grok + date) แล้วส่งข้อมูลไปเก็บที่ Elasticsearch
- Kibana (http://localhost:5601) ใช้ดูข้อมูลใน Discover

Quick summary (English):
- This repository runs a small ELK pipeline with Docker Compose.
- Filebeat (custom image) harvests files from `./logs` and sends to Logstash (5044).
- Logstash parses the lines and indexes into Elasticsearch daily indices (elk-YYYY.MM.DD).
- Kibana is available on http://localhost:5601 to view the indexed documents.

Run (PowerShell)
-----------------
- Start the stack (from this repo root):
  docker compose up -d --build

- Check which containers are running:
  docker compose ps

- Check Elasticsearch health (PowerShell):
  Invoke-RestMethod http://localhost:9200/_cluster/health?pretty

- List indices (to see the `elk-YYYY.MM.DD` index):
  Invoke-RestMethod http://localhost:9200/_cat/indices?v

- Query a few documents from the elk index (replace date if needed):
  Invoke-RestMethod http://localhost:9200/elk-*/_search?pretty -Method GET -Body '{"size":5,"query":{"match_all":{}}}'

Kibana
------
1. Open http://localhost:5601
2. Go to "Stack Management" → "Index Patterns" → Create index pattern.
   - Use `elk-*` as the pattern (or `elk-2025.11.*` depending on date).
   - Set the time field to `@timestamp`.
3. Go to Discover → select the `elk-*` pattern → you should see the sample log events.

Windows / OneDrive notes
------------------------
- Docker on Windows + OneDrive can cause file-permission and path issues when mounting single files.
- To avoid the common Filebeat permission error, Filebeat here is built from `filebeat/Dockerfile` which COPYs `filebeat.yml` into the image with safe permissions.
- For Logstash pipeline files we mount the whole directory `./logstash/logstash/` instead of a single file.

Security / TLS note
-------------------
- For local demo convenience Elasticsearch is started with `xpack.security.enabled=false` in docker-compose (this allows plain HTTP to 9200).
- Do NOT use this in production. To harden:
  - Re-enable security and configure TLS certificates for Elasticsearch.
  - Configure Logstash and Beats to use TLS + authentication when talking to Elasticsearch.

Troubleshooting
---------------
- If Filebeat exits with a permissions error when mounting `filebeat.yml`, rebuild:
  docker compose up -d --build filebeat
- If Logstash fails to index into Elasticsearch, check logs:
  docker compose logs --tail 200 logstash
  docker compose logs --tail 200 elasticsearch

What I changed
---------------
- docker-compose.yml: orchestrates elasticsearch, logstash, kibana, filebeat (Filebeat built from `filebeat/`).
- logstash/logstash/logstash.conf: pipeline (beats input, grok, date, elasticsearch output index `elk-%{+YYYY.MM.dd}`).
- filebeat/filebeat.yml + filebeat/Dockerfile: custom image to avoid Windows host file permission problems.
- logs/app.log: sample application log that filebeat harvests.

If you want, I can:
- create a Kibana saved search / dashboard for these logs
- show the exact curl/PowerShell outputs I ran and paste them here
- help re-enable TLS/secure communication for a production-ready setup

I've added these extras in the repo:

- `docker-compose.clean.yml` — clean compose file used for safe testing (includes Filebeat autodiscover mounts)
- `security/` — helper script `generate-self-signed-certs.sh` and `README.md` with instructions to enable TLS and basic auth for dev
- `slides.md` — short slide deck content (Markdown) you can paste into PowerPoint or export
- Kibana index pattern and dashboard were created: `elk-*` index pattern, saved search `All logs`, dashboard `Logs Dashboard` (visible in Kibana)

Note: `docker-compose.clean.yml` was used during development but has been consolidated — the canonical compose file is now `docker-compose.yml` in the repository root.

Next steps I can do on request:
- Fully automate enabling TLS in `docker-compose` (I will create a `docker-compose.tls.yml` and test it) — WARNING: this restarts services and will replace the current unsecured endpoints
- Build a nicer Kibana dashboard (visualizations + panels) and export saved_objects.json for reuse
- Produce a .pptx slide deck from `slides.md` and a PDF export
