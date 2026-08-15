//
//  CategoryResponse.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import Foundation
struct CategoryResponse: Codable {

    let triviaCategories: [TriviaCategory]

    enum CodingKeys: String, CodingKey {

        case triviaCategories = "trivia_categories"
    }
}
