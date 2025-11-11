# ELK Stack Demo — Slide-ready (ไทย)

## หน้าแรก — หัวข้อ
- หัวข้อ: ELK Stack Demo (Filebeat → Logstash → Elasticsearch → Kibana)
- คำอธิบายสั้น ๆ (1 บรรทัด): ตัวอย่างการเก็บ แปลง และแสดงผลข้อมูลล็อกด้วย Docker Compose บนเครื่อง Windows

---

## สไลด์ 1 — สำหรับผู้เริ่มต้น (Non-technical)
หัวข้อ: โปรเจ็คนี้คืออะไร?
- โปรเจ็คนี้เป็นตัวอย่างระบบ "เก็บและวิเคราะห์ล็อก" โดยใช้ชุดซอฟต์แวร์ที่เรียกว่า ELK (Elasticsearch, Logstash, Kibana) รันด้วย Docker Compose
- เป้าหมาย: แสดงการไหลของข้อมูลจากไฟล์ล็อก ไปยังการประมวลผล และแสดงผลในหน้าเว็บ (Kibana) — เหมาะสำหรับสาธิตหรือฝึกใช้งาน

Speaker note (พูดสั้น ๆ): "คิดว่าเป็นท่อที่รับล็อกจากโปรแกรมของเรา (Filebeat) ส่งผ่านการแปลงเล็กน้อย (Logstash) แล้วเก็บในฐานข้อมูลสำหรับค้นหา (Elasticsearch) และสุดท้ายเราดูผลในเว็บอินเทอร์เฟส (Kibana)"

---

## สไลด์ 2 — ปัญหาที่แก้ได้ (Why this matters)
- ปัญหา: แอปพลิเคชันหลายตัวผลิตล็อกจำนวนมาก ยากต่อการค้นหา/วิเคราะห์
- ELK ช่วยให้เรารวบรวม (collect), แปลง/จัดรูปแบบ (process), และวิเคราะห์/แสดงผล (visualize) ได้ง่ายขึ้น

Speaker note: ยกตัวอย่างสั้น ๆ — "เมื่อระบบช้าหรือผิดพลาด เราอยากค้นหาบันทึกที่เกี่ยวข้องอย่างรวดเร็ว"

---

## สไลด์ 3 — สถาปัตยกรรม (สั้น พร้อมภาพ/ไอคอน)
- Filebeat (harvester) → Logstash (pipeline: grok + date) → Elasticsearch (index) → Kibana (UI)
- Analogy: Filebeat = พนังงานเก็บจด, Logstash = ช่างแปลงรูป, Elasticsearch = ห้องสมุดที่ค้นหาได้เร็ว, Kibana = กระดานแสดงผล

Speaker note: เน้นการไหลของข้อมูลและพอร์ตที่ใช้ (Filebeat→Logstash:5044, Logstash→Elasticsearch:9200, Kibana:5601)

---

## สไลด์ 4 — องค์ประกอบไฟล์ใน repo (bullet)
- `docker-compose.yml`: ประกอบบริการทั้งหมด (Elasticsearch, Logstash, Kibana, Filebeat)
- `filebeat/filebeat.yml` และ `filebeat/Dockerfile`: config และ image ของ Filebeat (ปรับสำหรับ Windows)
- `logstash/logstash/logstash.conf`: pipeline ที่ใช้ parse ข้อความและตั้ง `@timestamp`
- `logs/app.log`: ตัวอย่างไฟล์ล็อกที่ Filebeat จะอ่าน
- `scripts/` (`bulk_index.py`, `fix_indices.ps1`): ช่วยซ่อม/นำเข้าข้อมูล demo

Speaker note: แนะนำให้เปิด `README.md` ใน repo เพื่ออ่านสรุปเพิ่มเติม

---

## สไลด์ 5 — Prerequisites (สิ่งที่ต้องมี)
- Docker Desktop ติดตั้งและรันได้
- เปิด PowerShell (แนะนำรันด้วยสิทธิ์ปกติ)
- อยู่ที่ root ของ repo (มี `docker-compose.yml`)

Speaker note: เตือนเรื่อง OneDrive และ permission บน Windows — Filebeat image ถูกเตรียมไว้เพื่อหลีกเลี่ยงปัญหา

---

## สไลด์ 6 — Step-by-step (สาธิต) — คำสั่งที่ใช้ (PowerShell)
1) เริ่มต้น stack (build + run):
```powershell
# จาก root ของ repo
docker compose up -d --build
```
- Capture: ผลลัพธ์ `docker compose ps`

2) ตรวจสอบสถานะ Elasticsearch:
```powershell
Invoke-RestMethod http://localhost:9200/_cluster/health?pretty
```
- Capture: JSON response (แสดง `status` และ `number_of_nodes`)

3) ดู indices ที่สร้าง:
```powershell
Invoke-RestMethod http://localhost:9200/_cat/indices?v
```
- Capture: รายการ indices (`elk-YYYY.MM.DD`)

4) ดึงตัวอย่างเอกสาร:
```powershell
Invoke-RestMethod http://localhost:9200/elk-*/_search?pretty -Method GET -Body '{"size":5,"query":{"match_all":{}}}'
```
- Capture: hits ตัวอย่าง (1–2 events)

5) เปิด Kibana และสร้าง Index Pattern (`elk-*`) → ดู Discover
- URL: `http://localhost:5601`
- Capture: Index pattern creation + Discover view

---

## สไลด์ 7 — ถ้าพบปัญหา `_dateparsefailure` (fix indices)
- ปัญหา: Logstash ไม่สามารถแปลง timestamp ได้ จึง tag เป็น `_dateparsefailure`
- สคริปต์ช่วย: `scripts/fix_indices.ps1` — หยุด Filebeat, ลบ indices ที่แปลงไม่ได้ (ถ้าระบุ), bulk-import จาก `logs/app.log`, แล้วสตาร์ท Filebeat ใหม่

คำสั่งตัวอย่าง:
```powershell
# Dry-run (ไม่ลบ indices โดย default)
.\scripts\fix_indices.ps1

# ลบ indices ที่มี _dateparsefailure แล้ว import ใหม่
.\scripts\fix_indices.ps1 -DeleteOldIndices
```
- Capture: Terminal output ของสคริปต์ และผลก่อน/หลัง (`_cat/indices` และ `_search`)

Speaker note: แนะนำให้สำรองข้อมูลก่อนลบ indices ในกรณีข้อมูลสำคัญ

---

## สไลด์ 8 — คำสั่งตรวจสอบ logs ในกรณี error
- ดู logs ของ Logstash / Filebeat:
```powershell
docker compose logs --tail 200 logstash
docker compose logs --tail 200 filebeat
```
- Capture: ข้อความ error หรือ grok failures ที่เกี่ยวข้อง

---

## สไลด์ 9 — ตัวอย่าง output ย่อสำหรับวางในสไลด์ (mock)
- Elasticsearch health (ย่อ):
```
{
  "cluster_name": "docker-cluster",
  "status": "yellow",
  "number_of_nodes": 1
}
```
- `_cat/indices` ตัวอย่าง:
```
health status index            docs.count
yellow open   elk-2025.11.12   123
```
- `_search` hit ตัวอย่าง (ย่อ):
```
{
  "_index": "elk-2025.11.12",
  "_source": {
    "@timestamp": "2025-11-12T10:00:00.000Z",
    "message": "User logged in",
    "level": "INFO"
  }
}
```

---

## สไลด์ 10 — Troubleshooting (สั้น ๆ)
- Filebeat permission error: ให้รัน
```powershell
docker compose up -d --build filebeat
```
- Logstash ไม่เชื่อม ES: ตรวจว่า Elasticsearch รัน และดู `docker compose logs --tail 200 logstash`
- หาก `_dateparsefailure` เยอะ: รัน `fix_indices.ps1` แบบ dry-run ก่อน แล้วค่อยใช้ `-DeleteOldIndices`

---

## สไลด์ 11 — Security note & Next steps
- หมายเหตุด้านความปลอดภัย: `docker-compose.yml` ปิด security (`xpack.security.enabled=false`) เพื่อความสะดวกในการเดโม — อย่าใช้ใน production
- Next steps ที่แนะนำ:
  - เปิด TLS และเปิดใช้งานการยืนยันตัวตน (ใช้โฟลเดอร์ `security/` ใน repo)
  - สร้าง Kibana dashboard และ export saved objects
  - เพิ่มตัวอย่างการแปลง log ที่ซับซ้อนขึ้นใน `logstash.conf`

---

## Slide footer / Speaker tips (สั้น)
- Show only 1–2 commands per slide to keep audience focused
- ใช้ screenshot ที่ชัด (terminal output + Kibana Discover)
- เตรียม 1–2 test events ใน `logs/app.log` เพื่อให้แน่ใจว่าเห็นผลทันทีใน demo

---

## Notes for presenter
- แนะนำรัน `docker compose up -d --build` ก่อนเริ่มการนำเสนอ
- ถ้าต้องการ ผมสามารถปรับ `slides_presentation.md` เป็นไฟล์แยกสไลด์ (เช่น PowerPoint) หรือช่วย export saved objects สำหรับ Kibana

---

*ไฟล์นี้สร้างเป็นเนื้อหาพร้อมนำไปวางในโปรแกรมพรีเซนต์ (PowerPoint/Google Slides). ถ้าต้องการ ผมจะสร้างเวอร์ชันภาษาอังกฤษหรือไฟล์ `.pptx` เลยให้คุณดาวน์โหลด* 
