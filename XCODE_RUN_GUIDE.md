# 工程管理系統 - Xcode 運行指南

## 🎯 當前狀態
✅ Xcode 已安裝並打開
✅ 項目文件已創建
✅ 模擬器已啟動
⚠️ 需要在 Xcode 中修復編譯錯誤

## 📋 在 Xcode 中運行應用的步驟

### 步驟 1: 查看編譯錯誤
1. 在 Xcode 左側導航器中，點擊最後一個圖標（感嘆號 ⚠️）
2. 這會顯示所有編譯錯誤和警告
3. 閱讀錯誤信息並告訴我具體內容

### 步驟 2: 選擇模擬器
1. 在 Xcode 頂部工具欄，找到設備選擇器（顯示 "No device" 或類似）
2. 點擊它，選擇 "iPhone 17 Pro" 或其他可用模擬器
3. 如果沒有顯示模擬器選項：
   - 點擊 "Add Additional Simulators..."
   - 選擇一個 iPhone 型型並創建

### 步驟 3: 運行應用
1. 按 `Cmd + R` 或點擊播放按鈕 ▶️
2. Xcode 會編譯並運行應用
3. 如果有錯誤，會在左側顯示

## 🔧 常見編譯錯誤及解決方案

### 錯誤 1: 文件未找到
**症狀**: "No such file or directory"
**解決**: 確保所有 Swift 文件都在正確的文件夾中

### 錯誤 2: 類型不匹配
**症狀**: "Cannot convert value of type..."
**解決**: 檢查數據類型是否正確

### 錯誤 3: 缺少導入
**症狀**: "Use of unresolved identifier"
**解決**: 添加必要的 import 語句

## 🚀 快速修復方法

### 方法 1: 清理並重新構建
1. 在 Xcode 菜單中選擇 `Product > Clean Build Folder` (Shift + Cmd + K)
2. 等待清理完成
3. 重新運行 (Cmd + R)

### 方法 2: 檢查文件結構
確保以下文件存在於正確位置：
```
EngineeringManager/
├── Models/
│   ├── Quote.swift
│   └── Project.swift
├── Views/
│   ├── ContentView.swift
│   ├── QuoteListView.swift
│   ├── QuoteDetailView.swift
│   ├── CreateQuoteView.swift
│   ├── AddQuoteItemView.swift
│   ├── ProjectListView.swift
│   ├── ReportListView.swift
│   └── SettingsView.swift
├── ViewModels/
│   └── QuoteViewModel.swift
├── Services/
│   └── PDFService.swift
├── Utils/
├── EngineeringManagerApp.swift
└── ContentView.swift
```

### 方法 3: 重新添加文件
1. 在 Xcode 項目導航器中，刪除所有紅色的文件引用
2. 右鍵點擊項目文件夾
3. 選擇 "Add Files to EngineeringManager..."
4. 導航到項目文件夾並選擇所有文件
5. 確保勾選 "Copy items if needed" 和目標 "EngineeringManager"

## 📱 如果編譯成功

編譯成功後，你會看到：
1. 模擬器窗口打開
2. 應用自動啟動
3. 顯示主界面（報價單、項目管理、施工報表、設定四個標籤）

## 🎮 測試應用功能

### 1. 報價單功能
- 點擊「報價單」標籤
- 點擊「+」創建新報價單
- 填寫客戶資訊
- 添加報價項目
- 預覽和分享 PDF

### 2. 項目管理
- 點擊「項目管理」標籤
- 查看示例項目
- 創建新項目

### 3. 施工報表
- 點擊「施工報表」標籤
- 查看示例報表
- 創建新報表

## 💡 提示

- **首次編譯可能需要幾分鐘**
- **如果模擬器沒有顯示，檢查是否已啟動**
- **錯誤信息會在 Xcode 左側顯示**
- **可以點擊錯誤直接跳轉到問題代碼**

## 📞 需要幫助嗎？

如果遇到任何錯誤：
1. 截圖錯誤信息
2. 告訴我具體的錯誤文字
3. 我會立即幫你解決

## 🎯 下一步

1. 在 Xcode 中查看編譯錯誤
2. 告訴我具體的錯誤信息
3. 我會幫你修復並運行應用