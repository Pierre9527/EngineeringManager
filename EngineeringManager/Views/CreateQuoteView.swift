import SwiftUI

struct CreateQuoteView: View {
    @ObservedObject var viewModel: QuoteViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var customerName = ""
    @State private var customerPhone = ""
    @State private var customerEmail = ""
    @State private var projectAddress = ""
    @State private var validUntil = Date()
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("客戶資訊")) {
                    TextField("客戶名稱", text: $customerName)
                    TextField("聯絡電話", text: $customerPhone)
                        .keyboardType(.phonePad)
                    TextField("電子郵件", text: $customerEmail)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                    TextField("工程地址", text: $projectAddress)
                }
                
                Section(header: Text("報價設定")) {
                    DatePicker("有效期限", selection: $validUntil, displayedComponents: .date)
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
                    .disabled(customerName.isEmpty || customerPhone.isEmpty)
                }
            }
        }
    }
    
    private func createQuote() {
        viewModel.createQuote(
            customerName: customerName,
            customerPhone: customerPhone,
            customerEmail: customerEmail,
            projectAddress: projectAddress,
            validUntil: validUntil
        )
        presentationMode.wrappedValue.dismiss()
    }
}