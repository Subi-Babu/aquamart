# AquaMart — Setup, Deployment & Recording Guide

## 1. Architecture Implemented
- **Flutter Mobile App (`lib/`)**:
  - **Custom Brand Logo & App Icon**: `assets/aquamart_logo.jpg` and `assets/ic_launcher_aquamart.jpg` generated and installed into Android & iOS launcher mipmaps.
  - **One Unified Login (`lib/screens/auth/unified_auth_screen.dart`)**: Single sign-in and sign-up screen with a **Customer / Dealer** role selector.
    - **Customer Section (`lib/screens/customer/`)**: 55 realistic products across **Purifiers, Dispensers, Pumps, Filters, Spares**, pinch-to-zoom Image Lightbox, Cart, OpenStreetMap address picker (`flutter_map` + Nominatim), Razorpay Test Mode checkout, Order History, Service Booking, Dark Mode, Referral Rewards (`₹500`), and FCM/EmailJS/TextBee notifications.
    - **Dealer Section (`lib/screens/dealer/`)**: Live Admin Approval Gate (`dealer_pending_screen.dart` listens to `users/{uid}` in Firestore), wholesale rate card (28–40% margin + volume tier discounts at `2× MOQ` and `4× MOQ`), B2B GST bulk cart, and wholesale order history.
- **Admin Panel (`admin-panel/`)**:
  - Real-time `onSnapshot` dashboard connected to Firebase project `aquamart-8d751`: **Live Orders**, **Dealer Approvals**, **Service Desk**, and **Catalog**.
- **AI Social Automation (`automation/`)**:
  - `docker-compose.yml` for **n8n** + **WAHA** (WhatsApp Status bonus) and `aquamart_daily_social_n8n.json`.

---

## 2. Firebase Console Setup (`aquamart-8d751`)
1. Open **Firebase Console → `aquamart-8d751`**:
   - **Authentication → Sign-in method**: Enable **Email/Password**.
   - **Firestore Database → Rules**: Paste rules from `firestore.rules` (allows live sync across Mobile App, Vercel Admin Panel, and n8n).
2. On first sign-in in the Flutter app, all **55 products** auto-seed into the `products` collection.

---

## 3. Free-Tier API Keys (`lib/core/config/app_config.dart`)
Update these optional keys in `lib/core/config/app_config.dart`:
- `razorpayTestKey`: Paste your `rzp_test_...` key from Razorpay Dashboard (no KYC required). Until then, the built-in Razorpay Test Checkout sheet simulates card/UPI/netbanking and records a `pay_rzp_test_...` ID.
- `emailJsServiceId` / `emailJsTemplateId` / `emailJsPublicKey`: From EmailJS free tier.
- `textBeeDeviceId` / `textBeeApiKey`: From TextBee Android SMS gateway.

---

## 4. Deploy Admin Panel Live on Vercel
```bash
cd admin-panel
npx vercel --prod
```
*(Or connect the GitHub repo in Vercel with **Root Directory** set to `admin-panel` and **Framework Preset** set to `Other` — zero build command needed.)*

---

## 5. Run Daily AI Automation (n8n + WAHA)
```bash
cd automation
docker compose up -d
```
1. Open n8n at `http://localhost:5678` and import `automation/aquamart_daily_social_n8n.json`.
2. Set environment variables in n8n (or Docker env): `GEMINI_API_KEY`, `HF_TOKEN`, `IMGBB_API_KEY`, `IG_USER_ID`, `META_ACCESS_TOKEN`.
3. Open WAHA at `http://localhost:3000`, scan the QR code with a secondary WhatsApp number, and activate the n8n workflow.

---

## 6. Build Android APK
```bash
flutter build apk --release
```
Output APK: `build/app/outputs/flutter-apk/app-release.apk`.
