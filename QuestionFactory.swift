import Foundation

struct QuestionFactory {
    static func generate(domain: Domain, difficulty: Double) -> Question {
        switch domain {
        case .fractions:
            return fractionQuestion(difficulty: difficulty)
        case .decimals:
            return decimalQuestion(difficulty: difficulty)
        case .wordProblems:
            return wordProblemQuestion(difficulty: difficulty)
        case .logic:
            return logicQuestion(difficulty: difficulty)
        }
    }

    private static func fractionQuestion(difficulty: Double) -> Question {
        let maxDen = Int(6 + difficulty * 10)
        let den = Int.random(in: 2...maxDen)
        var n1 = Int.random(in: 1...(den - 1))
        var n2 = Int.random(in: 1...(den - 1))
        let isAdd = Bool.random()
        if !isAdd && n2 > n1 { swap(&n1, &n2) }

        let resultNum = isAdd ? n1 + n2 : n1 - n2
        let reduced = reduceFraction(numerator: resultNum, denominator: den)
        let correctText = formatFraction(numerator: reduced.n, denominator: reduced.d)

        let promptOp = isAdd ? "+" : "-"
        let prompt = "What is \(n1)/\(den) \(promptOp) \(n2)/\(den)?"

        let options = makeFractionOptions(correct: reduced, denominator: den)

        return Question(
            prompt: prompt,
            options: options.all,
            correctIndex: options.correctIndex,
            domain: .fractions,
            difficulty: difficulty,
            explanation: "Combine the numerators because the denominators match. Then reduce the fraction."
        )
    }

    private static func decimalQuestion(difficulty: Double) -> Question {
        let places = difficulty < 0.5 ? 1 : 2
        let max = difficulty < 0.5 ? 20.0 : 80.0
        let a = randomDecimal(max: max, places: places)
        let b = randomDecimal(max: max, places: places)
        let isAdd = Bool.random()
        let result = isAdd ? a + b : a - b
        let promptOp = isAdd ? "+" : "-"
        let prompt = "What is \(formatDecimal(a, places)) \(promptOp) \(formatDecimal(b, places))?"

        let correct = formatDecimal(result, places)
        let options = makeNumberOptions(correct: correct, spread: 0.5 + difficulty * 1.5)

        return Question(
            prompt: prompt,
            options: options.all,
            correctIndex: options.correctIndex,
            domain: .decimals,
            difficulty: difficulty,
            explanation: "Line up the decimal points before adding or subtracting."
        )
    }

    private static func wordProblemQuestion(difficulty: Double) -> Question {
        let template = Int.random(in: 0...2)
        let count = Int(6 + difficulty * 8)
        let rate = Int(2 + difficulty * 5)
        let price = Double(Int(5 + difficulty * 10))

        let prompt: String
        let correct: String

        switch template {
        case 0:
            prompt = "Ava has \(count) stickers. She gives \(rate) to each of her 3 friends. How many stickers does she give away?"
            correct = "\(rate * 3)"
        case 1:
            prompt = "A store sells notebooks for $\(price). Sam buys \(count) notebooks. How much does he pay?"
            let total = price * Double(count)
            correct = String(format: "%.2f", total)
        default:
            let fracNum = Int(2 + difficulty * 6)
            let fracDen = fracNum + 2
            let total = Int(12 + difficulty * 12)
            prompt = "Nora read \(fracNum)/\(fracDen) of a \(total)-page book. About how many pages did she read?"
            let approx = Double(total) * Double(fracNum) / Double(fracDen)
            correct = "\(Int(round(approx)))"
        }

        let options = makeNumberOptions(correct: correct, spread: 3 + difficulty * 4)

        return Question(
            prompt: prompt,
            options: options.all,
            correctIndex: options.correctIndex,
            domain: .wordProblems,
            difficulty: difficulty,
            explanation: "Translate the story into a math equation and solve."
        )
    }

    private static func logicQuestion(difficulty: Double) -> Question {
        let start = Int.random(in: 1...8)
        let step = Int(2 + difficulty * 6)
        let count = 4
        let sequence = (0..<count).map { start + $0 * step }
        let correct = start + count * step
        let prompt = "What number comes next? \(sequence.map(String.init).joined(separator: ", "))"

        var options: [String] = ["\(correct)"]
        while options.count < 4 {
            let delta = Int.random(in: -4...4)
            let candidate = correct + delta * (delta == 0 ? 1 : 1)
            if candidate != correct {
                options.append("\(candidate)")
            }
        }
        options.shuffle()

        let correctIndex = options.firstIndex(of: "\(correct)") ?? 0
        let wrapped = options.map { AnswerOption(text: $0) }

        return Question(
            prompt: prompt,
            options: wrapped,
            correctIndex: correctIndex,
            domain: .logic,
            difficulty: difficulty,
            explanation: "Look for the constant step between numbers."
        )
    }

    private static func makeFractionOptions(correct: (n: Int, d: Int), denominator: Int) -> (all: [AnswerOption], correctIndex: Int) {
        var options: [String] = [formatFraction(numerator: correct.n, denominator: correct.d)]
        while options.count < 4 {
            let delta = Int.random(in: -2...2)
            let candidate = max(1, correct.n + delta)
            let reduced = reduceFraction(numerator: candidate, denominator: denominator)
            let text = formatFraction(numerator: reduced.n, denominator: reduced.d)
            if !options.contains(text) {
                options.append(text)
            }
        }
        options.shuffle()
        let idx = options.firstIndex(of: formatFraction(numerator: correct.n, denominator: correct.d)) ?? 0
        return (options.map { AnswerOption(text: $0) }, idx)
    }

    private static func makeNumberOptions(correct: String, spread: Double) -> (all: [AnswerOption], correctIndex: Int) {
        var options: [String] = [correct]
        let correctValue = Double(correct) ?? 0
        while options.count < 4 {
            let delta = Double.random(in: -spread...spread)
            let candidate = correctValue + delta
            let text: String
            if correct.contains(".") {
                text = String(format: "%.2f", candidate)
            } else {
                text = "\(Int(round(candidate)))"
            }
            if !options.contains(text) {
                options.append(text)
            }
        }
        options.shuffle()
        let idx = options.firstIndex(of: correct) ?? 0
        return (options.map { AnswerOption(text: $0) }, idx)
    }

    private static func reduceFraction(numerator: Int, denominator: Int) -> (n: Int, d: Int) {
        let g = gcd(numerator, denominator)
        return (numerator / g, denominator / g)
    }

    private static func gcd(_ a: Int, _ b: Int) -> Int {
        var x = a
        var y = b
        while y != 0 {
            let temp = x % y
            x = y
            y = temp
        }
        return x
    }

    private static func formatFraction(numerator: Int, denominator: Int) -> String {
        return "\(numerator)/\(denominator)"
    }

    private static func randomDecimal(max: Double, places: Int) -> Double {
        let factor = pow(10.0, Double(places))
        return Double(Int.random(in: 1...Int(max * factor))) / factor
    }

    private static func formatDecimal(_ value: Double, _ places: Int) -> String {
        return String(format: "%0.*f", places, value)
    }
}
