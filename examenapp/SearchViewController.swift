//
// ViewController principal para buscar películas.
// Equivalente a SearchActivity.kt
//

import UIKit

// NOTA: El TableView ahora será una IBOutlet
class SearchViewController: UIViewController, UISearchResultsUpdating, UISearchBarDelegate, UITableViewDataSource, UITableViewDelegate {

    // MARK: - Componentes de la UI
    
    // Conecta esta propiedad al Table View del Storyboard
    @IBOutlet weak var tableView: UITableView!
    
    // Usamos el constructor sin resultados para que la tabla sea la lista de resultados
    private let searchController = UISearchController(searchResultsController: nil)
    // El activityIndicator se mantiene programático o se convierte en IBOutlet si se añade al Storyboard
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    
    // MARK: - Propiedades
    
    // NOTA: Asegúrate de que 'APIService', 'Movie', y 'MovieCell' estén definidos en tu proyecto
    private let apiService = APIService()
    private var movies: [Movie] = []
    
    // MARK: - Ciclo de Vida
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        
        setupNavigationBar()
        setupTableView() // Ahora solo configura delegados y registro de celda
        setupActivityIndicator()
        
        // Propiedad que asegura la extensión completa de la vista detrás de las barras
        self.extendedLayoutIncludesOpaqueBars = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        navigationController?.setNavigationBarHidden(false, animated: animated)
        navigationController?.navigationBar.prefersLargeTitles = false
        navigationItem.largeTitleDisplayMode = .never
        
        navigationController?.navigationBar.layoutIfNeeded()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // FIX TECLADO: Enfocar la barra de búsqueda con un pequeño retraso
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.searchController.searchBar.becomeFirstResponder()
        }
    }
    
    // MARK: - Configuración de UI
    
    private func setupNavigationBar() {
        // 1. ANCLAJE DEL TÍTULO
        navigationItem.title = "Buscador de Películas"
        
        // 2. FORZAR MODO COMPACTO
        navigationItem.largeTitleDisplayMode = .never
        
        // FIX CLAVE: FORZAR APARIENCIA OPACA Y SÓLIDA DE LA BARRA (iOS 13+ fix)
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .systemBackground
        
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        
        // 3. CONFIGURACIÓN DE LA BARRA DE BÚSQUEDA
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Escribe el nombre de la película..."
        searchController.searchBar.delegate = self
        
        searchController.hidesNavigationBarDuringPresentation = false
        searchController.automaticallyShowsCancelButton = true
        navigationItem.hidesSearchBarWhenScrolling = false
        
        // Integrar la barra de búsqueda en la barra de navegación
        navigationItem.searchController = searchController
        
        definesPresentationContext = true
    }
    
    private func setupTableView() {
        // Si el tableView viene del Storyboard, solo configuramos delegados y registro
        tableView.delegate = self
        tableView.dataSource = self
        
        // NOTA: Si MovieCell está en un XIB o si no es la celda prototipo en el Storyboard,
        // DESCOMENTA esta línea:
        // tableView.register(UINib(nibName: String(describing: MovieCell.self), bundle: nil), forCellReuseIdentifier: MovieCell.identifier)
        
        // 2. AJUSTE DE CONTENT INSET
        tableView.contentInsetAdjustmentBehavior = .automatic
    }
    
    private func setupActivityIndicator() {
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    // MARK: - Lógica de Búsqueda (Se mantiene igual)
    
    private func searchMovies(searchTerm: String) {
        guard !searchTerm.isEmpty else {
            self.movies = []
            self.tableView.reloadData()
            return
        }
        
        // Ocultar el teclado inmediatamente después de empezar la búsqueda
        searchController.searchBar.resignFirstResponder()
        
        // 1. Mostrar indicador de carga y limpiar resultados
        self.activityIndicator.startAnimating()
        self.movies = []
        self.tableView.reloadData()
        
        // 2. Realizar la llamada a la API en un contexto asíncrono
        Task {
            do {
                // NOTA: Asegúrate de que tu apiService.searchMovies sea una función asíncrona válida
                let fetchedMovies = try await apiService.searchMovies(searchTerm: searchTerm)
                
                // 3. Actualizar la UI en el hilo principal
                await MainActor.run {
                    self.activityIndicator.stopAnimating()
                    self.movies = fetchedMovies
                    self.tableView.reloadData()
                }
            } catch {
                // 4. Manejar errores
                await MainActor.run {
                    self.activityIndicator.stopAnimating()
                    self.showErrorAlert(message: "Error al buscar películas: \(error.localizedDescription)")
                }
            }
        }
    }
    
    private func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    // MARK: - UISearchResultsUpdating (Maneja la entrada de texto)

    func updateSearchResults(for searchController: UISearchController) {
        // La búsqueda real se dispara en searchBarSearchButtonClicked
    }

    // MARK: - UISearchBarDelegate (Maneja el botón de búsqueda)

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let text = searchBar.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return }
        searchMovies(searchTerm: text)
    }

    // MARK: - TableView Data Source

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return movies.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: MovieCell.identifier, for: indexPath) as? MovieCell else {
            return UITableViewCell()
        }
        let movie = movies[indexPath.row]
        // NOTA: Asegúrate de que cell.configure(with:) esté implementado en MovieCell
        cell.configure(with: movie)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 122
    }

    // MARK: - TableView Delegate (Maneja la selección de celdas)

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let selectedMovie = movies[indexPath.row]
        
        // 💥 CORRECCIÓN DE ERROR: Instanciar desde el Storyboard
        // Asume que tu DetailViewController está en el Storyboard "Main"
        guard let detailVC = UIStoryboard(name: "Main", bundle: nil)
            .instantiateViewController(withIdentifier: "DetailViewControllerIdentifier") as? DetailViewController else {
                
            // Si esto falla, el Storyboard ID no está bien configurado
            showErrorAlert(message: "Error de configuración de la vista de detalle. Asegura que el Storyboard ID sea 'DetailViewControllerIdentifier'.")
            return
        }
        
        detailVC.imdbID = selectedMovie.imdbID
        
        // NOTA: Asegúrate de que DetailViewController exista
        navigationController?.pushViewController(detailVC, animated: true)
    }
}
