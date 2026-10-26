# App Review Submission – Version 1.0

Status: Version 1.0 wurde freigegeben. Ein nachträglicher Upload in den geschlossenen 1.0-Pre-Release-Train wurde mit ITMS-90186 und ITMS-90062 abgewiesen. Das nächste Release ist deshalb Version 1.0.1 (Build 10); iPhone- und Watch-Bundle verwenden dieselbe Version und Buildnummer.

## Guideline 1.3 / Kids Category response (English)

Thank you for pointing this out. Closer is designed primarily for adults aged 25–65 and was not intended for the Kids Category. “Made for Kids / Recommended for Kids (ages 9–11)” had been selected inadvertently in App Store Connect. We have now changed that setting to “Not Applicable” before the app's first approval. The calculated 4+ content rating remains unchanged, but Closer is no longer designated as a Kids Category app. We also corrected the store categories to Lifestyle (primary) and Books (secondary).

For completeness, here are the requested answers:

1. **Third-party analytics:** No. The app contains no third-party analytics SDK and does not send analytics or interaction data to us or to any third party.
2. **Third-party advertising:** No. The app contains no advertising, advertising SDK, attribution SDK, or advertising identifier use.
3. **Data shared with third parties:** No user or device data is shared with third parties. Optional communication with the paired Apple Watch uses Apple's WatchConnectivity directly between the user's devices; no server is involved. User-initiated external links open in the system browser or the relevant installed app, and Closer passes no journal, prayer, profile, or interaction data in those links.
4. **Other user or device data collection:** The developer does not collect user or device data. Preferences, completion history, optional journal text, general prayer-focus categories, saved Psalms, feedback, and reminder settings are stored only on the user's device. Users can delete all locally stored data in Settings. The app has no account, backend, tracking, remote analytics, or cloud synchronization.

Please continue reviewing the existing version 1.0, build 3. No binary change is required for this metadata correction.

## Guideline 2.1 response (English)

Thank you for reviewing Closer. Please find the requested information below.

1. **Physical-device recording:** We have attached a screen recording captured on an iPhone 16 Pro running iOS 27.0. It starts with a fresh launch and demonstrates onboarding, the Today screen, Psalm of the Day, the complete six-step journey, optional local feedback, Reflect, Prayers, Explore, Settings, Catholic Mode, and deletion of local data. Closer has no registration, login, paid content, purchases, subscriptions, shared user-generated content, or tracking prompts.

2. **Test devices and operating systems:**
   - iPhone 16 Pro — iOS 27.0 (physical device)
   - iPhone 17 — iOS 26.5 Simulator
   - iPad Pro 13-inch (M5) — iPadOS 27.0 Simulator
   - Apple Watch Series 11 (46 mm) — watchOS 26.5 Simulator, paired with the iPhone app

3. **Functions, audience, problem, and value:** Closer is a bilingual Christian daily-reflection app for adults, with secondary relevance for younger people and people exploring Christianity. It offers a calm, structured daily practice shaped by the Christian year: a seasonally curated Psalm, Scripture, reflection, private journaling, prayer, and one practical action. It helps people create a short, intentional moment with God without an account, advertising, performance pressure, or punitive streaks.

4. **Access and setup:** No login, credentials, sample files, backend, or special network is required. On first launch, complete the short welcome flow. On Today, choose “Begin journey,” move through all six steps, and complete the journey. Reflect shows locally stored completions and optional feedback. Prayers stores only general focus categories and local counters, never prayer text. Settings contains an optional local reminder, hemisphere choice, Catholic Mode, privacy information, and “Delete all local data.” Explore contains editorial context links that open only after a user action in the system browser or the relevant installed app.

5. **External services, tools, and platforms:** Core functionality is completely offline and uses only Apple system frameworks, including SwiftUI, UserNotifications for optional local reminders, WatchConnectivity for local paired-device synchronization, and the iOS share sheet. Closer has no backend, authentication provider, analytics SDK, advertising SDK, payment processor, AI service, or remote content feed. User-initiated Explore links can open YouTube, TikTok, the International Committee of the Red Cross, and Religions for Peace outside Closer; these services do not deliver the app’s core functionality and receive no journal, prayer, profile, or interaction data from Closer.

6. **Regional differences:** The feature set is consistent in all territories where the app is available. The interface follows the device language (German or English), dates follow the device locale, and users may select northern or southern hemisphere for natural-season presentation. Optional Catholic Mode is user-controlled and available consistently; it does not change access, pricing, or regional availability.

7. **Protected material and authorization:** Closer is not a regulated service and does not provide medical, financial, or legal advice. Scripture excerpts are short, unmodified passages from public-domain editions: Lutherbibel 1912 for German and World English Bible for English. Edition names are shown with the excerpts. Public-domain documentation is available at https://ebible.org/deu1912/copyright.htm and https://ebible.org/engwebp/copyright.htm. The seasonal artwork and app interface are original assets prepared for Closer. The app does not claim affiliation with or endorsement by a church, diocese, or other religious institution.

We have also copied these details into the App Review Information notes for future submissions. Please let us know if any further information is required.

## App Review Notes – Version 1.1.0 (English)

Version 1.1 adds features that all run on the device. No account, network service, purchase, or data collection was added.

- Daily journeys: on weekdays the six-step journey follows the Psalm of the Day; Sundays, Holy Week and Pentecost keep the seasonal journey.
- Home Screen and Lock Screen widget “Psalm of the Day” (WidgetKit extension `de.matthiasdirks.closer.widgets`). It computes the Psalm from the date only and reads no user data.
- Read aloud: the speaker button in a journey step and “Listen” on the Psalm card use Apple’s on-device AVSpeechSynthesizer.
- Stillness: Today › “A minute of stillness” opens an optional 1/3/5-minute breath prayer with gentle haptics. Nothing is recorded.
- “This week” lets people reread the last seven days; past days cannot be completed retroactively.
- App Shortcuts: “Psalm of the day in Closer”, “Start my journey in Closer”, “A minute of stillness with Closer”.
- Share as image renders the Psalm card locally and opens the system share sheet.

App Privacy answers are unchanged: no data is collected.

## App Review Notes (English)

Closer is a bilingual Christian daily reflection app for iPhone and iPad. No account, sign-in, subscription, purchase, or network connection is required.

To test the main flow:

1. Complete the welcome screen.
2. On Today, tap “Begin journey.”
3. Move through the six steps. Journaling is optional.
4. Complete the journey and choose Helpful or Not helpful.
5. Open Reflect to see the locally stored completion and feedback.
6. Open Prayers to select a general focus and record one prayer moment per day. The app offers no text field for names, prayers, or personal notes.
7. Open Settings to configure the local reminder, hemisphere, or optional Catholic Mode.

All progress, preferences, optional journal text, prayer focuses, saved Psalm favorites, feedback, and Explore interaction events remain on the device. “Delete all local data” in Settings removes them. The app contains no analytics or advertising SDK and does not transmit journal or prayer content.

Explore contains editorial cards with fixed context links and user-initiated YouTube/TikTok search links. These open in the system browser or installed platform app. Closer does not embed a general-purpose browser, ingest social feeds, or transmit local interaction history.

The optional “Purgatory-O-Meter” in Catholic Mode is explicitly presented as humor without a score or theological claim. It is not connected to payment, indulgences, forgiveness, or spiritual status. Version 1.0 contains no donation or monetization function.

The bundled Scripture excerpts use public-domain editions: Lutherbibel 1912 in German and the World English Bible in English. Their sources and exact excerpts are documented in `docs/scripture-sources.md`.

## Sign-in

- Sign-in required: No
- Demo account: Not applicable
- Backend or special network environment: None

## App Privacy answers

Current implementation:

- “Do you or your third-party partners collect data from this app?”: **No, we do not collect data from this app.**
- Tracking: No
- Third-party SDKs: None
- Data processed only on device: preferences, completion history, optional reflections, reminder time, content feedback
- Privacy policy URL: **still required**

Apple states that data processed only on device and never sent to a server is not treated as collected for the App Privacy answers. This declaration must be revisited before adding analytics, sync, donations, StoreKit, accounts, or any network service.

## Age Rating questionnaire working answers

The current binary has:

- Parental controls or age assurance: No
- Unrestricted web access: No; fixed external links open outside Closer and the app has no embedded browser
- User-generated content shared with others: No
- Messaging or chat: No
- Advertising: No
- Gambling, simulated gambling, contests, or loot boxes: None
- Sexual content or nudity: None
- Profanity or crude humor: None
- Alcohol, tobacco, or drugs: None
- Guns or weapons: None
- Violence: None
- Medical or wellness treatment information: None
- Horror or fear themes: None expected; confirm against Apple’s examples in the live questionnaire
- Mature or suggestive themes: None expected; confirm against Apple’s examples in the live questionnaire

Do not select “Made for Kids.” The product’s primary audience is adults. Accept the rating calculated by App Store Connect unless the final editorial content changes these answers.

## Manual fields still required

- Review contact first and last name
- Review contact email address
- Review contact phone number
- Public support URL
- Public privacy-policy URL
- Copyright/provider name
- Final category and territory availability
- Final editorial and theological approval

## Authoritative Apple references

- App privacy details: https://developer.apple.com/app-store/app-privacy-details/
- Manage App Privacy: https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy/
- Set an app age rating: https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/
- App Review information fields: https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/
