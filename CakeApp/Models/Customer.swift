//
//  Customer.swift
//  CakeApp
//
//  Created by Codex on 19/10/1447 AH.
//

import Foundation

struct CustomerResponse: Codable {
    let data: [Customer]
}

struct Customer: Codable, Identifiable {
    var id: String { name }

    let name: String
    let customer_name: String
}
