param(
    [switch]$DeleteOldIndices = $true
)

Write-Host "fix_indices.ps1 - Starting repair run" -ForegroundColor Cyan

Write-Host "Stopping filebeat (docker compose stop filebeat) ..."
docker compose stop filebeat

if ($DeleteOldIndices) {
    Write-Host "Searching for indices that contain documents tagged '_dateparsefailure'..."
    try {
        $resp = Invoke-RestMethod -Uri "http://localhost:9200/elk-*/_search?q=tags:%22_dateparsefailure%22&size=1000" -Method Get -ErrorAction Stop
    } catch {
        Write-Host "Failed to query Elasticsearch - is it running?" -ForegroundColor Red
        throw $_
    }

    $indices = @()
    if ($resp.hits.hits) {
        $resp.hits.hits | ForEach-Object { $indices += $_._index }
        $indices = $indices | Select-Object -Unique
    }

    if ($indices.Count -eq 0) {
        Write-Host "No indices with _dateparsefailure found."
    } else {
        Write-Host "Found indices with _dateparsefailure:`n" + ($indices -join "`n") -ForegroundColor Yellow
        foreach ($idx in $indices) {
            Write-Host "Deleting index: $idx"
            try {
                Invoke-RestMethod -Uri "http://localhost:9200/$idx" -Method Delete -ErrorAction Stop
                Write-Host "Deleted $idx" -ForegroundColor Green
            } catch {
                Write-Host ("Failed to delete {0}: {1}" -f $idx, $_) -ForegroundColor Red
            }
        }
    }
} else {
    Write-Host "Skipping deletion of old indices (DeleteOldIndices = $false)" -ForegroundColor Yellow
}

Write-Host "Running bulk import from logs/app.log using Python container..."
docker run --rm -v "${PWD}:/work" -w /work python:3.11-slim bash -lc "pip install requests >/dev/null 2>&1 || true; python scripts/bulk_index.py"

Write-Host "Starting filebeat (docker compose start filebeat) ..."
docker compose start filebeat

Write-Host "Verifying no documents with _dateparsefailure remain..."
$count = Invoke-RestMethod -Uri "http://localhost:9200/_count?q=tags:%22_dateparsefailure%22&pretty" -Method Get
Write-Host "_dateparsefailure document count: $($count.count)"

if ($count.count -eq 0) { Write-Host "Repair complete: no _dateparsefailure documents found." -ForegroundColor Green } else { Write-Host "Warning: $($count.count) documents still have _dateparsefailure" -ForegroundColor Red }

Write-Host "Done." -ForegroundColor Cyan
