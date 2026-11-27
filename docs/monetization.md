# Monetization (local build, nothing created in stores or RevenueCat yet)

- RevenueCat (`purchases_flutter`), entitlement `pro`. Offerings are fetched at runtime, so ids and prices can change in the dashboards.
- Keys via `--dart-define`: `RC_ANDROID_KEY`, `RC_IOS_KEY`. Empty key = billing off, no paywall, no tiles.
- Products to create (DE plan): `com.roidnet.einbuergerungstest.pass_1week` EUR 2.99 (decoy), `...pass_1month` EUR 5.99 (highlighted), `...pro_lifetime` EUR 17.99 (anchor, default).
- Welcome offer: an offering with identifier `welcome` (about 40 to 50 percent off). Shown once, only after the first paywall is closed. If it does not exist, nothing shows.
- Trial only on an annual package that carries a free intro price, with a reminder line. No yearly product is planned in the DE set.
- Flow: onboarding (4 steps: value, translation language, state, optional exam date) then full-screen paywall with a visible close button. Value-moment paywall once after the first finished quiz or exam. "Remove ads" tile on home. Restore Purchases on the paywall.
- Ads: banner on home only. UMP consent first, then ads only while not pro. Debug uses Google test units; release needs `ADMOB_BANNER_ANDROID` / `ADMOB_BANNER_IOS`, otherwise no ads are requested. AdMob app ids in the manifest and Info.plist are Google test ids: replace before release.
- No "no ads" claim in listings. In-app label "Remove ads" is fine.
- No fake countdowns.
