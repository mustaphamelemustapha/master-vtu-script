# VTU Master — White-Label Clients Hub

Every brand powered by `vtu-master-platform` has a standardized folder here:

```
clients/
├── _template/               # Copy this folder whenever a new client arrives
│   ├── assets/              # logo.png, icon.png (1024x1024), splash.png
│   ├── store-listing/       # Feature graphic (1024x500), screenshots, store copy
│   ├── releases/            # Latest .apk, .aab, .ipa (gitignored)
│   └── brand-spec.md        # Client configuration & contacts
├── meledata/
├── kullomadata/
└── mzdata/
```

## How to Onboard a New Client (`<client_key>`)

1. **Create Client Folder:** Copy `clients/_template/` to `clients/<client_key>/` and fill out `brand-spec.md` + drop `logo.png` & `icon.png` in `assets/`.
2. **Register in Super Admin:** On `https://meledata.ng/admin/settings` → **White-Label App Feature Controls (Live)**, add `<client_key>` and toggle their purchased features ON/OFF.
3. **Add `BrandConfig` & Flavor:**
   - Add `<client_key>` to `mobile-core/lib/config/brand_config.dart` (`AppBrand` + `BrandConfig`).
   - Add the Android flavor block (`applicationId`) in `mobile-core/android/app/build.gradle.kts` + `google-services.json`.
   - Set iOS `PRODUCT_BUNDLE_IDENTIFIER`, `CFBundleDisplayName`, and `GoogleService-Info.plist` for the iOS build.
4. **Build & Archive Releases:** Place final `.aab` / `.apk` / `.ipa` into `clients/<client_key>/releases/`.
