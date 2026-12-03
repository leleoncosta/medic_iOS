// GERADO por tools/generate-tokens.ps1 a partir de tools/tokens-data.txt. Não edite à mão.
// Fonte: Figma "Design System - iOS" (NdxangiWk18nefmJvebkTW).

import SwiftUI

/// Uma camada de sombra de um nível de elevação (valores lidos dos estilos de efeito `Elevation/*` do Figma).
/// `blur` é o raio do Figma; no SwiftUI o raio é `blur / 2`. Sombra interna (`isInner`) não existe no SwiftUI:
/// `medicElevation` a desenha como borda interna de largura `spread`.
public struct MedicShadowLayer {
    public let isInner: Bool
    public let x: CGFloat
    public let y: CGFloat
    public let blur: CGFloat
    public let spread: CGFloat
    public let isWhite: Bool
    public let alpha: Double

    public var color: Color { (isWhite ? Color.white : Color.black).opacity(alpha) }
}

/// Níveis de elevação (0 a 4), claro e escuro. Use `.medicElevation(.level2, cornerRadius: spacing.radiusXl)`.
public enum MedicElevation: CaseIterable {
    case level0
    case level1
    case level2
    case level3
    case level4

    public func layers(isDark: Bool) -> [MedicShadowLayer] {
        switch (self, isDark) {
        case (.level0, false): return []
        case (.level0, true): return []
        case (.level1, false): return [
            MedicShadowLayer(isInner: false, x: 0, y: 1, blur: 3, spread: 0, isWhite: false, alpha: 0.08),
            MedicShadowLayer(isInner: false, x: 0, y: 1, blur: 2, spread: 0, isWhite: false, alpha: 0.04)
        ]
        case (.level1, true): return [
            MedicShadowLayer(isInner: true, x: 0, y: 0, blur: 0, spread: 0.5, isWhite: true, alpha: 0.12)
        ]
        case (.level2, false): return [
            MedicShadowLayer(isInner: false, x: 0, y: 4, blur: 8, spread: 0, isWhite: false, alpha: 0.08),
            MedicShadowLayer(isInner: false, x: 0, y: 2, blur: 4, spread: 0, isWhite: false, alpha: 0.06)
        ]
        case (.level2, true): return [
            MedicShadowLayer(isInner: false, x: 0, y: 4, blur: 8, spread: 0, isWhite: false, alpha: 0.45),
            MedicShadowLayer(isInner: true, x: 0, y: 0, blur: 0, spread: 0.5, isWhite: true, alpha: 0.08)
        ]
        case (.level3, false): return [
            MedicShadowLayer(isInner: false, x: 0, y: 12, blur: 20, spread: 0, isWhite: false, alpha: 0.12),
            MedicShadowLayer(isInner: false, x: 0, y: 4, blur: 8, spread: 0, isWhite: false, alpha: 0.06)
        ]
        case (.level3, true): return [
            MedicShadowLayer(isInner: false, x: 0, y: 12, blur: 20, spread: 0, isWhite: false, alpha: 0.5),
            MedicShadowLayer(isInner: true, x: 0, y: 0, blur: 0, spread: 0.5, isWhite: true, alpha: 0.06)
        ]
        case (.level4, false): return [
            MedicShadowLayer(isInner: false, x: 0, y: 24, blur: 32, spread: 0, isWhite: false, alpha: 0.14),
            MedicShadowLayer(isInner: false, x: 0, y: 8, blur: 12, spread: 0, isWhite: false, alpha: 0.08)
        ]
        case (.level4, true): return [
            MedicShadowLayer(isInner: false, x: 0, y: 24, blur: 32, spread: 0, isWhite: false, alpha: 0.6),
            MedicShadowLayer(isInner: true, x: 0, y: 0, blur: 0, spread: 1, isWhite: true, alpha: 0.1)
        ]
        }
    }
}

private struct MedicElevationModifier: ViewModifier {
    let level: MedicElevation
    let cornerRadius: CGFloat
    @Environment(\.colorScheme) private var colorScheme

    func body(content: Content) -> some View {
        let layers = level.layers(isDark: colorScheme == .dark)
        let outer = layers.filter { !$0.isInner }
        let inner = layers.filter { $0.isInner }
        return outer.reduce(AnyView(content)) { view, layer in
            AnyView(view.shadow(color: layer.color, radius: layer.blur / 2, x: layer.x, y: layer.y))
        }
        .overlay {
            ForEach(Array(inner.enumerated()), id: \.offset) { _, layer in
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(layer.color, lineWidth: layer.spread)
                    .allowsHitTesting(false)
            }
        }
    }
}

public extension View {
    /// Aplica a elevação do Figma (`Elevation/Level-N`), com o tema atual. `cornerRadius` é o raio da borda interna do escuro.
    func medicElevation(_ level: MedicElevation, cornerRadius: CGFloat = 0) -> some View {
        modifier(MedicElevationModifier(level: level, cornerRadius: cornerRadius))
    }
}
