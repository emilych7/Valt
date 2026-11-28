import Foundation
import SwiftUI

enum PromptCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case reflections = "Reflections"
    case creative = "Creative"
    case mindfulness = "Mindfulness"
    case growth = "Growth"
    case life = "Life"
    
    var id: String { rawValue }
}

struct CategorizedPrompt: Identifiable, Hashable {
    let id: String
    let text: String
    let category: PromptCategory
}

@MainActor
final class PromptsViewModel: ObservableObject {
    @Published var selectedCategory: PromptCategory = .all
    @Published var displayedPrompts: [CategorizedPrompt] = []
    @Published var selectedPromptForDraft: String? = nil
    
    var filteredPrompts: [CategorizedPrompt] {
        if selectedCategory == .all {
            return displayedPrompts
        }
        return displayedPrompts.filter { $0.category == selectedCategory }
    }
    
    func selectCategory(_ category: PromptCategory) {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
            selectedCategory = category
        }
    }
    
    func shufflePrompts() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
        withAnimation(.snappy(duration: 0.25)) {
            displayedPrompts.shuffle()
        }
    }
    
    func loadPrompts(aiPrompts: [String]) {
        var items: [CategorizedPrompt] = []
        
        for (idx, prompt) in aiPrompts.enumerated() {
            guard !prompt.isEmpty && !prompt.contains("Come back when you have") else { continue }
            items.append(CategorizedPrompt(id: "ai_\(idx)", text: prompt, category: .creative))
        }
        
        for (idx, tuple) in Self.curatedPrompts.enumerated() {
            items.append(CategorizedPrompt(id: "curated_\(idx)", text: tuple.0, category: tuple.1))
        }
        
        self.displayedPrompts = items.shuffled()
    }
    
    static let curatedPrompts: [(String, PromptCategory)] = [
        ("What is something non-essential you recently stopped doing?", .reflections),
        ("What book or sentence altered the way you make daily decisions?", .reflections),
        ("What is a piece of advice you often give but struggle to follow yourself?", .growth),
        ("What made you feel truly alive in the last forty-eight hours?", .life),
        ("Who in your life makes you feel understood without explaining yourself?", .life),
        ("What is a promise you made to yourself that you are still keeping?", .growth),
        ("Describe a place where your thoughts automatically slow down.", .mindfulness),
        ("What truth did you recently accept that was hard to swallow?", .reflections),
        ("If you could tell your younger self one thing about failure, what would it be?", .growth),
        ("What is an unanswered question you find yourself coming back to?", .reflections),
        ("What small ritual brings rhythm to an otherwise chaotic day?", .mindfulness),
        ("Write about something you forgave someone for without them asking.", .reflections),
        ("What emotion do you tend to suppress the most, and why?", .reflections),
        ("What does genuine rest look like for you when sleep isn't enough?", .mindfulness),
        ("What is something you loved doing as a child that you rarely do now?", .creative),
        ("How do you know when a decision is coming from intuition versus fear?", .mindfulness),
        ("What is a conversation you need to have, but have been postponing?", .life),
        ("What boundary did you set that made your life noticeably better?", .growth),
        ("Write about a stranger who left an unexpected imprint on your memory.", .life),
        ("What is something you are proud of that nobody else knows about?", .reflections),
        ("What has silence taught you when words fell short?", .mindfulness),
        ("What do you need to let go of before you can move forward?", .growth),
        ("How has your definition of success shifted over the past year?", .growth),
        ("Describe a moment when you felt proud of how you handled yourself.", .reflections),
        ("What is a belief you held strongly that no longer serves who you are?", .reflections),
        ("What is the kindest thing someone did for you during a dark season?", .life),
        ("What would you do today if you weren't concerned with anyone's approval?", .creative),
        ("What is a memory that always brings a gentle smile to your face?", .life),
        ("How do you recharge when your social battery reaches zero?", .mindfulness),
        ("What does home feel like when it isn't a physical place?", .reflections),
        ("What is a creative project or dream you haven't spoken aloud yet?", .creative),
        ("What part of your personality has softened with time?", .growth),
        ("What is something you wish people understood about your quiet moments?", .mindfulness),
        ("What was a turning point in your life that didn't feel significant until later?", .life),
        ("What are you holding onto that feels heavier than it needs to be?", .growth),
        ("Describe the atmosphere of your ideal morning from start to finish.", .creative),
        ("What is something ordinary that you find extraordinary?", .mindfulness),
        ("What does patience feel like in your body when you are waiting for an answer?", .mindfulness),
        ("Who has been an anchor in your life, even from a distance?", .life),
        ("What is a lesson about love or friendship you had to learn the hard way?", .life),
        ("If today was your last ordinary day, what would you pay attention to?", .mindfulness),
        ("What is a fear you've outgrown without realizing it?", .growth),
        ("What is something you are curious about right now?", .creative),
        ("How do you know you are making progress when results are invisible?", .growth)
    ]
}
