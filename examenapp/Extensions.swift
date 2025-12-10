//
// Extensión para que las etiquetas puedan mostrar texto en negrita (simulando labels y valores)
//

import Foundation
import UIKit // Necesario para usar UIFont si se quiere aplicar el fallback

extension String {
    /// Convierte la cadena Markdown (soportando negrita, p.ej. **Texto**) en un NSAttributedString.
    var attributedMarkdown: NSAttributedString? {
        // La funcionalidad de Markdown requiere iOS 15.0 o superior
        if #available(iOS 15.0, *) {
            do {
                return try NSAttributedString(
                    markdown: self,
                    options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
                )
            } catch {
                // Fallback: Si falla la conversión a Markdown, devuelve nil
                return nil
            }
        } else {
            // Fallback para iOS < 15.0: Devuelve una cadena simple
            return NSAttributedString(string: self)
        }
    }
}
