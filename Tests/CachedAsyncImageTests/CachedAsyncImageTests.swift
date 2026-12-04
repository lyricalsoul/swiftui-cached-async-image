import Testing
import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
@testable import CachedAsyncImage

@Test func sessionIsSharedPerCache() {
    let cache = URLCache(memoryCapacity: 0, diskCapacity: 0)
    #expect(SessionStore.shared.session(for: cache) === SessionStore.shared.session(for: cache))
    #expect(SessionStore.shared.session(for: cache) !== SessionStore.shared.session(for: .shared))
}

@Test func decodesPNG() async throws {
    let context = try #require(CGContext(data: nil, width: 20, height: 10, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
    let image = try #require(context.makeImage())
    let data = NSMutableData()
    let destination = try #require(CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil))
    CGImageDestinationAddImage(destination, image, nil)
    #expect(CGImageDestinationFinalize(destination))
    let decoded = try #require(await decodeForDisplay(data as Data, scale: 1))
    #expect(decoded.size.width == 20 && decoded.size.height == 10)
    #expect(await decodeForDisplay(Data("nope".utf8), scale: 1) == nil)
}
