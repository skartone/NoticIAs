import Foundation

extension String {
    /// Truncates the string to a maximum number of characters.
    /// This is critical for keeping the prompt size under Gemma's context window.
    func truncated(to length: Int) -> String {
        if self.count <= length {
            return self
        }
        let index = self.index(self.startIndex, offsetBy: length)
        return String(self[..<index]) + "..."
    }
}
