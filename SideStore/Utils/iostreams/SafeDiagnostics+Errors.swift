import Foundation
import SideSign

extension SafeDiagnostics {
    /// Preserve Apple's numeric error or the Anisette HTTP status without a payload.
    nonisolated static func numericCode(_ error: Error) -> Int {
        if let serverError = error as? SideSign.ServerError,
           case .underlyingError(let code, _) = serverError {
            return code
        }
        if let anisetteError = error as? SideSign.AnisetteError,
           case .badServerResponse(let statusCode, _) = anisetteError {
            return statusCode
        }
        return (error as NSError).code
    }
}
