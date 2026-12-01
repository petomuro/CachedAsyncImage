# CachedAsyncImage

## 🔍 Overview

`CachedAsyncImage` is a SwiftUI view that loads and displays an image from a URL, using both in-memory and disk-based caching. It's optimized for performance and memory efficiency, designed to prevent unnecessary image reloads across sessions.

It is designed to work seamlessly with [CustomImage](https://github.com/petomuro/CustomImage), providing a robust image pipeline.

## 📋 Requirements

- iOS 15+ (uses `UIImage`, so iOS only)
- Swift 5.9+

## 📦 Installation

### Xcode

1. **File → Add Package Dependencies…**
2. Enter `https://github.com/petomuro/CachedAsyncImage`
3. Choose **Up to Next Major Version** from `1.0.2`

### Package.swift

```swift
dependencies: [
    .package(url: "https://github.com/petomuro/CachedAsyncImage", from: "1.0.2")
],
targets: [
    .target(
        name: "YourTarget",
        dependencies: ["CachedAsyncImage"]
    )
]
```

## 💡 Usage

```swift
import CachedAsyncImage
import SwiftUI

struct PhotoView: View {
    let url: URL

    var body: some View {
        CachedAsyncImage(url: url) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            ProgressView()
        }
        .frame(width: 120, height: 120)
        .clipped()
    }
}
```

### API

```swift
public struct CachedAsyncImage<Content: View, Placeholder: View>: View {
    public init(
        url: URL,
        @ViewBuilder content: @escaping (Image) -> Content,
        @ViewBuilder placeholder: @escaping () -> Placeholder
    )
}
```

## 📦 Features

- 🧠 **Memory cache** via `NSCache` with a 50 MB cost limit and memory usage tracking
- 💾 **Disk cache** in the app's Caches directory, persisted across launches
- 🔄 **Automatic promotion** of disk images to the memory cache
- 🔁 **Request deduplication**: views showing the same URL share a single download
- 🧪 **Remote URL validation** using `NSDataDetector`

## 🔄 Image Fetch Flow

1. Try to fetch from in-memory cache
2. Fallback to disk cache if not found
3. If not on disk, download via `URLSession`
4. On success, store in both memory and disk
5. If it fails, show placeholder

## ⚙️ How It Works

These types are internal to the package; they are listed here to explain its behavior.

- **ImageCacheManager**: singleton managing the two-tier cache (memory via `NSCache`, disk via `FileManager`). A `CacheImageWrapper` tracks the memory cost of each image and reports evictions.
- **MemoryUsageTracker**: actor that keeps memory usage accounting accurate when images are evicted.
- **ImageLoader**: one loader per URL; deduplicates fetches, publishes the image state and failure flag, loads via `URLSession` and promotes disk images into the memory cache.

## 🌉 Integration with `CustomImage`

`CachedAsyncImage` is the backend renderer for remote images used in the [CustomImage](https://github.com/petomuro/CustomImage) component:

```swift
CustomImage.remote(
    url: URL(string: "https://example.com/image.png"),
    placeholder: Image(systemName: "photo"),
    placeholderColor: .gray
).view()
```

👉 See the [CustomImage documentation](https://github.com/petomuro/CustomImage#readme) for recommended usage and API details.

## 📄 License

MIT. See [LICENSE](LICENSE).
