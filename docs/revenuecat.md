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

1. In Two More Minutes → In-App Purchases, verify the existing **Classic Collection** product against the table above. Confirm the English description reads “Add 14 characters and 3 backgrounds to your timer.” Check Family Sharing is enabled. Apple makes this setting irreversible.
2. Check availability and localized prices for every planned storefront. Only the US was explicitly configured. Verify a second storefront is available before testing its localized price.
3. Replace the blank **review screenshot** with a capture of the hosted purchase flow on the release candidate. This is separate from the **promotional image**. Leave Classic's promotional image empty. Remove the promotional images from both old subscriptions and keep their product records.
4. Attach only Classic to the replacement 1.0 submission. Check the submission summary for leftover subscription items. See the [draft review notes](app-review.md).

## RevenueCat and hosted paywall

1. Compare the product, entitlement and Lifetime package with the verified IDs below. Confirm the offering contains only Classic and that the hosted paywall uses that package.
2. Check the [hosted paywall](https://app.revenuecat.com/projects/fb5a3207/paywalls/pw22d035b2babc4138/builder) on phone and tablet. Verify the offer describes 14 additional characters and three backgrounds, permanent access, no subscription and the possibility of separately sold collections. Check purchase, **Restore purchases**, close and the [privacy policy](https://michaelbiggers.com/two-more-minutes/privacy).
3. Verify Classic remains current. Check that no targeting rule or experiment still serves the old offer. Retain the historical offering, products and `two_more_minutes_unlimited` entitlement outside the launch flow.
4. Confirm [restore behavior](https://www.revenuecat.com/docs/projects/restore-behavior) supports anonymous users reinstalling with the same Apple account. Verify with the walkthrough below.

## Verification record

- **2026-12-30, before migration** — RevenueCat CLI confirmed the project, App Store app and bundle ID above. The current offering was `default` (`ofrng7a05325de7`) with `$rc_monthly`, `$rc_annual` and Main Paywall (`pw961afda5c4224129`). Apple products were `unlimited_month`, `unlimited_annual` and inactive `unlimited_monthly`. The only entitlement was `two_more_minutes_unlimited`. No Classic product was present.
- **App Store Connect** — RevenueCat’s App Store sync reported `applied` for one new product, `classic_collection`, with US availability, US $4.99, English metadata, review notes and approved Family Sharing enabled. The sync used a blank review screenshot as a fallback. Its replacement, legacy promotional image removal and submission checks remain pending.
- **2026-12-30, RevenueCat mapping** — The CLI returned non-consumable `prod9b491e57b9` for `classic_collection` in the App Store app. Entitlement `entl64bd08614f` lists only that product. Offering `ofrngc09b52ce66` contains only Lifetime package `pkge5ed2df1e24`, which lists the same product. The former default offering is no longer current.
- **Hosted paywall** — Preview and configuration checks confirmed purchase, restore and dismiss actions. Both price fields use the [localized price variable](https://www.revenuecat.com/docs/tools/paywalls/creating-paywalls/variables) `{{ product.price }}`. The preview showed a sample $119.99. Verify US $4.99 against Apple's sheet in sandbox. After approval, the CLI confirmed publication of `pw22d035b2babc4138` and activation of Classic as the current offering. The offering verification returned no issues.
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
