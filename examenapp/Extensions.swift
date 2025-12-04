//
// Extensión para que las etiquetas puedan mostrar texto en negrita (simulando labels y valores)
//

import Foundation

extension String {
    /// Convierte la cadena Markdown (soportando negrita, p.ej. **Texto**) en un NSAttributedString.
    var attributedMarkdown: NSAttributedString? {
        do {
            return try NSAttributedString(
                markdown: self,
                options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
            )
        } catch {
            // Fallback: Si falla la conversión a Markdown, devolvemos nil o una cadena simple.
            return nil
        }
    }
}
