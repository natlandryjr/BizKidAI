# BizKid.ai — iOS App (Xcode Project)

A native iOS WKWebView wrapper for [bizkid.ai](https://bizkid.ai) that delivers the full web experience as a native iPhone and iPad app.

---

## Setup Instructions

### 1. Open in Xcode

```
File → Open → BizKidAI.xcodeproj
```

Requires **Xcode 15.4+** and **macOS 14+**.

### 2. Set Your Development Team

In the project navigator, select **BizKidAI** → **Signing & Capabilities** → set your **Team** to your Apple Developer account.

Replace `942D2DKRWV` in `project.pbxproj` with your actual Team ID (found at [developer.apple.com](https://developer.apple.com/account)).

### 3. Add App Icons

Copy all PNG files from the `AppIcons/AppIcon.appiconset/` folder (in the parent directory) into:

```
BizKidAI/Assets.xcassets/AppIcon.appiconset/
```

The `Contents.json` is already configured with all required sizes.

### 4. Add the Splash Screen Image

Add your `icon_1024x1024.png` to the Assets catalog as `AppIcon-Splash` (used by the native splash screen in `ContentView.swift`).

### 5. Configure Bundle ID

The bundle identifier is set to `ai.bizkid.app`. If you need a different identifier, update it in:
- **Build Settings** → `PRODUCT_BUNDLE_IDENTIFIER`
- **Info.plist** → `CFBundleURLTypes` → `CFBundleURLName`

### 6. Universal Links (Deep Linking)

To enable Universal Links so `bizkid.ai/s/*` URLs open in the app instead of Safari, add an `apple-app-site-association` file to your web server:

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "942D2DKRWV.ai.bizkid.app",
        "paths": ["/s/*", "/dashboard", "/pricing", "/features"]
      }
    ]
  }
}
```

Host this file at: `https://bizkid.ai/.well-known/apple-app-site-association`

---

## Architecture

```
BizKidApp.swift          — @main entry point, sets dark color scheme
ContentView.swift        — Root view: SplashView + WebAppView
  SplashView             — Animated bee mascot splash (2 second display)
  WebAppView             — WKWebView wrapper (UIViewRepresentable)
    Coordinator          — WKNavigationDelegate + WKUIDelegate
                           • Deep link routing (bizkid.ai in-app, external → Safari)
                           • window.open() handling
                           • Native alert() support
                           • Offline error page with retry
```

---

## Key Behaviors

| Feature | Implementation |
|---|---|
| Splash screen | Native SwiftUI, 2s display, fade-out transition |
| Web content | `WKWebView` loading `https://bizkid.ai` |
| Navigation | Back/forward swipe gestures enabled |
| External links | Open in Safari via `UIApplication.shared.open()` |
| Offline | Custom HTML error page with Retry button |
| Cookies | `WKWebsiteDataStore.default()` — persists login sessions |
| Orientation | Portrait + Landscape on both iPhone and iPad |
| Status bar | Light content (white text on dark background) |

---

## App Store Submission Checklist

- [ ] Set Development Team in Signing & Capabilities
- [ ] Add all app icons to Assets.xcassets/AppIcon.appiconset/
- [ ] Add `AppIcon-Splash` image asset for splash screen
- [ ] Configure Universal Links (apple-app-site-association file on server)
- [ ] Test on physical device (iPhone + iPad)
- [ ] Archive → Distribute App → App Store Connect
- [ ] Complete Privacy Nutrition Labels in App Store Connect
- [ ] Add `https://bizkid.ai/privacy` as Privacy Policy URL
- [ ] Add `https://bizkid.ai/support` as Support URL
- [ ] Set age rating (likely 4+)
- [ ] Upload at least 3 screenshots per device size

---

## Privacy Nutrition Labels

In App Store Connect, declare the following data types:

| Data Type | Collected? | Purpose | Linked to User? |
|---|---|---|---|
| Email Address | Yes | Account creation | Yes |
| Name | Yes | Account creation | Yes |
| Usage Data | Yes | Analytics | No |
| Crash Data | Yes | App stability | No |

---

## Minimum Deployment Target

**iOS 16.0** — covers 97%+ of active iPhone devices as of 2026.
