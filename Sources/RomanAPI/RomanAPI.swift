import Hummingbird
import RomanConverter

@main
struct RomanAPI {
    static func main() async throws {
        let router = Router()

        router.get("health") { _, _ -> HTTPResponse.Status in
            return .ok
        }

        router.get("roman/{number}") { request, context -> String in
            guard let param = context.parameters.get("number"),
                  let number = Int(param), number > 0 else {
                throw HTTPError(.badRequest, message: "Provide a positive integer")
            }
            return toRoman(number)
        }

        router.get("roman/{number}/ascii") { request, context -> String in
            guard let param = context.parameters.get("number"),
                  let number = Int(param), number > 0 else {
                throw HTTPError(.badRequest, message: "Provide a positive integer")
            }
            return toAsciiArt(toRoman(number))
        }

        let app = Application(
            router: router,
            configuration: .init(address: .hostname("0.0.0.0", port: 8080))
        )
        try await app.runService()
    }
}
