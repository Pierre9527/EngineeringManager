# 工程管理系統 - 項目文件清單

## 📁 項目結構

```
EngineeringManager/
├── EngineeringManager/           # 主項目文件夾
│   ├── Models/                   # 數據模型
│   │   ├── Quote.swift          # 報價單模型和相關結構
│   │   └── Project.swift        # 項目、報表、材料模型
│   │
│   ├── Views/                    # 用戶界面
│   │   ├── ContentView.swift    # 主界面（標籤頁導航）
│   │   ├── QuoteListView.swift  # 報價單列表視圖
│   │   ├── QuoteDetailView.swift # 報價單詳情和 PDF 功能
│   │   ├── CreateQuoteView.swift # 創建報價單表單
│   │   ├── AddQuoteItemView.swift # 添加報價項目表單
│   │   ├── ProjectListView.swift # 項目管理視圖
│   │   ├── ReportListView.swift  # 施工報表視圖
│   │   └── SettingsView.swift    # 設定頁面
│   │
│   ├── ViewModels/               # 視圖模型（業務邏輯）
│   │   └── QuoteViewModel.swift # 報價單業務邏輯
│   │
│   ├── Services/                 # 服務層
│   │   └── PDFService.swift      # PDF 生成服務
│   │
│   ├── Utils/                    # 工具類（預留）
│   │
│   ├── ContentView.swift        # 應用主入口
│   ├── EngineeringManagerApp.swift # App 入口文件
│   └── Info.plist               # 應用配置文件
│
├── README.md                     # 項目詳細文檔
├── QUICKSTART.md                # 快速開始指南
├── setup.sh                     # Xcode 項目設置腳本
└── FILE_STRUCTURE.md            # 本文件
```

## 📄 文件說明

### Models/ - 數據模型

#### Quote.swift
- `Quote`: 報價單主模型
  - 客戶資訊（姓名、電話、郵箱、地址）
  - 報價項目列表
  - 費用計算（小計、稅額、總計）
  - 狀態追蹤
  
- `QuoteStatus`: 報價狀態枚舉
  - draft（草稿）、sent（已發送）、approved（已批准）等
  
- `QuoteItem`: 報價項目模型
  - 項目描述、數量、單價、單位
  - 自動計算小計

#### Project.swift
- `Project`: 項目模型
  - 項目基本信息
  - 預算和支出追蹤
  - 進度計算
  - 報表列表
  
- `ProjectStatus`: 項目狀態枚舉
  
- `ConstructionReport`: 施工報表模型
  - 報告日期和類型
  - 工作記錄和材料使用
  - 問題和計劃
  
- `ReportType`: 報表類型枚舉（日報、週報、月報）
  
- `MaterialUsage`: 材料使用模型
  - 材料名稱、數量、單位、成本

### Views/ - 用戶界面

#### ContentView.swift
- 應用主界面
- TabView 導航（4個標籤頁）
- 報價單、項目管理、施工報表、設定

#### QuoteListView.swift
- 報價單列表視圖
- 顯示所有報價單
- 支持刪除操作
- 導航到詳情頁面

#### QuoteDetailView.swift
- 報價單詳情視圖
- 顯示客戶資訊
- 顯示報價項目列表
- 費用總計展示
- PDF 預覽和分享功能
- 狀態更新

#### CreateQuoteView.swift
- 創建報價單表單
- 客戶資訊輸入
- 有效期限設置

#### AddQuoteItemView.swift
- 添加報價項目表單
- 項目描述、數量、單價輸入
- 單位選擇
- 實時計算小計

#### ProjectListView.swift
- 項目管理視圖
- 項目列表展示
- 創建新項目
- 項目詳情查看
- 預算和進度追蹤

#### ReportListView.swift
- 施工報表視圖
- 報表列表展示
- 創建新報表
- 報表詳情查看
- PDF 生成和分享

#### SettingsView.swift
- 設定頁面
- 公司資訊管理
- 報價設定（稅率、貨幣）
- 數據管理功能

### ViewModels/ - 視圖模型

#### QuoteViewModel.swift
- 報價單業務邏輯
- 創建、更新、刪除報價單
- 添加報價項目
- 計算費用
- PDF 生成
- 示例數據加載

### Services/ - 服務層

#### PDFService.swift
- PDF 生成服務
- `generateQuotePDF()`: 生成報價單 PDF
- `generateReportPDF()`: 生成施工報表 PDF
- PDF 格式化
- 文件保存

### 應用入口文件

#### EngineeringManagerApp.swift
- App 入口點
- 配置主視圖

#### ContentView.swift
- 主視圖
- TabView 導航結構

#### Info.plist
- 應用配置
- 權限設置
- 支持的方向

## 🔧 技術棧

### 核心技術
- **Swift 5.0+**: 主要編程語言
- **SwiftUI**: 用戶界面框架
- **PDFKit**: PDF 生成和處理
- **QuickLook**: 文檔預覽
- **Combine**: 響應式編程

### iOS 框架
- **Foundation**: 基礎功能
- **UIKit**: 部分 UI 組件（PDF 預覽、分享）
- **CoreGraphics**: PDF 繪圖

## 📊 數據流

```
用戶交互
    ↓
View (SwiftUI)
    ↓
ViewModel (@ObservedObject)
    ↓
Model (數據結構)
    ↓
Service (PDF 生成)
    ↓
PDF 文件
    ↓
用戶查看/分享
```

## 🎯 核心功能實現

### 1. 報價單管理
- 創建報價單
- 添加項目
- 自動計算
- PDF 生成
- 分享功能

### 2. 項目管理
- 項目創建
- 預算追蹤
- 進度監控
- 狀態管理

### 3. 施工報表
- 報表創建
- 工作記錄
- 材料追蹤
- PDF 導出

## 🚀 下一步開發

### 功能擴展
- [ ] 用戶認證
- [ ] 雲端同步
- [ ] 照片上傳
- [ ] 簽名功能
- [ ] 通知提醒

### 技術優化
- [ ] Core Data 集成
- [ ] 單元測試
- [ ] 性能優化
- [ ] 暗黑模式
- [ ] iPad 適配

## 📝 開發筆記

### SwiftUI 使用模式
- 使用 `@State` 管理本地狀態
- 使用 `@ObservedObject` 管理共享狀態
- 使用 `@Published` 實現數據綁定
- 使用 `@Environment` 訪問環境值

### PDF 生成技巧
- 使用 `UIGraphicsPDFRenderer` 生成 PDF
- 計算文本寬度進行佈局
- 使用坐標系繪製內容
- 支持中文顯示

### 數據持久化
- 當前使用內存存儲（Demo）
- 未來可使用 Core Data
- 設定使用 UserDefaults

## 📚 相關資源

- [SwiftUI 官方文檔](https://developer.apple.com/documentation/swiftui)
- [PDFKit 框架](https://developer.apple.com/documentation/pdfkit)
- [iOS 人機界面指南](https://developer.apple.com/design/human-interface-guidelines/)

---

**最後更新**: 2026-03-15
**版本**: 1.0.0 Demo