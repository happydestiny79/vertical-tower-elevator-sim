# Vertical Tower & Elevator Sim — Play Store release prep

App: Vertical Tower & Elevator Sim (Flutter, Android)
Package (`applicationId`): `com.porchlight.verticaltower`
Publisher: Porch Light Games
Privacy policy (live):
https://happydestiny79.github.io/porch-light-games/vertical-tower/privacy-policy.html

Data practices: **LOCAL-ONLY.** Best delivery count + sound on/off are stored in
`shared_preferences` on-device. No network, no ads, no in-app purchases, no
analytics/crash, no accounts, no server.

## Google Play Data Safety form (answers)
Because the app collects and transmits nothing:
- **Data collected:** No data collected.
- **Data shared:** No data shared.
- (No encryption/transparency/deletion-request fields apply when there is no data.)
- Note: settings are stored locally only and are not reported to Google or any server.
Keep this consistent with the privacy policy (local-only); update both if capabilities change.

## Store listing (drafts — review/copy as needed)
Short description:
"A cozy elevator puzzle: route the car, deliver passengers, and beat the clock — offline and ad-free."

Full description (draft):
"Vertical Tower & Elevator Sim is a SimTower-inspired puzzle game. Route the elevator car
between floors, pick up waiting passengers, and deliver them before time runs out. Quick to
learn, satisfying to master, and playable entirely offline — no ads, no in-app purchases, no
account, and no data sent anywhere.

- Local-only: your best score and sound preference stay on your device.
- No ads, no in-app purchases, no analytics or crash reporting.
- Not directed at children under 13.

Privacy Policy: <live url above>"

## Before publishing (checklist)
- [ ] Play Console → App content: Privacy Policy (URL above), Data Safety (above),
      Content rating, Target audience (not under-13), Ads declaration (No — no ads),
      App access (No — no login).
- [ ] Confirm `applicationId` = com.porchlight.verticaltower and signing
      (see docs/RELEASE_SIGNING.md).
- [ ] Build/release AAB via CI; upload.
- [ ] Store listing assets required by Play and NOT yet created: app icon,
      feature graphic, and screenshots. (Need these before the listing can go live.)
- [ ] Localize if targeting additional languages (English-only for now).