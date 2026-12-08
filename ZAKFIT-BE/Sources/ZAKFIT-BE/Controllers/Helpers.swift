import Vapor

extension Request {
    // recupere l'id de l'utilisateur connecte grace au token
    func userId() throws -> UUID {
        let payload = try auth.require(UserPayload.self)
        guard let id = payload.userId else {
            throw Abort(.unauthorized)
        }
        return id
    }
}
