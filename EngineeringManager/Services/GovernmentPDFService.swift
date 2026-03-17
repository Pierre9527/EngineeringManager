import UIKit
import PDFKit

class GovernmentPDFService {
    static let shared = GovernmentPDFService()
    
    private init() {}
    
    func generateQuotePDF(quote: GovernmentQuote) -> URL? {
        print("GovernmentPDFService: 開始生成政府報價單PDF，報價單號: \(quote.quoteNumber)")
        
        let pdfMetaData = [
            kCGPDFContextCreator: "工程管理系統",
            kCGPDFContextAuthor: "工程管理",
            kCGPDFContextTitle: "報價單 \(quote.quoteNumber) - \(quote.customerUnit)"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        print("GovernmentPDFService: 開始繪製PDF內容")
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            // 頂部標題區域
            let title = "報價單"
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.black
            ]
            let titleSize = title.size(withAttributes: titleAttributes)
            title.draw(at: CGPoint(x: (pageRect.width - titleSize.width) / 2, y: 20), withAttributes: titleAttributes)
            print("GovernmentPDFService: 繪製標題完成")
            
            // 政府採購資訊
            var yPosition: CGFloat = 60
            
            let procurementInfo = """
            政府採購案號: \(quote.procurementCaseNumber)
            機關名稱: \(quote.customerUnit)
            客戶名稱: \(quote.customerName)
            聯絡人: \(quote.customerContact)
            聯絡電話: \(quote.customerPhone)
            電子郵件: \(quote.customerEmail)
            工程地址: \(quote.projectAddress)
            報價日期: \(self.formatDate(quote.creationDate))
            有效期限: \(self.formatDate(quote.validUntil))
            報價單號: \(quote.quoteNumber)
            案件類型: \(quote.governmentStandard.rawValue)
            """
            
            let infoAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 11),
                .foregroundColor: UIColor.black
            ]
            
            procurementInfo.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: infoAttributes)
            yPosition += 150
            
            // 公司資訊
            yPosition += 10
            let companyTitle = "投標廠商資訊:"
            let companyTitleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]
            companyTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: companyTitleAttributes)
            yPosition += 20
            
            let companyInfo = """
            公司名稱: \(quote.companyInfo.companyName)
            統一編號: \(quote.companyInfo.companyRegistrationNumber)
            資本額: \(quote.companyInfo.companyCapital)
            公司地址: \(quote.companyInfo.companyAddress)
            電話: \(quote.companyInfo.companyPhone)
            傳真: \(quote.companyInfo.companyFax)
            電子郵件: \(quote.companyInfo.companyEmail)
            資格證書: \(quote.companyInfo.qualificationCertificate)
            資格等級: \(quote.companyInfo.qualificationLevel)
            資格日期: \(self.formatDate(quote.companyInfo.qualificationDate))
            資格到期: \(self.formatDate(quote.companyInfo.qualificationExpiry))
            """
            
            companyInfo.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: infoAttributes)
            yPosition += 140
            
            // 工程說明
            yPosition += 10
            let projectTitle = "工程說明:"
            projectTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: companyTitleAttributes)
            yPosition += 20
            
            let projectDescription = quote.projectDescription
            projectDescription.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: infoAttributes)
            yPosition += 60
            
            // 報價項目表格
            yPosition += 20
            let itemsTitle = "報價明細:"
            itemsTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: companyTitleAttributes)
            yPosition += 20
            
            let tableHeader = ["項次", "項目名稱", "規格說明", "數量", "單位", "單價", "小計"]
            let columnWidths: [CGFloat] = [40, 150, 120, 50, 40, 70, 70]
            var xPosition: CGFloat = 50
            
            for (index, header) in tableHeader.enumerated() {
                let headerAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 10),
                    .foregroundColor: UIColor.black
                ]
                header.draw(at: CGPoint(x: xPosition, y: yPosition), withAttributes: headerAttributes)
                xPosition += columnWidths[index]
            }
            
            yPosition += 20
            
            let separatorPath = UIBezierPath()
            separatorPath.move(to: CGPoint(x: 50, y: yPosition))
            separatorPath.addLine(to: CGPoint(x: 545, y: yPosition))
            separatorPath.stroke()
            yPosition += 5
            
            for item in quote.items {
                let itemNumber = item.itemNumber
                let itemDescription = item.description
                let specification = item.specification
                let quantityText = String(format: "%.2f", item.quantity)
                let unitText = item.unit
                let priceText = String(format: "$%.2f", item.unitPrice)
                let totalText = String(format: "$%.2f", item.total)
                
                let itemAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 9),
                    .foregroundColor: UIColor.black
                ]
                
                xPosition = 50
                [itemNumber, itemDescription, specification, quantityText, unitText, priceText, totalText].forEach { text in
                    text.draw(at: CGPoint(x: xPosition, y: yPosition), withAttributes: itemAttributes)
                    xPosition += columnWidths[xPosition == 50 ? 0 : (xPosition - 50) / 80 + 1]
                }
                yPosition += 18
            }
            
            yPosition += 15
            
            // 保固及保證金
            yPosition += 10
            let guaranteeTitle = "保固及保證金:"
            guaranteeTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: companyTitleAttributes)
            yPosition += 20
            
            let guaranteeInfo = """
            保險金額: $\(String(format: "%.2f", quote.insuranceAmount))
            保證金額: $\(String(format: "%.2f", quote.guaranteeAmount))
            稅率: \(Int(quote.taxRate * 100))%
            稅額: $\(String(format: "%.2f", quote.taxAmount))
            """
            
            guaranteeInfo.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: infoAttributes)
            yPosition += 80
            
            // 金額總計
            yPosition += 10
            let summaryText = """
            小計: $\(String(format: "%.2f", quote.subtotal))
            稅額: $\(String(format: "%.2f", quote.taxAmount))
            保險: $\(String(format: "%.2f", quote.insuranceAmount))
            保證: $\(String(format: "%.2f", quote.guaranteeAmount))
            總計: $\(String(format: "%.2f", quote.total))
            """
            
            let summaryAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 14),
                .foregroundColor: UIColor.black
            ]
            
            summaryText.draw(at: CGPoint(x: 400, y: yPosition), withAttributes: summaryAttributes)
            yPosition += 60
            
            // 備註
            if !quote.notes.isEmpty {
                yPosition += 10
                let notesTitle = "備註:"
                notesTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: companyTitleAttributes)
                
                yPosition += 20
                let notesContentAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 10),
                    .foregroundColor: UIColor.black
                ]
                quote.notes.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: notesContentAttributes)
            }
            
            // 政府標準聲明
            yPosition += 40
            let standardDeclaration = """
            本報價單依據政府採購法及相關規定辦理
            報價有效期: \(Int((quote.validUntil.timeIntervalSince1970 - quote.creationDate.timeIntervalSince1970) / 86400)) 天
            報價狀態: \(quote.status.rawValue)
            """
            
            let declarationAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 9),
                .foregroundColor: UIColor.gray
            ]
            
            standardDeclaration.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: declarationAttributes)
        }
        
        print("GovernmentPDFService: PDF繪製完成，數據大小: \(data.count) bytes")
        
        let tempDir = FileManager.default.temporaryDirectory
        let pdfURL = tempDir.appendingPathComponent("Government_Quote_\(quote.quoteNumber).pdf")
        
        print("GovernmentPDFService: 保存PDF到: \(pdfURL.path)")
        
        do {
            try data.write(to: pdfURL)
            print("GovernmentPDFService: PDF保存成功")
            return pdfURL
        } catch {
            print("GovernmentPDFService: PDF保存失敗: \(error)")
            return nil
        }
    }
    
    func generateReportPDF(report: ConstructionReport, projectName: String) -> URL? {
        print("GovernmentPDFService: 開始生成施工報表PDF，報表號: \(report.reportNumber)")
        
        let pdfMetaData = [
            kCGPDFContextCreator: "工程管理系統",
            kCGPDFContextAuthor: "工程管理",
            kCGPDFContextTitle: "\(report.reportType.rawValue) - \(report.reportNumber)"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        print("GovernmentPDFService: 開始繪製PDF內容")
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            // 標題
            let title = "\(report.reportType.rawValue) - \(projectName)"
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 20),
                .foregroundColor: UIColor.black
            ]
            let titleSize = title.size(withAttributes: titleAttributes)
            title.draw(at: CGPoint(x: (pageRect.width - titleSize.width) / 2, y: 20), withAttributes: titleAttributes)
            
            var yPosition: CGFloat = 60
            
            // 報表資訊
            let reportInfo = """
            報表編號: \(report.reportNumber)
            報表日期: \(self.formatDate(report.reportDate))
            報表類型: \(report.reportType.rawValue)
            報表標題: \(report.reportTitle)
            項目編號: \(report.projectNumber)
            機關名稱: \(report.customerUnit)
            客戶名稱: \(report.customerName)
            承包商: \(report.contractor)
            監工: \(report.supervisor)
            """
            
            let infoAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 10),
                .foregroundColor: UIColor.black
            ]
            
            reportInfo.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: infoAttributes)
            yPosition += 100
            
            // 天氣資訊
            yPosition += 10
            let weatherTitle = "天氣狀況:"
            let weatherTitleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]
            weatherTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: weatherTitleAttributes)
            
            let weatherInfo = """
            天氣狀況: \(report.weatherCondition)
            溫度: \(report.temperature)
            風速: \(report.windSpeed)
            """
            
            weatherInfo.draw(at: CGPoint(x: 50, y: yPosition + 20), withAttributes: infoAttributes)
            yPosition += 80
            
            // 人員及設備
            yPosition += 10
            let personnelTitle = "人員及設備:"
            personnelTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: weatherTitleAttributes)
            
            let personnelInfo = """
            總人數: \(report.workersCount)人
            設備數量: \(report.equipmentCount)台
            """
            
            personnelInfo.draw(at: CGPoint(x: 50, y: yPosition + 20), withAttributes: infoAttributes)
            yPosition += 80
            
            // 工作進度
            yPosition += 10
            let progressTitle = "工作進度:"
            progressTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: weatherTitleAttributes)
            
            yPosition += 20
            let workCompletedAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 10),
                .foregroundColor: UIColor.black
            ]
            report.workCompleted.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: workCompletedAttributes)
            yPosition += 60
            
            // 使用材料
            yPosition += 10
            let materialsTitle = "使用材料:"
            materialsTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: weatherTitleAttributes)
            
            yPosition += 20
            if report.materialsUsed.isEmpty {
                "無材料記錄".draw(at: CGPoint(x: 50, y: yPosition), withAttributes: workCompletedAttributes)
            } else {
                let materialsText = report.materialsUsed.map { material in
                    "\(material.materialName): \(material.quantity) \(material.unit) × $\(material.unitCost) = $\(material.totalCost)"
                }.joined(separator: "\n")
                materialsText.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: workCompletedAttributes)
            }
            yPosition += 80
            
            // 問題與改善
            yPosition += 10
            let issuesTitle = "問題與改善:"
            issuesTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: weatherTitleAttributes)
            
            yPosition += 20
            report.issuesEncountered.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: workCompletedAttributes)
            yPosition += 60
            
            // 安全檢查
            yPosition += 10
            let safetyTitle = "安全檢查:"
            safetyTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: weatherTitleAttributes)
            
            let safetyInfo = """
            安全檢查: \(report.safetyCheck.safetyInspection)
            安全隱患: \(report.safetyCheck.safetyHazards)
            安全措施: \(report.safetyCheck.safetyMeasures)
            安全訓練: \(report.safetyCheck.safetyTraining)
            安全設備: \(report.safetyCheck.safetyEquipment)
            """
            
            safetyInfo.draw(at: CGPoint(x: 50, y: yPosition + 20), withAttributes: infoAttributes)
            yPosition += 120
            
            // 品質檢查
            yPosition += 10
            let qualityTitle = "品質檢查:"
            qualityTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: weatherTitleAttributes)
            
            let qualityInfo = """
            品質檢查: \(report.qualityCheck.qualityInspection)
            品質問題: \(report.qualityCheck.qualityIssues)
            品質措施: \(report.qualityCheck.qualityMeasures)
            材料檢驗: \(report.qualityCheck.materialInspection)
            工作品質: \(report.qualityCheck.workmanship)
            """
            
            qualityInfo.draw(at: CGPoint(x: 50, y: yPosition + 20), withAttributes: infoAttributes)
            yPosition += 120
            
            // 環境檢查
            yPosition += 10
            let environmentalTitle = "環境檢查:"
            environmentalTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: weatherTitleAttributes)
            
            let environmentalInfo = """
            環境檢查: \(report.environmentalCheck.environmentalInspection)
            環境問題: \(report.environmentalCheck.environmentalIssues)
            環境措施: \(report.environmentalCheck.environmentalMeasures)
            廢棄物處理: \(report.environmentalCheck.wasteDisposal)
            噪音管制: \(report.environmentalCheck.noiseControl)
            """
            
            environmentalInfo.draw(at: CGPoint(x: 50, y: yPosition + 20), withAttributes: infoAttributes)
            yPosition += 120
            
            // 明日計劃
            yPosition += 10
            let nextDayTitle = "明日計劃:"
            nextDayTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: weatherTitleAttributes)
            
            yPosition += 20
            report.nextDayPlan.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: workCompletedAttributes)
            yPosition += 60
            
            // 政府標準聲明
            yPosition += 20
            let standardDeclaration = """
            本報表依據政府公共工程管理規定填報
            報表狀態: \(report.approvalStatus.rawValue)
            """
            
            let declarationAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 9),
                .foregroundColor: UIColor.gray
            ]
            
            standardDeclaration.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: declarationAttributes)
        }
        
        print("GovernmentPDFService: PDF繪製完成，數據大小: \(data.count) bytes")
        
        let tempDir = FileManager.default.temporaryDirectory
        let pdfURL = tempDir.appendingPathComponent("Government_Report_\(report.reportNumber).pdf")
        
        print("GovernmentPDFService: 保存PDF到: \(pdfURL.path)")
        
        do {
            try data.write(to: pdfURL)
            print("GovernmentPDFService: PDF保存成功")
            return pdfURL
        } catch {
            print("GovernmentPDFService: PDF保存失敗: \(error)")
            return nil
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        formatter.locale = Locale(identifier: "zh_TW")
        return formatter.string(from: date)
    }
    
    private func formatMaterials(_ materials: [MaterialUsage]) -> String {
        guard !materials.isEmpty else { return "無" }
        
        return materials.map { material in
            "\(material.materialName): \(material.quantity) \(material.unit) × $\(material.unitCost) = $\(material.totalCost)"
        }.joined(separator: "\n")
    }
}
