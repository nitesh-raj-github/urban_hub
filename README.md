# UrbanHub

Android app for city services in Rajkot, Gujarat:

- Cab rent by the hour or the week, with a driver
- Bike and scooter rent by the hour or the week
- Trip plans
- Room rent by the day or the month
- Nearby restaurants and events
- Job search and applications
- Email login and sign up
- Cloud Firestore when Firebase is connected

Until Firebase is set up, the app runs in **demo mode**. Accounts, bookings, trips, and applications stay on the phone. The listings (cabs, bikes, rooms, places, jobs) are built in.

## Run

Install Flutter, then from this folder:

```powershell
flutter pub get
flutter run
```

Package name: `com.urbanhub.urban_hub`

On a phone or emulator, create an account from the sign-up screen. Password must be at least 6 characters. The mobile number is 10 digits.

## Connect Firebase

1. Create a project in the [Firebase console](https://console.firebase.google.com).
2. Add an Android app with package name `com.urbanhub.urban_hub`.
3. Download `google-services.json` and put it in `android/app/`.
4. In Firebase, open **Authentication** and enable **Email/Password**.
5. Create a **Cloud Firestore** database.
6. Open **Firestore → Rules**, paste the contents of `firestore.rules`, and publish.

The Gradle setup applies the Google services plugin only when `google-services.json` is present, so demo mode still builds without it.

You can leave `lib/firebase_options.dart` as-is. On Android, `Firebase.initializeApp()` reads `google-services.json`. If you prefer explicit options, replace every `REPLACE_ME` in that file:

| Field | Where it is in `google-services.json` |
| --- | --- |
| apiKey | `client` → `api_key` → `current_key` |
| appId | `client` → `client_info` → `mobilesdk_app_id` |
| messagingSenderId | `project_info` → `project_number` |
| projectId | `project_info` → `project_id` |
| storageBucket | `project_info` → `project_id` + `.appspot.com` |

Restart the app. The home banner disappears, and the profile page says data is saved in Firebase.

The first signed-in user writes the sample cabs, bikes, rooms, places, and jobs into Firestore. After that, new accounts only read the catalog. Each person’s bookings, trips, and job applications are stored under their user id.

### Collections

| Collection | What it stores |
| --- | --- |
| `users` | Name, email, phone |
| `cabs`, `bikes` | Vehicles and hourly / weekly rates |
| `rooms` | Daily and monthly rent |
| `places` | Restaurants and events |
| `jobs` | Open roles |
| `bookings` | Cab, bike, and room bookings |
| `trips` | Trip plans |
| `applications` | Job applications |

Catalog writes are open to any signed-in user so the first login can seed listings. After the data is in Firestore, you can delete the `create` and `update` lines for `cabs`, `bikes`, `rooms`, `places`, and `jobs` in `firestore.rules`.
