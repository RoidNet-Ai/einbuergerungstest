# Einbürgerungstest Trainer

Offline Flutter study app for the German naturalisation test (all 460 questions of the published BAMF Gesamtfragenkatalog, Stand 07.05.2025), 33-question exam simulator, Leitner study path, readiness score, DE/EN/AR/TR.

Independent app, not affiliated with BAMF or any authority.

## Data
- Questions: BAMF Gesamtfragenkatalog (official, public). Answer key cross-checked against two independent sources (300/300 and 160/160 agree); verify time-sensitive answers (Q72, Q73, Q75, Q213, state items) before each release.
- Photo questions 55, 70, 181, 216, 235 carry image credits (Deutscher Bundestag / Bundesregierung); credit lines are shown in-app.
- EN/AR/TR texts are machine-assisted study aids, labelled as such in the app.
- Arabic text for the 160 state questions (16 Bundeslaender x 10) is app-team
  written, translated from the official German catalog, and has NOT been
  native-reviewed; the loader falls back to German when a translation is absent.

## Release
CI runs analyze and test only. `android_release.yml` is manual (workflow_dispatch) and needs KEYSTORE_* secrets. No automatic release.
