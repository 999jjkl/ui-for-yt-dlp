# ui-for-yt-dlp

一套以 PowerShell 打造、輕量的 [yt-dlp](https://github.com/yt-dlp/yt-dlp) 圖形化介面。將最常用的下載選項包裝成簡單的視窗介面，讓你不需要碰命令列也能輕鬆下載音訊或影片。

![Platform](https://img.shields.io/badge/platform-Windows-lightgrey)
![Language](https://img.shields.io/badge/language-PowerShell-blue)
![License](https://img.shields.io/badge/license-MIT-green)

---

## 目錄

- [功能特色](#功能特色)
- [系統需求](#系統需求)
- [安裝方式](#安裝方式)
- [使用說明](#使用說明)
- [輸出結構](#輸出結構)
- [進階選項](#進階選項)
- [疑難排解](#疑難排解)
- [貢獻](#貢獻)
- [授權](#授權)
- [致謝](#致謝)

---

## 功能特色

- **兩種下載模式** — 透過下拉選單切換 **音訊** 或 **影片**。
- **音訊格式** — 可選擇 `flac`、`wav` 或 `mp3`。
- **影片容器** — 可選擇 `mp4`、`mkv`、`webm`、`avi`、`wmv` 或 `mov`。
- **字幕嵌入** — 可指定字幕語言（預設 `zh-Hant,en`），並直接嵌入影片檔案中。
- **多執行緒下載** — 可設定同時下載片段數，從 0（單執行緒）到 16，建議使用 4–8。
- **播放清單支援** — 自動偵測播放清單網址，依清單分類資料夾並以編號命名檔案。
- **選擇性嵌入** — 可嵌入縮圖與中繼資料至輸出檔案。
- **略過 SSL 檢查** — 遇到憑證問題時可選擇略過。
- **直接寫入模式** — 避免下載過程中產生 `.part` 暫存檔。
- **即時日誌** — 內建輸出面板會顯示完整的 yt-dlp 指令與即時進度。
- **停止按鈕** — 可隨時安全地中止正在進行的下載。

---

## 系統需求

1. **Windows**（本介面採用 Windows Forms / PowerShell 打造）。
2. **PowerShell 5.1 或更新版本**（Windows 10/11 內建）。
3. **yt-dlp** — 以下任一方式：
   - 將 `yt-dlp.exe` 放在與腳本相同的資料夾，**或**
   - 安裝於系統中並加入 `PATH` 環境變數。
4. **Deno**（可選但建議）— 腳本會傳入 `--js-runtimes deno` 參數以啟用 JavaScript 執行環境支援。

---

## 安裝方式

1. **複製專案**

   ```bash
   git clone https://github.com/999jjkl/ui-for-yt-dlp.git
   cd ui-for-yt-dlp
   
2.將 yt-dlp.exe 放入專案資料夾（或確保它已在 PATH 中）。

3.啟動程式

直接雙擊 dl_GUI.bat。此批次檔會以隱藏視窗啟動 PowerShell 並載入 yt-dlp-gui-zhtw.ps1。

或者也可以直接執行 PowerShell 腳本：powershell -NoProfile -ExecutionPolicy Bypass -File .\yt-dlp-gui-zhtw.ps1

輸出結構

依模式不同，下載檔案會存放到兩個上層資料夾：
模式	資料夾	播放清單行為
音訊	OST/	OST/<播放清單標題>/01 - <標題>.ext
影片	VIDEO/	VIDEO/<播放清單標題>/01 - <標題>.ext

若為單一影片，檔名即為 <標題>.ext

