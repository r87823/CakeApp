//
//  Invoice.swift
//  CakeApp
//
//  Created by minii on 19/10/1447 AH.
//

struct InvoiceResponse: Codable {
    let data: [Invoice]
}

struct Invoice: Codable, Identifiable {
    var id: String { name }
    
    let name: String
    let grand_total: Double
    let outstanding_amount: Double
}
