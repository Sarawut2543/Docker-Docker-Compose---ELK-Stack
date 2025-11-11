ELK Stack — สไลด์สรุป (สั้น)
=============================

สไลด์ 1 — หัวข้อ
- ชื่อ: ระบบจัดการ Log ด้วย ELK (Elasticsearch, Logstash, Kibana) + Filebeat
- ผู้จัดทำ: [ชื่อของคุณ]
- วันที่: 2025-11-11

สไลด์ 2 — สถาปัตยกรรมโดยรวม
- Filebeat (shippers) -> Logstash (processing/grok) -> Elasticsearch (store & search) -> Kibana (visualization)
- Deployment: Docker Compose (local/demo)
- ข้อดี: ง่ายต่อการติดตั้ง, ขยายได้, วิเคราะห์ได้แบบ near real-time

สไลด์ 3 — docker-compose.yml (ตัวอย่าง)
- บริการหลัก: elasticsearch, logstash, kibana, filebeat
- Filebeat มี 2 โหมด: static file input และ autodiscover (Docker)
- ปัญหาที่พบบ่อยบน Windows: OneDrive path & file-permission — แก้โดย build image ที่ COPY config ภายใน container

สไลด์ 4 — ตัวอย่าง log pipeline
- Log format: 2025-11-11 00:05:32 INFO Application started
- Logstash ใช้ grok + date filter เพื่อ parse fields
- Output -> index `elk-YYYY.MM.DD`

สไลด์ 5 — การสาธิตคำสั่ง (PowerShell)
- ขึ้นระบบ:
  docker compose up -d --build
- ดูสถานะ:
  docker compose ps
- ตรวจ ES health:
  Invoke-RestMethod http://localhost:9200/_cluster/health?pretty
- ดู indices:
  Invoke-RestMethod http://localhost:9200/_cat/indices?v

สไลด์ 6 — การเปิดใช้งาน autodiscover
- Filebeat: enable `filebeat.autodiscover.providers: - type: docker` และ mount `/var/run/docker.sock`
- ผล: Filebeat จะเพิ่ม inputs อัตโนมัติตาม containers ที่รัน

สไลด์ 7 — ความปลอดภัย (สั้น)
- สำหรับ demo ผมปิด `xpack.security` ชั่วคราว
- Production: ต้องเปิด TLS + user/password
- มีสคริปต์ตัวอย่างใน `security/generate-self-signed-certs.sh`

สไลด์ 8 — ถัดไป / Roadmap
- สร้าง Kibana dashboards สวย ๆ
- เปิด TLS + authentication
- Integrate with Beats central management หรือ Elastic Fleet (ถ้าต้องการ)

สไลด์ 9 — Q&A
- ช่องทางติดต่อ / วิธีรันซ้ำ demo
