# Reply to App Review — Guideline 2.1 Information Needed (2026-12-21, build 105)

Paste the block below into the App Store Connect reply (App Review → message), and attach the screen recording.
The same text is in App Review Information → Notes.

---

Thank you for reviewing Gym Free. Here is the information you asked for.

1. Screen recording
Attached: recorded on an iPhone running the latest iOS, starting from app launch. It shows onboarding, the Today tab, starting a workout with the camera rep counter, the pocket (no-camera) mode, the plan, exercise guide and records tabs, Sign in with Apple, and account deletion (Profile & Settings > Account > Delete account).
The app has no paid content, no In-App Purchase and no user-generated content.

2. Purpose and audience
Gym Free is a home workout coach for adults who exercise without a trainer, using body weight or small equipment (band, dumbbell, mat, pull-up bar) or common gym machines. People training alone usually lose count of reps and rest, and do not know how to progress. The app teaches each exercise with illustrated guides, builds a weekly plan following ACSM resistance-training guidelines, counts reps automatically and times rest, and adjusts the next plan from the user's records.

3. How to use the main features
No login is needed; every feature works without an account.
- First launch: answer the short profile questions (level, goal, days per week). A plan is created.
- Today tab: tap Start. Choose Camera (place the phone 2–3 m away so the whole body is visible) or Pocket (the phone counts with its motion sensor and vibrates each rep).
- Camera: pose detection runs on the device; only joint positions are used to count reps. Video and photos are never saved or sent.
- Plan tab: the weekly plan. Moves tab: every exercise with its guide. Records tab: past workouts. Profile & Settings is the person icon at the top right of every tab.
- Optional login: Profile & Settings > Account > Sign in with Apple. Logging in only backs up the profile, plan and records to our server. Account deletion is in the same place and removes all server data.
- The ID/password field on the login screen is for existing internal test accounts only; there is no sign-up form, and new users use Sign in with Apple. No demo account is needed.
- Tapping the version number seven times in Profile & Settings opens a developer diagnostics screen; it is not a user feature.

4. External services
- Google ML Kit Pose Detection — on-device pose estimation (no data leaves the phone).
- Sign in with Apple — optional authentication.
- Cloudflare Workers, D1 and R2 — our own backend for optional backup of profile, plan and records.
- GitHub Releases — download of exercise animation files (static content).
- Apple text-to-speech (on device) — spoken rep counts.
No payment processor, no advertising, no analytics or tracking SDK, and no AI service receives user data.

5. Regional differences
The app is offered in South Korea. Features and content are the same everywhere; the interface is available in Korean and English.

6. Regulated industry / third-party material
Not applicable. Gym Free is general fitness guidance, not a medical device and gives no medical advice. All exercise illustrations and animations were created for this app; no third-party licensed material is included.

7. In-App Purchase
None. The app is free, with no purchases or subscriptions.
