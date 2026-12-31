# Two More Minutes 1.0 resubmission

Draft for #56. Keep the submission with the authorized account holder. Complete the [sandbox walkthrough](revenuecat.md#apple-sandbox-walkthrough-55) and verify the statements below against the uploaded build before sending.

## Saved draft changes

On December 30, 2026, the following replacements were saved and verified in the version 1.0 draft. All other listing and review text was preserved.

### Description

Unlimited timers, Puppy, Fox, Orchard, Meadow, and all celebrations are free. The optional Classic Collection adds 14 characters and three backgrounds with a one-time purchase. Future additions to Classic are included. Other collections may be sold separately.

### Review notes

No sign-in is required. Tap Customize, then the locked Bear in Image. Buy Classic to select Bear and unlock 14 characters and three backgrounds permanently. Verify Sunset in Background. Restore purchases is available on the offer and in Settings under Collections.

## Resolution Center response

Use only after confirming both corrections in App Store Connect.

> Thank you for reviewing Two More Minutes. For guideline 2.3.2, we removed the duplicate promotional images from the previous subscriptions. The Classic Collection has no promotional image.
>
> For guideline 3.1.2, we replaced both subscriptions with a non-consumable in-app purchase. Classic Collection unlocks 14 characters and three backgrounds permanently. All timer features and celebrations remain free. You can find the purchase by tapping Customize and then Bear. Only Classic Collection is included with this submission.

## Release record

- Start from a clean `codex/collection-purchases` checkout. Record the full Git SHA, confirm the Apple SDK key is present and archive Release for iOS. The project defaults to build 1. Choose an unused build number above the latest upload and verify version 1.0, bundle ID and build in the archive and App Store Connect.
- Check the [iPhone](../art/app-store/iphone-preview.jpg) and [iPad](../art/app-store/ipad-preview.jpg) sets against the archive. Verify the free choices, locks, celebration picker and artwork counts. The examples include paid backgrounds. Identify optional purchases in the listing and replace mismatched captures. Check the published privacy policy against the [updated copy](privacy-policy.md).
- Confirm the legacy promotions and subscriptions remain excluded and Classic has no promotional image. Confirm the attached iPhone **review** screenshot matches the hosted offer in the release candidate. Confirm US $4.99, localized pricing, Family Sharing and the selected product on the submission summary.
- After the account holder submits, record the time, version, actual uploaded build and exact SHA in #56. Tag that SHA as `v<version>-build.<number>`. Preserve the tag and branch. Merge the tagged revision into main for #57, retain newer timer and typography work, reconcile documentation and rerun UI tests. Record the integration SHA and results.
