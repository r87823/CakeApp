//
//  Order.swift
//  CakeApp
//
//  Created by minii on 18/10/1447 AH.
//

import Foundation

struct CreateOrderRequest: Codable {
    let name: String
    let phone: String
    let cake: String
    let notes: String
}
