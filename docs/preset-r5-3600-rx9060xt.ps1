# Tailored runtime preset for:
#   CPU : AMD Ryzen 5 3600 (6C/12T, Zen 2 / znver2)
#   GPU : AMD Radeon RX 9060 XT 16 GB (RDNA 4)
#   RAM : 16 GB DDR4-3000 + ~15.5 GB pagefile
#
# Usage:
#   Copy this script into your Larp\ folder (next to series-x.cmd) and run:
#     .\preset-r5-3600-rx9060xt.ps1
#   Or dot-source it before launching series-x.cmd.

# --- CPU & RAM Balance (6C/12T + 16 GB RAM) ---
# Cap DirectStorage workers to physical cores so asset streaming doesn't starve
# the render/game threads on Ryzen 5 3600.
$env:LARP_DSTORAGE_WORKERS = "6"

# Keep DirectStorage staging moderate (64 MiB) to preserve 16 GB system RAM headroom.
$env:LARP_DSTORAGE_STAGING_MB = "64"

# Use 50% threads (6) for background shader/PSO compilation so amdxc64 doesn't
# spike 16 GB RAM commit or saturate all 12 threads during gameplay.
$env:LARP_PRELOAD_THREADS = "medium"

# Cap per-frame non-lasting graphics pipeline wait to 8 ms to eliminate driving hitches.
$env:LARP_PIPELINE_WAIT_MS = "8"

# Free orphaned numbered GPU memory copies (PR #468) to preserve 16 GB RAM headroom.
$env:LARP_MEMORY_ORPHANS = "1"

# --- AMD RDNA 4 (RX 9060 XT 16 GB) ---
# AMD register-pressure shader optimizations (already default ON on Windows, explicit here).
$env:LARP_LOOP_EXIT = "1"
$env:LARP_JOIN_EDGES = "1"
# Keep existing graphics shader cache on RX 9060 XT (set to "1" only if hitting 0x887A0006).
$env:LARP_NO_LIVE_QUADS = "0"
# Even frame pacing disabled: A/B benchmark on R5 3600 + RX 9060 XT showed +0.6 to +1.4 fps and fewer spikes with 0.
$env:LARP_EVEN_PACING = "0"

# Display & UX
$env:LARP_DISPLAY_MODE = "borderless"

# Optional FSR 4 shadow fix (uncomment ONLY if FSR 4 shadows look too dark):
# $env:LARP_FSR_AUTO_EXPOSURE = "0"
# $env:LARP_FSR_PRE_EXPOSURE = "0.25"

# Optional: force FSR 3.1 instead of FSR 4, or force Wave32 if testing an issue:
# $env:LARP_FSR_VERSION = "3"
# $env:LARP_HOST_WAVE = "32"

$launcher = Join-Path $PSScriptRoot "series-x.cmd"
if (Test-Path $launcher) {
    Write-Host "Launching Series X preset with Ryzen 5 3600 + RX 9060 XT 16 GB optimizations..." -ForegroundColor Cyan
    & $launcher
} else {
    Write-Host "Environment variables configured. Copy this script next to Larp\series-x.cmd to auto-launch." -ForegroundColor Yellow
}
