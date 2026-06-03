//
//  PostmanResponse.swift
//  Example
//
//  Created by Matthew Gallagher on 08/08/2025.
//

import Foundation

struct PostmanResponse: Decodable {
    let args: Arguments
    let headers: [String: String]
    let url: String

    struct Arguments: Decodable {
        let sdk: String
        let app: String
    }
}

extension PostmanResponse: Identifiable {
    var id: String {
        headers["postman-token"] ?? ""
    }
}
