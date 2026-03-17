import SwiftUI
import QuickLook

struct QuoteDetailView: View {
    let quote: Quote
    @ObservedObject var viewModel: QuoteViewModel
    @State private var showingShareSheet = false
    @State private var showingQuickLook = false
    @State private var quickLookURL: URL?
    @State private var showingAddItem = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                customerInfoSection
                itemsSection
                totalsSection
                notesSection
                actionsSection
            }
            .padding()
        }
        .navigationTitle("報價單詳情")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddItem) {
            AddQuoteItemView(viewModel: viewModel)
        }
        .sheet(isPresented: $showingShareSheet) {
            if let url = generatePDF() {
                ShareSheet(items: [url])
            }
        }
        .sheet(isPresented: $showingQuickLook) {
            if let url = quickLookURL {
                QuickLookPreview(url: url)
            }
        }
    }
    
    private var customerInfoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("客戶資訊")
                .font(.headline)
            
            InfoRow(label: "客戶名稱", value: quote.customerName)
            InfoRow(label: "聯絡電話", value: quote.customerPhone)
            InfoRow(label: "電子郵件", value: quote.customerEmail)
            InfoRow(label: "工程地址", value: quote.projectAddress)
            InfoRow(label: "報價日期", value: formatDate(quote.creationDate))
            InfoRow(label: "有效期限", value: formatDate(quote.validUntil))
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var itemsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("報價項目")
                    .font(.headline)
                Spacer()
                Button(action: { showingAddItem = true }) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            
            ForEach(quote.items) { item in
                QuoteItemRow(item: item)
            }
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var totalsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("費用總計")
                .font(.headline)
            
            HStack {
                Text("小計")
                Spacer()
                Text("$\(String(format: "%.2f", quote.subtotal))")
            }
            
            HStack {
                Text("稅額 (\(Int(quote.taxRate * 100))%)")
                Spacer()
                Text("$\(String(format: "%.2f", quote.taxAmount))")
            }
            
            Divider()
            
            HStack {
                Text("總計")
                    .font(.headline)
                Spacer()
                Text("$\(String(format: "%.2f", quote.total))")
                    .font(.headline)
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("備註")
                .font(.headline)
            
            Text(quote.notes.isEmpty ? "無備註" : quote.notes)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            Button(action: {
                if let url = generatePDF() {
                    quickLookURL = url
                    showingQuickLook = true
                }
            }) {
                Label("預覽 PDF", systemImage: "doc.text")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Button(action: {
                showingShareSheet = true
            }) {
                Label("分享 PDF", systemImage: "square.and.arrow.up")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
            
            Picker("狀態", selection: Binding(
                get: { quote.status },
                set: { newValue in
                    viewModel.updateQuoteStatus(newValue)
                }
            )) {
                ForEach(QuoteStatus.allCases, id: \.self) { status in
                    Text(status.rawValue).tag(status)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
        }
    }
    
    private func generatePDF() -> URL? {
        return PDFService.shared.generateQuotePDF(quote: quote)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        formatter.locale = Locale(identifier: "zh_TW")
        return formatter.string(from: date)
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.medium)
        }
    }
}

struct QuoteItemRow: View {
    let item: QuoteItem
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.description)
                    .font(.subheadline)
                Text("\(item.quantity) \(item.unit) × $\(item.unitPrice)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text("$\(String(format: "%.2f", item.total))")
                .fontWeight(.semibold)
        }
        .padding(.vertical, 4)
    }
}

struct QuickLookPreview: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> QLPreviewController {
        let controller = QLPreviewController()
        controller.dataSource = context.coordinator
        return controller
    }
    
    func updateUIViewController(_ uiViewController: QLPreviewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        return Coordinator(url: url)
    }
    
    class Coordinator: NSObject, QLPreviewControllerDataSource {
        let url: URL
        
        init(url: URL) {
            self.url = url
        }
        
        func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
            return 1
        }
        
        func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
            return url as QLPreviewItem
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}