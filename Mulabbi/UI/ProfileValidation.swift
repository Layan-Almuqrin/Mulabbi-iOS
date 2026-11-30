import Foundation

struct SettingsValidationRule {
    let title: String
    let isMet: Bool
}

extension String {
    var isBlank: Bool {
        trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var isValidEmail: Bool {
        let value = normalizedEmail
        let pattern = #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#
        return value.range(of: pattern, options: .regularExpression) != nil
    }

    var normalizedEmail: String {
        trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    var isValidAge: Bool {
        let digits = trimmingCharacters(in: .whitespacesAndNewlines)
        guard digits.count <= 3,
              digits.allSatisfy({ $0.isASCII && $0.isNumber }),
              let value = Int(digits)
        else { return false }
        return value >= 15
    }

    var withWesternDigits: String {
        map { character in
            character.wholeNumberValue.map(String.init) ?? String(character)
        }
        .joined()
    }

    var hasValidUsernameLength: Bool {
        (4...20).contains(count)
    }

    var hasValidUsernameCharacters: Bool {
        !isEmpty && allSatisfy { character in
            character == "_"
                || (character.isASCII && (character.isLetter || character.isNumber))
        }
    }

    var hasUsernameLetter: Bool {
        contains { $0.isASCII && $0.isLetter }
    }

    var hasNoUsernameSpaces: Bool {
        !isEmpty && !contains(where: \.isWhitespace)
    }

    var isValidUsername: Bool {
        hasValidUsernameLength
            && hasValidUsernameCharacters
            && hasUsernameLetter
            && hasNoUsernameSpaces
    }

    var hasValidPasswordLength: Bool {
        count >= 8
    }

    var hasPasswordUppercase: Bool {
        contains { $0.isASCII && $0.isUppercase }
    }

    var hasPasswordNumber: Bool {
        contains { $0.isASCII && $0.isNumber }
    }

    var isValidPassword: Bool {
        hasValidPasswordLength
            && hasPasswordUppercase
            && hasPasswordNumber
    }

    var usernameRules: [SettingsValidationRule] {
        [
            SettingsValidationRule(
                title: "4 to 20 characters",
                isMet: hasValidUsernameLength
            ),
            SettingsValidationRule(
                title: "English letters, numbers and _ only",
                isMet: hasValidUsernameCharacters
            ),
            SettingsValidationRule(
                title: "At least one letter",
                isMet: hasUsernameLetter
            ),
            SettingsValidationRule(
                title: "No spaces",
                isMet: hasNoUsernameSpaces
            )
        ]
    }

    var passwordRules: [SettingsValidationRule] {
        [
            SettingsValidationRule(
                title: "At least 8 characters",
                isMet: hasValidPasswordLength
            ),
            SettingsValidationRule(
                title: "At least one uppercase letter",
                isMet: hasPasswordUppercase
            ),
            SettingsValidationRule(
                title: "At least one number",
                isMet: hasPasswordNumber
            )
        ]
    }
}
