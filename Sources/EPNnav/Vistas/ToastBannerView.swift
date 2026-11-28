import SwiftUI

/// Banner flotante que imita el `Toast` de Android.
///
/// Se dibuja con SwiftUI (no es un componente del sistema), igual que un
/// `SnackBar` de Flutter: vive dentro de la jerarquía de la app, no del SO.
struct ToastBannerView: View {
    let mensaje: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.green)

            Text(mensaje)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 13)
        .background(
            Capsule(style: .continuous)
                .fill(.regularMaterial)
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(.white.opacity(0.18), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(0.28), radius: 14, y: 6)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isStaticText)
    }
}

#Preview {
    ToastBannerView(mensaje: "Biblioteca General eliminada")
        .padding()
        .background(Color(.systemGroupedBackground))
}
