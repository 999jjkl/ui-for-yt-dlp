Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# --- 檢查 yt-dlp ---
$scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$localExe = Join-Path $scriptDir "yt-dlp.exe"
if (Test-Path $localExe) { $ytdlp = $localExe }
else { $ytdlp = (Get-Command yt-dlp -ErrorAction SilentlyContinue).Source }
if (-not $ytdlp) {
    [System.Windows.Forms.MessageBox]::Show("找不到 yt-dlp！請先安裝，或將執行檔放在此腳本所在資料夾。", "錯誤", "OK", "Error")
    exit 1
}

# --- 建立表單 ---
$form = New-Object System.Windows.Forms.Form
$form.Text = "yt-dlp 下載器"
$form.Size = New-Object System.Drawing.Size(520, 550)
$form.StartPosition = "CenterScreen"
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false

# --- 控制項 ---
$lblMode = New-Object System.Windows.Forms.Label
$lblMode.Location = New-Object System.Drawing.Point(15, 20)
$lblMode.Size = New-Object System.Drawing.Size(80, 20)
$lblMode.Text = "下載模式："

$cmbMode = New-Object System.Windows.Forms.ComboBox
$cmbMode.Location = New-Object System.Drawing.Point(95, 17)
$cmbMode.Size = New-Object System.Drawing.Size(70, 20)
$cmbMode.DropDownStyle = "DropDownList"
$cmbMode.Items.AddRange(@("音訊", "影片"))

$lblFormat = New-Object System.Windows.Forms.Label
$lblFormat.Location = New-Object System.Drawing.Point(175, 20)
$lblFormat.Size = New-Object System.Drawing.Size(50, 20)
$lblFormat.Text = "格式："

$cmbFormat = New-Object System.Windows.Forms.ComboBox
$cmbFormat.Location = New-Object System.Drawing.Point(225, 17)
$cmbFormat.Size = New-Object System.Drawing.Size(80, 20)
$cmbFormat.DropDownStyle = "DropDownList"

# 字幕選項（僅影片模式顯示）
$lblSub = New-Object System.Windows.Forms.Label
$lblSub.Location = New-Object System.Drawing.Point(15, 55)
$lblSub.Size = New-Object System.Drawing.Size(80, 20)
$lblSub.Text = "字幕語言："
$lblSub.Visible = $false
$txtSub = New-Object System.Windows.Forms.TextBox
$txtSub.Location = New-Object System.Drawing.Point(100, 52)
$txtSub.Size = New-Object System.Drawing.Size(200, 20)
$txtSub.Text = "zh-Hant,en"
$txtSub.Visible = $false

# 網址
$lblURL = New-Object System.Windows.Forms.Label
$lblURL.Location = New-Object System.Drawing.Point(15, 110)
$lblURL.Size = New-Object System.Drawing.Size(80, 20)
$lblURL.Text = "網址："
$txtURL = New-Object System.Windows.Forms.TextBox
$txtURL.Location = New-Object System.Drawing.Point(100, 107)
$txtURL.Size = New-Object System.Drawing.Size(390, 20)

# 多執行緒
$lblThreads = New-Object System.Windows.Forms.Label
$lblThreads.Location = New-Object System.Drawing.Point(15, 140)
$lblThreads.Size = New-Object System.Drawing.Size(120, 20)
$lblThreads.Text = "同時下載片段數："
$numThreads = New-Object System.Windows.Forms.NumericUpDown
$numThreads.Location = New-Object System.Drawing.Point(135, 137)
$numThreads.Size = New-Object System.Drawing.Size(60, 20)
$numThreads.Minimum = 0
$numThreads.Maximum = 16
$numThreads.Value = 0
$lblThreadsNote = New-Object System.Windows.Forms.Label
$lblThreadsNote.Location = New-Object System.Drawing.Point(200, 140)
$lblThreadsNote.Size = New-Object System.Drawing.Size(200, 20)
$lblThreadsNote.Text = "(0 = 單線程，建議 4~8)"

# 選項勾選框
$chkSSL = New-Object System.Windows.Forms.CheckBox
$chkSSL.Location = New-Object System.Drawing.Point(15, 170)
$chkSSL.Size = New-Object System.Drawing.Size(180, 20)
$chkSSL.Text = "略過 SSL 憑證檢查"

$chkEmbed = New-Object System.Windows.Forms.CheckBox
$chkEmbed.Location = New-Object System.Drawing.Point(200, 170)
$chkEmbed.Size = New-Object System.Drawing.Size(180, 20)
$chkEmbed.Text = "嵌入縮圖與中繼資料"
$chkEmbed.Checked = $true

$chkDirectWrite = New-Object System.Windows.Forms.CheckBox
$chkDirectWrite.Location = New-Object System.Drawing.Point(15, 195)
$chkDirectWrite.Size = New-Object System.Drawing.Size(180, 20)
$chkDirectWrite.Text = "使用直接寫入模式"

$chkArchive = New-Object System.Windows.Forms.CheckBox
$chkArchive.Location = New-Object System.Drawing.Point(15, 220)
$chkArchive.Size = New-Object System.Drawing.Size(300, 20)
$chkArchive.Text = "略過已下載項目（使用 downloaded.txt）"
$chkArchive.Checked = $true

# 開始按鈕
$btnDownload = New-Object System.Windows.Forms.Button
$btnDownload.Location = New-Object System.Drawing.Point(15, 250)
$btnDownload.Size = New-Object System.Drawing.Size(100, 30)
$btnDownload.Text = "開始下載"

# 停止按鈕
$btnStop = New-Object System.Windows.Forms.Button
$btnStop.Location = New-Object System.Drawing.Point(130, 250)
$btnStop.Size = New-Object System.Drawing.Size(100, 30)
$btnStop.Text = "停止下載"
$btnStop.Enabled = $false

# 輸出記錄區
$txtLog = New-Object System.Windows.Forms.TextBox
$txtLog.Location = New-Object System.Drawing.Point(15, 290)
$txtLog.Size = New-Object System.Drawing.Size(475, 210)
$txtLog.Multiline = $true
$txtLog.ScrollBars = "Vertical"
$txtLog.ReadOnly = $true

# 加入表單
$form.Controls.AddRange(@(
    $lblMode, $cmbMode, $lblFormat, $cmbFormat,
    $lblSub, $txtSub,
    $lblURL, $txtURL,
    $lblThreads, $numThreads, $lblThreadsNote,
    $chkSSL, $chkEmbed, $chkDirectWrite, $chkArchive,
    $btnDownload, $btnStop, $txtLog
))

# --- 切換模式事件 ---
$cmbMode.Add_SelectedIndexChanged({
    if ($cmbMode.SelectedIndex -eq 0) {
        $cmbFormat.Items.Clear()
        $cmbFormat.Items.AddRange(@("flac", "wav", "mp3"))
        $cmbFormat.SelectedIndex = 0
        $lblSub.Visible = $false
        $txtSub.Visible = $false
    } else {
        $cmbFormat.Items.Clear()
        $cmbFormat.Items.AddRange(@("mp4", "mkv", "webm", "avi", "wmv", "mov"))
        $cmbFormat.SelectedIndex = 0
        $lblSub.Visible = $true
        $txtSub.Visible = $true
    }
})
$cmbMode.SelectedIndex = 0   # 預設音訊

# --- 輔助函式 ---
function Stop-YtDlpProcess {
    param([System.Diagnostics.Process]$Process)
    if ($null -eq $Process) { return }
    try {
        if (-not $Process.HasExited) {
            $taskkill = Get-Command taskkill.exe -ErrorAction SilentlyContinue
            if ($taskkill) {
                Start-Process -FilePath $taskkill.Source -ArgumentList "/PID $($Process.Id) /T /F" -WindowStyle Hidden -Wait -ErrorAction SilentlyContinue
            }
            if (-not $Process.HasExited) { $Process.Kill() }
            $Process.WaitForExit(3000) | Out-Null
        }
    } catch {
        try { if (-not $Process.HasExited) { $Process.Kill() } } catch { }
    }
}

function Clear-YtDlpEvents {
    foreach ($ev in @($global:outEvent, $global:errEvent)) {
        if ($null -ne $ev) {
            try { Unregister-Event -SubscriptionId $ev.Id -ErrorAction SilentlyContinue } catch { }
            try { Remove-Job -Id $ev.Id -Force -ErrorAction SilentlyContinue } catch { }
        }
    }
    $global:outEvent = $null
    $global:errEvent = $null
}

# --- 全域變數 ---
$timer = New-Object System.Windows.Forms.Timer
$timer.Interval = 100
$global:downloadProcess = $null
$global:logQueue = [System.Collections.Concurrent.ConcurrentQueue[string]]::new()
$global:processExited = $false
$global:exitTicksRemaining = 0
$global:detectedExitCode = $null
$global:outEvent = $null
$global:errEvent = $null

# 計時器事件：讀取輸出 + 檢查進程結束
$timer.Add_Tick({
    # 讀取佇列
    $line = $null
    while ($global:logQueue.TryDequeue([ref]$line)) {
        $txtLog.AppendText($line)
        $txtLog.ScrollToCaret()
    }

    # 檢查下載是否完成（自然結束）
    if ($global:downloadProcess -ne $null) {
        if (-not $global:processExited -and $global:downloadProcess.HasExited) {
            $global:processExited = $true
            $global:detectedExitCode = $global:downloadProcess.ExitCode
            # 多等幾個 tick，讓非同步輸出的最後幾行先進入佇列
            $global:exitTicksRemaining = 3
        }
        if ($global:processExited) {
            $global:exitTicksRemaining--
            if ($global:exitTicksRemaining -le 0) {
                $exitCode = $global:detectedExitCode
                if ($exitCode -eq 0) {
                    $txtLog.AppendText("`r`n全部成功下載！完成！`r`n")
                } else {
                    $txtLog.AppendText("`r`n部分影片因錯誤跳過（結束代碼：$exitCode），其餘檔案已儲存。完成！`r`n")
                }
                $txtLog.ScrollToCaret()
                $timer.Stop()
                $btnDownload.Enabled = $true
                $btnStop.Enabled = $false
                Clear-YtDlpEvents
                $global:downloadProcess.Dispose()
                $global:downloadProcess = $null
                $global:processExited = $false
                $global:exitTicksRemaining = 0
            }
        }
    }
})

# --- 停止按鈕事件 ---
$btnStop.Add_Click({
    if ($global:downloadProcess -ne $null -and !$global:downloadProcess.HasExited) {
        Stop-YtDlpProcess -Process $global:downloadProcess
        $global:processExited = $true
        $txtLog.AppendText("`r`n下載已被使用者停止。`r`n")
        $txtLog.ScrollToCaret()
        $timer.Stop()
        $btnDownload.Enabled = $true
        $btnStop.Enabled = $false
        Clear-YtDlpEvents
        # 等待一下確保進程完全終止
        $global:downloadProcess.Dispose()
        $global:downloadProcess = $null
        $global:processExited = $false
        $global:exitTicksRemaining = 0
    }
})

# --- 開始下載按鈕邏輯 ---
$btnDownload.Add_Click({
    if ($btnDownload.Enabled -eq $false) { return }
    $btnDownload.Enabled = $false
    $btnStop.Enabled = $true
    $txtLog.Clear()
    $global:processExited = $false
    $global:exitTicksRemaining = 0
    $global:detectedExitCode = $null
    Clear-YtDlpEvents

    $url = $txtURL.Text.Trim()
    if (-not $url) {
        [System.Windows.Forms.MessageBox]::Show("請輸入網址！", "提示", "OK", "Warning")
        $btnDownload.Enabled = $true
        $btnStop.Enabled = $false
        return
    }

    # 構建參數
    $commonParams = @("--ignore-errors")
    if (Get-Command deno -ErrorAction SilentlyContinue) {
        $commonParams += @("--js-runtimes", "deno")
    } else {
        $global:logQueue.Enqueue("提示：未偵測到 deno，已略過 --js-runtimes deno。若下載失敗，請先安裝 Deno。`r`n")
    }

    $sslParam = if ($chkSSL.Checked) { @("--no-check-certificate") } else { @() }
    $embedParams = if ($chkEmbed.Checked) { @("--embed-thumbnail", "--no-write-thumbnail", "--embed-metadata") } else { @() }
    $writeParams = if ($chkDirectWrite.Checked) { @("--no-part") } else { @() }
    $archiveParams = if ($chkArchive.Checked) { @("--download-archive", (Join-Path $scriptDir "downloaded.txt")) } else { @() }
    # Bilibili 對沒有 Range 的全段請求會回 HTTP 567，改用分段下載
    $chunkParams = if ($url -match '(?i)bilibili\.com|b23\.tv') { @("--http-chunk-size", "10M") } else { @() }
    
    $threads = $numThreads.Value
    $threadParams = if ($threads -gt 0) { @("-N", $threads.ToString()) } else { @() }

    $mode = $cmbMode.SelectedItem
    $format = $cmbFormat.SelectedItem

    # 動態輸出模板
    if ($url -match '([?&]list=|/list/)') {
        if ($mode -eq "音訊") {
            $output = "OST/%(playlist_title)s/%(playlist_index)02d - %(title)s.%(ext)s"
        } else {
            $output = "VIDEO/%(playlist_title)s/%(playlist_index)02d - %(title)s.%(ext)s"
        }
    } else {
        if ($mode -eq "音訊") {
            $output = "OST/%(title)s.%(ext)s"
        } else {
            $output = "VIDEO/%(title)s.%(ext)s"
        }
    }

    if ($mode -eq "音訊") {
        $dlArgs = @(
            $url,
            "-f", "bestaudio",
            "-x", "--audio-format", $format,
            "--audio-quality", "0"
        )
    } else {
        $dlArgs = @(
            $url,
            "-f", "bestvideo+bestaudio/best",
            "--merge-output-format", $format
        )
        $subLang = $txtSub.Text.Trim()
        if ($subLang) {
            $dlArgs += "--sub-langs"
            $dlArgs += $subLang
            $dlArgs += "--embed-subs"
        }
    }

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

    # 記錄命令
    $command = "& '$ytdlp' " + ($dlArgs -join ' ')
    $global:logQueue.Enqueue("執行命令：`r`n$command`r`n`r`n")

    # 建立背景進程
    $global:downloadProcess = New-Object System.Diagnostics.Process
    $global:downloadProcess.StartInfo.FileName = $ytdlp

    # 將含空格的參數加上雙引號
    $escapedArgs = foreach ($arg in $dlArgs) {
        if ($arg -match '\s') { '"' + $arg + '"' } else { $arg }
    }
    $global:downloadProcess.StartInfo.Arguments = $escapedArgs -join ' '

    $global:downloadProcess.StartInfo.UseShellExecute = $false
    $global:downloadProcess.StartInfo.RedirectStandardOutput = $true
    $global:downloadProcess.StartInfo.RedirectStandardError = $true
    $global:downloadProcess.StartInfo.CreateNoWindow = $true

    $global:downloadProcess.Start() | Out-Null
    $timer.Start()

    # 非同步讀取輸出
    $global:downloadProcess.BeginOutputReadLine()
    $global:downloadProcess.BeginErrorReadLine()

    # 將輸出/錯誤加入佇列
    $global:outEvent = Register-ObjectEvent -InputObject $global:downloadProcess -EventName OutputDataReceived -Action {
        if (-not [string]::IsNullOrEmpty($EventArgs.Data)) {
            $global:logQueue.Enqueue($EventArgs.Data + "`r`n")
        }
    }
    $global:errEvent = Register-ObjectEvent -InputObject $global:downloadProcess -EventName ErrorDataReceived -Action {
        if (-not [string]::IsNullOrEmpty($EventArgs.Data)) {
            $global:logQueue.Enqueue("錯誤: " + $EventArgs.Data + "`r`n")
        }
    }
})

# --- 表單關閉事件 ---
$form.Add_FormClosed({
    $timer.Stop()
    $timer.Dispose()
    if ($global:downloadProcess -ne $null -and !$global:downloadProcess.HasExited) {
        Stop-YtDlpProcess -Process $global:downloadProcess
    }
    if ($global:downloadProcess -ne $null) {
        $global:downloadProcess.Dispose()
        $global:downloadProcess = $null
    }
    Clear-YtDlpEvents
    try { Get-EventSubscriber | Unregister-Event -Force -ErrorAction SilentlyContinue } catch { }
    Remove-Variable downloadProcess -Scope Global -ErrorAction SilentlyContinue
    Remove-Variable logQueue -Scope Global -ErrorAction SilentlyContinue
    Remove-Variable processExited -Scope Global -ErrorAction SilentlyContinue
    Remove-Variable exitTicksRemaining -Scope Global -ErrorAction SilentlyContinue
    Remove-Variable detectedExitCode -Scope Global -ErrorAction SilentlyContinue
    Remove-Variable outEvent -Scope Global -ErrorAction SilentlyContinue
    Remove-Variable errEvent -Scope Global -ErrorAction SilentlyContinue
})

# --- 顯示視窗 ---
$form.ShowDialog() | Out-Null
