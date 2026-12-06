# RevenueCat setup for Toddler Timer

The app resolves the RevenueCat and RevenueCatUI products through Swift Package Manager. The default bundle ID is `com.michaelbiggers.toddler-timer`. Build with that ID or set `PRODUCT_BUNDLE_IDENTIFIER` to the iOS app already registered in App Store Connect and RevenueCat.

Supply the matching RevenueCat **public Apple SDK key** in the Xcode build setting `TODDLER_TIMER_REVENUECAT_API_KEY`. The generated app Info.plist exposes it as `RevenueCatAPIKey`. For local Debug and Release builds, put `TODDLER_TIMER_REVENUECAT_API_KEY = appl_…` in `Config/RevenueCat.local.xcconfig` (ignored by Git). In CI, create that file before archiving or pass the setting to xcodebuild. Keep App Store Connect server credentials in the dashboard. With an empty key, the timer and starter artwork work and locked tiles explain that subscriptions are unavailable. [RevenueCat iOS setup](https://www.revenuecat.com/docs/getting-started/installation/ios)

## App Store Connect and RevenueCat

1. In App Store Connect, add two auto-renewable products to a single subscription group. Use one year at US $5.99 and one month at US $0.99. Leave both products without introductory offers or trials.
2. In RevenueCat, connect the iOS app to App Store Connect and import both products. Attach both products to the entitlement `two_more_minutes_unlimited`. In the current offering, map the same products to the standard Annual and Monthly packages.
3. Publish a RevenueCat Paywall for that offering. Describe access to all subscriber pictures and backgrounds, including Bear, Bunny, Kitten, Sunset, Beach, and Snowy Woods. Add a selectable package component for Annual and Monthly, mark Annual as the default selection, and put `{{ product.price_per_period }}` in each package component to show the localized price and renewal period. Add a Subscribe purchase button, a Restore purchases button using the restore action, and an icon-only close button using the dismiss action. [Paywall components](https://www.revenuecat.com/docs/tools/paywalls/creating-paywalls/components) · [Localized price variables](https://www.revenuecat.com/docs/tools/paywalls/creating-paywalls/variables)
4. Toddler Timer uses RevenueCat's anonymous App User IDs. RevenueCat aliases its anonymous owner on restoration, so a caregiver can restore on a fresh installation using the same App Store account. Verify that the project supports the fresh-install restore walkthrough. [RevenueCat restore behavior](https://www.revenuecat.com/docs/projects/restore-behavior)

Use the same privacy policy URL for the paywall’s Privacy button and the App Store Connect privacy policy field. [Two More Minutes privacy policy](https://michaelbiggers.com/two-more-minutes/privacy)

## Sandbox walkthrough

Use a build with the public Apple SDK key and a sandbox Apple account on a supported device. The SDK loads the current hosted paywall when the caregiver taps a locked tile.

1. Tap Bear in Customize. Verify that both localized prices and renewal periods are visible, Annual is preselected, and no trial is offered. Close and verify the original picture remains selected.
2. Tap Bear again. Switch to Monthly and subscribe. Verify that Bear is selected and the entire subscriber catalog is selectable. Repeat with Annual using a separate clean sandbox purchase and verify the same access.
3. Use the same sandbox Apple account as one successful purchase on a fresh installation. Tap Bear, then Restore purchases. Confirm Bear is selected and all subscriber pictures and backgrounds are available.
