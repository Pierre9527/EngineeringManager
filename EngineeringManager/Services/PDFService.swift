import UIKit
import PDFKit

class PDFService {
    static let shared = PDFService()
    
    private init() {}
    
    func generateQuotePDF(quote: Quote) -> URL? {
        let pdfMetaData = [
            kCGPDFContextCreator: "工程管理系統",
            kCGPDFContextAuthor: "工程管理",
            kCGPDFContextTitle: "報價單 \(quote.quoteNumber)"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            let title = "報價單"
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.black
            ]
            let titleSize = title.size(withAttributes: titleAttributes)
            title.draw(at: CGPoint(x: (pageRect.width - titleSize.width) / 2, y: 40), withAttributes: titleAttributes)
            
            var yPosition: CGFloat = 100
            
            let infoText = """
            報價單號: \(quote.quoteNumber)
            客戶名稱: \(quote.customerName)
            聯絡電話: \(quote.customerPhone)
            電子郵件: \(quote.customerEmail)
            工程地址: \(quote.projectAddress)
            報價日期: \(formatDate(quote.creationDate))
            有效期限: \(formatDate(quote.validUntil))
            狀態: \(quote.status.rawValue)
            """
            
            let infoAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]
            
            infoText.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: infoAttributes)
            yPosition += 140
            
            let tableHeader = ["項目描述", "數量", "單位", "單價", "小計"]
            let columnWidths: [CGFloat] = [200, 60, 60, 80, 80]
            var xPosition: CGFloat = 50
            
            for (index, header) in tableHeader.enumerated() {
                let headerAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 12),
                    .foregroundColor: UIColor.black
                ]
                header.draw(at: CGPoint(x: xPosition, y: yPosition), withAttributes: headerAttributes)
                xPosition += columnWidths[index]
            }
            
            yPosition += 25
            
            let separatorPath = UIBezierPath()
            separatorPath.move(to: CGPoint(x: 50, y: yPosition))
            separatorPath.addLine(to: CGPoint(x: 545, y: yPosition))
            separatorPath.stroke()
            yPosition += 10
            
            for item in quote.items {
                let itemText = item.description
                let quantityText = String(format: "%.2f", item.quantity)
                let unitText = item.unit
                let priceText = String(format: "$%.2f", item.unitPrice)
                let totalText = String(format: "$%.2f", item.total)
                
                let itemAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 10),
                    .foregroundColor: UIColor.black
                ]
                
                xPosition = 50
                [itemText, quantityText, unitText, priceText, totalText].forEach { text in
                    text.draw(at: CGPoint(x: xPosition, y: yPosition), withAttributes: itemAttributes)
                    xPosition += 80
                }
                yPosition += 20
            }
            
            yPosition += 20
            
            let summaryText = """
            小計: $\(String(format: "%.2f", quote.subtotal))
            稅率: \(Int(quote.taxRate * 100))%
            稅額: $\(String(format: "%.2f", quote.taxAmount))
            總計: $\(String(format: "%.2f", quote.total))
            """
            
            let summaryAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 14),
                .foregroundColor: UIColor.black
            ]
            
            summaryText.draw(at: CGPoint(x: 400, y: yPosition), withAttributes: summaryAttributes)
            
            if !quote.notes.isEmpty {
                yPosition += 80
                let notesTitle = "備註:"
                let notesAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 12),
                    .foregroundColor: UIColor.black
                ]
                notesTitle.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: notesAttributes)
                
                yPosition += 20
                let notesContentAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 10),
                    .foregroundColor: UIColor.black
                ]
                quote.notes.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: notesContentAttributes)
            }
        }
        
        let tempDir = FileManager.default.temporaryDirectory
        let pdfURL = tempDir.appendingPathComponent("Quote_\(quote.quoteNumber).pdf")
        
        do {
            try data.write(to: pdfURL)
            return pdfURL
        } catch {
            return nil
        }
    }
    
    func generateReportPDF(report: ConstructionReport, projectName: String) -> URL? {
        let pdfMetaData = [
            kCGPDFContextCreator: "工程管理系統",
            kCGPDFContextAuthor: "工程管理",
            kCGPDFContextTitle: "\(report.reportType.rawValue) - \(formatDate(report.reportDate))"
        ]
        
        let format = UIGraphicsPDFRendererFormat()
        format.documentInfo = pdfMetaData as [String: Any]
        
        let pageRect = CGRect(x: 0, y: 0, width: 595.2, height: 841.8)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect, format: format)
        
        let data = renderer.pdfData { context in
            context.beginPage()
            
            let title = "\(report.reportType.rawValue) - \(projectName)"
            let titleAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 20),
                .foregroundColor: UIColor.black
            ]
            let titleSize = title.size(withAttributes: titleAttributes)
            title.draw(at: CGPoint(x: (pageRect.width - titleSize.width) / 2, y: 40), withAttributes: titleAttributes)
            
            var yPosition: CGFloat = 100
            
            let reportInfo = """
            報告日期: \(formatDate(report.reportDate))
            報告類型: \(report.reportType.rawValue)
            天氣狀況: \(report.weatherCondition)
            工人數量: \(report.workersPresent)人
            """
            
            let infoAttributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]
            
            reportInfo.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: infoAttributes)
            yPosition += 80
            
            let sectionTitles = ["完成工作", "使用材料", "遇到的問題", "明日計劃"]
            let sectionContents = [report.workCompleted, formatMaterials(report.materialsUsed), report.issuesEncountered, report.nextDayPlan]
            
            for (_, (title, content)) in zip(sectionTitles, sectionContents).enumerated() {
                let titleAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.boldSystemFont(ofSize: 14),
                    .foregroundColor: UIColor.black
                ]
                title.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: titleAttributes)
                
                yPosition += 25
                let contentAttributes: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: 11),
                    .foregroundColor: UIColor.black
                ]
                content.draw(at: CGPoint(x: 50, y: yPosition), withAttributes: contentAttributes)
                yPosition += 60
            }
        }
        
        let tempDir = FileManager.default.temporaryDirectory
        let pdfURL = tempDir.appendingPathComponent("Report_\(report.reportDate.timeIntervalSince1970).pdf")
        
        do {
            try data.write(to: pdfURL)
            return pdfURL
        } catch {
            print("Error saving PDF: \(error)")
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