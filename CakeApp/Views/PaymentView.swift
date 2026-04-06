//
//  PaymentView.swift
//  CakeApp
//
//  Created by Codex on 19/10/1447 AH.
//

import SwiftUI

struct PaymentView: View {
    @State private var search = ""
    @State private var customers: [Customer] = []
    @State private var selectedCustomer: Customer?
    @State private var invoices: [Invoice] = []
    @State private var selectedInvoice: Invoice?
    @State private var amount = ""
    @State private var isSearching = false
    @State private var isLoadingInvoices = false
    @State private var isSubmitting = false
    @State private var successMessage: String?
    @State private var errorMessage: String?

    var body: some View {
        List {
            Section("العميل") {
                TextField("ابحث عن عميل", text: $search)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onChange(of: search) { _, newValue in
                        searchCustomers(query: newValue)
                    }

                if isSearching {
                    ProgressView("جاري البحث...")
                }

                ForEach(customers) { customer in
                    Button {
                        selectCustomer(customer)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(customer.customer_name)
                                    .foregroundColor(.primary)
                                Text(customer.name)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            if selectedCustomer?.id == customer.id {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                }

                if let selectedCustomer {
                    Text("العميل المحدد: \(selectedCustomer.customer_name)")
                        .font(.subheadline)
                }
            }

            if selectedCustomer != nil {
                Section("الفواتير") {
                    if isLoadingInvoices {
                        ProgressView("جاري جلب الفواتير...")
                    } else if invoices.isEmpty {
                        Text("لا توجد فواتير مستحقة لهذا العميل")
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(invoices) { invoice in
                            Button {
                                selectedInvoice = invoice
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(invoice.name)
                                        .foregroundColor(.primary)
                                    Text("المتبقي: \(invoice.outstanding_amount, specifier: "%.2f")")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                            }

                            if selectedInvoice?.id == invoice.id {
                                Text("تم اختيار هذه الفاتورة")
                                    .font(.caption)
                                    .foregroundColor(.green)
                            }
                        }
                    }
                }
            }

            Section("الدفع") {
                TextField("المبلغ", text: $amount)
                    .keyboardType(.decimalPad)

                Button("تسجيل الدفع") {
                    submitPayment()
                }
                .disabled(isSubmitDisabled)

                if isSubmitting {
                    ProgressView("جاري تسجيل الدفع...")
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
        }
        .navigationTitle("الدفعات")
    }

    private var isSubmitDisabled: Bool {
        selectedCustomer == nil || Double(amount) == nil || (Double(amount) ?? 0) <= 0 || isSubmitting
    }

    private func searchCustomers(query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)

        successMessage = nil
        errorMessage = nil

        guard !trimmedQuery.isEmpty else {
            customers = []
            selectedCustomer = nil
            invoices = []
            selectedInvoice = nil
            isSearching = false
            return
        }

        isSearching = true

        APIService.shared.searchCustomers(query: trimmedQuery) { result in
            isSearching = false

            switch result {
            case .success(let customers):
                self.customers = customers
            case .failure(let error):
                self.customers = []
                errorMessage = error.localizedDescription
            }
        }
    }

    private func selectCustomer(_ customer: Customer) {
        selectedCustomer = customer
        selectedInvoice = nil
        successMessage = nil
        errorMessage = nil
        invoices = []
        isLoadingInvoices = true

        APIService.shared.fetchInvoices(customer: customer.name) { result in
            isLoadingInvoices = false

            switch result {
            case .success(let invoices):
                self.invoices = invoices.filter { $0.outstanding_amount > 0 }
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
    }

    private func submitPayment() {
        guard let selectedCustomer, let amountValue = Double(amount), amountValue > 0 else { return }

        isSubmitting = true
        successMessage = nil
        errorMessage = nil

        APIService.shared.createPayment(
            customer: selectedCustomer.name,
            amount: amountValue,
            invoice: selectedInvoice?.name
        ) { result in
            isSubmitting = false

            switch result {
            case .success:
                successMessage = "تم تسجيل الدفع بنجاح"
                amount = ""
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
    }
}
