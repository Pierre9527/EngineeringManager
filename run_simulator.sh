#!/bin/bash

echo "========================================="
echo "  工程管理系統 - 模擬器運行腳本"
echo "========================================="
echo ""

PROJECT_DIR="/Users/pierre/Documents/trae_projects/EngineeringManager"
PROJECT_NAME="EngineeringManager"
SCHEME_NAME="EngineeringManager"

cd "$PROJECT_DIR"

echo "步驟 1: 檢查 Xcode 項目..."
if [ ! -f "$PROJECT_NAME.xcodeproj/project.pbxproj" ]; then
    echo "❌ 錯誤: 找不到 Xcode 項目文件"
    exit 1
fi
echo "✅ Xcode 項目文件存在"
echo ""

echo "步驟 2: 列出可用的模擬器..."
xcrun simctl list devices available | grep -E "iPhone|iPad" | head -10
echo ""

echo "步驟 3: 構建項目..."
echo "正在編譯項目，請稍候..."
xcodebuild -project "$PROJECT_NAME.xcodeproj" \
    -scheme "$SCHEME_NAME" \
    -sdk iphonesimulator \
    -destination 'platform=iOS Simulator,name=iPhone 15,OS=latest' \
    clean build 2>&1 | grep -E "error:|warning:|BUILD SUCCEEDED|BUILD FAILED"

BUILD_RESULT=${PIPESTATUS[0]}

if [ $BUILD_RESULT -eq 0 ]; then
    echo ""
    echo "✅ 構建成功！"
    echo ""
    echo "步驟 4: 在模擬器中運行..."
    echo "正在啟動模擬器並運行應用..."
    
    # 打開 Xcode 並運行
    open -a Xcode "$PROJECT_NAME.xcodeproj"
    
    echo ""
    echo "========================================="
    echo "✅ Xcode 已打開！"
    echo ""
    echo "接下來請在 Xcode 中："
    echo "1. 選擇模擬器（點擊頂部設備選擇器）"
    echo "2. 選擇 'iPhone 15' 或其他可用模擬器"
    echo "3. 按 Cmd + R 運行應用"
    echo ""
    echo "或者，你可以："
    echo "- 在 Xcode 中點擊播放按鈕 ▶️"
    echo "- 使用菜單: Product > Run"
    echo "========================================="
else
    echo ""
    echo "❌ 構建失敗"
    echo ""
    echo "可能的解決方案："
    echo "1. 檢查是否有編譯錯誤"
    echo "2. 確保所有 Swift 文件都在正確的位置"
    echo "3. 嘗試在 Xcode 中打開項目並查看詳細錯誤"
    echo ""
    echo "要在 Xcode 中打開項目，請運行："
    echo "open $PROJECT_NAME.xcodeproj"
fi