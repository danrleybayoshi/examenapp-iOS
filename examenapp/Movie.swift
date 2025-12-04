//
// Estructuras de datos para mapear la respuesta de la API de OMDb.
// Usamos Decodable para convertir el JSON en objetos Swift.
//

import Foundation

// MARK: - Modelo para la lista de resultados de búsqueda

struct SearchResponse: Decodable {
    // La clave 'Search' contiene un array de películas. Puede ser nulo si la búsqueda no encuentra nada.
    let Search: [Movie]?
    let totalResults: String
    let Response: String // "True" o "False"
    let Error: String?
}

// Modelo base para una película en la lista de resultados.
struct Movie: Decodable {
    let Title: String
    let Year: String
    let imdbID: String // Usado para la navegación al detalle
    let `Type`: String // 'Type' está reservado en Swift, se usa `Type`
    let Poster: String
}


// MARK: - Modelo para el detalle de la película (cuando se busca por imdbID)

struct MovieDetail: Decodable {
    let Title: String
    let Year: String
    let Rated: String
    let Released: String
    let Runtime: String
    let Genre: String
    let Director: String
    let Plot: String
    let Country: String
    let Poster: String
    let imdbID: String
    let Response: String
    let Error: String?
}
