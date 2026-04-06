//
//  APIService.swift
//  CakeApp
//
//  Created by minii on 18/10/1447 AH.
//

import Foundation

final class APIService {
    static let shared = APIService()
    
    // ⚠️ عدّل IP حسب جهازك
    private let baseURL = "http://127.0.0.1:3000/api" // http://127.0.0.1:3000
    
    enum APIError: LocalizedError {
        case invalidURL
        case invalidResponse
        case serverError(statusCode: Int)
        case emptyData
        
        var errorDescription: String? {
            switch self {
            case .invalidURL:
                return "تعذر تكوين رابط الطلب."
            case .invalidResponse:
                return "الاستجابة من الخادم غير صالحة."
            case .serverError(let statusCode):
                return "الخادم أعاد خطأ برمز \(statusCode)."
            case .emptyData:
                return "لم يتم استلام بيانات من الخادم."
            }
        }
    }
    
    // MARK: - Fetch Products
    func fetchProducts(completion: @escaping (Result<[Product], Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/products") else {
            DispatchQueue.main.async {
                completion(.failure(APIError.invalidURL))
            }
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let response = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.invalidResponse))
                }
                return
            }
            
            guard 200 ..< 300 ~= response.statusCode else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.serverError(statusCode: response.statusCode)))
                }
                return
            }
            
            guard let data else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.emptyData))
                }
                return
            }
            
            Task { @MainActor in
                do {
                    let decoded = try JSONDecoder().decode(ProductResponse.self, from: data)
                    completion(.success(decoded.data))
                } catch {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
    
    // MARK: - Create Order
    func createOrder(order: CreateOrderRequest, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/orders") else {
            DispatchQueue.main.async {
                completion(.failure(APIError.invalidURL))
            }
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(order)
        } catch {
            DispatchQueue.main.async {
                completion(.failure(error))
            }
            return
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let response = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.invalidResponse))
                }
                return
            }
            
            guard 200 ..< 300 ~= response.statusCode else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.serverError(statusCode: response.statusCode)))
                }
                return
            }
            
            if data == nil || data?.isEmpty == true || response.statusCode == 204 {
                DispatchQueue.main.async {
                    completion(.success(()))
                }
                return
            }
            
            DispatchQueue.main.async {
                completion(.success(()))
            }
        }.resume()
    }

    // MARK: - Search Customers
    func searchCustomers(query: String, completion: @escaping (Result<[Customer], Error>) -> Void) {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            DispatchQueue.main.async {
                completion(.success([]))
            }
            return
        }

        guard
            var components = URLComponents(string: "\(baseURL)/customers/search")
        else {
            DispatchQueue.main.async {
                completion(.failure(APIError.invalidURL))
            }
            return
        }

        components.queryItems = [
            URLQueryItem(name: "q", value: query)
        ]

        guard let url = components.url else {
            DispatchQueue.main.async {
                completion(.failure(APIError.invalidURL))
            }
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard let response = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.invalidResponse))
                }
                return
            }

            guard 200 ..< 300 ~= response.statusCode else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.serverError(statusCode: response.statusCode)))
                }
                return
            }

            guard let data else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.emptyData))
                }
                return
            }

            Task { @MainActor in
                do {
                    let decoded = try JSONDecoder().decode(CustomerResponse.self, from: data)
                    completion(.success(decoded.data))
                } catch {
                    completion(.failure(error))
                }
            }
        }.resume()
    }

    // MARK: - Fetch Invoices
    func fetchInvoices(customer: String, completion: @escaping (Result<[Invoice], Error>) -> Void) {
        guard
            var components = URLComponents(string: "\(baseURL)/invoices")
        else {
            DispatchQueue.main.async {
                completion(.failure(APIError.invalidURL))
            }
            return
        }

        components.queryItems = [
            URLQueryItem(name: "customer", value: customer)
        ]

        guard let url = components.url else {
            DispatchQueue.main.async {
                completion(.failure(APIError.invalidURL))
            }
            return
        }

        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard let response = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.invalidResponse))
                }
                return
            }

            guard 200 ..< 300 ~= response.statusCode else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.serverError(statusCode: response.statusCode)))
                }
                return
            }

            guard let data else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.emptyData))
                }
                return
            }

            Task { @MainActor in
                do {
                    let decoded = try JSONDecoder().decode(InvoiceResponse.self, from: data)
                    completion(.success(decoded.data))
                } catch {
                    completion(.failure(error))
                }
            }
        }.resume()
    }

    // MARK: - Create Payment
    func createPayment(customer: String, amount: Double, invoice: String?, completion: @escaping (Result<Void, Error>) -> Void) {
        guard let url = URL(string: "\(baseURL)/payments") else {
            DispatchQueue.main.async {
                completion(.failure(APIError.invalidURL))
            }
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "customer": customer,
            "amount": amount,
            "invoice": invoice ?? NSNull()
        ]

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            DispatchQueue.main.async {
                completion(.failure(error))
            }
            return
        }

        URLSession.shared.dataTask(with: request) { _, response, error in
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard let response = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.invalidResponse))
                }
                return
            }

            guard 200 ..< 300 ~= response.statusCode else {
                DispatchQueue.main.async {
                    completion(.failure(APIError.serverError(statusCode: response.statusCode)))
                }
                return
            }

            DispatchQueue.main.async {
                completion(.success(()))
            }
        }.resume()
    }
}
