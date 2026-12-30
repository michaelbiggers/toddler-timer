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
| Running | Partially uncovered portrait as time elapses, and remaining time in large fixed-width digits | Pause, stop, skip ahead, or skip back. Keep the setup tools out of the countdown. |
| Paused | Overlay and digits hold at the current remaining time, with a visible “Paused” label | Resume, stop, skip ahead, or skip back. |
| Finished | The selected emoji falls across the scene with the portrait fully revealed. The panel reads “Time’s up!” and shows zero. | “Again” starts a fresh countdown at the configured duration. “Done” returns to setup. |

### Picture reveal

Setup shows the complete picture so the caregiver can check the selection. Start and Again immediately cover the entire picture with a solid, opaque overlay clipped to its circle. The background stays visible. Uncover the picture with a clockwise sweep starting at twelve o’clock. For a two-minute timer, the right half is visible at 1:00 and the whole picture is visible at 0:00. Keep the uncovered portion at full brightness. While paused, hold the mask at the current remaining time and update it immediately after a skip.

### Countdown cues

Center a large, high-contrast numeral above both the picture and its reveal mask. When 10 seconds remain, show **10**. Leave the portrait clear from 9 through 6 seconds. At 5 seconds, show **5**, then **4**, **3**, **2**, and **1** on successive seconds. At zero, clear the numeral and start the selected emoji rain immediately.

Each numeral fades in for 120 ms, holds for 600 ms, and fades out for 180 ms, for a total of 900 ms. The final 100 ms of the second leaves the picture clear. With reduced motion, hold the numeral steady for the same 900 ms. Drive these cues from the same remaining time as the digital clock. A short timer starts with its applicable cue. Pause hides the cue, resume continues at its current point, and returning from the background skips elapsed cues.

A skip jumps directly to the cue, if any, for the resulting remaining time. A cue plays again if the countdown returns to it after skipping back. Cues stay hidden while paused.

### Timer controls

Label the setup panel **Ready!** and show the selected celebration emoji below Start. Put an icon-only Settings button in the top-right corner of the screen. Keep Customize and Shuffle side by side when they fit.

Above the native duration pickers, show four presets labeled **10 sec**, **1 min**, **2 min**, and **5 min**. Leave extra space between the presets and the picker labels. Tapping a preset updates the pickers and saves the configured duration. The caregiver can fine-tune it before tapping Start. Set durations in whole seconds. Start is disabled at zero. Display minutes and zero-padded seconds during a session, adding hours when needed. Tapping Stop while running or paused immediately ends the session and returns to Ready. The configured duration and artwork remain selected. Stop skips the celebration and requires a single tap.

Show two icon-only skip buttons below Stop and Pause or Resume while Running and Paused. Align Skip back with the left edge of the timer controls container and Skip ahead with its right edge. Use the native numbered circular-arrow symbols `goforward.10` and `gobackward.10` in standard circular buttons with accessible names “Skip ahead 10 seconds” and “Skip back 10 seconds.” Each button acts on a single tap.

Use one shared 10-second skip interval that a future Settings preference can supply. Skip ahead reduces the session’s remaining time to a minimum of zero. Skip back increases it up to the configured duration. Disable Skip back whenever the timer is at that duration. Update the digits and picture reveal together and preserve the Running or Paused state while time remains. A skip to zero from either state finishes the timer and plays the normal celebration. The configured duration still determines the next Start or Again.

### Parental gate

By default, tapping Settings from Ready starts a caregiver check. Pass once to open the whole Settings sheet and change its preferences for that visit. Closing Settings ends the visit. Canceling the check returns to Ready. In **Parental gate**, let families turn the check for opening Settings off or back on. While that toggle is off, Settings opens directly and editing parental gate preferences requires a check. Each protected action has its own rule about whether a check is required.

Use one device-local check method across protected actions. Default to **Math Question** and offer **Device Unlock** and **PIN**. Show a single-digit multiplication question from a curated bank of 20–50 questions in a bottom sheet with three distinct tappable answers and Cancel. Pick a fresh question after a wrong answer and allow retries. Use the system’s biometrics or passcode for Device Unlock and a four-digit app PIN for PIN. Enable Device Unlock after successful system authentication. Enable PIN after matching entries. Keep the existing method if setup is canceled or fails.

Give brief feedback after a wrong PIN. After five wrong PIN entries in the running app, pause PIN entry for 30 seconds. Canceling a check keeps the retry count and any cooldown. A fresh launch clears both. The selected method, saved PIN, and Settings toggle persist.

Offer **Reset to Math Question** from the PIN prompt and when Device Unlock becomes unavailable. Explain that resetting changes the method for all protected actions on the device. A correct answer to a fresh math question resets the method and completes the pending check. Canceling recovery preserves the current method. A successful check covers only the action or in-progress flow that requested it.

## Customization

“Customize” opens one sheet from setup. Keep its title, tabs, and close action in view while the grid scrolls. Use four columns on each tab. Give the active tile a checkmark and outline. Tapping an available choice applies it immediately. Closing returns to setup with the duration intact.

- **Image.** Show bundled illustrations and saved custom portraits cropped to the portrait circle.
- **Background.** Show scene-shaped thumbnails so a caregiver can judge the backdrop. Retain the current portrait when previewing a scene.
- **Celebration.** Offer party, award, music, dance, magic, heart, and holiday emoji, with 🎀 as the default. Each tile displays just the emoji and its selection indicator. Give the emoji a VoiceOver name. Show a brief preview at the bottom of the sheet so it stays visible while the grid scrolls. At zero, drop the selected emoji from the top of the scene like rain. Stagger the drops across the width for about four seconds. Keep the panel legible and interactive, then clear the drops. Again or Done clears the effect immediately. Use this same falling animation for every celebration emoji.
- **Shuffle.** Randomize among available built-in pictures and backgrounds in one tap. Keep duration and celebration. Apply and save the new pair immediately. The updated artwork is the feedback. Omit the shuffle notice and Undo action.

Save the configured duration in whole seconds and the selected portrait and background identifiers in device-local preferences as soon as they change, including after Shuffle. On relaunch, restore those values before showing setup. Save the chosen celebration and reduced-motion preference alongside them. On first launch, use the puppy, orchard, two minutes, and 🎀. If an asset is unavailable, fall back to its starter default. A session’s remaining time is separate from the configured duration. Use original or licensed illustrations for the shipped collection.

### Custom artwork

In both the Image and Background tabs, show a custom artwork section above the bundled choices. On the free tier, each section holds one item. An empty section shows only the **Add** circle. A filled section shows the artwork with an **Upgrade** circle to its right. Subscribers see eight positions in each section. **Add** occupies the first open position, and dashed circles show the remaining open positions. When all eight positions are filled, **Add** disappears. Tap **Add** to start an add session. Tap a filled slot to select its artwork or use its **Edit** action to replace it. Uploaded photos and generated images share the same slots.

Start every add, replacement, or artwork upgrade flow with a fresh caregiver check using the family’s chosen method, even when the Settings check is off. Pass the check before opening the photo picker, Image Playground, or the paywall. One check covers the requested flow through Save or dismissal. After purchase or restore, continue to add artwork in the same section if there is room. Dismissing the paywall returns to that section.

Offer **Choose Photo** and, when available, **Generate Image**. A photo from Photos can become the artwork directly. For generation, explain the process and accept an optional idea. Open Image Playground with preschool picture-book guidance, the caregiver’s idea when provided, and Animation selected by default. Also offer Illustration and Sketch. Apple’s editor handles photo inspiration and iteration. Photo import and saved artwork remain available when generation is unavailable.

Both sources use the same preview. Show a portrait in the timer’s circular crop and a background behind the timer. Use the timer’s automatic framing for photos and let the caregiver choose a different photo before saving. Prefill an editable numbered name such as “Custom portrait 1” or “Custom background 1” and enable Save immediately. When supported, request a short name from the finished image on device. Apply it only while the preview is open and the caregiver has not edited the name. Save commits the displayed name as the artwork’s VoiceOver label.

**Save** adds the approved artwork to the first empty slot after the existing artwork and returns to the section with the new item visible. The current timer selection stays in place. **Save Replacement** updates the named item in place. If it was selected, the timer shows the replacement and keeps its other artwork. Canceling leaves the original artwork and selection in place. Shuffle draws only from the available built-in collection.

Keep Delete in the item’s management actions. Require a separate caregiver check and confirm the item by name. When an item is deleted, move later items forward so the empty slots follow the filled ones. Other items keep their relative order and any selection survives that move. When deleting the selected artwork, restore Puppy for a portrait or Orchard for a background and preserve the other selection.

When a subscription ends, saved custom artwork remains selectable, usable, and deletable. Apply the free limit independently in each section. If a section has more than one saved item, show only the **Upgrade** circle above a separate row of saved artwork. Additions and replacements are unavailable in that section while it is over the limit. Once one item remains, show it beside **Upgrade** and allow replacement. Deleting the last item returns the section to the **Add** circle alone. Restoring the subscription returns the items to the subscriber section in their saved order.

Keep approved, timer-sized images and the library index in private Application Support with ordinary device backup. Strip source photo metadata from the saved copy and leave the original in Photos. Keep selection identifiers in device-local preferences.

## Free starter set and subscription

The free tier includes the full timer loop, the Puppy and Fox images, the Orchard and Meadow backgrounds, and every celebration emoji, including future additions. Subscriptions ship at launch. An active subscription unlocks the full built-in image and background collection, including additions released during the subscription. The subscriber images are Bear, Bunny, Kitten, Airplane, Apple, Cow, Excavator, Flashlight, Goldfish, Octopus, Red Light, Rocket Ship, Strawberry, and Trash Truck. The subscriber backgrounds are Sunset, Beach, and Snowy Woods. Both subscription plans unlock the same collection. U.S. pricing is $0.99 per month or $5.99 per year. Neither plan offers a free trial.

Mark subscriber-only choices with a lock and an accessible label. Tapping one opens a caregiver-facing RevenueCat paywall explaining what is included. Show both plans with their localized prices and renewal periods, with Annual preselected. The caregiver can switch to Monthly before subscribing. Provide Subscribe, Restore purchases, and Close actions. After a successful purchase or restore, continue with the choice that opened the sheet. Dismissing it preserves the previous selection. Keep purchase prompts in setup and customization.

If a subscription ends during a timer, finish the session with its original artwork. Before the next run, replace any newly unavailable bundled selection with a starter choice and show the change in setup. If the caregiver taps Again after losing access to a bundled choice used in the session, return to setup so they can see the replacement before starting. Settings provides subscription management, purchase restoration, and a reduced-celebration-motion preference.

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

1. Set 2 minutes and 25 seconds, choose the puppy, orchard, and pink bow, and close the sheet. Setup shows the puppy against the orchard. Reopen the celebration picker to verify the bow is selected, then close it and start the timer at 2:25.
2. Pause partway through. Wait several seconds, then resume. The first resumed value matches the paused value and continues down from there.
3. Tap Stop once while running and repeat while paused. Each tap returns directly to setup. The wheels still show 0 hours, 2 minutes, 25 seconds. No finish effect plays.
4. Run to zero. Bows fall from above the puppy and the finish message stays readable. Again starts at 2:25. Done after a completed run restores setup.
5. Background a running timer and return after its deadline. The app shows completion once. Repeat while paused and verify the remaining time stays fixed.
6. Change the duration, image, and background. Quit and relaunch. Verify that all three values return. Shuffle, relaunch again, and verify that the shuffled pair returns with the same duration. With reduced motion enabled, finish a timer and verify that the still celebration and message communicate the end.
7. Start a two-minute timer. Verify that the picture starts fully covered. At 1:30 remaining, only the upper-right quarter is visible. At 1:00, the entire right half is visible. At zero, the whole picture is visible and the celebration is silent. Replay covers it again.
8. With free access, select Heart and finish a timer. Verify Puppy, Fox, Orchard, Meadow, and every celebration are available. Tap Bear and dismiss the offer. Confirm the previous picture remains selected. From Bear, verify Annual is preselected. Switch to Monthly, purchase, and verify Bear is selected and all subscriber artwork is available. Repeat with Annual using a separate test purchase and verify the same access. On a fresh installation with that subscription, restore from the locked Bear tile and verify Bear is selected.
9. Rotate or resize the iPad halfway through a countdown. Verify the controls remain reachable and the reveal continues from the same position.
10. In layout C, choose 10 sec and tap Start. Verify the initial 10, the clear interval, the five individual countdown cues, and the transition from 1 to emoji rain. Pause during a cue, then resume and verify the numeral stays synchronized with the clock.
11. Start a two-minute timer and quit while it is running. Relaunch before its deadline. Verify Ready shows two minutes and the saved artwork. Repeat after pausing at 0:45 and after reaching Finished. Each fresh launch returns to the same setup.
12. Start a two-minute timer. Verify the numbered Skip back icon is on the left and Skip ahead on the right, with accessible names for both. Skip ahead while running and back while paused. Verify the digits, picture reveal, and VoiceOver announcement reflect each skip and the paused timer stays paused. Skip back from 1:55 and verify it stops at 2:00 with Skip back disabled. Skip ahead from 0:07 while paused and verify the usual completion announcement and celebration. Tap Again and verify a fresh two-minute timer.
13. With free access and generation unavailable, verify the empty portrait section shows only **Add**. Pass the caregiver check and save a portrait from Photos. Verify the preview uses the timer crop, the saved photo appears beside **Upgrade**, and the selection stays the same until you tap it. Edit the selected item. Cancel once and verify it still shows the original, then save a replacement and verify the timer shows it.
14. With subscriber access, verify each custom section shows eight positions and **Add** occupies the first open one. Save eight portraits in sequence and verify **Add** moves forward after each save and disappears at capacity. Select the fifth portrait and delete the third. Verify the first seven positions are filled in order, the selected portrait moves to the fourth position, and **Add** returns in the eighth.
15. End a subscription with several custom portraits and zero custom backgrounds. Verify the portrait section shows only **Upgrade** above the saved artwork row, the portraits stay selectable and deletable, and replacement is unavailable there. Verify the background section shows **Add** alone and accepts a save. Delete down to one portrait and verify it appears beside **Upgrade** and can be replaced. Delete the last portrait and verify only **Add** remains.
16. Check Fredoka on the native duration wheels and the lighter text in Settings. Watch the clock count from 2:11 to 2:08. Verify the minutes digit and colon stay in place and VoiceOver reads one duration. At a large text size, check that 23:59:59 fits on one line and the controls remain readable.
