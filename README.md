# Earthi Naturals — Mobile App

Cross-platform (iOS + Android) e-commerce app for natural / ayurvedic skincare
& haircare, built in **Flutter** from the Figma designs (`EN APP`).

## Stack
- **Flutter** (Dart) — single codebase, identical UI on iOS & Android
- **Riverpod** — state management (cart)
- **go_router** — navigation + bottom-nav shell
- **google_fonts** (Poppins) — typography
- _Planned:_ Supabase (auth/DB/storage), Razorpay (payments — currently stubbed)

## Status — Milestone 1: vertical slice ✅
A tap-through shopping flow with mock data, verified on the iOS simulator:

`Login → Signup → Home → Product Detail → Cart → Checkout (payment stub)`

All screens match the Figma design language (olive-green palette, pill buttons,
rounded inputs, discount badges).

## Project layout
```
lib/
  core/
    theme/      # app_colors, app_theme (spacing, radii, typography)
    widgets/    # buttons, text field, logo, price row, rating, qty stepper
    router/     # go_router config + bottom-nav shell
  data/
    models/     # Product, CartItem
    mock/       # MockData catalogue
  features/
    auth/       # login, signup
    home/       # home + product card
    product/    # product detail
    cart/       # cart screen + cart_controller (Riverpod)
    checkout/   # select address & pay (payment stubbed)
    shell/      # bottom-nav scaffold
```

## Run
```bash
flutter pub get
flutter run                 # pick a device, or:
flutter run -d <ios-sim-id>
```

### Product management on Android

Sign in with an existing admin account and open **Profile → Manage Products**
to add, edit, or remove products. The Android emulator uses the local API at
`http://10.0.2.2:4000/api` by default. For a physical device or a deployed API,
build or run with `--dart-define=API_BASE_URL=<HTTPS API URL ending in /api>`.

### Direct Android APK releases

The GitHub Actions **Build APK** workflow runs on pushes to `main` and can
also be started manually from `main`. It builds a signed APK and publishes it
with an update manifest to GitHub Releases.

- Set the repository variable `API_BASE_URL` to the deployed HTTPS API URL
  ending in `/api`.
- In GitHub Actions secrets, set `ANDROID_KEYSTORE_BASE64` to the Base64
  contents of the direct-distribution APK keystore and
  `ANDROID_KEYSTORE_PASSWORD` to its store and key password. The keystore
  must use the alias `earthi`. Use the same key for
  every release. Keep backups of both signing files in private storage.
- The release assets must be accessible to users without signing in. A private
  GitHub repository requires a separate public download host. Review the
  repository contents before making any source repository public.

Share `https://github.com/OWNER/REPO/releases/latest/download/earthi-naturals.apk`.
The APK built by the workflow checks for a newer version when entering the app
and shows **Download app update** when one is available. Android handles
installation and asks the user to confirm. The workflow uses the same build
number for the APK and the update check. Reserve subsequent GitHub **latest**
releases in that repository for Android APKs so the stable link keeps working.

### Debug screenshot hooks (no effect in production defaults)
- `--dart-define=START=/home` — launch straight into a given route
- `--dart-define=SEED=true` — pre-fill the cart with sample items

## Next steps
- [ ] Remaining screens: OTP, filters, sort, profile, orders, addresses,
      exchange/return, notifications, policy pages (~35 more from Figma)
- [ ] Wire Supabase (products, auth, orders, addresses, reviews)
- [ ] Integrate Razorpay payments
- [ ] Real product imagery + brand logo asset from Figma
- [ ] Android AVD verification
- [ ] App icons, splash, store metadata
