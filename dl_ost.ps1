# --- 檢查 yt-dlp ---
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$localExe = Join-Path $scriptDir "yt-dlp.exe"
if (Test-Path $localExe) {
    $ytdlp = $localExe
} else {
    $cmd = Get-Command yt-dlp -ErrorAction SilentlyContinue
    $ytdlp = if ($cmd) { $cmd.Source } else { $null }
}
if (-not $ytdlp) {
    Write-Host "找不到 yt-dlp！請先安裝，或將執行檔放在此腳本所在資料夾。" -ForegroundColor Red
    pause
    exit 1
}

# 1. 詢問格式
Write-Host "--- 選擇下載格式 ---" -ForegroundColor Cyan
Write-Host "音訊（無損/高品質）：flac, wav, mp3"
Write-Host "影片：mp4, mkv, webm, avi, wmv, mov"
$ext = (Read-Host "請輸入格式名稱（例如 flac）").Trim().ToLower()

# 2. 詢問網址
$url = (Read-Host "請輸入網址").Trim()
if (-not $url) {
    Write-Host "未輸入網址，結束。" -ForegroundColor Red
    pause
    exit 1
}

# 3. 詢問多執行緒
Write-Host "`n--- 多線程加速下載 ---" -ForegroundColor Cyan
Write-Host "同時下載多個片段可加快速度（建議 4 ~ 8）"
Write-Host "直接按 Enter 則不使用（單線程）"
$threads = Read-Host "請輸入同時下載的片段數"
if ($threads -match '^\d+$' -and [int]$threads -gt 0) {
    $threadParams = @("-N", [int]$threads)
} else {
    $threadParams = @()
}

# 4. SSL 問題應急選項
Write-Host "`n--- SSL 憑證問題應急選項 ---" -ForegroundColor Cyan
Write-Host "若遇到 SSL CERTIFICATE_VERIFY_FAILED，可暫時略過憑證檢查（不安全）"
$skipSSL = Read-Host "是否略過 SSL 憑證檢查？(y/n，預設 n)"
if ($skipSSL -eq 'y') {
    $sslParam = @("--no-check-certificate")
} else {
    $sslParam = @()
}

# 5. 權限問題應急選項
Write-Host "`n--- 檔案寫入權限問題應急選項 ---" -ForegroundColor Cyan
Write-Host "若遇到 [WinError 5] 存取被拒，可能是防毒或檔案總管鎖定檔案"
$embedMeta = Read-Host "是否嵌入縮圖與中繼資料？(y/n，預設 y)"
if ($embedMeta -ne 'n') {
    $embedParams = @("--embed-thumbnail", "--no-write-thumbnail", "--embed-metadata")
} else {
    $embedParams = @()
}

Write-Host "`n直接寫入模式 (--no-part) 可避免部分重新命名錯誤，但會失去續傳功能"
$directWrite = Read-Host "是否使用直接寫入模式？(y/n，預設 n)"
if ($directWrite -eq 'y') {
    $writeParams = @("--no-part")
} else {
    $writeParams = @()
}

# 6. 是否略過已下載項目
Write-Host "`n--- 跳過已下載項目 ---" -ForegroundColor Cyan
Write-Host "使用 downloaded.txt 記錄已下載的影片，避免重複下載"
$skipDone = Read-Host "是否略過已下載項目？(y/n，預設 y)"
if ($skipDone -ne 'n') {
    $archiveParams = @("--download-archive", (Join-Path $scriptDir "downloaded.txt"))
} else {
    $archiveParams = @()
}

# 通用參數：忽略單項錯誤；有安裝 Deno 才指定 JS 執行環境
$commonParams = @("--ignore-errors")
if (Get-Command deno -ErrorAction SilentlyContinue) {
    $commonParams += @("--js-runtimes", "deno")
} else {
    Write-Host "提示：未偵測到 deno，已略過 --js-runtimes deno。若下載失敗，請先安裝 Deno。" -ForegroundColor Yellow
}

# Bilibili 對沒有 Range 的全段請求會回 HTTP 567，改用分段下載
$chunkParams = if ($url -match '(?i)bilibili\.com|b23\.tv') { @("--http-chunk-size", "10M") } else { @() }

# 7. 根據格式建立專屬參數
if ($ext -match "^(mp3|flac|wav)$") {
    # 音訊模式
    if ($url -match '([?&]list=|/list/)') {
        $output = "OST/%(playlist_title)s/%(playlist_index)02d - %(title)s.%(ext)s"
    } else {
        $output = "OST/%(title)s.%(ext)s"
    }
    $dlArgs = @(
        $url,
        "-f", "bestaudio",
        "-x", "--audio-format", $ext,
        "--audio-quality", "0"
    )
    $dlArgs += $sslParam
    $dlArgs += $threadParams
    $dlArgs += $embedParams
    $dlArgs += $writeParams
    $dlArgs += $archiveParams
    $dlArgs += $chunkParams
    $dlArgs += $commonParams
    $dlArgs += "--paths"
    $dlArgs += "home:$scriptDir"
    $dlArgs += "-o"
    $dlArgs += $output
}
elseif ($ext -match "^(mp4|mkv|webm|avi|wmv|mov)$") {
    # 影片模式（含字幕語言詢問）
    Write-Host "`n可下載的字幕語言代碼範例：" -ForegroundColor Cyan
    Write-Host "  繁體中文: zh-Hant   簡體中文: zh-Hans"
    Write-Host "  英文: en   日文: ja   韓文: ko"
    Write-Host "  多個語言用逗號分隔，例如: zh-Hant,en"
    Write-Host "  直接按 Enter 則不下載字幕"
    $subLang = Read-Host "請輸入要嵌入的字幕語言"

    if ($url -match '([?&]list=|/list/)') {
        $output = "VIDEO/%(playlist_title)s/%(playlist_index)02d - %(title)s.%(ext)s"
    } else {
        $output = "VIDEO/%(title)s.%(ext)s"
    }
    $dlArgs = @(
        $url,
        "-f", "bestvideo+bestaudio/best",
        "--merge-output-format", $ext
    )
    $dlArgs += $sslParam
    $dlArgs += $threadParams
    $dlArgs += $embedParams
    $dlArgs += $writeParams
    $dlArgs += $archiveParams
    $dlArgs += $chunkParams
    $dlArgs += $commonParams

    if ($subLang.Trim() -ne "") {
        $dlArgs += "--sub-langs"
        $dlArgs += $subLang.Trim()
        $dlArgs += "--embed-subs"
    }

    $dlArgs += "--paths"
    $dlArgs += "home:$scriptDir"
    $dlArgs += "-o"
    $dlArgs += $output
}
else {
    Write-Host "不支援的格式，僅接受上方列出的音訊或影片格式。" -ForegroundColor Red
    pause
    exit 1
}

# 8. 執行 yt-dlp
Write-Host "`n開始下載..." -ForegroundColor Yellow
& $ytdlp @dlArgs

if ($LASTEXITCODE -eq 0) {
    Write-Host "全部成功下載！" -ForegroundColor Green
} else {
    Write-Host "部分影片因錯誤跳過（結束代碼：$LASTEXITCODE），其餘檔案已成功儲存。" -ForegroundColor Yellow
}
pause
