//
//  TriviaService.swift
//  TriviaQuizAPI
//
//  Created by saif najdawi on 07/08/2026.
//

import Foundation

import Foundation

protocol TriviaServiceProtocol {


    func fetchQuestions(
        amount: Int,
        categoryID: Int,
        difficulty: String,
        completion: @escaping (
            Result<[TriviaQuestion], Error>
        ) -> Void
    )


    func fetchCategories(
        completion: @escaping (
            Result<[TriviaCategory], Error>
        ) -> Void
    )
}

final class TriviaService: TriviaServiceProtocol {


    func fetchQuestions(
        amount: Int,
        categoryID: Int,
        difficulty: String,
        completion: @escaping (
            Result<[TriviaQuestion], Error>
        ) -> Void
    ) {


        var components =
        URLComponents(
            string: "https://opentdb.com/api.php"
        )


        components?.queryItems = [

            URLQueryItem(
                name: "amount",
                value: "\(amount)"
            ),

            URLQueryItem(
                name: "category",
                value: "\(categoryID)"
            ),

            URLQueryItem(
                name: "difficulty",
                value: difficulty.lowercased()
            ),

            URLQueryItem(
                name: "type",
                value: "multiple"
            )
        ]



        guard let url = components?.url else {

            completion(
                .failure(
                    URLError(.badURL)
                )
            )

            return
        }



        URLSession.shared.dataTask(
            with: url
        ) { data, _, error in


            if let error = error {

                completion(
                    .failure(error)
                )

                return
            }



            guard let data = data else {

                completion(
                    .failure(
                        URLError(.badServerResponse)
                    )
                )

                return
            }



            do {


                let response =
                try JSONDecoder()
                    .decode(
                        TriviaResponse.self,
                        from: data
                    )


                completion(
                    .success(
                        response.results
                    )
                )



            } catch {


                completion(
                    .failure(error)
                )
            }


        }
        .resume()
    }



    // MARK: - Categories

    func fetchCategories(
        completion: @escaping (
            Result<[TriviaCategory], Error>
        ) -> Void
    ) {


        guard let url =
                URL(
                    string:
                    "https://opentdb.com/api_category.php"
                )
        else {

            completion(
                .failure(
                    URLError(.badURL)
                )
            )

            return
        }



        URLSession.shared.dataTask(
            with: url
        ) { data, _, error in



            if let error = error {

                completion(
                    .failure(error)
                )

                return
            }



            guard let data = data else {

                completion(
                    .failure(
                        URLError(.badServerResponse)
                    )
                )

                return
            }



            do {


                let response =
                try JSONDecoder()
                    .decode(
                        CategoryResponse.self,
                        from: data
                    )


                completion(
                    .success(
                        response.triviaCategories
                    )
                )


            } catch {


                completion(
                    .failure(error)
                )
            }



        }
        .resume()
    }
}
