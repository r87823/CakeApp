//
//  Product.swift
//  CakeApp
//
//  Created by minii on 18/10/1447 AH.
//

import Foundation

struct ProductResponse: Codable {
    let data: [Product]
}

struct Product: Codable, Identifiable {
    var id: String { item_code }
    
    let item_code: String
    let item_name: String
    let price: Double
}
