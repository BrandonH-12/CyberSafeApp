import Foundation

// MARK: - User

struct UserProfile: Identifiable, Codable {
    var id: UUID = UUID()
    var name: String
    var createdAt: Date = Date()
    var moduleProgress: [String: ModuleProgress] = [:]

    var completedCount: Int {
        moduleProgress.values.filter { $0.isCompleted }.count
    }

    var averageImprovement: Double {
        let completed = moduleProgress.values.filter { $0.isCompleted }
        guard !completed.isEmpty else { return 0 }
        let improvements = completed.compactMap { $0.improvement }
        guard !improvements.isEmpty else { return 0 }
        return improvements.reduce(0, +) / Double(improvements.count)
    }
}

struct ModuleProgress: Codable {
    var moduleId: String
    var preTestScore: Int?       // 0–100
    var postTestScore: Int?      // 0–100
    var preTestAnswers: [String: Int] = [:]   // questionId -> answerIndex
    var postTestAnswers: [String: Int] = [:]
    var learningCompleted: Bool = false
    var completedAt: Date?

    var isCompleted: Bool { postTestScore != nil }

    var improvement: Double? {
        guard let pre = preTestScore, let post = postTestScore else { return nil }
        return Double(post - pre)
    }

    var improvementLabel: String {
        guard let imp = improvement else { return "—" }
        let sign = imp >= 0 ? "+" : ""
        return "\(sign)\(Int(imp))%"
    }
}

// MARK: - Learning Content

struct LearningModule: Identifiable {
    var id: String
    var title: String
    var subtitle: String
    var iconName: String
    var accentColor: ModuleColor
    var learningSlides: [LearningSlide]
    var quiz: [QuizQuestion]   // same questions used for pre and post
}

enum ModuleColor: String {
    case blue, orange, green

    var hex: String {
        switch self {
        case .blue:   return "#2563EB"
        case .orange: return "#EA580C"
        case .green:  return "#16A34A"
        }
    }
}

struct LearningSlide: Identifiable {
    var id: UUID = UUID()
    var type: SlideType

    enum SlideType {
        case titleCard(title: String, body: String, iconName: String)
        case tipList(heading: String, tips: [String])
        case scenario(prompt: String, redFlags: [String], explanation: String)
        case summary(points: [String])
    }
}

struct QuizQuestion: Identifiable, Codable {
    var id: String
    var question: String
    var options: [String]
    var correctIndex: Int
    var explanation: String
}

// MARK: - Content Data

struct ModuleContent {
    static let all: [LearningModule] = [phishing, phoneScams, safeBrowsing]

    // ─────────────────────────────────────────
    // MODULE 1: PHISHING EMAILS
    // ─────────────────────────────────────────
    static let phishing = LearningModule(
        id: "phishing",
        title: "Phishing Emails",
        subtitle: "Spot fake emails before they trick you",
        iconName: "envelope.badge.shield.half.filled",
        accentColor: .blue,
        learningSlides: [
            LearningSlide(type: .titleCard(
                title: "What is Phishing?",
                body: "Phishing is when scammers send fake emails pretending to be banks, government agencies, or companies you trust — trying to steal your password or personal details.",
                iconName: "envelope.badge.shield.half.filled"
            )),
            LearningSlide(type: .tipList(
                heading: "5 Warning Signs in Emails",
                tips: [
                    "🚨  Urgency: 'Act NOW or your account will be closed!'",
                    "🔗  Suspicious links: hover over any link before clicking",
                    "✉️  Wrong sender address: 'support@amaz0n-help.com'",
                    "💰  Too good to be true: unexpected prizes or refunds",
                    "📎  Unexpected attachments you didn't ask for"
                ]
            )),
            LearningSlide(type: .scenario(
                prompt: "You receive this email:\n\n\"Dear Customer, your Commonwealth Bank account has been SUSPENDED. Click here immediately to verify your identity and restore access.\"\n\nThe sender is: security@commbank-alert.net",
                redFlags: [
                    "The domain is 'commbank-alert.net' — NOT the real commbank.com.au",
                    "Urgent language: 'SUSPENDED' and 'immediately'",
                    "Real banks never ask you to verify via email link"
                ],
                explanation: "This is a classic phishing email. Always log in directly by typing the bank's address yourself — never through an email link."
            )),
            LearningSlide(type: .summary(points: [
                "Check the sender's email address carefully",
                "Never click links in unexpected emails",
                "Go directly to the website by typing it yourself",
                "When in doubt, call the company on their official number"
            ]))
        ],
        quiz: [
            QuizQuestion(id: "ph1", question: "An email says your bank account is suspended and you must click a link to fix it. What should you do?", options: ["Click the link immediately", "Call your bank using the number on their official website", "Reply to the email with your details", "Forward it to a friend"], correctIndex: 1, explanation: "Always contact your bank directly using a number you find yourself — never use contact details in the suspicious email."),
            QuizQuestion(id: "ph2", question: "Which email address is most likely fake?", options: ["support@commbank.com.au", "no-reply@ato.gov.au", "refunds@ato-gov-au.com", "help@mypost.com.au"], correctIndex: 2, explanation: "'ato-gov-au.com' is a fake domain imitating the ATO. The real site is ato.gov.au — notice the extra words added to trick you."),
            QuizQuestion(id: "ph3", question: "You weren't expecting a package but get an email with a tracking link. What do you do?", options: ["Click the link — it's probably fine", "Open the attachment in the email", "Go directly to Australia Post's website and enter your details there", "Give them your address to confirm delivery"], correctIndex: 2, explanation: "Unsolicited delivery notifications are a common phishing trick. Always visit the courier's official website directly."),
            QuizQuestion(id: "ph4", question: "What is the safest way to visit your bank's website?", options: ["Click a link from a Google ad", "Click a link someone sent on Facebook", "Type the address directly into your browser", "Use whatever link is in your email"], correctIndex: 2, explanation: "Typing the address yourself ensures you're going to the real site and not a convincing fake."),
            QuizQuestion(id: "ph5", question: "An email offers you a $500 Coles voucher just for completing a survey. This is likely:", options: ["A real promotion — enter your details", "A phishing scam to steal your information", "From Coles — they do this all the time", "Safe if the email looks professional"], correctIndex: 1, explanation: "Unexpected prize offers are almost always scams designed to harvest your personal details.")
        ]
    )

    // ─────────────────────────────────────────
    // MODULE 2: PHONE SCAMS
    // ─────────────────────────────────────────
    static let phoneScams = LearningModule(
        id: "phone_scams",
        title: "Phone Scams",
        subtitle: "Recognise and hang up on scammers",
        iconName: "phone.badge.waveform",
        accentColor: .orange,
        learningSlides: [
            LearningSlide(type: .titleCard(
                title: "Phone Scams in Australia",
                body: "Scammers call pretending to be the ATO, NBN, police, or even your grandchild in trouble. Australians lost over $90 million to phone scams last year.",
                iconName: "phone.badge.waveform"
            )),
            LearningSlide(type: .tipList(
                heading: "Common Phone Scam Types",
                tips: [
                    "🏛️  ATO scam: 'You owe tax, pay now or be arrested'",
                    "💻  Tech support: 'Your computer has a virus, give us access'",
                    "👶  Family emergency: 'Your grandchild is in hospital, send money'",
                    "🏆  Prize scam: 'You've won! Just pay a small fee to claim'",
                    "📡  NBN scam: 'Your internet will be cut off unless you act now'"
                ]
            )),
            LearningSlide(type: .scenario(
                prompt: "A caller says:\n\n\"This is the Australian Tax Office. You have an outstanding tax debt of $3,200. If you don't pay within the hour using iTunes gift cards, police will be at your door.\"\n\nThey sound very official and know your name.",
                redFlags: [
                    "The ATO never demands gift cards as payment — ever",
                    "Threatening arrest to force immediate payment",
                    "Urgency ('within the hour') prevents you from thinking clearly",
                    "Knowing your name doesn't mean they're legitimate"
                ],
                explanation: "The ATO only contacts you by mail first and never demands gift card payments. Hang up and call the ATO directly on 13 28 61."
            )),
            LearningSlide(type: .summary(points: [
                "It's always OK to hang up — real agencies won't mind",
                "Government agencies NEVER demand gift cards",
                "Call back on the official number if you're unsure",
                "Never give remote access to your computer"
            ]))
        ],
        quiz: [
            QuizQuestion(id: "ps1", question: "The 'ATO' calls saying you owe $2,000 and must pay with gift cards today. What do you do?", options: ["Buy the gift cards and call back", "Hang up and call the ATO on 13 28 61", "Give them your bank details to process payment", "Ask them to email you instead"], correctIndex: 1, explanation: "The ATO never asks for gift card payments. Hang up and verify by calling the official ATO number yourself."),
            QuizQuestion(id: "ps2", question: "A caller claims to be from Microsoft and says your computer is sending them error messages. They want remote access to fix it. You should:", options: ["Let them in — they seem to know what they're talking about", "Give them access but watch what they do", "Hang up — Microsoft does not call customers unsolicited", "Give them your email so they can send instructions"], correctIndex: 2, explanation: "Microsoft, Apple, and NBN Co do not call you out of the blue. This is a classic tech support scam aiming to steal data or money."),
            QuizQuestion(id: "ps3", question: "What do scammers often use to create a sense of urgency?", options: ["Polite, patient conversation", "Threats of arrest or account suspension", "Long detailed explanations", "Asking questions about your preferences"], correctIndex: 1, explanation: "Urgency and fear are key weapons. They stop you from pausing to verify. Real organisations give you time to check."),
            QuizQuestion(id: "ps4", question: "A caller says your grandchild is in hospital and needs $800 transferred immediately. What's the safest first step?", options: ["Transfer the money right away", "Hang up and call your grandchild or a close family member directly", "Ask the caller for a hospital name", "Transfer half and wait for more details"], correctIndex: 1, explanation: "Always verify family emergency claims by calling the person directly or another family member. Don't use any number the caller gives you."),
            QuizQuestion(id: "ps5", question: "Is it rude to hang up on someone you think might be a scammer?", options: ["Yes — always stay on the line to be polite", "No — it is always OK to hang up if you feel uncomfortable", "Only hang up if they say something obviously wrong", "You should ask permission to end the call"], correctIndex: 1, explanation: "You have every right to hang up at any time. Legitimate callers will understand. Scammers rely on politeness to keep you on the line.")
        ]
    )

    // ─────────────────────────────────────────
    // MODULE 3: SAFE BROWSING
    // ─────────────────────────────────────────
    static let safeBrowsing = LearningModule(
        id: "safe_browsing",
        title: "Safe Browsing",
        subtitle: "Stay safe when using the internet",
        iconName: "lock.shield",
        accentColor: .green,
        learningSlides: [
            LearningSlide(type: .titleCard(
                title: "Browsing the Web Safely",
                body: "Not every website is safe. Fake sites can steal your details, install viruses, or trick you into paying for things that don't exist.",
                iconName: "lock.shield"
            )),
            LearningSlide(type: .tipList(
                heading: "How to Tell if a Website is Safe",
                tips: [
                    "🔒  Look for the padlock icon in the address bar",
                    "🌐  The address should start with https:// (not just http://)",
                    "🔍  Check the domain carefully — e.g. 'mygovv.com' vs 'my.gov.au'",
                    "⚠️  Pop-ups saying 'Your device is infected!' are always fake",
                    "💳  Only enter payment details on sites you fully trust"
                ]
            )),
            LearningSlide(type: .scenario(
                prompt: "You search for Medicare online and click the first result. The site looks identical to Medicare's real site, but the address bar shows:\n\nhttp://medicare-gov-australia.info/login\n\nIt asks for your myGov username and password.",
                redFlags: [
                    "No padlock — uses 'http' not 'https'",
                    "The domain 'medicare-gov-australia.info' is not official",
                    "Real Medicare is at my.gov.au — always check this",
                    "Ads at the top of search results can lead to fake sites"
                ],
                explanation: "Always check the full web address before entering any login details. Bookmark official government sites so you always go to the right place."
            )),
            LearningSlide(type: .summary(points: [
                "Look for https:// and the padlock on every site",
                "Bookmark your trusted sites (bank, Medicare, ATO)",
                "Pop-ups warning about viruses are always scams",
                "When in doubt, close the tab and search again carefully"
            ]))
        ],
        quiz: [
            QuizQuestion(id: "sb1", question: "What does the padlock icon in the address bar mean?", options: ["The website is owned by the government", "Your connection to the site is encrypted", "The website is 100% safe and legitimate", "You have already visited this site before"], correctIndex: 1, explanation: "A padlock means your connection is encrypted (https), but it doesn't guarantee the site is legitimate. Scam sites can also have padlocks."),
            QuizQuestion(id: "sb2", question: "A pop-up appears saying 'VIRUS DETECTED! Call 1800-XXX-XXX immediately!' What should you do?", options: ["Call the number right away", "Click the pop-up to close it", "Close the entire browser tab or window — it's a scam", "Download the software it offers to fix the virus"], correctIndex: 2, explanation: "These pop-ups are always fake scare tactics. Close the tab. Your real antivirus software will never ask you to call a phone number."),
            QuizQuestion(id: "sb3", question: "Which web address is the real Australian government myGov site?", options: ["mygov.australia.com", "my.gov.au", "www.mygov-australia.info", "login-mygov.net.au"], correctIndex: 1, explanation: "Official Australian government sites end in .gov.au. Always check this carefully — fake sites add extra words to look convincing."),
            QuizQuestion(id: "sb4", question: "You want to buy something from an online store you've never used. What should you check first?", options: ["Whether they have a nice logo", "Reviews from trusted sources and whether the site has https://", "If they have a Facebook page", "Whether the prices are very low"], correctIndex: 1, explanation: "Check for https, read reviews on independent sites, and look for clear contact details. Very low prices are often a warning sign of a scam."),
            QuizQuestion(id: "sb5", question: "What is the safest way to access your bank online?", options: ["Click a link from an email", "Type your bank's address directly into the browser or use a saved bookmark", "Search for it on Google and click the first result", "Use a link shared in a text message"], correctIndex: 1, explanation: "Typing the address directly or using a bookmark you saved yourself is the safest method. Search results and links can lead to convincing fake sites.")
        ]
    )
}
