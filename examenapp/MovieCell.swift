//
// Celda personalizada para mostrar los resultados de la búsqueda.
//

import UIKit

class MovieCell: UITableViewCell {
    
    // Identificador para reutilizar la celda en el TableView
    // NOTA: Asegúrate de que este identificador se establezca en el Storyboard.
    static let identifier = "MovieCell"
    
    // MARK: - Componentes de la UI (Conectados desde el Storyboard)
    
    // Conecta estas propiedades como IBOutlets a los componentes en el Storyboard.
    @IBOutlet weak var posterImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var yearLabel: UILabel!
    
    // MARK: - Configuración de la celda
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Configuración de estilo que se puede hacer en código si no se hace en Storyboard
        posterImageView.contentMode = .scaleAspectFill
        posterImageView.clipsToBounds = true
        posterImageView.layer.cornerRadius = 4 // Bordes redondeados
        posterImageView.backgroundColor = .lightGray
        
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 2
        
        yearLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        yearLabel.textColor = .darkGray
    }
    
    // MARK: - Configuración de Datos
    
    func configure(with movie: Movie) {
        titleLabel.text = movie.Title
        yearLabel.text = "Año: \(movie.Year)"
        
        // Limpiar la imagen anterior y establecer un placeholder
        posterImageView.image = UIImage(systemName: "film")
        
        // Cargar la imagen de forma asíncrona
        if let url = URL(string: movie.Poster), movie.Poster != "N/A" {
            // Usamos Task/await para la carga asíncrona de red
            Task {
                do {
                    let (data, _) = try await URLSession.shared.data(from: url)
                    if let image = UIImage(data: data) {
                        await MainActor.run {
                            self.posterImageView.image = image
                        }
                    }
                } catch {
                    // El placeholder ya está puesto, no es necesario hacer más.
                }
            }
        }
    }
    
    // NOTA: Se elimina el init(style:reuseIdentifier:) y required init?(coder:),
    // ya que Storyboard llama a awakeFromNib()
}
