# Image Playground safeguards for Two More Minutes

> These notes predate the approved custom artwork design. The subscriber-only flow below records the proposal under review at the time. The current spec covers both free and paid slots, direct photo import, and Apple image generation. [Current custom artwork design](../DESIGN.md#custom-artwork) · [Issue #19](https://github.com/michaelbiggers/toddler-timer/issues/19)

Reviewed December 6, 2026. Apple documents an Image Playground refusal for harmful requests. Its published guidance gives no guarantee that every vulgar prompt will be rejected or every resulting image will be suitable for toddlers. Apple rates its own U.S. Image Playground app 13+ and lists infrequent profanity or crude humor, horror or fear themes, and sexual content or nudity. That rating describes Apple’s standalone app. [Apple’s generative AI design guidance](https://developer.apple.com/design/human-interface-guidelines/generative-ai) · [U.S. App Store listing](https://apps.apple.com/us/app/image-playground/id6479176117)

## Controls available to the app

| Question | What Apple documents |
| --- | --- |
| Can the app generate silently from an approved prompt? | Apple discontinued the programmatic `ImageCreator` API on iOS and iPadOS 27 and later. Apple directs developers to present the system Image Playground sheet. The caregiver can edit the description, preview candidates, and confirm a result. The app receives a temporary file URL after confirmation. [Deprecation notice](https://developer.apple.com/news/?id=dz9wvq0r) · [WWDC26 sheet demonstration](https://developer.apple.com/videos/play/wwdc2026/375/?time=302) |
| Can the app limit what someone types or imports? | The app can supply initial concepts and a source image. The sheet allows changes to both. Disabling personalization removes the people picker and name detection. Apple describes this control in terms of personal likenesses. The reviewed interfaces document no general switch to lock the text or restrict subjects to an app-provided list. [Framework overview](https://developer.apple.com/documentation/imageplayground/) · [WWDC26 sheet and personalization controls](https://developer.apple.com/videos/play/wwdc2026/375/) |
| Can the app restrict style and provider? | An explicit single-style list locks the picker to that style. External providers such as ChatGPT require opting in through the allowed styles. Apple’s own iOS 27 model uses Private Cloud Compute, so excluding external providers still permits Apple cloud processing. [WWDC26 style controls and model architecture](https://developer.apple.com/videos/play/wwdc2026/375/) |
| What if a family disables generation? | Screen Time can block image creation. The SwiftUI environment value `supportsImageGeneration` reflects system availability, including device support, language, region, and settings. [Apple’s Screen Time guide](https://support.apple.com/guide/iphone/block-access-to-apple-intelligence-features-iph3fed3f2c3/26/ios/26) · [WWDC26 availability check](https://developer.apple.com/videos/play/wwdc2026/375/?time=735) |

## Implications for the timer

The current design ships bundled illustrations and limits Shuffle to built-in artwork. The proposed subscriber feature would let a caregiver use a photo as inspiration for a portrait or background. Default to Animation and offer Animation, Illustration, and Sketch. The caregiver can edit the subject and inspect candidates inside Apple’s sheet. Apple documents a configurable list of allowed styles and gives no visual conformity guarantee for individual results. [App design](../DESIGN.md#customization) · [Apple’s sheet and style controls](https://developer.apple.com/videos/play/wwdc2026/375/)

### Proposed character creation flow

A subscriber taps **+** in the character grid and passes the parental gate before the creation modal opens. The modal explains the process and collects a character idea. Pass the idea and an app-supplied concept such as “a friendly character in a preschool picture book, with a gentle expression and a simple setting” to Apple’s editor. Image Playground exposes initial concepts. Its documented interface offers no privileged system prompt. The caregiver can refine the description and preview candidates. After returning to the app, **Save** approves the final portrait and adds it to the grid. [Image Playground framework](https://developer.apple.com/documentation/imageplayground) · [Apple’s preview and completion flow](https://developer.apple.com/videos/play/wwdc2026/375/)

### Suggested artwork names

Apple’s on-device Foundation Model on iOS 27 can describe an image attachment. The app can ask it to suggest a short name from the finished illustration after Image Playground returns the file. This accounts for changes the caregiver made in Apple’s editor. The editor’s completion supplies the file URL. The app would generate the name separately. [Apple’s on-device image understanding demonstration](https://developer.apple.com/videos/play/wwdc2026/241/?time=201) · [Image Playground completion](https://developer.apple.com/videos/play/wwdc2026/375/)

### Local storage and generation

Keep a draft temporarily until Save. Store the approved image and library index in the app’s private Application Support directory and leave backup settings at their defaults. iOS includes these files in device backups when the user backs up the app’s data. Restoring that backup can bring back the character library. This requires no CloudKit schema, iCloud sync setup, or custom backup code. Keep the source photo and prompt out of the saved library. [Apple’s iOS storage guidance](https://developer.apple.com/videos/play/tech-talks/204/?time=240)

On iOS 27, Image Playground uses Apple’s Private Cloud Compute during generation. Apple says the service does not retain the request data. Describe the saved library as local and distinguish it from generation when explaining the feature. [Apple’s Image Playground walkthrough](https://developer.apple.com/videos/play/wwdc2026/375/) · [Existing privacy research](privacy-research.md)
