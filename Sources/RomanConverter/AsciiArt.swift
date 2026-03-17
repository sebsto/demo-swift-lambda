// Each letter is 5 lines tall
private let asciiLetters: [Character: [String]] = [
    "I": [
        " ___ ",
        "|_ _|",
        " | | ",
        " | | ",
        "|___|",
    ],
    "V": [
        "__     __",
        "\\ \\   / /",
        " \\ \\ / / ",
        "  \\ V /  ",
        "   \\_/   ",
    ],
    "X": [
        "__  __",
        "\\ \\/ /",
        " \\  / ",
        " /  \\ ",
        "/_/\\_\\",
    ],
    "L": [
        " _    ",
        "| |   ",
        "| |   ",
        "| |__ ",
        "|____|",
    ],
    "C": [
        "  ____ ",
        " / ___|",
        "| |    ",
        "| |___ ",
        " \\____|",
    ],
    "D": [
        " ____  ",
        "|  _ \\ ",
        "| | | |",
        "| |_| |",
        "|____/ ",
    ],
    "M": [
        " __  __ ",
        "|  \\/  |",
        "| |\\/| |",
        "| |  | |",
        "|_|  |_|",
    ],
]

public func toAsciiArt(_ roman: String) -> String {
    let lineCount = 5
    var lines = Array(repeating: "", count: lineCount)
    for ch in roman {
        guard let art = asciiLetters[ch] else { continue }
        for i in 0..<lineCount {
            if !lines[i].isEmpty { lines[i] += " " }
            lines[i] += art[i]
        }
    }
    return lines.joined(separator: "\n")
}
