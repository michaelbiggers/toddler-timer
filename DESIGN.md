# Toddler Timer

## Purpose

A caregiver sets a duration and hands the screen to a child. The child can follow time passing through a favorite picture and recognize the end through a chosen celebration, even before they can read a clock. The caregiver can start the same timer again without rebuilding it. The first release runs on iPhone and iPad. The timer is silent throughout, including at completion.

## Reading the references

| Photo | Visible evidence | Design implication |
| --- | --- | --- |
| [Setup](reference_photos/IMG_0749.PNG) | A dog portrait sits inside a gray ring over a forest scene. Wheels read 0 hours, 2 minutes, 25 seconds. A green play button sits below them. A gear, music note, picture, dice, and unlock banner surround the timer. | Keep the portrait, independent duration units, and one obvious start action. Give secondary controls names. |
| [Image picker](reference_photos/IMG_0750.PNG) | A sheet has Image, Background, and Celebration tabs. The dog has a green outline. Many pictures and the personal-photo option have padlocks. | Treat the foreground picture as its own choice. Make the current selection recognizable without relying on color. |
| [Background picker](reference_photos/IMG_0751.PNG) | A separate grid mixes illustrated and photographic scenes. The forest is outlined in green. | Changing scenery should preserve the subject and celebration. |
| [Celebration picker](reference_photos/IMG_0752.PNG) | Eight rows of five symbols include balloons, medals, and a pink bow. | Let the caregiver preview and select the symbol that appears when time is up. |
| [Celebration in progress](reference_photos/IMG_0753.PNG) | Pink bows fall across the screen. The dog is still visible, its ring is red, and the lower panel now shows a digital time with play and stop controls. Some digits are obscured. | Carry the chosen picture through completion. Keep particles behind the message and controls so both stay legible. |

The photos establish setup, customization, and the celebration. None of the five shows a partially covered picture. The clockwise picture reveal is a confirmed requirement. The agreed interactions below take precedence over the reference screens.

## Main screen

Build layout C (“Picture first”). Center the large circular portrait over the top edge of a compact, softly rounded control panel. Keep the top of the scene free of an app title or logo. Use the orchard as the full-bleed backdrop and the puppy as the initial portrait. Keep the composition stacked on iPhone and iPad, including wide windows. Cap the panel width on iPad. Preserve the circular crop and reveal position through resizing and rotation.

The interactive prototype opens in layout C. [Open the prototype](timer-prototype.html)

Use system UI wherever possible. On iOS and iPadOS, use native number pickers for hours, minutes, and seconds, system menus for dropdowns, and standard buttons, toggles, segmented controls, and sheets. Let each control adopt its platform’s touch, keyboard, VoiceOver, and Dynamic Type behavior. Reserve custom drawing for the illustrated scene, clockwise reveal, and emoji rain. Use a warm neutral panel, dark text, and a single accent for the primary action.

| State | Child sees | Caregiver actions |
| --- | --- | --- |
| Ready | Chosen scene and portrait with the timer ready underneath | Adjust hours, minutes, and seconds. Start, customize, shuffle, or open settings. |
| Running | Partially uncovered portrait as time elapses, and remaining time in large fixed-width digits | Pause or stop. Keep the setup tools out of the countdown. |
| Paused | Frozen overlay and digits plus a visible “Paused” label | Resume from the same remaining time or stop. |
| Finished | The selected emoji falls across the scene with the portrait fully revealed. The panel reads “Time’s up!” and shows zero. | “Again” starts a fresh countdown at the configured duration. “Done” returns to setup. |

### Picture reveal

Setup shows the complete picture so the caregiver can check the selection. Start and Again immediately cover the entire picture with a solid, opaque overlay clipped to its circle. The background stays visible. Uncover the picture with a clockwise sweep starting at twelve o’clock. For a two-minute timer, the right half is visible at 1:00 and the whole picture is visible at 0:00. Keep the uncovered portion at full brightness. Freeze the mask on pause and resume from that position.

### Countdown cues

Center a large, high-contrast numeral above both the picture and its reveal mask. When 10 seconds remain, show **10** once. Leave the portrait clear from 9 through 6 seconds. At 5 seconds, show **5**, then **4**, **3**, **2**, and **1** on successive seconds. At zero, clear the numeral and start the selected emoji rain immediately.

Each numeral fades in for 120 ms, holds for 600 ms, and fades out for 180 ms, for a total of 900 ms. The final 100 ms of the second leaves the picture clear. With reduced motion, hold the numeral steady for the same 900 ms. Drive these cues from the same remaining time as the digital clock. A short timer starts with its applicable cue. Pause hides the cue, resume continues at its current point, and returning from the background skips elapsed cues.

### Timer controls

Label the setup panel **Ready!** and show the selected celebration emoji below Start. Put an icon-only Settings button in the top-right corner of the screen. Keep Customize and Shuffle side by side when they fit.

Above the native duration pickers, show four presets labeled **10 sec**, **1 min**, **2 min**, and **5 min**. Leave extra space between the presets and the picker labels. Tapping a preset updates the pickers and saves the configured duration. The caregiver can fine-tune it before tapping Start. Set durations in whole seconds. Start is disabled at zero. Display minutes and zero-padded seconds during a session, adding hours when needed. Tapping Stop while running or paused immediately ends the session and returns to Ready. The configured duration and artwork remain selected. Stop skips the celebration and requires a single tap.

## Customization

“Customize” opens one sheet from setup. Keep its title, tabs, and close action in view while the grid scrolls. Use four columns on each tab. Give the active tile a checkmark and outline. Tapping an available choice applies it immediately. Closing returns to setup with the duration intact.

- **Image.** Show illustrated subjects cropped to the portrait circle. Offer bundled illustrations only. Personal-photo import and storage are outside the release scope.
- **Background.** Show scene-shaped thumbnails so a caregiver can judge the backdrop. Retain the current portrait when previewing a scene.
- **Celebration.** Offer party, award, music, dance, magic, heart, and holiday emoji, with 🎀 as the default. Each tile displays just the emoji and its selection indicator. Give the emoji a VoiceOver name. Show a brief preview at the bottom of the sheet so it stays visible while the grid scrolls. At zero, drop the selected emoji from the top of the scene like rain. Stagger the drops across the width for about four seconds. Keep the panel legible and interactive, then clear the drops. Again or Done clears the effect immediately. Use this same falling animation for every celebration emoji.
- **Shuffle.** Choose the image and background independently across all available built-in artwork, including seasonal artwork year-round. Keep duration and celebration. Apply and save the new pair immediately. The updated artwork is the feedback. Omit the shuffle notice and Undo action.

Save the configured duration in whole seconds and the selected built-in image and background identifiers in device-local preferences as soon as they change, including after Shuffle. On relaunch, restore those values before showing setup. Save the chosen celebration and reduced-motion preference alongside them. Store asset identifiers rather than image files. On first launch, use the puppy, orchard, two minutes, and 🎀. If an asset is unavailable, fall back to its starter default. A session’s remaining time is separate from the configured duration. Use original or licensed illustrations for the shipped collection.

## Artwork collections

Every family gets the full timer and every finale emoji, including future additions. The Starter Collection includes Puppy, Fox, Orchard and Meadow. Keep the name “Starter Collection” internal.

Classic Collection is the only paid collection at launch. A one-time US $4.99 purchase includes Bear, Bunny, Kitten, Airplane, Apple, Cow, Excavator, Flashlight, Goldfish, Octopus, Red Light, Rocket Ship, Strawberry and Trash Truck, plus Sunset, Beach and Snowy Woods. There is no subscription or trial.

Each built-in item belongs to one collection. Families can buy collections independently and mix any available character and background. Ownership includes future additions to that collection and continues year-round even if sales end. Other collections may be sold separately. See [ADR 0001](docs/adr/0001-independent-artwork-collections.md).

### Purchasing and restoring collections

Keep locked artwork visible alongside available choices in the customization grid. Give each locked tile a lock and an accessible label. Tapping it opens the remotely configured RevenueCat paywall for its collection. Avoid unsolicited prompts and never interrupt a countdown. Revisit the grid when additional collections arrive.

The Classic Collection paywall describes 14 additional characters and 3 additional backgrounds. Show the localized one-time price, permanent ownership, no subscription, and that additional collections may be sold separately. Provide purchase, **Restore purchases**, and close actions. After purchase, select the requested artwork and return to customization without a success screen. Dismissing the offer preserves the previous selection.

Replace the Subscription section in Settings with **Collections**. Show purchased collections and **Restore purchases**. With no purchases, show only **Restore purchases**. Keep purchase entry points in the customization grid. Remove subscription management and renewal messaging.

Restore all owned collections in one operation from Settings or the paywall. Acknowledge the restored collections. Only apply a pending artwork choice if its collection is now owned. Otherwise keep that tile locked and preserve the previous selection.

Enable Apple Family Sharing for Classic and future paid collections. Eligible family members can use the shared artwork without purchasing it again. Show shared and directly purchased collections identically in Settings, without an ownership-source label. On a new device or reinstall, use automatically recognized access when available and offer **Restore purchases** for recovery. No app account is required.

Keep the grid, free timer and previously verified collections usable indefinitely offline on the same installation. Explain an outage only when a purchase or restore is attempted. Load locally remembered ownership before resolving saved selections. Refresh access in the background once per cold launch, when iOS starts a new app process. Do not poll or explicitly refresh on each return from the background. Apply successful purchases and restores immediately. See [ADR 0002](docs/adr/0002-offline-collection-access.md).

After confirmed loss of access, remove only the affected collection from Settings. Finish any active timer with its original artwork. Before the next run, replace an unavailable character with Puppy or an unavailable background with Orchard, preserving any still-available selection. If the caregiver taps Again after losing access to artwork used in the session, return to setup so they can see the replacement before starting.

### Launch configuration

Use a separate non-consumable product and RevenueCat entitlement per paid collection. Configure only Classic with entitlement `classic_collection`. Keep the existing monthly and annual product records and `two_more_minutes_unlimited` entitlement in their dashboards. Exclude them from the submission, active offering and app purchase flow. Remove promotional images from the old subscriptions and launch Classic without an App Store promotional image.

Keep collection definitions and artwork membership in Swift and ship artwork in the app. Route each locked choice to its own collection’s paywall. Use test-only collections to verify independent access, restoration, mixing, Shuffle and loss of one collection while retaining another.

Limit this release to the purchase migration, necessary interface changes, tests, documentation and submission instructions. Defer custom artwork, the parental gate, additional products, storefront redesign, trials, subscriptions, bundles and discounts.

## Timing and accessibility

Store a deadline when a session starts or resumes. Derive the digits and overlay from the same remaining time. The uncovered fraction equals elapsed active time divided by configured duration, clamped between zero and one. On pause, save the remaining duration. When the app returns from the background in the same process, reconcile with the deadline before drawing. A timer that elapsed in the background opens in Finished. A paused timer stays paused. Quitting the app or system termination ends the session. Every fresh launch opens in Ready with the saved configured duration and selections. Keep the screen awake while the timer runs in the foreground.

Keep the timer readable at arm’s length. Use large labeled controls, generous touch areas, screen-reader names for every thumbnail, and a selected state on the active choice. Announce starts, pauses, and completion once per transition. Let a screen-reader user query remaining time on demand. With reduced motion enabled, show a still arrangement of the selected symbol at completion. Confine countdown fades to the numeral and keep the surrounding scene at a steady brightness. On short screens or at large text sizes, shrink the artwork before compressing the control labels.

## Acceptance walkthrough

1. Set 2 minutes and 25 seconds, choose the puppy, orchard, and pink bow, and close the sheet. Setup shows the puppy against the orchard. Reopen the celebration picker to verify the bow is selected, then close it and start the timer at 2:25.
2. Pause partway through. Wait several seconds, then resume. The first resumed value matches the paused value and continues down from there.
3. Tap Stop once while running and repeat while paused. Each tap returns directly to setup. The wheels still show 0 hours, 2 minutes, 25 seconds. No finish effect plays.
4. Run to zero. Bows fall from above the puppy and the finish message stays readable. Again starts at 2:25. Done after a completed run restores setup.
5. Background a running timer and return after its deadline. The app shows completion once. Repeat while paused and verify the remaining time stays fixed.
6. Change the duration, image, and background. Quit and relaunch. Verify that all three values return. Shuffle, relaunch again, and verify that the shuffled pair returns with the same duration. With reduced motion enabled, finish a timer and verify that the still celebration and message communicate the end.
7. Start a two-minute timer. Verify that the picture starts fully covered. At 1:30 remaining, only the upper-right quarter is visible. At 1:00, the entire right half is visible. At zero, the whole picture is visible and the celebration is silent. Replay covers it again.
8. With free access, select Heart and finish a timer. Verify Puppy, Fox, Orchard, Meadow, and every finale are available. Tap Bear and dismiss the offer. Confirm the previous picture remains selected. From Bear, purchase Classic and verify Bear is selected and all Classic artwork is available. On a fresh installation, restore Classic from the locked Bear tile and verify Bear is selected.
9. Rotate or resize the iPad halfway through a countdown. Verify the controls remain reachable and the reveal continues from the same position.
10. In layout C, choose 10 sec and tap Start. Verify the initial 10, the clear interval, the five individual countdown cues, and the transition from 1 to emoji rain. Pause during a cue, then resume and verify the numeral stays synchronized with the clock.
11. Start a two-minute timer and quit while it is running. Relaunch before its deadline. Verify Ready shows two minutes and the saved artwork. Repeat after pausing at 0:45 and after reaching Finished. Each fresh launch returns to the same setup.
