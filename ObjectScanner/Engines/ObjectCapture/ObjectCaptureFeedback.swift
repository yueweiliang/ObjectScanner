import RealityKit
// Cross-import overlay: `ObjectCaptureSession` needs both modules in scope.
import SwiftUI

extension ObjectCaptureSession.Feedback {
    /// Turkish coaching line, or nil for feedback not worth interrupting the user
    /// with. Returning nil matters: surfacing every hint at once turns the overlay
    /// into noise and people stop reading it.
    var hint: String? {
        switch self {
        case .objectTooFar:
            AppLanguage.text("Objeye yaklaşın")
        case .objectTooClose:
            AppLanguage.text("Biraz uzaklaşın")
        case .movingTooFast:
            AppLanguage.text("Daha yavaş hareket ettirin")
        case .environmentTooDark:
            AppLanguage.text("Ortam çok karanlık — ışık ekleyin")
        case .environmentLowLight:
            AppLanguage.text("Işık yetersiz, detay kaybolabilir")
        case .outOfFieldOfView:
            AppLanguage.text("Objeyi kadraja alın")
        case .objectNotFlippable:
            AppLanguage.text("Bu obje çevrilerek taranamaz — yörüngeye devam edin")
        case .overCapturing:
            nil
        default:
            nil
        }
    }
}

extension ObjectCaptureSession.Tracking {
    var isReliable: Bool {
        if case .normal = self { return true }
        return false
    }

    /// Tracking loss is the single most common cause of a warped mesh, so it gets
    /// a distinct message from the framing hints.
    var warning: String? {
        switch self {
        case .normal:
            nil
        case .notAvailable:
            AppLanguage.text("Konum takibi yok — cihazı hareket ettirip yeniden deneyin")
        case .limited(let reason):
            switch reason {
            case .initializing: nil
            case .relocalizing: AppLanguage.text("Konum yeniden bulunuyor — yavaş hareket edin")
            case .excessiveMotion: AppLanguage.text("Çok hızlı hareket — yavaşlayın")
            case .insufficientFeatures: AppLanguage.text("Ortamda yeterli doku yok — dokulu bir zemin kullanın")
            @unknown default: AppLanguage.text("Konum takibi zayıf")
            }
        @unknown default:
            nil
        }
    }
}
