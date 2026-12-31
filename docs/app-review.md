# App Store releases

## Release tags

Record the full source SHA from a clean checkout before archiving. After submission, use the version and build number verified in App Store Connect to create an annotated tag named `v<version>-build.<number>` on that exact commit. Push the tag to `origin` and verify that the remote tag resolves to the recorded SHA. Preserve the release branch and never move a submitted tag. A metadata-only resubmission reuses the existing tag.

For a replacement binary, branch from the submitted tag and use a new build number. Bring fixes forward into `main` and rerun the UI suite.

## Submitted build for 1.0

The account holder [submitted version 1.0 (20261230.1)](https://appstoreconnect.apple.com/apps/6843451355/distribution/reviewsubmissions/details/01270741-7c73-4528-9455-0e5329b806f4) on December 31, 2026 at 2:17 PM. App Store Connect showed two items waiting for review, the iOS app and Classic Collection. Both were configured for US availability only. See [#56](https://github.com/michaelbiggers/toddler-timer/issues/56).

The submitted source is `8044c58d4c918bcd173c9e514022d4e8796d02b0`, tagged `v1.0-build.20261230.1`. The release uses Image and Celebration. Current development uses Character and Finale and includes new timer controls and Fredoka typography.

## If Apple requests a fix

From a clean checkout, run `git switch -c codex/review-fix-20261230-1 v1.0-build.20261230.1` to work from the submitted code. Keep the tag and `codex/collection-purchases` intact.

### Required for the next binary after 1.0 (20261230.1)

Include the pending purchase approval fix from [cc03178](https://github.com/michaelbiggers/toddler-timer/commit/cc03178). It is already on `main`. Leave the submitted build in review. If Apple rejects it, include the fix in the replacement build.

For a branch based on `v1.0-build.20261230.1`, port the `ToddlerTimer/ArtworkStore.swift` changes and only the new `testEarlierLaunchRefreshCannotUndoPendingApproval` test in `ToddlerTimerUITests/ArtworkStoreTests.swift`. Skip the unrelated Fredoka and finale switch edits in that commit. Run `ArtworkStoreTests` and confirm that a delayed launch refresh cannot relock Classic after approval. Check [RevenueCat configuration and tests](revenuecat.md) before archiving.

## Listing and review notes

On December 30, 2026, the following replacements were saved and verified in the version 1.0 draft. All other listing and review text was preserved.

### Description

Unlimited timers, Puppy, Fox, Orchard, Meadow, and all celebrations are free. The optional Classic Collection adds 14 characters and three backgrounds with a one-time purchase. Future additions to Classic are included. Other collections may be sold separately.

### Initial review notes

No sign-in is required. Tap Customize, then the locked Bear in Image. Buy Classic to select Bear and unlock 14 characters and three backgrounds permanently. Verify Sunset in Background. Restore purchases is available on the offer and in Settings under Collections.

The account holder expanded these notes before submission with both guideline fixes and numbered testing instructions.

## Response template

Use only after confirming both corrections in App Store Connect.

> Thank you for reviewing Two More Minutes. For guideline 2.3.2, we removed the duplicate promotional images from the previous subscriptions. The Classic Collection has no promotional image.
>
> For guideline 3.1.2, we replaced both subscriptions with a non-consumable in-app purchase. Classic Collection unlocks 14 characters and three backgrounds permanently. All timer features and celebrations remain free. You can find the purchase by tapping Customize and then Bear. Only Classic Collection is included with this submission.

## Checklist for another submission

- For a replacement binary, start from the review fix branch above and verify the pending approval fix. Record the full Git SHA, confirm the Apple SDK key is present and archive Release for iOS. The project defaults to build 1. Choose an unused build number above the latest upload and verify version 1.0, bundle ID and build in the archive and App Store Connect.
- Check the [iPhone](../art/app-store/iphone-preview.jpg) and [iPad](../art/app-store/ipad-preview.jpg) sets against the archive. Verify the free choices, locks, celebration picker and artwork counts. The examples include paid backgrounds. Identify optional purchases in the listing and replace mismatched captures. Check the published privacy policy against the [updated copy](privacy-policy.md).
- Confirm the legacy promotions and subscriptions remain excluded and Classic has no promotional image. Confirm the attached iPhone **review** screenshot matches the hosted offer in the release candidate. Confirm US $4.99, localized pricing, Family Sharing and the selected product on the submission summary.
- After the account holder submits, record the time, version, actual uploaded build and exact SHA in #56. Follow the release tagging rules above. Merge the fix forward, retain newer timer and typography work, reconcile documentation and rerun UI tests. Record the integration SHA and results.
