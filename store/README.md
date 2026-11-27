# Store assets

- `listings.json`: Play and App Store text for de-DE, ar, tr, ru. Limits checked: title <= 30, subtitle <= 30, Play short <= 80, iOS keywords <= 100, full <= 4000.
- Keywords come from the DE keyword research (einbürgerungstest, leben in deutschland test, fragen, 2027, 300/33 fragen, state names, app, üben). "BAMF" is used only descriptively with a non-affiliation line. No "official" or "no ads" claims.
- Screenshots and feature graphic: still to produce.

## Metadata layout (fastlane supply / deliver style)
- `fastlane/metadata/android/<locale>/{title,short_description,full_description}.txt` for en-US (default), de-DE, ar, tr-TR, ru-RU.
- `fastlane/metadata/<locale>/{name,subtitle,keywords,description}.txt` for iOS: en-US, de-DE, ar-SA, tr, ru.
- Still missing: iOS promotional text, release notes, support/privacy URLs, screenshots, icon, feature graphic.
