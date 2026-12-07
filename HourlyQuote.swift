import Foundation

struct HourlyQuote {
    static let quotes = QuoteCatalog.expanded(with: [
        "작은 한 걸음도 앞으로 가는 걸음이다.",
        "오늘 할 수 있는 만큼이면 충분하다.",
        "쉬어 가도 방향은 잃지 않는다.",
        "다시 시작하는 데 늦은 때는 없다.",
        "용기는 한 번 더 해보는 마음이다.",
        "지금 배우는 중이라면 서툴러도 괜찮다.",
        "오늘의 작은 습관이 내일을 바꾼다.",
        "나아가는 속도보다 방향이 중요하다.",
        "한 번에 다 해낼 필요는 없다.",
        "마음이 복잡할 땐 한 번만 깊게 숨 쉬자.",
        "힘든 하루에도 잘한 일 하나는 있다.",
        "어제보다 오늘 자신에게 다정하자.",
        "가장 쉬운 일 하나부터 시작하자.",
        "잠깐 멈춰도 쌓아 온 것은 남는다.",
        "서툴렀던 경험도 결국 내 편이 된다.",
        "막막할수록 바로 앞 한 걸음만 보자.",
        "지금까지 해 온 일도 잊지 말자.",
        "오늘의 실수는 내일의 경험이 된다.",
        "한 번 쉬고 해도 충분히 잘할 수 있다.",
        "누구의 속도도 따라갈 필요는 없다.",
        "처음부터 자신 있을 필요는 없다.",
        "당장 답이 없어도 괜찮다.",
        "잘하고 싶은 마음도 이미 시작이다.",
        "조금씩 나아지는 나를 믿어 보자.",
        "오늘을 견뎌 낸 것만으로도 수고했다.",
        "지나간 시간은 놓아주고, 지금부터 하자.",
        "길을 바꿔도 그동안의 걸음은 남는다.",
        "마음이 지쳤다면 쉬는 것도 할 일이다.",
        "작게 시작해도 끝까지 갈 수 있다.",
        "어려운 하루가 나의 전부는 아니다.",
        "오늘의 시도는 그 자체로 의미가 있다.",
        "한 걸음 물러서면 길이 더 잘 보인다.",
    ])

    private let defaults: UserDefaults
    private let storageKey = "displayedHourlyQuote"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func current(at now: Date, calendar: Calendar = .autoupdatingCurrent) -> (text: String, nextUpdate: Date) {
        let hour = calendar.dateInterval(of: .hour, for: now)
        let start = hour?.start.timeIntervalSinceReferenceDate ?? now.timeIntervalSinceReferenceDate
        let nextUpdate = hour?.end ?? now.addingTimeInterval(3600)
        let previous = defaults.dictionary(forKey: storageKey)
        let previousText = previous?["text"] as? String

        if previous?["hour"] as? Double == start, let previousText, Self.quotes.contains(previousText) {
            return (previousText, nextUpdate)
        }

        let candidates = Self.quotes.filter { $0 != previousText }
        let text = candidates.randomElement()!
        defaults.set(["hour": start, "text": text], forKey: storageKey)
        return (text, nextUpdate)
    }
}
