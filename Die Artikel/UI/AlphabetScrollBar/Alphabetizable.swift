import Foundation


// Protocol for items that can be sorted alphabetically.
public protocol Alphabetizable: Identifiable, Equatable {
  var id: UUID { get }
  var name: String { get }
}
