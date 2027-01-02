# Toddler Timer

## Purpose

A caregiver sets a duration and hands the screen to a child. The child can follow time passing through a favorite picture and recognize the end through a chosen finale, even before they can read a clock. The caregiver can start the same timer again without rebuilding it. The first release runs on iPhone and iPad. The timer is silent throughout, including at completion.

## Reading the references

| Photo | Visible evidence | Design implication |
| --- | --- | --- |
| [Setup](reference_photos/IMG_0749.PNG) | A dog portrait sits inside a gray ring over a forest scene. Wheels read 0 hours, 2 minutes, 25 seconds. A green play button sits below them. A gear, music note, picture, dice, and unlock banner surround the timer. | Keep the portrait, independent duration units, and one obvious start action. Give secondary controls names. |
| [Image picker](reference_photos/IMG_0750.PNG) | A sheet has Image, Background, and Celebration tabs. The dog has a green outline. Many pictures and the personal-photo option have padlocks. | Treat the foreground picture as its own choice. Make the current selection recognizable without relying on color. |
| [Background picker](reference_photos/IMG_0751.PNG) | A separate grid mixes illustrated and photographic scenes. The forest is outlined in green. | Changing scenery should preserve the subject and finale. |
| [Celebration picker](reference_photos/IMG_0752.PNG) | Eight rows of five symbols include balloons, medals, and a pink bow. | Let the caregiver preview and select the symbol that appears when time is up. |
| [Celebration in progress](reference_photos/IMG_0753.PNG) | Pink bows fall across the screen. The dog is still visible, its ring is red, and the lower panel now shows a digital time with play and stop controls. Some digits are obscured. | Carry the chosen picture through completion. Keep the finish controls usable throughout the finale. |

The photos establish setup, customization, and the finale. None of the five shows a partially covered picture. The clockwise picture reveal is a confirmed requirement. The agreed interactions below take precedence over the reference screens.

## Main screen

Build layout C (“Picture first”). Center the large circular portrait over the top edge of a compact, softly rounded control panel. Keep the top of the scene free of an app title or logo. Use the orchard as the full-bleed backdrop and the puppy as the initial portrait. Keep the composition stacked on iPhone and iPad, including wide windows. Cap the panel width on iPad. Preserve the circular crop and reveal position through resizing and rotation.

The interactive prototype opens in layout C. [Open the prototype](timer-prototype.html)

Use system UI wherever possible. On iOS and iPadOS, use native number pickers for hours, minutes, and seconds, system menus for dropdowns, and standard buttons, toggles, segmented controls, and sheets. Let each control adopt its platform’s touch, keyboard, VoiceOver, and Dynamic Type behavior. Reserve custom drawing for the illustrated scene, clockwise reveal, and emoji rain. Use a warm neutral panel, dark text, and a single accent for the primary action.

| State | Child sees | Caregiver actions |
| --- | --- | --- |
| Ready | Chosen scene and portrait with the timer ready underneath | Adjust minutes and seconds, plus hours when enabled. Start, customize, shuffle, or open settings. |
| Running | Partially uncovered portrait as time elapses, and remaining time in large fixed-width digits | Pause, stop, skip ahead, or skip back. Keep the setup tools out of the countdown. |
| Paused | Overlay and digits hold at the current remaining time, with the Play icon indicating that the timer is paused | Resume, stop, skip ahead, or skip back. |
| Finished | The selected emoji falls across the scene with the portrait fully revealed. The panel reads “Time’s up!” and shows zero. | “Again” starts a fresh countdown at the configured duration. “Done” returns to setup. |

### Picture reveal

Setup shows the complete picture so the caregiver can check the selection. Start and Again immediately cover the entire picture with a solid, opaque overlay clipped to its circle. The background stays visible. Uncover the picture with a clockwise sweep starting at twelve o’clock. For a two-minute timer, the right half is visible at 1:00 and the whole picture is visible at 0:00. Keep the uncovered portion at full brightness. While paused, hold the mask at the current remaining time and update it immediately after a skip.

### Countdown cues

Center a large, high-contrast numeral above both the picture and its reveal mask. When 10 seconds remain, show **10**. Leave the portrait clear from 9 through 6 seconds. At 5 seconds, show **5**, then **4**, **3**, **2**, and **1** on successive seconds. At zero, clear the numeral and start the selected emoji rain immediately.

Each numeral fades in for 120 ms, holds for 600 ms, and fades out for 180 ms, for a total of 900 ms. The final 100 ms of the second leaves the picture clear. With reduced motion, hold the numeral steady for the same 900 ms. Drive these cues from the same remaining time as the digital clock. A short timer starts with its applicable cue. Pause hides the cue, resume continues at its current point, and returning from the background skips elapsed cues.

A skip jumps directly to the cue, if any, for the resulting remaining time. A cue plays again if the countdown returns to it after skipping back. Cues stay hidden while paused.

### Timer controls

Label the setup panel **Set Timer**. Make the Start button taller and narrower and enlarge its text. Show the selected finale emoji below Start. Show the icon-only Settings button in the top-right corner only during setup. Keep Customize and Shuffle side by side when they fit.

By default, show four presets above the native duration pickers in this order — **10 sec**, **1 min**, **2 min**, and **5 min**. Leave extra space between the presets and the picker labels. When hidden, remove the buttons and their extra spacing.

Label durations under a minute in seconds and whole minutes in minutes. For mixed durations use minutes and two-digit seconds, such as **1:30**. Have VoiceOver read the full duration. Use four columns when the labels fit and two at accessibility text sizes or whenever four would truncate a label.

Tapping a preset updates the pickers and saves the configured duration without starting the countdown or changing the preset. The caregiver can fine-tune it before tapping Start. Set durations in whole seconds. Start is disabled at zero. Display minutes and zero-padded seconds during a session, adding hours when needed. Keep the configured duration and artwork when the session ends.

Omit both Running and Paused headings. Use the freed space to enlarge the portrait slightly. Keep the portrait and clock in place when pausing or resuming. Use native SF Symbols for Pause, Resume (Play), Stop, Again, and Done. Keep the existing button hierarchy and colors, generous touch targets, and VoiceOver action names.

While running or paused, put Skip back to the left of the centered digital clock and Skip ahead to its right. Move both below the clock if the duration or text size leaves too little room. Use the native numbered circular-arrow symbols `goforward.10` and `gobackward.10` in standard circular buttons with accessible names “Skip ahead 10 seconds” and “Skip back 10 seconds.” Each button acts on a single tap.

Use one shared 10-second skip interval that a future Settings preference can supply. Skip ahead reduces the session’s remaining time to a minimum of zero. Skip back increases it up to the configured duration. Disable Skip back whenever the timer is at that duration. Update the digits and picture reveal together and preserve the Running or Paused state while time remains. A skip to zero from either state finishes the timer and plays the normal finale. The configured duration still determines the next Start or Again.

### Timer Behavior

Open Settings only from setup. Group these preferences under **Timer Behavior**. Use native toggles and a native picker for placement. Put helper text directly below the corresponding label. Save these preferences and all four preset durations on the device across launches. Preserve existing preferences on upgrade. Future skip preferences belong here. Keep parental gates separate.

| Setting | Default | Helper text |
| --- | --- | --- |
| Show Hours | Off | Set timers for 1 hour or more. |
| Show Presets | On | Show quick-set times above the timer. |
| Edit Presets | | |
| Play Finale on Stop | Off | Show the finale when you stop early. |
| Finale Placement | In Front | |
| Reduce Finale Motion | Off | |
| Include custom images in Shuffle | Off | |

Show **Include custom images in Shuffle** to every family, even with no saved custom artwork. Leave it off for new and existing users until they enable it. Follow the usual Settings entry rule with no extra caregiver check. Changing the toggle affects the next Shuffle and leaves the current selection in place.

Preset customization is free for everyone. Show **Edit Presets** directly below **Show Presets** only while the toggle is on. Turning it off keeps all saved presets. New and existing users start with presets visible and the four default times until they change them.

Edit presets only in Settings. Open **Edit Presets** to show **Preset 1** through **Preset 4** with their current durations in setup order. Tap a row to open native Minutes and Seconds wheels set to its saved value, regardless of **Show Hours**. Allow 1 second through 59 minutes 59 seconds. Disable **Save** at zero. Save changes only the selected position. **Cancel** discards edits. Allow duplicates and keep positions fixed without sorting or drag handles.

Below the rows, offer **Reset to Defaults**. Disable it when all four positions match their defaults. Ask for confirmation in a native dialog before restoring the original times in order. Editing, resetting or hiding presets leaves the configured duration alone. Reset preserves visibility.

With **Show Hours** off, show only Minutes and Seconds. Turning it on adds Hours. Turning it off clears the hours from the saved duration and keeps minutes and seconds. Turning it back on starts the Hours wheel at zero. Start always uses the duration shown.

With **Play Finale on Stop** off, tapping Stop while running or paused returns directly to setup. With it on, Stop finishes the timer just like reaching zero. Fully reveal the character, show “Time’s up!” and zero, play the finale, and offer Again and Done. Again uses the original configured duration. Done always returns to setup.

**In Front** lets falling emoji pass over the entire interface, including the portrait and buttons. **Behind** keeps them above the background but behind the portrait and panel. The effect never intercepts touches. If **Reduce Finale Motion** or the system motion preference is on, keep the emoji still and clear of text and controls.

### Parental gate (future update)

The launch release is for parents and is outside the App Store Kids Category. Opening Settings or a collection paywall does not require an in-app caregiver check at launch. The following controls are planned for a later release.

By default, tapping Settings from Ready starts a caregiver check. Pass once to open the whole Settings sheet and change its preferences for that visit. Closing Settings ends the visit. Canceling the check returns to Ready. In **Parental gate**, let families turn the check for opening Settings off or back on. While that toggle is off, Settings opens directly and editing parental gate preferences requires a check. Each protected action has its own rule about whether a check is required.

Use one device-local check method across protected actions. Default to **Math Question** and offer **Device Unlock** and **PIN**. Show a single-digit multiplication question from a curated bank of 20–50 questions in a bottom sheet with three distinct tappable answers and Cancel. Pick a fresh question after a wrong answer and allow retries. Use the system’s biometrics or passcode for Device Unlock and a four-digit app PIN for PIN. Enable Device Unlock after successful system authentication. Enable PIN after matching entries. Keep the existing method if setup is canceled or fails.

Give brief feedback after a wrong PIN. After five wrong PIN entries in the running app, pause PIN entry for 30 seconds. Canceling a check keeps the retry count and any cooldown. A fresh launch clears both. The selected method, saved PIN, and Settings toggle persist.

Offer **Reset to Math Question** from the PIN prompt and when Device Unlock becomes unavailable. Explain that resetting changes the method for all protected actions on the device. A correct answer to a fresh math question resets the method and completes the pending check. Canceling recovery preserves the current method. A successful check covers only the action or in-progress flow that requested it.

## Customization

From setup, tapping the portrait opens Customize on **Character**. Tapping the emoji below Start opens the same sheet on **Finale**. The Customize button opens it on **Character**. Keep its title, tabs, and close action in view while the grid scrolls. Use four columns on each tab. Give the active tile a checkmark and outline. Tapping an available choice applies it immediately. Closing returns to setup with the duration intact.

- **Character.** Show bundled illustrations and saved custom portraits cropped to the portrait circle.
- **Background.** Show scene-shaped thumbnails so a caregiver can judge the backdrop. Retain the current portrait when previewing a scene.
- **Finale.** Offer party, award, music, dance, magic, heart, and holiday emoji, with 🎀 as the default. Each tile displays just the emoji and its selection indicator. Give the emoji a VoiceOver name. Show a brief preview at the bottom of the sheet so it stays visible while the grid scrolls. At zero, drop the selected emoji from the top of the scene like rain. Stagger the drops across the width for about four seconds. Keep controls responsive throughout, then clear the drops. Again or Done clears the effect immediately. Use this same falling animation for every finale emoji.
- **Shuffle.** Use all available built-in characters and backgrounds, including seasonal artwork year-round. When **Include custom images in Shuffle** is on, add saved custom portraits to the characters and saved custom backgrounds to the backgrounds. Give every possible pair equal weight except the exact current pair, which cannot repeat. Either half may repeat. If no alternative exists, keep the current pair. Keep duration and finale. Apply and save the new pair immediately. The updated artwork is the feedback. Omit the shuffle notice and Undo action.

Save the configured duration in whole seconds and the selected portrait and background identifiers in device-local preferences as soon as they change, including after Shuffle. On relaunch, restore those values before showing setup. Save the chosen finale and reduced-motion preference alongside them. On first launch, use the puppy, orchard, two minutes, and 🎀. If an asset is unavailable, fall back to its starter default. A session’s remaining time is separate from the configured duration. Use original or licensed illustrations for the shipped collection.

### Custom artwork (future update)

Launch with built-in artwork only. Omit custom artwork controls and promises of future features from the launch paywall. When custom artwork ships, any available portrait and background can be paired, including custom artwork.

In both the Character and Background tabs, show a custom artwork section above the bundled choices. Without Classic, each section holds one item, even if the family owns themed collections. An empty section shows only the **Add** circle. A filled section shows the artwork with an **Upgrade** circle to its right. All Classic owners receive eight positions in each section at no additional charge. **Add** occupies the first open position, and dashed circles show the remaining open positions. When all eight positions are filled, **Add** disappears. Tap **Add** to start an add session. Tap a filled slot to select its artwork or long-press it for **Rename** and **Delete**. Uploaded photos and generated images share the same slots.

Start every add, rename, or artwork upgrade flow with a fresh caregiver check using the family’s chosen method, even when the Settings check is off. Pass the check before opening the photo picker, Image Playground, or the paywall. One check covers the requested flow through Save or dismissal. After purchase or restore, continue to add artwork in the same section if there is room. Dismissing the paywall returns to that section.

Offer **Choose Photo** and, when available, **Generate Image**. A photo from Photos can become the artwork directly. When the caregiver taps **Generate Image**, show progress immediately and open Image Playground with no initial prompt. Let the caregiver enter a description, add a photo, and choose a style there. Default to Animation and limit the choices to Animation, Illustration, and Sketch. Request a square image for portraits when supported. Keep the existing preview if the caregiver cancels generation. Photo import and saved artwork remain available when generation is unavailable.

Both sources use the same preview. Show a portrait in the timer’s circular crop and a background behind the timer. Use the timer’s automatic framing for photos and let the caregiver choose a different photo before saving. Prefill an editable numbered name such as “Custom portrait 1” or “Custom background 1” and enable Save immediately. When supported, request a short name from the finished image on device. Apply it only while the preview is open and the caregiver has not edited the name. Use a live character counter when adding or renaming artwork. Limit names and suggestions to 24 characters, counting each emoji as one character. Save commits the displayed name as the artwork’s VoiceOver label.

**Save** adds the approved artwork to the first empty slot after the existing artwork and returns to the section with the new item visible. The current timer selection stays in place. **Rename** opens with the name field focused and the cursor at the end of the existing name. Save only a changed, nonblank name. Keep the image, its position, and the timer selection intact. Preserve older, longer names until the caregiver saves a shorter one. Cancel leaves the name unchanged.

With **Include custom images in Shuffle** on, each Shuffle uses all custom artwork available for manual selection, including photos and generated images retained after loss of Classic access. Saves and deletions take effect on the next Shuffle. If either section is empty, use built-in artwork for that side.

Keep Delete in the item’s management actions. Require a separate caregiver check and confirm the item by name. When an item is deleted, move later items forward so the empty slots follow the filled ones. Other items keep their relative order and any selection survives that move. When deleting the selected artwork, restore Puppy for a portrait or Orchard for a background and preserve the other selection.

If Classic access is revoked, saved custom artwork remains available for selection, renaming, and deletion. Apply the free limit independently in each section. If a section has more than one saved item, show only the **Upgrade** circle above a separate row of saved artwork. Additions are unavailable in that section while it is over the limit. Once one item remains, show it beside **Upgrade**. Deleting the last item returns the section to the **Add** circle alone. Restoring Classic returns the items to the expanded section in their saved order.

Keep approved, timer-sized images and the library index in private Application Support with ordinary device backup. Strip source photo metadata from the saved copy and leave the original in Photos. Keep selection identifiers in device-local preferences.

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

## Typography

Use [Fredoka](https://fonts.google.com/specimen/Fredoka) throughout the app. Keep native controls and Dynamic Type. Apply Fredoka directly to the numbers in the duration wheels. Where a native control would need a custom replacement or extensive workarounds to change its font, keep the system font.

| Text | Fredoka weight |
| --- | ---: |
| Timer headings, digital clock, and countdown cues over the portrait | 650 |
| Primary buttons and duration wheel numbers | 600 |
| Presets and secondary controls | 500 |
| Settings and other administrative text | 400 |

Fredoka’s digits vary in width. Center each clock digit in an equal-width space so the other digits and the colon stay still as the seconds change. Keep the clock centered when the number of digits changes and expose the remaining time as a single VoiceOver value.

## Timing and accessibility

Store a deadline when a session starts or resumes. Derive the digits and overlay from the same remaining time. The uncovered fraction equals the configured duration minus the remaining time, divided by the configured duration and clamped between zero and one. On pause, save the remaining duration. After a skip, update the deadline while running or the saved remaining duration while paused. When the app returns from the background in the same process, reconcile with the deadline before drawing. A timer that elapsed in the background opens in Finished. A paused timer stays paused. Quitting the app or system termination ends the session. Every fresh launch opens in Ready with the saved configured duration and selections. Keep the screen awake while the timer runs in the foreground.

Keep the timer readable at arm’s length. Use large labeled controls, generous touch areas, screen-reader names for every thumbnail, and a selected state on the active choice. Announce starts, pauses, and completion once per transition. After a skip, announce the new remaining time or give the usual completion announcement at zero. Let a screen-reader user query remaining time on demand. With reduced motion enabled, show a still arrangement of the selected symbol at completion. Confine countdown fades to the numeral and keep the surrounding scene at a steady brightness. On short screens or at large text sizes, shrink the artwork before compressing the control labels.

## Acceptance walkthrough

1. Set 2 minutes and 25 seconds, choose the puppy, orchard, and pink bow, and close the sheet. Setup shows the puppy against the orchard. Tap the portrait to verify Character opens with the puppy selected. Close Customize and tap the emoji below Start to verify Finale opens with the bow selected, then close the sheet and start the timer at 2:25.
2. Pause partway through. Wait several seconds, then resume. The first resumed value matches the paused value and continues down from there.
3. With **Play Finale on Stop** off, tap Stop while running and repeat while paused. Each tap returns directly to setup at 2 minutes, 25 seconds with no finale. Enable the setting and repeat both cases. Verify the normal finish screen, then check that Again starts at 2:25 and Done returns to setup without replaying the finale.
4. Run to zero. Try both finale placements. Verify that bows fall in front of or behind the portrait and controls as selected. Tap the controls while bows are falling. Again starts at 2:25. Done after a completed run restores setup.
5. Background a running timer and return after its deadline. The app shows completion once. Repeat while paused and verify the remaining time stays fixed.
6. Change the duration, character, and background. Quit and relaunch. Verify that all three values return. Shuffle, relaunch again, and verify that the shuffled pair returns with the same duration. With reduced motion enabled, finish a timer and verify that the still finale and message communicate the end.
7. Start a two-minute timer. Verify that the picture starts fully covered. At 1:30 remaining, only the upper-right quarter is visible. At 1:00, the entire right half is visible. At zero, the whole picture is visible and the finale is silent. Replay covers it again.
8. With free access, select Heart and finish a timer. Verify Puppy, Fox, Orchard, Meadow, and every finale are available. Tap Bear and dismiss the offer. Confirm the previous picture remains selected. From Bear, purchase Classic and verify Bear is selected and all Classic artwork is available. On a fresh installation, restore Classic from the locked Bear tile and verify Bear is selected.
9. Rotate or resize the iPad halfway through a countdown. Verify the controls remain reachable and the reveal continues from the same position.
10. In layout C, choose 10 sec and tap Start. Verify the initial 10, the clear interval, the five individual countdown cues, and the transition from 1 to emoji rain. Pause during a cue, then resume and verify the numeral stays synchronized with the clock.
11. Start a two-minute timer and quit while it is running. Relaunch before its deadline. Verify Ready shows two minutes and the saved artwork. Repeat after pausing at 0:45 and after reaching Finished. Each fresh launch returns to the same setup.
12. Start a two-minute timer. Verify the numbered skip icons flank the clock, back on the left and ahead on the right, with accessible names for both. Pause and resume. Check that the Play and Pause icons swap without a heading appearing or the portrait moving. Skip ahead while running and back while paused. Verify the digits, picture reveal, and VoiceOver announcement reflect each skip and the paused timer stays paused. Skip back from 1:55 and verify it stops at 2:00 with Skip back disabled. Skip ahead from 0:07 while paused and verify the usual completion announcement and finale. Tap Again and verify a fresh two-minute timer.
13. **Future update.** With free access and generation unavailable, verify the empty portrait section shows only **Add**. Pass the caregiver check and save a portrait from Photos. Verify the preview uses the timer crop, the saved photo appears beside **Upgrade**, and the selection stays the same until you tap it. Rename the selected item. Cancel once and verify the original name remains. Save a new name and verify the timer shows the same portrait with its new VoiceOver label after relaunch.
14. **Future update.** With Classic access, verify each custom section shows eight positions and **Add** occupies the first open one. Save eight portraits in sequence and verify **Add** moves forward after each save and disappears at capacity. Select the fifth portrait and delete the third. Verify the first seven positions are filled in order, the selected portrait moves to the fourth position, and **Add** returns in the eighth.
15. **Future update.** Revoke Classic access with several custom portraits and zero custom backgrounds. Verify the portrait section shows only **Upgrade** above the saved artwork row, and the portraits stay selectable, renamable, and deletable. Verify the background section shows **Add** alone and accepts a save. Delete down to one portrait and verify it appears beside **Upgrade**. Delete the last portrait and verify only **Add** remains.
16. Check Fredoka on the native duration wheels and the lighter text in Settings. Watch the clock count from 2:11 to 2:08. Verify the minutes digit and colon stay in place and VoiceOver reads one duration. At a large text size, check that 23:59:59 fits on one line and the controls remain readable.
17. On first launch, check that only Minutes and Seconds appear. Enable Show Hours, set 1:15:30, then disable it before starting. Verify the picker and the next countdown both show 15:30. Repeat with 1:00:00 and verify 0:00 with Start disabled. Re-enable Show Hours and verify zero hours.
18. Change the Timer Behavior preferences and relaunch. Verify that the settings and their effects persist. With motion reduced, check that the still emoji leave text and buttons clear in both placements.
19. On first launch and after upgrading without preset preferences, verify all four defaults and a disabled reset action. Select 5 min, then edit Preset 4. Try zero, cancel, and reopen to verify 5 min. Save 1:30 and check that setup still reads 5 min. Tap 1:30, fine-tune to 1:31 and relaunch. Verify the preset and configured duration remain distinct.
20. Save 59:59, 1 sec, 1 sec and 1:30 in that order. Toggle Show Hours and verify preset values and editor units stay the same. Hide presets and verify the editing row, buttons and extra spacing disappear. Relaunch and re-enable presets. Check the order, duplicate times, full VoiceOver labels and readable layout at standard and accessibility text sizes on iPhone and iPad.
21. Cancel a reset and verify the custom times remain. Confirm a reset and relaunch. Verify all four defaults in order, reset disabled, presets still visible and the configured duration unchanged.
22. With an empty library and free access, verify **Include custom images in Shuffle** is off below **Reduce Finale Motion** with no helper text. Turn it on without another check, relaunch and verify it stays on. Shuffle with no saved artwork, then save a portrait and verify it can appear with a built-in background. Save a custom background and verify both custom items can appear together.
23. Turn the toggle off with a custom pair selected. Verify the pair survives relaunch and the next Shuffle selects two built-in items. Turn it back on and verify saved items remain eligible after Classic access ends. Delete an item and verify it no longer appears in Shuffle.
