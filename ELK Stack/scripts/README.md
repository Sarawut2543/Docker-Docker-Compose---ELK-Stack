# scripts/

This folder contains helper scripts used to repair and (re)populate the demo ELK indices from the local `logs/app.log` file.

Files
- `bulk_index.py` - Python script that reads `logs/app.log` and bulk-indexes events into Elasticsearch (`elk-YYYY.MM.DD` indices). It uses `host.docker.internal:9200` to reach Elasticsearch from a container.
- `fix_indices.ps1` - PowerShell one-shot that automates the common repair steps:
  1. Stop Filebeat
  2. Find and delete indices that still contain documents with the `_dateparsefailure` tag
  3. Run `bulk_index.py` in a disposable Python container to repopulate indices from `logs/app.log`
  4. Start Filebeat
  5. Verify there are no `_dateparsefailure` documents left

Usage (from repo root on Windows PowerShell):

```powershell
# Dry-run (no delete) - will still run the bulk import and restart Filebeat
.\scripts\fix_indices.ps1

# Delete indices that contain `_dateparsefailure` before importing (default behaviour)
.\scripts\fix_indices.ps1 -DeleteOldIndices
```

Notes
- The script is intended for local/demo use only. It stops/starts containers and will delete indices if matching documents are found.
- Keep `bulk_index.py` if you want to re-run the repair manually. The script is idempotent enough for small demo datasets.
