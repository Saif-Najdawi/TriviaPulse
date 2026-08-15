//
//  HTMLDecoder.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import Foundation

enum HTMLDecoder {

    static func decode(_ string: String) -> String {

        let data = Data(string.utf8)

        let decoded = try? NSAttributedString(
            data: data,
            options: [
                .documentType: NSAttributedString.DocumentType.html
            ],
            documentAttributes: nil
        )

        return decoded?.string ?? string
    }
}
