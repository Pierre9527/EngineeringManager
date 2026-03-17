import SwiftUI

struct GovernmentCreateQuoteView: View {
    @Environment(\.presentationMode) var presentationMode
    let onCreate: ((GovernmentQuote) -> Void)?
    
    @State private var customerName = ""
    @State private var customerUnit = ""
    @State private var customerContact = ""
    @State private var customerPhone = ""
    @State private var customerEmail = ""
    @State private var projectAddress = ""
    @State private var projectDescription = ""
    @State private var validUntil = Calendar.current.date(byAdding: .day, value: 30, to: Date())!
    @State private var items: [QuoteItem] = []
    @State private var showingAddItem = false
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("客戶資訊")) {
                    TextField("機關名稱", text: $customerUnit)
                    TextField("客戶名稱", text: $customerName)
                    TextField("聯絡人", text: $customerContact)
                    TextField("聯絡電話", text: $customerPhone)
                        .keyboardType(.phonePad)
                    TextField("電子郵件", text: $customerEmail)
                        .keyboardType(.emailAddress)
                    TextField("工程地址", text: $projectAddress)
                }
                
                Section(header: Text("工程說明")) {
                    TextField("工程描述", text: $projectDescription, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section(header: Text("報價項目")) {
                    if items.isEmpty {
                        Text("暫無報價項目")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(items) { item in
                            QuoteItemRow(item: item)
                        }
                    }
                    
                    Button(action: { showingAddItem = true }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                            Text("添加報價項目")
                        }
                    }
                }
            }
            .navigationTitle("新建報價單")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("創建") {
                        createQuote()
                    }
                    .disabled(customerName.isEmpty || projectAddress.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddItem) {
                GovernmentAddQuoteItemView { newItem in
                    items.append(newItem)
                }
            }
        }
    }
    
    private func createQuote() {
        var newQuote = GovernmentQuote(
            customerName: customerName,
            customerUnit: customerUnit,
            customerContact: customerContact,
            customerPhone: customerPhone,
            customerEmail: customerEmail,
            projectAddress: projectAddress,
            validUntil: validUntil,
            projectDescription: projectDescription
        )
        
        newQuote.items = items
        newQuote.calculateTotals()
        
        onCreate?(newQuote)
        presentationMode.wrappedValue.dismiss()
    }
}

struct GovernmentQuoteRowView: View {
    let quote: GovernmentQuote
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(quote.status.rawValue)
                    .font(.headline)
                Spacer()
                Text(formatDate(quote.creationDate))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Text(quote.quoteNumber)
                    .font(.subheadline)
                Spacer()
                Text("$\(String(format: "%.2f", quote.total))")
                    .font(.headline)
                    .foregroundColor(.blue)
            }
            
            Text(quote.customerName)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(quote.projectAddress)
                .font(.caption2)
                .foregroundColor(.tertiary)
                .lineLimit(1)
        }
        .padding(.vertical, 4)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter.string(from: date)
    }
}

struct GovernmentQuoteDetailView: View {
    let quote: GovernmentQuote
    @State private var showingShareSheet = false
    @State private var showingQuickLook = false
    @State private var quickLookURL: URL?
    @State private var showingAddItem = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                customerInfoSection
                companyInfoSection
                projectDescriptionSection
                itemsSection
                totalsSection
                guaranteeSection
                notesSection
                actionsSection
            }
            .padding()
        }
        .navigationTitle("報價單詳情")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddItem) {
            GovernmentAddQuoteItemView { newItem in
                quote.items.append(newItem)
                quote.calculateTotals()
            }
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
            
            InfoRow(label: "機關名稱", value: quote.customerUnit)
            InfoRow(label: "客戶名稱", value: quote.customerName)
            InfoRow(label: "聯絡人", value: quote.customerContact)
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
    
    private var companyInfoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("投標廠商資訊")
                .font(.headline)
            
            InfoRow(label: "公司名稱", value: quote.companyInfo.companyName)
            InfoRow(label: "統一編號", value: quote.companyInfo.companyRegistrationNumber)
            InfoRow(label: "資本額", value: quote.companyInfo.companyCapital)
            InfoRow(label: "公司地址", value: quote.companyInfo.companyAddress)
            InfoRow(label: "電話", value: quote.companyInfo.companyPhone)
            InfoRow(label: "資格證書", value: quote.companyInfo.qualificationCertificate)
            InfoRow(label: "資格等級", value: quote.companyInfo.qualificationLevel)
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(10)
    }
    
    private var projectDescriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("工程說明")
                .font(.headline)
            
            Text(quote.projectDescription.isEmpty ? "無工程說明" : quote.projectDescription)
                .foregroundColor(.secondary)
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
    
    private var guaranteeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("保固及保證金")
                .font(.headline)
            
            HStack {
                Text("保險金額")
                Spacer()
                Text("$\(String(format: "%.2f", quote.insuranceAmount))")
            }
            
            HStack {
                Text("保證金額")
                Spacer()
                Text("$\(String(format: "%.2f", quote.guaranteeAmount))")
            }
            
            HStack {
                Text("保固期限")
                Spacer()
                Text("2年")
            }
        }
        .padding()
        .background(Color.green.opacity(0.1))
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
                    // 更新狀態邏輯
                }
            )) {
                ForEach(GovernmentQuoteStatus.allCases, id: \.self) { status in
                    Text(status.rawValue).tag(status)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
        }
    }
    
    private func generatePDF() -> URL? {
        return GovernmentPDFService.shared.generateQuotePDF(quote: quote)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日"
        formatter.locale = Locale(identifier: "zh_TW")
        return formatter.string(from: date)
    }
}

struct GovernmentAddQuoteItemView: View {
    let onAdd: (QuoteItem) -> Void
    @Environment(\.presentationMode) var presentationMode
    
    @State private var itemNumber = ""
    @State private var description = ""
    @State private var specification = ""
    @State private var quantity = ""
    @State private var unitPrice = ""
    @State private var unit = "個"
    @State private var unitRate = "基本"
    @State private var source = "自購"
    @State private var note = ""
    
    private let units = ["個", "台", "套", "米", "平方公尺", "公斤", "包", "升", "項", "日"]
    private let unitRates = ["基本", "特殊", "加價", "減價"]
    private let sources = ["自購", "甲方供應", "指定品牌", "參考規範"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("項目資訊")) {
                    TextField("項次", text: $itemNumber)
                        .keyboardType(.numberPad)
                    TextField("項目名稱", text: $description)
                    TextField("規格說明", text: $specification, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section(header: Text("數量及價格")) {
                    HStack {
                        Text("數量")
                        Spacer()
                        TextField("數量", text: $quantity)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text("單價")
                        Spacer()
                        TextField("單價", text: $unitPrice)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    Picker("單位", selection: $unit) {
                        ForEach(units, id: \.self) { unit in
                            Text(unit).tag(unit)
                        }
                    }
                    
                    Picker("單價類別", selection: $unitRate) {
                        ForEach(unitRates, id: \.self) { rate in
                            Text(rate).tag(rate)
                        }
                    }
                    
                    Picker("來源", selection: $source) {
                        ForEach(sources, id: \.self) { src in
                            Text(src).tag(src)
                        }
                    }
                }
                
                Section(header: Text("備註")) {
                    TextField("備註", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("添加報價項目")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("添加") {
                        addQuoteItem()
                    }
                    .disabled(description.isEmpty || quantity.isEmpty || unitPrice.isEmpty)
                }
            }
        }
    }
    
    private func addQuoteItem() {
        guard let qty = Double(quantity),
              let price = Double(unitPrice) else { return }
        
        let newItem = QuoteItem(
            itemNumber: itemNumber,
            description: description,
            specification: specification,
            quantity: qty,
            unitPrice: price,
            unit: unit,
            unitRate: unitRate,
            source: source,
            note: note
        )
        
        onAdd(newItem)
        presentationMode.wrappedValue.dismiss()
    }
}

struct QuoteItemRow: View {
    let item: QuoteItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(item.itemNumber)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text(item.unitRate)
                    .font(.caption2)
                    .foregroundColor(.tertiary)
            }
            
            Text(item.description)
                .font(.subheadline)
            
            Text(item.specification)
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack {
                Text("\(item.quantity) \(item.unit) × $\(item.unitPrice)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("$\(String(format: "%.2f", item.total))")
                    .fontWeight(.semibold)
            }
            
            if !item.note.isEmpty {
                Text("備註: \(item.note)")
                    .font(.caption2)
                    .foregroundColor(.tertiary)
            }
        }
        .padding(.vertical, 4)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(5)
    }
}

struct GovernmentQuoteStatus: String, Codable, CaseIterable {
    case draft = "草稿"
    case submitted = "已提交"
    case underReview = "審核中"
    case approved = "已批准"
    case rejected = "已拒絕"
    case awarded = "已決標"
    case completed = "已完成"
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
                .multilineTextAlignment(.trailing)
        }
    }
}
