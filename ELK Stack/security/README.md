Enabling TLS & basic authentication (dev/self-signed)
=====================================================

This folder contains a simple helper script and instructions to produce a self-signed CA and certificates for local development. It DOES NOT set up a production-grade PKI.

Overview
--------
1. Generate a CA and server certificates (Elasticsearch, Logstash, Kibana).
2. Configure Docker Compose to mount the certs into containers and enable TLS.
3. Set built-in passwords for Elasticsearch (or create service users) and configure Logstash/Filebeat to use credentials.

Quick steps (recommended using WSL or Git Bash on Windows)
---------------------------------------------------------
1. Generate certs (run from repo root):

   bash security/generate-self-signed-certs.sh

   This will create `security/certs/` containing: ca.crt, ca.key, elasticsearch.crt/.key, logstash.crt/.key, kibana.crt/.key

2. Update `docker-compose.yml` (recommended to create a `docker-compose.tls.yml` override) to:
   - Mount `security/certs` into each container (e.g. `/usr/share/elasticsearch/config/certs`)
   - Set Elasticsearch `elasticsearch.yml` to enable `xpack.security.enabled=true` and configure `http.ssl.enabled: true` and point `http.ssl.key`/`http.ssl.certificate` to the mounted files.
   - Configure Kibana to trust the CA (KIBANA_TLS/ELASTICSEARCH_HOSTS env) and use TLS to talk to Elasticsearch.
   - Configure Logstash beats input to use `ssl => true` and `ssl_certificate`/`ssl_key` pointing to mounted certs; configure Logstash output to Elasticsearch with `ssl => true` and credentials.

3. Set passwords for built-in users (dev):
   - You can run `docker exec -it elasticsearch bin/elasticsearch-setup-passwords auto` to set passwords, or use `elastic` user and a password you set via env. For local testing, you can create a bootstrap password env (check Elasticsearch docs).

Notes & caveats
---------------
- Running `elasticsearch-setup-passwords` requires the cluster to be running with security enabled. For a careful migration, follow the Elastic docs.
- The script uses OpenSSL and will work on Linux/macOS/WSL. On pure Windows cmd/PowerShell you should run it inside WSL or Git Bash.
- After enabling security, update `filebeat`/`logstash` configs to use TLS and the created credentials.

If you want, I can:
- Produce a `docker-compose.tls.yml` example showing exact mounts and env changes (I recommend we do this and test locally), or
- Try to automate enabling security in-place (I will stop services and restart with TLS; this may briefly interrupt the demo).
