//
//  OpenFoodFactsService.swift
//  skaner_kodow
//
//  Created by Kostkovy on 12/12/2026.
//

import Foundation

enum OFFError: Error {
    case niePoprawnyKod
    case nieZnaleziono
    case bladSieci
}

struct OFFResponse: Decodable {
    let status: Int
    let product: OFFProduct?
}

struct OFFProduct: Decodable {
    let productName: String?
    let nutriments: OFFNutriments?

    enum CodingKeys: String, CodingKey {
        case productName = "product_name"
        case nutriments
    }
}

struct OFFNutriments: Decodable {
    let kcalNa100g: Double?

    enum CodingKeys: String, CodingKey {
        case kcalNa100g = "energy-kcal_100g"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        if let d = try? c.decode(Double.self, forKey: .kcalNa100g) {
            kcalNa100g = d
        } else if let s = try? c.decode(String.self, forKey: .kcalNa100g) {
            kcalNa100g = Double(s)
        } else {
            kcalNa100g = nil
        }
    }
}

struct OpenFoodFactsService {
    func pobierzProdukt(kodKreskowy: String) async throws -> Produkt {
        let kod = kodKreskowy.filter(\.isNumber)
        guard !kod.isEmpty else { throw OFFError.niePoprawnyKod }

        var components = URLComponents(string: "https://world.openfoodfacts.org/api/v2/product/\(kod).json")!
        components.queryItems = [
            URLQueryItem(name: "fields", value: "product_name,nutriments")
        ]

        var request = URLRequest(url: components.url!)
        request.setValue("skaner_kodow/1.0 (twoj@email.pl)", forHTTPHeaderField: "User-Agent")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw OFFError.bladSieci
        }

        if let http = response as? HTTPURLResponse, http.statusCode == 404 {
            throw OFFError.nieZnaleziono
        }

        let wynik = try JSONDecoder().decode(OFFResponse.self, from: data)
        guard wynik.status == 1, let p = wynik.product else {
            throw OFFError.nieZnaleziono
        }

        let nazwa = (p.productName?.isEmpty == false) ? p.productName! : "Nieznany produkt"
        let kcal = p.nutriments?.kcalNa100g.map { "\(Int($0.rounded())) kcal/100g" } ?? "brak danych"

        return Produkt(nazwa: nazwa, kalorycznosc: kcal)
    }
}
