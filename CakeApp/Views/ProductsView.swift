//
//  Untitled.swift
//  CakeApp
//
//  Created by minii on 18/10/1447 AH.
//

import SwiftUI

struct ProductsView: View {
    @State private var products: [Product] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    
    var body: some View {
        NavigationView {
            Group {
                if isLoading {
                    ProgressView("جاري تحميل المنتجات...")
                } else if let errorMessage {
                    ContentUnavailableView {
                        Label("تعذر تحميل المنتجات", systemImage: "wifi.exclamationmark")
                    } description: {
                        Text(errorMessage)
                    } actions: {
                        Button("إعادة المحاولة") {
                            loadProducts()
                        }
                    }
                } else if products.isEmpty {
                    ContentUnavailableView("لا توجد منتجات حاليًا", systemImage: "birthday.cake")
                } else {
                    List(products) { product in
                        NavigationLink(destination: CheckoutView(product: product)) {
                            VStack(alignment: .leading) {
                                Text(product.item_name)
                                    .font(.headline)
                                
                                Text("\(product.price, specifier: "%.2f") SAR")
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                }
            }
            .navigationTitle("الطرطات")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink("الدفعات") {
                        PaymentView()
                    }
                }
            }
            .onAppear {
                guard products.isEmpty, !isLoading else { return }
                loadProducts()
            }
        }
    }
    
    private func loadProducts() {
        isLoading = true
        errorMessage = nil
        
        APIService.shared.fetchProducts { result in
            isLoading = false
            
            switch result {
            case .success(let data):
                products = data
            case .failure(let error):
                products = []
                errorMessage = error.localizedDescription
            }
        }
    }
}
