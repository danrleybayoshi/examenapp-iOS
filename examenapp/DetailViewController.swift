//
// ViewController que muestra el detalle de una película.
// Equivalente a DetailActivity.kt
//
import UIKit

class DetailViewController: UIViewController {
    
    // MARK: - Propiedades (Recibidas de SearchViewController)
    
    var imdbID: String? // ID de la película a buscar

    // MARK: - Componentes de la UI (Conectados desde el Storyboard)
    
    // El ScrollView, ContentView, y los Constraints deben configurarse en el Storyboard.
    // Solo necesitamos las referencias de los elementos que vamos a modificar.
    @IBOutlet weak var posterImageView: UIImageView!
    @IBOutlet weak var plotLabel: UILabel!
    @IBOutlet weak var runtimeLabel: UILabel!
    @IBOutlet weak var directorLabel: UILabel!
    @IBOutlet weak var genreLabel: UILabel!
    @IBOutlet weak var countryLabel: UILabel!
    @IBOutlet weak var yearLabel: UILabel!
    
    // El activityIndicator se mantiene programático o se convierte en IBOutlet si se añade al Storyboard
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    // NOTA: Si el ScrollView existe en el Storyboard, es una buena práctica tener la referencia.
    // Aunque no la usemos aquí, la agregamos como ejemplo.
    @IBOutlet weak var scrollView: UIScrollView!
    
    // MARK: - Servicios
    
    private let apiService = APIService() // Asegúrate de que esta clase esté definida
    
    // MARK: - Ciclo de Vida
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // El fondo ya se puede configurar en el Storyboard
        // view.backgroundColor = .systemBackground
        
        //setupUI() // Solo queda el setup del activity indicator y el título
        
        // Iniciar la carga de datos
        if let id = imdbID {
            fetchMovieDetail(for: id)
        } else {
            // Mostrar título de error si no hay ID
            navigationItem.title = "ID No Encontrado"
            showErrorAlert(message: "No se proporcionó el ID de la película.")
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Asegurar que la barra de navegación es visible
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    // MARK: - Configuración de UI
    
    private func setupUI() {
        // El título se maneja por la barra de navegación (navigationItem.title)
        navigationItem.largeTitleDisplayMode = .never
        
        // *** SE ELIMINA TODO EL CÓDIGO DE AUTO LAYOUT ***
        // (ya que se hace en Storyboard)
        
        // --- Estilo de imagen más prominente --- (Se hace en awakeFromNib o viewDidLoad)
        posterImageView.contentMode = .scaleAspectFill
        posterImageView.backgroundColor = .systemGray4
        posterImageView.layer.cornerRadius = 12
        posterImageView.clipsToBounds = true
        
        // --- Estilo del Plot (Sinopsis) ---
        plotLabel.numberOfLines = 0
        plotLabel.font = UIFont.systemFont(ofSize: 17, weight: .medium)
        plotLabel.textColor = .secondaryLabel
        
        // Configuración de las etiquetas de detalle
        [runtimeLabel, directorLabel, genreLabel, countryLabel, yearLabel].forEach { label in
            label?.numberOfLines = 0
        }
        
        // Configuración del Activity Indicator
        activityIndicator.hidesWhenStopped = true
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        
        // Constraints del Activity Indicator
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    // MARK: - Lógica de Datos (Se mantiene igual)
    
    private func fetchMovieDetail(for imdbID: String) {
        // Mostrar "Cargando..." en la barra de navegación mientras se obtienen los datos
        navigationItem.title = "Cargando..."
        
        // Mostrar carga y ocultar contenido
        activityIndicator.startAnimating()
        scrollView.isHidden = true // Ocultamos el scroll view que contiene todo
        
        Task {
            do {
                // Suponemos que apiService.getMovieDetail devuelve MovieDetail
                let detail = try await apiService.getMovieDetail(imdbID: imdbID)
                
                // Actualizar la UI en el hilo principal
                await MainActor.run {
                    self.activityIndicator.stopAnimating()
                    self.scrollView.isHidden = false
                    self.displayMovieDetail(movie: detail)
                }
            } catch {
                // Manejar errores
                await MainActor.run {
                    self.activityIndicator.stopAnimating()
                    self.navigationItem.title = "Error" // Mostrar Error en el título fijo
                    self.showErrorAlert(message: "Error al cargar el detalle: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func displayMovieDetail(movie: MovieDetail) {
        // Función auxiliar para formatear una línea de información
        // Suponemos que MovieDetail tiene las propiedades Title, Runtime, Director, etc.
        func formatLine(label: String, value: String) -> String {
            // Usamos Markdown para poner la etiqueta en negrita
            return "**\(label):** \(value)"
        }
        
        // Asignación de datos: El título de la película ahora va al navigationItem
        navigationItem.title = movie.Title
        
        // Usamos la extensión 'attributedMarkdown' ahora definida en Extensions.swift
        runtimeLabel.attributedText = formatLine(label: "Duración", value: movie.Runtime).attributedMarkdown
        directorLabel.attributedText = formatLine(label: "Director", value: movie.Director).attributedMarkdown
        genreLabel.attributedText = formatLine(label: "Género", value: movie.Genre).attributedMarkdown
        countryLabel.attributedText = formatLine(label: "País", value: movie.Country).attributedMarkdown
        yearLabel.attributedText = formatLine(label: "Año", value: movie.Year).attributedMarkdown

        // Plot
        plotLabel.attributedText = formatLine(label: "Sinopsis", value: movie.Plot).attributedMarkdown
        
        // Cargar Póster
        if let url = URL(string: movie.Poster), movie.Poster != "N/A" {
            Task {
                do {
                    let (data, _) = try await URLSession.shared.data(from: url)
                    if let image = UIImage(data: data) {
                        await MainActor.run {
                            self.posterImageView.image = image
                        }
                    }
                } catch {
                    // Si falla la carga de la imagen, no hacemos nada (el fondo gris sirve de placeholder)
                }
            }
        }
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            self.navigationController?.popViewController(animated: true) // Volver a la vista anterior
        })
        present(alert, animated: true)
    }
}
