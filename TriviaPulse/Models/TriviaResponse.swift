//
//  TriviaResponse.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import Foundation
struct TriviaResponse: Codable {
    let results: [TriviaQuestion]
}
