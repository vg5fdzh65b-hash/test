# App Review Submission – Version 0.1.0

Status: Einreichungsentwurf. Kontaktdaten, URLs und die von App Store Connect berechnete Altersfreigabe müssen vor dem Absenden ergänzt beziehungsweise bestätigt werden.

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

The optional “Purgatory-O-Meter” in Catholic Mode is explicitly presented as humor without a score or theological claim. It is not connected to payment, indulgences, forgiveness, or spiritual status. Version 0.1.0 contains no donation or monetization function.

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
