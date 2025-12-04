//
// Gestor de llamadas a la API de OMDb utilizando URLSession.
//

import Foundation

class APIService {
    // La clave API y la URL base se definen aquí
    private let apiKey = "e6137079" // La misma clave usada en Android
    private let baseURL = "https://www.omdbapi.com/"
    
    // Define errores personalizados
    enum APIError: Error {
        case invalidURL
        case invalidResponse
        case noData
        case decodingError(Error)
        case custom(String)
    }
    
    // Función para buscar películas
    func searchMovies(searchTerm: String) async throws -> [Movie] {
        // 1. Construir la URL para la búsqueda
        guard var components = URLComponents(string: baseURL) else {
            throw APIError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "s", value: searchTerm),
            URLQueryItem(name: "apikey", value: apiKey)
        ]
        
        guard let url = components.url else { throw APIError.invalidURL }
        
        // 2. Realizar la petición asíncrona
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // 3. Validar la respuesta HTTP
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        // 4. Decodificar la respuesta
        do {
            let searchResponse = try JSONDecoder().decode(SearchResponse.self, from: data)
            
            // 5. Validar la respuesta de la API (Response="True")
            if searchResponse.Response == "True", let movies = searchResponse.Search {
                // Filtramos para mostrar solo películas, igual que en la app Android
                return movies.filter { $0.Type == "movie" }
            } else {
                throw APIError.custom(searchResponse.Error ?? "No se encontraron películas o error desconocido.")
            }
        } catch let decodingError {
            throw APIError.decodingError(decodingError)
        }
    }
    
    // Función para obtener detalles de la película
    func getMovieDetail(imdbID: String) async throws -> MovieDetail {
        guard var components = URLComponents(string: baseURL) else {
            throw APIError.invalidURL
        }
        components.queryItems = [
            URLQueryItem(name: "i", value: imdbID),
            URLQueryItem(name: "apikey", value: apiKey)
        ]
        
        guard let url = components.url else { throw APIError.invalidURL }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        do {
            let detailResponse = try JSONDecoder().decode(MovieDetail.self, from: data)
            
            if detailResponse.Response == "True" {
                return detailResponse
            } else {
                throw APIError.custom(detailResponse.Error ?? "Detalle no encontrado o error desconocido.")
            }
        } catch let decodingError {
            throw APIError.decodingError(decodingError)
        }
    }
}
