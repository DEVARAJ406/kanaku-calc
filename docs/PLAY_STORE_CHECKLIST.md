# Google Play Store Publishing & AdMob Checklist

1. **AdMob Production IDs**
   - Replace `ADMOB_TEST_APP_ID` in `scripts/configure_android.py` with your real AdMob App ID.
   - Replace the test Ad Unit IDs in `lib/config/ad_config.dart` with your production Banner and Rewarded Ad Unit IDs.
2. **Release Signing**
   - Generate an upload keystore (`keytool -genkey -v -keystore upload-keystore.jks ...`) and configure `android/key.properties` before generating your signed `app-release.aab`.
3. **Play Console Declarations**
   - Complete **Ads declaration** (Yes, contains ads via Google AdMob).
   - Complete **Data Safety** (Offline local storage; AdMob SDK network & device identifiers).
   - Complete **Financial features declaration** (Informational/educational calculators only; no lending, trading, or banking services).
   - Host a public **Privacy Policy** URL matching the in-app Privacy Policy.
4. **Google Play Developer Account**
   - Complete identity verification and any closed-testing track requirements for new personal developer accounts.
