import FirebaseAuth
import FirebaseFirestore

enum ProfileEmailAvailability {
    static func isAvailable(_ email: String) async throws -> Bool {
        let currentUserID = Auth.auth().currentUser?.uid
        let documents = try await Firestore.firestore()
            .collection("users")
            .whereField("email", isEqualTo: email)
            .getDocuments()
            .documents

        return !documents.contains { $0.documentID != currentUserID }
    }
}

enum ProfileUsernameAvailability {
    static func isAvailable(_ username: String) async throws -> Bool {
        let usernameKey = username
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        let document = try await Firestore.firestore()
            .collection("usernames")
            .document(usernameKey)
            .getDocument()

        guard document.exists else { return true }
        return document.data()?["uid"] as? String == Auth.auth().currentUser?.uid
    }
}
