import SwiftUI

struct AddQuoteItemView: View {
    @ObservedObject var viewModel: QuoteViewModel
    @Environment(\.presentationMode) var presentationMode
    
    @State private var description = ""
    @State private var quantity = 1.0
    @State private var unitPrice = 0.0
    @State private var unit = "項"
    
    private let units = ["項", "個", "台", "套", "米", "平方公尺", "公斤", "小時", "天"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("項目資訊")) {
                    TextField("項目描述", text: $description)
                    
                    HStack {
                        Text("數量")
                        Spacer()
                        TextField("數量", value: $quantity, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    Picker("單位", selection: $unit) {
                        ForEach(units, id: \.self) { unit in
                            Text(unit).tag(unit)
                        }
                    }
                    
                    HStack {
                        Text("單價")
                        Spacer()
                        TextField("單價", value: $unitPrice, format: .currency(code: "TWD"))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                }
                
                if quantity > 0 && unitPrice > 0 {
                    Section(header: Text("小計")) {
                        HStack {
                            Text("總計")
                            Spacer()
                            Text("$\(String(format: "%.2f", quantity * unitPrice))")
                                .fontWeight(.semibold)
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .navigationTitle("添加項目")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("添加") {
                        addItem()
                    }
                    .disabled(description.isEmpty || quantity <= 0 || unitPrice <= 0)
                }
            }
        }
    }
    
    private func addItem() {
        viewModel.addItemToCurrentQuote(
            description: description,
            quantity: quantity,
            unitPrice: unitPrice,
            unit: unit
        )
        presentationMode.wrappedValue.dismiss()
    }
}