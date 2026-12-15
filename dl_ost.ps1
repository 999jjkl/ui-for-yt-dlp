$ytdlp = Get-Command yt-dlp -ErrorAction SilentlyContinue
if (-not $ytdlp) {
    $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
    $localExe = Join-Path $scriptDir "yt-dlp.exe"
    if (Test-Path $localExe) { $ytdlp = $localExe }
    else {
        Write-Host "�䤣�� yt-dlp�I�Х��w�ˡA�αN�����ɩ�b���}���Ҧb��Ƨ��C" -ForegroundColor Red
        pause
        exit 1
    }
}
else { $ytdlp = "yt-dlp" }

Write-Host "--- ��ܤU���榡 ---" -ForegroundColor Cyan
Write-Host "���T�]�L�l/���~��^�Gflac, wav, mp3"
Write-Host "�v���Gmp4, mkv, webm, avi, wmv, mov"
$ext = Read-Host "�п�J�榡�W�١]�Ҧp flac�^"

$url = Read-Host "�п�J��}"

Write-Host "`n--- �h�u�{�[�t�U�� ---" -ForegroundColor Cyan
Write-Host "�P�ɤU���h�Ӥ��q�i�[�ֳt�ס]��ĳ 4 ~ 8�^"
Write-Host "������ Enter �h���ϥΡ]��u�{�^"
$threads = Read-Host "�п�J�P�ɤU�������q��"
if ($threads -match '^\d+$' -and [int]$threads -gt 0) {
    $threadParams = @("-N", $threads)
} else {
    $threadParams = @()
}

Write-Host "`n--- SSL ���Ұ��D����ﶵ ---" -ForegroundColor Cyan
Write-Host "�Y�J�� SSL CERTIFICATE_VERIFY_FAILED�A�i�Ȯɲ��L�����ˬd�]���w���^"
$skipSSL = Read-Host "�O�_���L SSL �����ˬd�H(y/n�A�w�] n)"
if ($skipSSL -eq 'y') {
    $sslParam = @("--no-check-certificate")
} else {
    $sslParam = @()
}

Write-Host "`n--- �ɮ׼g�J�v�����D����ﶵ ---" -ForegroundColor Cyan
Write-Host "�Y�J�� [WinError 5] �s���Q�ڡA�i��O���r���ɮ��`����w�ɮ�"
$embedMeta = Read-Host "�O�_�O�J�Y�ϻP���~��ơH(y/n�A�w�] y)"
if ($embedMeta -ne 'n') {
    $embedParams = @("--embed-thumbnail", "--no-write-thumbnail", "--embed-metadata")
} else {
    $embedParams = @()
}

Write-Host "`n�����g�J�Ҧ� (--no-part) �i�קK�������s�R�W���~�A���|���h��ǥ\��"
$directWrite = Read-Host "�O�_�ϥΪ����g�J�Ҧ��H(y/n�A�w�] n)"
if ($directWrite -eq 'y') {
    $writeParams = @("--no-part")
} else {
    $writeParams = @()
}

$commonParams = @("--ignore-errors", "--js-runtimes", "deno")

if ($ext -match "^(mp3|flac|wav)$") {
    $output = "OST/%(playlist_title)s/%(playlist_index)02d - %(title)s.%(ext)s"
    $args = @(
        $url,
        "-f", "bestaudio",
        "-x", "--audio-format", $ext,
        "--audio-quality", "0"
    )
    $args += $sslParam
    $args += $threadParams
    $args += $embedParams
    $args += $writeParams
    $args += $commonParams
    $args += "-o"
    $args += $output
}
elseif ($ext -match "^(mp4|mkv|webm|avi|wmv|mov)$") {
    Write-Host "`n�i�U�����r���y���N�X�d�ҡG" -ForegroundColor Cyan
    Write-Host "  �c�餤��: zh-Hant   ²�餤��: zh-Hans"
    Write-Host "  �^��: en   ���: ja   ����: ko"
    Write-Host "  �h�ӻy���γr�����j�A�Ҧp: zh-Hant,en"
    Write-Host "  ������ Enter �h���U���r��"
    $subLang = Read-Host "�п�J�n�O�J���r���y��"

    $output = "VIDEO/%(playlist_title)s/%(playlist_index)02d - %(title)s.%(ext)s"
    $args = @(
        $url,
        "-f", "bestvideo+bestaudio/best",
        "--merge-output-format", $ext
    )
    $args += $sslParam
    $args += $threadParams
    $args += $embedParams
    $args += $writeParams
    $args += $commonParams

    if ($subLang.Trim() -ne "") {
        $args += "--sub-langs"
        $args += $subLang.Trim()
        $args += "--embed-subs"
    }

    $args += "-o"
    $args += $output
}
else {
    Write-Host "���䴩���榡�A�ȱ����W��C�X�����T�μv���榡�C" -ForegroundColor Red
    pause
    exit 1
}

Write-Host "`n�}�l�U��..." -ForegroundColor Yellow
& $ytdlp @args

if ($LASTEXITCODE -eq 0) {
    Write-Host "�������\�U���I" -ForegroundColor Green
} else {
    Write-Host "�����v���]���~���L�]����N�X�G$LASTEXITCODE�^�A��l�ɮפw���\�x�s�C" -ForegroundColor Yellow
}
pause
