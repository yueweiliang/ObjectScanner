import Foundation

/// What the user tells us about the object before scanning.
///
/// The app asks about the *object*, never "TrueDepth or photogrammetry?" — the
/// mode names mean nothing to someone holding a shoe, and picking wrong wastes
/// several minutes of capture and reconstruction.
struct ObjectProfile: Equatable {
    var size: Size = .small
    var finish: Finish = .matte
    var pattern: Pattern = .some

    enum Size: String, CaseIterable, Identifiable {
        case tiny, small, medium, large
        var id: String { rawValue }
        var displayName: String {
            switch self {
            case .tiny: AppLanguage.text("5 cm'den küçük")
            case .small: AppLanguage.text("5 – 30 cm")
            case .medium: AppLanguage.text("30 cm – 1 m")
            case .large: AppLanguage.text("1 m'den büyük")
            }
        }
    }

    enum Finish: String, CaseIterable, Identifiable {
        case matte, satin, glossy
        var id: String { rawValue }
        var displayName: String {
            switch self {
            case .matte: AppLanguage.text("Mat")
            case .satin: AppLanguage.text("Yarı parlak")
            case .glossy: AppLanguage.text("Parlak / metalik")
            }
        }
    }

    enum Pattern: String, CaseIterable, Identifiable {
        case rich, some, none
        var id: String { rawValue }
        var displayName: String {
            switch self {
            case .rich: AppLanguage.text("Bol desen / doku")
            case .some: AppLanguage.text("Biraz var")
            case .none: AppLanguage.text("Düz tek renk")
            }
        }
    }
}

struct ModeRecommendation: Equatable {
    enum Strength: Equatable {
        /// The chosen mode is clearly right for this object.
        case strong
        /// It will work, but the object fights the technique.
        case qualified
        /// The genuinely better tool is not available on this build/device.
        case fallback
    }

    let kind: ScanEngineKind
    let strength: Strength
    let rationale: String
    var warnings: [String] = []
    var tips: [String] = []
}

extension ObjectProfile {

    /// Picks a mode and explains itself.
    ///
    /// The decisive input is `pattern`, not `size`: photogrammetry derives
    /// geometry *from* surface detail, so a featureless object starves it no
    /// matter how well lit or how many photos are taken. That is exactly the case
    /// TrueDepth's active illumination is for.
    func recommendation(availableKinds: Set<ScanEngineKind>) -> ModeRecommendation {
        let trueDepthUsable = availableKinds.contains(.trueDepth)

        var warnings: [String] = []
        var tips: [String] = []

        if finish == .glossy {
            warnings.append(AppLanguage.text("Parlak ve metalik yüzeyler her iki yöntemi de zorlar: yansıma açıyla değiştiği için eşleşme kurulamaz."))
            tips.append(AppLanguage.text("Objeyi geçici olarak matlaştırın — talk pudrası, kuru şampuan veya mat tarama spreyi belirgin fark yaratır."))
        }

        if size == .tiny {
            warnings.append(AppLanguage.text("5 cm'in altındaki objeler her iki sensörün de çözünürlük sınırına girer."))
            tips.append(AppLanguage.text("Objeyi dokulu bir zemine koyup kadrajı sıkı tutun; çok küçük parçalar için masaüstü tarayıcı gerekir."))
        }

        if size == .large {
            tips.append(AppLanguage.text("Büyük objede tek geçiş yetmez: farklı yüksekliklerde 2-3 yörünge çekin."))
        }

        // A turntable only helps when the object is small enough to sit on one and
        // light enough to reposition — otherwise orbiting is strictly easier.
        if size == .tiny || size == .small {
            tips.append(AppLanguage.text("Döner tabla modu bu boyutta işe yarar: telefonu sabitleyip objeyi çevirmek daha kararlı sonuç verir. Düz, desensiz bir arka plan şart."))
        }

        // Featureless surface → depth sensing is the right tool.
        if pattern == .none {
            if trueDepthUsable {
                return ModeRecommendation(
                    kind: .trueDepth,
                    strength: size == .tiny ? .qualified : .strong,
                    rationale: AppLanguage.text("Obje düz ve desensiz. Fotogrametri geometriyi yüzey deseninden türetir, desen yoksa mesh yumuşayıp detay kaybolur. TrueDepth aktif IR aydınlatma yaptığı için görünümden bağımsız ölçüm alır."),
                    warnings: warnings,
                    tips: tips
                )
            }

            warnings.append(AppLanguage.text("Bu obje için doğru araç TrueDepth modu, ancak o mod henüz gelmedi (Faz 2)."))
            tips.append(AppLanguage.text("Geçici çözüm: objeye silinebilir işaretler koyun — kurşun kalem noktaları, düşük yapışkanlı bant parçaları veya üzerine desenli bir örtü. Fotogrametriye eşleşecek özellik vermek yeterli."))
            return ModeRecommendation(
                kind: .objectCapture,
                strength: .fallback,
                rationale: AppLanguage.text("Desensiz yüzeyde fotogrametri zorlanır, ama şu an mevcut olan tek mod bu."),
                warnings: warnings,
                tips: tips
            )
        }

        // Matte black is the classic IR failure: the surface swallows the dot
        // pattern and leaves holes. Photogrammetry only needs enough light.
        if finish == .matte, pattern == .rich {
            return ModeRecommendation(
                kind: .objectCapture,
                strength: .strong,
                rationale: AppLanguage.text("Mat ve dokulu yüzey fotogrametrinin en iyi çalıştığı durum. Bu objede geometri detayı TrueDepth'ten belirgin şekilde yüksek olur."),
                warnings: warnings,
                tips: tips
            )
        }

        return ModeRecommendation(
            kind: .objectCapture,
            strength: finish == .glossy ? .qualified : .strong,
            rationale: AppLanguage.text("Yüzeyde eşleşmeye yetecek kadar detay var; fotogrametri bu objede iyi sonuç verir."),
            warnings: warnings,
            tips: tips
        )
    }

}
