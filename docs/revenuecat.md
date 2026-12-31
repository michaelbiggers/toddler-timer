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
3. Compare the attached **review screenshot** with the release candidate. Replace it if the hosted offer changes. This is separate from the **promotional image**. Leave Classic's promotional image empty. Keep both old subscriptions without promotional images and retain their product records.
4. Attach only Classic to the replacement 1.0 submission. Check the submission summary for leftover subscription items. See the [submission record and review fix instructions](app-review.md).

## RevenueCat and hosted paywall

1. Compare the product, entitlement and Lifetime package with the verified IDs below. Confirm the offering contains only Classic and that the hosted paywall uses that package.
2. Check the [hosted paywall](https://app.revenuecat.com/projects/fb5a3207/paywalls/pw22d035b2babc4138/builder) on phone and tablet. Verify the offer describes 14 additional characters and three backgrounds, permanent access, no subscription and the possibility of separately sold collections. Check purchase, **Restore purchases**, close and the [privacy policy](https://michaelbiggers.com/two-more-minutes/privacy).
3. Verify Classic remains current. Check that no targeting rule or experiment still serves the old offer. Retain the historical offering, products and `two_more_minutes_unlimited` entitlement outside the launch flow.
4. Confirm [restore behavior](https://www.revenuecat.com/docs/projects/restore-behavior) supports anonymous users reinstalling with the same Apple account. Verify with the walkthrough below.

## Verification record

- **2026-12-30, before migration** — RevenueCat CLI confirmed the project, App Store app and bundle ID above. The current offering was `default` (`ofrng7a05325de7`) with `$rc_monthly`, `$rc_annual` and Main Paywall (`pw961afda5c4224129`). Apple products were `unlimited_month`, `unlimited_annual` and inactive `unlimited_monthly`. The only entitlement was `two_more_minutes_unlimited`. No Classic product was present.
- **App Store Connect** — RevenueCat’s App Store sync reported `applied` for one new product, `classic_collection`, with US availability, US $4.99, English metadata, review notes and approved Family Sharing enabled. The blank review screenshot was replaced with the physical iPhone capture below. Apple confirmed Family Sharing on [Classic](https://appstoreconnect.apple.com/apps/6843451355/distribution/iaps/6854464276) and showed an empty optional image slot. Both legacy promotional images were removed. The [rejected submission](https://appstoreconnect.apple.com/apps/6843451355/distribution/reviewsubmissions/details/9d80c015-910c-479e-8894-97f112475d12) shows the monthly, annual and subscription group items as Removed. The product records remain intact.
- **2026-12-30, RevenueCat mapping** — The CLI returned non-consumable `prod9b491e57b9` for `classic_collection` in the App Store app. Entitlement `entl64bd08614f` lists only that product. Offering `ofrngc09b52ce66` contains only Lifetime package `pkge5ed2df1e24`, which lists the same product. The former default offering is no longer current.
- **Hosted paywall** — Preview and configuration checks confirmed purchase, restore and dismiss actions. Both price fields use the [localized price variable](https://www.revenuecat.com/docs/tools/paywalls/creating-paywalls/variables) `{{ product.price }}`. The tester confirmed US $4.99 on Apple’s sheet in TestFlight. After approval, the CLI confirmed publication of `pw22d035b2babc4138` and activation of Classic as the current offering. The offering verification returned no issues.

### Verification for #55 · 2026-12-30

Local device and simulator checks used Debug 1.0 (1). The iPhone TestFlight results are recorded separately. See the [verified archive and submission](app-review.md).

**Hosted paywall on a physical device.** On iPhone 15 Pro running iOS 27.2.1 (`cdb4680`), the hosted offer showed $4.99 in both price fields and a visible restore action. The second capture confirmed that all three benefits, including “Includes future Classic additions”, fit above the one-time purchase panel without scrolling. Swiping down dismissed the offer. The original 1178 × 2556 capture triggered Apple's dimensions warning. After resizing to 1179 × 2556, App Store Connect displayed the new thumbnail without the warning (review screenshot `a26e6b2b-2c9e-4323-98a6-4ad49949925a`). The check stopped before Apple's confirmation sheet. No transaction or restore was attempted.

**Simulator regression results.** All listed tests passed on iOS 26.5. Purchase and ownership scenarios used the controlled artwork store. The runs span several revisions.

| Simulator | Revision | Passed | Coverage |
| --- | --- | ---: | --- |
| iPad Air 11-inch (M4) | `4aba250` | 17/17 | Setup, customization, free finales, picture reveal, Settings privacy link, timer controls and lifecycle |
| iPhone 17 Pro | `2e85af8` | 17/17 | Same baseline suite |
| iPad Air 11-inch (M4) | `2e85af8` | 15/15 | Locked artwork, dismissal, cancellation, purchase and selection, Settings, both restore paths, independent collections, Shuffle, offline launch and stale responses |
| iPad Air 11-inch (M4) and iPhone 17 | `cdb4680` (iPad), pre-commit #54 (iPhone) | 1/1 each | Loss during a countdown, followed by Again or return to setup |

**Post-review regression.** The iOS Release build compiled without signing at `f058455`. All 35 current UI test methods had passing results across iOS 26.5 simulators. The iPhone 17 Pro ran 10 timer, Settings and celebration tests. The iPhone 17 ran nine customization, offline and reveal tests. The 11-inch iPad Air ran the 16 store tests. Its initial run reported one obsolete test name, so the renamed character test and both new race tests were run explicitly. The count excludes the obsolete name. The new cases cover an earlier Settings restore finishing after purchase and a pending purchase approved after dismissal.

**iPhone TestFlight results reported by the tester.** The Classic purchase, automatic selection, access to both categories and offline cold launch passed. A fresh install recognized Classic automatically and Settings restore succeeded. On another fresh install, launching offline and reconnecting from Customize allowed a manual paywall restore. Bear became selected and Meadow stayed selected. The tester confirmed that Apple’s purchase sheet on TestFlight 1.0 (20261230.1) matched the hosted one-time price of US $4.99. Classic is available only in the US.

**Hosted paywall on the 11-inch iPad Air (M4) simulator.** A focused UI test passed on iPadOS 26.5 at `26db6ff` with the hosted offer and no controlled store. The default screen showed Puppy and Orchard. Settings showed Restore purchases as the only Collections action. Selecting Fox and Meadow allowed a free timer to start. Tapping locked Bear showed all three benefits, the one-time price and Buy button at $4.99, Restore purchases, Privacy Policy and the close control without scrolling in portrait. Swiping down returned to customization with Bear locked. No iPad transaction was attempted. No blocking layout issues were observed.

**Deferred until after launch.** Family Sharing is enabled for Classic. The owner will verify shared access with their own family after release. Shared access and its withdrawal remain unverified and do not block submission. No change to the live family group is required for release.

Record the build number, revision, device, OS, storefront, observed prices and results in the relevant release ticket. Keep account details and credentials out of screenshots.

## Apple sandbox walkthrough (#55)

Use a signed build with the Apple SDK key on iPhone and iPad, including the reviewed 11-inch iPad Air. Disable any local StoreKit configuration and controlled test store. Use [Sandbox Apple Accounts](https://developer.apple.com/help/app-store-connect/test-in-app-purchases/manage-sandbox-apple-account-settings) with no previous purchase for initial checks.

1. On the submitted build use Image and Celebration. On main use Character and Finale. Run a free timer. Verify Puppy, Fox, Orchard, Meadow and all finales are available. In Settings, Collections should show only **Restore purchases**. Check locked labels with VoiceOver.
2. Tap Bear. Compare the hosted offer and Apple confirmation sheet. Verify US $4.99 once, then repeat with the localized price if another storefront is enabled. Check text wrapping, price, close and restore controls on both device sizes. Close the paywall and confirm the setup and access stay unchanged.
3. Buy from Bear. Verify immediate selection, unchanged background, all 14 additional characters and three additional backgrounds unlocked, and Classic in Settings. Repeat from Sunset with a clean buyer and check that the character stays selected.
4. Save paid artwork, quit, disable networking and relaunch. Start immediately and check both selections. Reconnect and confirm continued access on a later cold launch.
5. Reinstall using the buyer's account. Record automatic recognition separately. If locked, restore from Bear and verify acknowledgement, selection and access to both categories. Repeat on a fresh install from Settings, preserving the current setup. If automatic recognition prevents a manual path, record that limitation.

## Deferred sandbox checks

The owner deferred both checks. Neither has been verified in the Apple sandbox, and neither blocks submission.

- Cancel Apple’s purchase sheet for a new buyer. Verify that the paywall dismisses, the setup stays unchanged and Classic remains locked.
- Use a sandbox build with [Apple’s refund request sheet](https://developer.apple.com/documentation/storekit/testing-refund-requests) to request a refund for Classic. Once the refund is confirmed, relaunch online and check that Classic disappears and unavailable selections fall back to the free defaults. Record any propagation delay.

## Family Sharing follow-up after launch

Verify Classic on an eligible family member’s device without purchasing again. The following sandbox steps remain available for isolated testing of sharing and withdrawal.

1. Create a [Sandbox Test Family](https://developer.apple.com/documentation/storekit/testing-family-sharing) with two accounts in the same region. Enable purchase sharing. Verify that the eligible second member sees Classic just like the buyer, without paying again. Restore if needed.
2. On the recipient's device start a timer with Classic artwork. Stop sharing purchases for that sandbox member. Verify the timer finishes unchanged. After a fresh online ownership check confirms loss, verify Classic disappears from the recipient's Settings and only unavailable selections fall back to Puppy or Orchard. Check the buyer still has access. Record propagation delays and any unobserved revocation separately.
