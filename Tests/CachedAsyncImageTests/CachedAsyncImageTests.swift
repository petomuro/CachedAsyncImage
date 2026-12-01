import Foundation
import Testing
@testable import CachedAsyncImage

@Suite struct URLValidationTests {
    @Test(arguments: [
        "https://example.com/image.png",
        "http://example.com/a/b/c.jpg?size=large"
    ])
    func acceptsWebURLs(_ string: String) {
        #expect(ImageLoader.isValidURL(string))
    }

    @Test(arguments: [
        "",
        "not a url",
        "https://example.com/a.png https://example.com/b.png"
    ])
    func rejectsInvalidURLs(_ string: String) {
        #expect(!ImageLoader.isValidURL(string))
    }
}

@Suite struct DiskCacheFileNameTests {
    @Test func isFileSystemSafe() throws {
        let url = try #require(URL(string: "https://example.com/path/image.png?w=100&h=100"))
        let name = ImageCacheManager.fileName(for: url)

        #expect(name.hasSuffix(".png"))
        #expect(!name.dropLast(4).contains("/"))
        #expect(!name.dropLast(4).contains("?"))
    }

    @Test func isStableAndUniquePerURL() throws {
        let first = try #require(URL(string: "https://example.com/a.png"))
        let second = try #require(URL(string: "https://example.com/b.png"))

        #expect(ImageCacheManager.fileName(for: first) == ImageCacheManager.fileName(for: first))
        #expect(ImageCacheManager.fileName(for: first) != ImageCacheManager.fileName(for: second))
    }
}

@Suite struct ImageLoaderTests {
    @Test func sharesOneLoaderPerURL() throws {
        let url = try #require(URL(string: "https://example.invalid/shared.png"))

        #expect(ImageLoader.shared(for: url) === ImageLoader.shared(for: url))
    }

    @Test func marksInvalidURLAsFailedImmediately() throws {
        let url = try #require(URL(string: "invalid"))
        let loader = ImageLoader.shared(for: url)

        #expect(loader.didFail)
        #expect(loader.image == nil)
    }
}
