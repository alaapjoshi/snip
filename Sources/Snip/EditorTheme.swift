import AppKit
import SwiftUI

enum EditorTheme {
  static let background = Color(nsColor: .windowBackgroundColor)
  static let accent = Color(nsColor: .systemBlue)

  static let defaultWidth: CGFloat = 980
  static let defaultHeight: CGFloat = 620
  static let minimumWidth: CGFloat = 680
  static let minimumHeight: CGFloat = 480
  static let windowPadding: CGFloat = 16
  static let spacing: CGFloat = 12
  static let surfaceRadius: CGFloat = 8
  static let clipRadius: CGFloat = 5
  static let filmstripHeight: CGFloat = 64
  static let playheadWidth: CGFloat = 2
  static let playheadInset: CGFloat = 6
  static let exportProgressWidth: CGFloat = 130
}
