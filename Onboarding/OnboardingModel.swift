import Foundation

struct OnboardingPage: Identifiable, Equatable {
    let id = UUID()
    let imageName: String
    let title: String
    let subtitle: String
}

enum OnboardingCopy {
    // Важно: имена картинок должны совпадать с Assets: ob_air, ob_forecast, ob_routes, ob_personal
    static let pages: [OnboardingPage] = [
        OnboardingPage(
            imageName: "ob_air",
            title: "Воздух влияет на самочувствие каждый день",
            subtitle: "Даже когда он кажется чистым"
        ),
        OnboardingPage(
            imageName: "ob_forecast",
            title: "Прогноз качества воздуха на 72 часа",
            subtitle: "Чтобы заранее планировать прогулки, спорт и маршруты"
        ),
        OnboardingPage(
            imageName: "ob_routes",
            title: "Выбирай более безопасные маршруты",
            subtitle: "Мы покажем путь с наименьшим риском по качеству воздуха"
        ),
        OnboardingPage(
            imageName: "ob_personal",
            title: "Со временем — персонально для тебя",
            subtitle: "Отмечай самочувствие и симптомы —\nмы выявим твои индивидуальные триггеры"
        )
    ]
}

