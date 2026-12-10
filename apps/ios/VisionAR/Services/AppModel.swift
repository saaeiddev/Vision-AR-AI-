Warning: truncated output (original token count: 2176)
Total output lines: 129

import Combine
import Foundation
import UIKit

@MainActor
final class AppModel: ObservableObject {
    @Published var language: String {
        didSet { UserDefaults.standard.set(language, forKey: "visionar.language") }
    }
    @Published var apiURL: String {
        didSet { UserDefaults.standard.set(apiURL, forKey: "visionar.api-url") }
    }
    @Published private(set) var analysis: AnalysisResponse?
    @Published private(set) var answer: AnswerResponse?
    @Published private(set) var history: [ScanRecord]
    @Published private(set) var isWorking = false
    @Published var errorMessage: String?

    private let api = AnalysisAPIClient()

    init() {
        language = UserDefaults.standard.string(forKey: "visionar.language") ?? "fa"
        let configuredURL = Bundle.main.object(forInfoDictionaryKey: "VisionARAPIURL") as? String
        apiURL = UserDefaults.standard.string(forKey: "visionar.api-url") ?? configuredURL ?? "http://127.0.0.1:8787"
        if let data = UserDefaults.standard.data(forKey: "visionar.history"),
           let decoded = try? JSONDecoder().decode([ScanRecord].self, from: data) {
            history = decoded
        } else {
            history = []
        }
    }

    var isPersian: Bool { language == "fa" }

    func analyze(image: UIImage, region: NormalizedRegion? = nil) async {
        guard !isWorking else { return }
        isWorking = true
        errorMessage = nil
        answer = nil
        defer { isWorking = false }
        do {
            let result = try await api.analyze(image: image, region: region, language: language, baseURL: apiURL)
            analysis = result
            history.insert(ScanRecord(analysis: result), at: 0)
            history = Array(history.prefix(40))
            persistHistory()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func ask(question: String, context: String = "", image: UIImage? = nil) async {
        guard !isWorking, !question.tri…1176 tokens truncated… انتخاب‌شده",
            "no-image": "تصویری از یک شیء، نمودار یا اثر هنری انتخاب کنید.", "question-placeholder": "چه چیزی می‌خواهید بدانید؟",
            "send": "ارسال", "answer": "پاسخ", "evidence": "شواهد قابل مشاهده", "uncertainty": "موارد نامطمئن", "components": "اجزای قابل مشاهده",
            "function": "عملکرد", "direct": "قابل مشاهده", "inferred": "استنباطی", "unknown": "نامشخص", "no-components": "جزئی قابل توضیح با اطمینان کافی پیدا نشد.",
            "history-empty": "تاریخچهٔ اسکن اینجا نمایش داده می‌شود. تصویرها ذخیره نمی‌شوند.", "clear": "پاک‌کردن تاریخچه", "language": "زبان",
            "api-url": "نشانی سرور API", "api-token": "توکن دسترسی API", "token-note": "در Keychain ذخیره می‌شود. این توکن دسترسی سرویس است، نه کلید OpenAI.",
            "privacy": "حریم خصوصی", "privacy-note": "تشخیص اولیه روی دستگاه انجام می‌شود. تصویر فقط با شروع تحلیل یا ارسال پرسش فرستاده می‌شود.",
            "working": "در حال تحلیل…", "error": "مشکلی پیش آمد", "camera-error": "جلسهٔ دوربین با خطا روبه‌رو شد. اسکنر را ببندید و دوباره باز کنید.", "world-unavailable": "رهگیری فضایی ARKit در این دستگاه در دسترس نیست.", "english": "English", "persian": "فارسی",
            "confidence-status": "برآورد هوش مصنوعی", "api-status": "برای فعال‌شدن توضیحات ابری، نشانی سرور VisionAR را وارد کنید.", "scan-again": "اسکن بخش دیگری"
        ]
        return (fa ? faValues[key] : en[key]) ?? key
    }
}
