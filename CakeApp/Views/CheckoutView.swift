//
//  CheckoutView.swift
//  CakeApp
//
//  Created by minii on 18/10/1447 AH.
//

import SwiftUI

struct CheckoutView: View {
    let product: Product
    
    @State private var name = ""
    @State private var phone = ""
    @State private var notes = ""
    @State private var successMessage: String?
    @State private var errorMessage: String?
    @State private var isSubmitting = false
    
    var body: some View {
        Form {
            Section(header: Text("المنتج")) {
                Text(product.item_name)
                Text("\(product.price, specifier: "%.2f") SAR")
            }
            
            Section(header: Text("بياناتك")) {
                TextField("الاسم", text: $name)
                TextField("الجوال", text: $phone)
                    .keyboardType(.phonePad)
                TextField("ملاحظات", text: $notes)
            }
            
            Button("تأكيد الطلب") {
                submitOrder()
            }
            .disabled(
                isSubmitting ||
                name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                phone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            )
            
            if isSubmitting {
                ProgressView("جاري إرسال الطلب...")
            }
            
            if let successMessage {
                Text(successMessage)
                    .foregroundColor(.green)
            }
            
            if let errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
            }
        }
        .navigationTitle("إتمام الطلب")
    }
    
    private func submitOrder() {
        isSubmitting = true
        successMessage = nil
        errorMessage = nil
        
        let order = CreateOrderRequest(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: phone.trimmingCharacters(in: .whitespacesAndNewlines),
            cake: product.item_code,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        APIService.shared.createOrder(order: order) { result in
            isSubmitting = false
            
            switch result {
            case .success:
                successMessage = "تم إرسال الطلب بنجاح"
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
    }
}
