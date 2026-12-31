# Classic Collection purchases

## Launch configuration

Use the **Two More Minutes** RevenueCat project (`projfb5a3207`) and its App Store app (`app6bf27b3abd`, bundle ID `com.michaelbiggers.toddler-timer`). The launch configuration for #50 is below. See the verification record for which steps are complete.

| Setting | Expected value |
| --- | --- |
| Apple product ID / RevenueCat store identifier | `classic_collection` |
| Product type | Non-consumable, US $4.99 once, localized elsewhere |
| RevenueCat entitlement lookup key | `classic_collection` |
| RevenueCat offering lookup key | `classic_collection` |
| Only package in the offering | Lifetime (`$rc_lifetime`) |

Set `TODDLER_TIMER_REVENUECAT_API_KEY` to the matching **public Apple SDK key** in the ignored `Config/RevenueCat.local.xcconfig` or pass it as a build setting in CI. Both Debug and Release read it as `RevenueCatAPIKey` in Info.plist. Keep server credentials out of the app and repository. Check each worktree separately. A build without the key can exercise free timers but cannot verify purchases.

## App Store Connect

1. In Two More Minutes, look up the product ID before creating anything. Create **Classic Collection** under In-App Purchases as a non-consumable. Use the US $4.99 price point, review Apple's localized prices and confirm availability in the app's storefronts. Use “Unlock 14 more characters and 3 backgrounds forever.” for the English description.
2. Confirm the bundle ID and product ID with the account owner before enabling Family Sharing. **Apple makes this irreversible.** Record the enabled setting.
3. Remove the promotional images from both legacy subscriptions. Keep their product records. Leave Classic's promotional image empty. Supply a separate review screenshot showing the actual purchase flow.
4. Attach only Classic to the replacement 1.0 submission. Check the submission summary for leftover subscription items.

## RevenueCat and hosted paywall

1. Check the existing Apple integration and import the Apple product, or match it to the existing RevenueCat product by store identifier. Verify the app and non-consumable type. Attach only this product to the Classic entitlement and the Classic offering's Lifetime package. Verify both links separately.
2. Attach a hosted paywall to that offering. Select Lifetime by default. Use the [localized package price](https://www.revenuecat.com/docs/tools/paywalls/creating-paywalls/variables) on the purchase button. Suggested copy follows.

   > **Classic Collection**
   >
   > Add 14 characters and 3 backgrounds. Pay once and keep Classic forever, including future additions to this collection. No subscription. Other collections may be sold separately.
   >
   > **Buy Classic for {{ product.price }}**

   Assign the purchase action to the button, the restore action to **Restore purchases** and the dismiss action to an accessible close button. Link Privacy to the [app privacy policy](https://michaelbiggers.com/two-more-minutes/privacy). Omit trials, renewal terms and unshipped features.
3. Preview the selected package, price and all actions on phone and tablet. After approval, publish the paywall and make Classic current. Check that no targeting rule or experiment still serves the old offer. Retain the historical offering, products and `two_more_minutes_unlimited` entitlement outside the launch flow.
4. Confirm [restore behavior](https://www.revenuecat.com/docs/projects/restore-behavior) supports anonymous users reinstalling with the same Apple account. Verify with the walkthrough below.

## Verification record

- **2026-12-30, before migration** — RevenueCat CLI confirmed the project, App Store app and bundle ID above. The current offering was `default` (`ofrng7a05325de7`) with `$rc_monthly`, `$rc_annual` and Main Paywall (`pw961afda5c4224129`). Apple products were `unlimited_month`, `unlimited_annual` and inactive `unlimited_monthly`. The only entitlement was `two_more_minutes_unlimited`. No Classic product was present.
- **App Store Connect** — Pending authenticated verification of Apple product, pricing, sharing, promotional images and submission contents.
- **2026-12-30, RevenueCat mapping** — The CLI returned non-consumable `prod9b491e57b9` for `classic_collection` in the App Store app. Entitlement `entl64bd08614f` lists only that product. Offering `ofrngc09b52ce66` contains only Lifetime package `pkge5ed2df1e24`, which lists the same product. This verifies RevenueCat's mapping only. Classic was not current. Paywall preview, publication and activation remain pending.
- **Apple sandbox** — Pending. Record the release build number, revision, device, OS, storefront, observed prices and results per step in #55. Keep account details and credentials out of screenshots. Track simulator regressions separately.

## Apple sandbox walkthrough (#55)

Use a signed build with the Apple SDK key on iPhone and iPad, including the reviewed 11-inch iPad Air. Disable any local StoreKit configuration and controlled test store. Use [Sandbox Apple Accounts](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/manage-sandbox-apple-account-settings) with no previous purchase for initial checks.

1. Run a free timer. Verify Puppy, Fox, Orchard, Meadow and all finales are available. In Settings, Collections should show only **Restore purchases**. Check locked labels with VoiceOver.
2. Tap Bear. Compare the hosted offer and Apple confirmation sheet. Verify US $4.99 once, then repeat in a second storefront with its localized price. Check text wrapping, price, close and restore controls on both device sizes. Close the paywall, then reopen and cancel Apple's sheet. Confirm neither action changes the setup or grants access.
3. Buy from Bear. Verify immediate selection, unchanged background, all 14 additional characters and three additional backgrounds unlocked, and Classic in Settings. Repeat from Sunset with a clean buyer and check that the character stays selected.
4. Save paid artwork, quit, disable networking and relaunch. Start immediately and check both selections. Reconnect and confirm continued access on a later cold launch.
5. Reinstall using the buyer's account. Record automatic recognition separately. If locked, restore from Bear and verify acknowledgement, selection and access to both categories. Repeat on a fresh install from Settings, preserving the current setup. If automatic recognition prevents a manual path, record that limitation.
6. Create a [Sandbox Test Family](https://developer.apple.com/documentation/storekit/testing-family-sharing) with two accounts in the same region. Enable purchase sharing. Verify that the eligible second member sees Classic just like the buyer, without paying again. Restore if needed.
7. On the recipient's device start a timer with Classic artwork. Stop sharing purchases for that sandbox member. Verify the timer finishes unchanged. After a fresh online ownership check confirms loss, verify Classic disappears from the recipient's Settings and only unavailable selections fall back to Puppy or Orchard. Check the buyer still has access. Record propagation delays and any unobserved revocation separately.
