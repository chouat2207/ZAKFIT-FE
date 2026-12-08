import JWT
import Vapor

// le contenu du token JWT
struct UserPayload: JWTPayload, Authenticatable {
    var sub: SubjectClaim
    var exp: ExpirationClaim

    var userId: UUID? {
        UUID(uuidString: sub.value)
    }

    init(userId: UUID) {
        self.sub = SubjectClaim(value: userId.uuidString)
        // le token dure 7 jours
        self.exp = ExpirationClaim(value: Date().addingTimeInterval(60 * 60 * 24 * 7))
    }

    func verify(using algorithm: some JWTAlgorithm) async throws {
        try exp.verifyNotExpired()
    }
}
