# Kanaku Calc — Calculate Smart. Learn More. Plan Better.

An offline-first **All-in-One Smart Calculator** built with **Flutter + Dart** (Material 3) for Android & Google Play Store.

## Highlights

- **Calculate + Learn + Visualize + Schedule**: Every financial calculator includes interactive inputs/sliders, formula & real-world explanations, custom charts, and year/month schedules.
- **34+ Integrated Calculators & Tools**:
  - **Normal & Scientific Calculator**: Full BODMAS expression parser, `sin/cos/tan/asin/acos/atan`, `DEG/RAD`, `log/ln`, `√`, `n!`, memory (`MC/M+/M-/MR`), session history, copy & share, and ad-free UX.
  - **Investments & Wealth**: SIP (Start/End of month), Step-Up SIP, Lumpsum, CAGR, Goal Planner, Retirement Planner, SWP, XIRR (Newton-Raphson), Inflation, Stock Average & P&L, DCF Valuation.
  - **Interest & Deposits**: Simple Interest, Compound Interest (Yearly/Half-Yearly/Quarterly/Monthly/Daily), Fixed Deposit (FD), Recurring Deposit (RD), PPF, NSC & Senior Citizen Savings (SCSS).
  - **Loans & Rates**: Home/Car/Personal/Education EMI with Monthly & Yearly Amortization Schedule, Loan Prepayment Savings, Loan Eligibility (FOIR), Implied Rate Finder, EMI vs Rent.
  - **Taxes & Valuation**: GST (Inclusive & Exclusive + CGST/SGST/IGST), India Income Tax (FY 2024-25 & FY 2025-26 Old vs New Regime Comparison), Discount & Profit Margin.
  - **Everyday Tools**: Age & Date Difference, Unit Converter, Currency Converter (offline + optional live update), BMI, Fuel Trip Cost & Tip/Bill Split.
  - **Planning & Education**: Financial Health Snapshot, Smart Compare, SQLite Goal Tracker, Learn Finance Lessons, Financial Glossary, and Interactive Finance Quiz.
- **8 Languages on First Launch & in Settings**: English, Tamil (தமிழ்), Hindi (हिन्दी), Telugu (తెలుగు), Kannada (ಕನ್ನಡ), Malayalam (മലയാളം), Bengali (বাংলা), Marathi (मराठी).
- **Light, Dark & System Themes**, Indian (`12,34,567` / Lakh / Crore) & International number formatting, PDF Report Generator, Offline SQLite History/Favorites/Goals + JSON Backup & Restore, and Google AdMob integration.

## Build APK & Play Store AAB (GitHub Actions)

1. Push `kanaku_calc` to a GitHub repository (`main` or `master` branch).
2. GitHub Actions (`.github/workflows/build-apk.yml`) automatically:
   - Generates Android platform files (`com.devaraj.kanakucalc`) and patches `AndroidManifest.xml` & `build.gradle` via `scripts/configure_android.py`.
   - Runs `flutter analyze` and `flutter test`.
   - Builds `app-debug.apk`, `app-release.apk`, and Play Store `app-release.aab`.
3. Before publishing to Google Play Store, replace the AdMob Test App ID in `scripts/configure_android.py` and test Ad Unit IDs in `lib/config/ad_config.dart` with your production AdMob IDs, and sign the AAB with your release keystore.
