# Smart Homework AI - Xcode + Firebase Setup

This repository now includes:

- `SmartHomeworkAI.xcodeproj` (full project file)
- Swift source tree under `SmartHomeworkAI/`
- Firestore seed tooling under `scripts/firestore-seed/`

## 1) Open the project

1. Open `SmartHomeworkAI.xcodeproj` in Xcode 15+.
2. Select the `SmartHomeworkAI` scheme.
3. In Signing & Capabilities, set your own Team and Bundle Identifier.

## 2) Firebase package setup (per target)

The project file already references Firebase SPM:

- Repository: `https://github.com/firebase/firebase-ios-sdk.git`
- Minimum version: `11.0.0`

For target **`SmartHomeworkAI`**, ensure these package products are linked:

- `FirebaseCore`
- `FirebaseAuth`
- `FirebaseFirestore`
- `FirebaseStorage`
- `FirebaseMessaging`

If Xcode asks to resolve package dependencies, click **Resolve**.

## 3) Add GoogleService-Info.plist

1. In Firebase Console, create iOS app with your bundle ID.
2. Download `GoogleService-Info.plist`.
3. Drag it into Xcode under the `SmartHomeworkAI` group.
4. In the add dialog, check:
   - **Copy items if needed**
   - **Add to targets: SmartHomeworkAI**

## 4) Required iOS capabilities (SmartHomeworkAI target)

In **Signing & Capabilities**, add:

- **Push Notifications**
- **Background Modes** -> enable `Remote notifications`

In Firebase Console:

- Upload APNs key/certificate in **Project Settings -> Cloud Messaging**

## 5) Firestore and Storage rules (starter)

Use secure rules in production. For local dev, you can start with:

### Firestore

```txt
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /homework/{docId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
    match /submissions/{docId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

### Storage

```txt
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 6) Run Firestore seed script

### Prerequisites

- Node.js 18+
- Firebase project with Firestore enabled
- Service account JSON key downloaded

### Steps

1. Copy your service account key JSON file to:
   - `scripts/firestore-seed/serviceAccountKey.json`
2. Run:

```bash
cd scripts/firestore-seed
npm install
npm run seed
```

This seeds collections:

- `users`
- `homework`
- `submissions`

## 7) Run app

1. Build and run on simulator/device.
2. Register users through in-app signup.
3. Use Firestore data to test role dashboards and flows.

## Notes

- The app uses generated `Info.plist` build settings (`GENERATE_INFOPLIST_FILE = YES`).
- Update `PRODUCT_BUNDLE_IDENTIFIER` in target build settings before release.
- Replace permissive rules with role-based security rules for production.
