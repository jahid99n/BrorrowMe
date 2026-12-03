# BorrowMate

BorrowMate is a cross-platform mobile app (Flutter) for a local community to **buy, sell, borrow and lend** everyday items.
Built for ICT725 Assessment 4, based on the Assessment 3 high-fidelity Figma prototype.

## Implemented features (front end)
1. **Browse & search** – Home with categories and nearby items; Search with Buy / Sell / Borrow / Lend tabs and filters (category, distance, condition, price).
2. **Borrow process** – Item details → Borrow request (date range + cost + deposit) → Payment & pickup → "Request sent" confirmation → My items → Confirm return → Rate owner.
3. **Buy process** – Item details → Buy now → Payment & pickup → "Order placed".
4. **Post a listing** – photo, Lend/Sell type, title, description, category, condition, price and dates, with validation. New items appear on Home.
5. **Chat** – conversation list and chat screen with sending messages (demo auto-reply).
6. **Log in, Profile, Edit profile, Log out.**

Data is stored in memory (no backend yet).

## Run
1. Install Flutter (3.x) and Android Studio with an Android emulator (the Android NDK is required by the Flutter Gradle plugin).
2. In the project folder:
```bash
flutter pub get
flutter run
```
Log in with the pre-filled email and any password of 4+ characters.
