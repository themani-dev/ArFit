import SwiftUI

extension Font {
    static func arDisplay() -> Font   { .system(size: 32, weight: .bold) }
    static func arTitle() -> Font     { .system(size: 24, weight: .semibold) }
    static func arHeading() -> Font   { .system(size: 18, weight: .semibold) }
    static func arSubhead() -> Font   { .system(size: 16, weight: .semibold) }
    static func arBody() -> Font      { .system(size: 15, weight: .regular) }
    static func arBodyMed() -> Font   { .system(size: 15, weight: .medium) }
    static func arCaption() -> Font   { .system(size: 13, weight: .regular) }
    static func arLabel() -> Font     { .system(size: 12, weight: .semibold) }
    static func arMicro() -> Font     { .system(size: 11, weight: .regular) }
    static func arNumLarge() -> Font  { .system(size: 28, weight: .bold) }
    static func arNumMed() -> Font    { .system(size: 22, weight: .bold) }
}
