# MediLocker

MediLocker is a Flutter mobile application for securely storing and managing medical records such as prescriptions, lab reports, and X-ray images. It uses Firebase Authentication, Firestore, Firebase Storage, Google ML Kit OCR, AI-based report summarization, and local medicine reminders.

## Features

- Google Sign-In with Firebase Authentication
- Dashboard with quick actions for upload, reports, reminders, and profile
- Upload medical reports from camera or file picker
- Firebase Storage upload and Firestore metadata tracking
- OCR text extraction for image-based reports using Google ML Kit
- AI summary generation using Gemini API or OpenAI API
- Reports list with thumbnails, upload dates, and summary previews
- Report detail page with extracted text and sharing actions
- Medicine reminders using `flutter_local_notifications`
- Bottom navigation and healthcare-themed Material 3 UI

## Project Structure

```text
lib/
  models/
  screens/
  services/
  utils/
  widgets/
```

## Packages Used

- `firebase_core`
- `firebase_auth`
- `cloud_firestore`
- `firebase_storage`
- `google_sign_in`
- `google_mlkit_text_recognition`
- `image_picker`
- `file_picker`
- `http`
- `flutter_local_notifications`
- `timezone`
- `share_plus`
- `url_launcher`

## Run Locally

1. Install Flutter and verify with:

```bash
flutter doctor
```

2. Open the project:

```bash
cd /Users/palakpandit/Documents/New\ project/medilocker
```

3. Create a Firebase project in the Firebase console.

4. Enable these Firebase products:

- Authentication
- Cloud Firestore
- Storage

5. Enable Google Sign-In inside Firebase Authentication.

6. Configure FlutterFire:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates platform-specific Firebase configuration. You can keep the existing `lib/firebase_options.dart` placeholder file or replace it with the generated one.

7. For Android, add your SHA-1 and SHA-256 fingerprints in Firebase so Google Sign-In works.

You also need the Web OAuth client ID as the Google server client ID for Android sign-in with `google_sign_in` v7. Pass it with `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`.

8. For iOS:

- Add `GoogleService-Info.plist` to `ios/Runner/`
- Open `ios/Runner.xcworkspace` in Xcode
- Add the reversed client ID to URL Types

9. Set your AI provider and API key using `--dart-define`.

Gemini example:

```bash
flutter run \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_FIREBASE_WEB_CLIENT_ID \
  --dart-define=AI_PROVIDER=gemini \
  --dart-define=AI_API_KEY=YOUR_GEMINI_API_KEY \
  --dart-define=AI_MODEL=gemini-1.5-flash
```

OpenAI example:

```bash
flutter run \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=YOUR_FIREBASE_WEB_CLIENT_ID \
  --dart-define=AI_PROVIDER=openai \
  --dart-define=AI_API_KEY=YOUR_OPENAI_API_KEY \
  --dart-define=AI_MODEL=gpt-4.1-mini
```

10. Install dependencies and run:

```bash
flutter pub get
flutter run
```

## Firestore Data Model

### `reports`

```json
{
  "userId": "firebase-user-id",
  "reportType": "prescription",
  "uploadDate": "timestamp",
  "fileURL": "https://storage-download-url",
  "fileName": "report.jpg",
  "mimeType": "image/jpeg",
  "extractedText": "OCR result",
  "aiSummary": "Patient-friendly summary"
}
```

### `reminders`

```json
{
  "userId": "firebase-user-id",
  "medicineName": "Amoxicillin",
  "timeOfDay": "09:00",
  "durationDays": 7,
  "createdAt": "timestamp"
}
```

## Suggested Firestore Rules

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /reports/{reportId} {
      allow read, write: if request.auth != null && request.auth.uid == request.resource.data.userId;
    }
    match /reminders/{reminderId} {
      allow read, write: if request.auth != null && request.auth.uid == request.resource.data.userId;
    }
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Suggested Storage Rules

```text
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /medical_reports/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Notes

- OCR currently runs on image files. PDFs are uploaded and organized, but not OCR-processed by this version.
- If no AI API key is set, the app falls back to a basic local preview summary.
- Use a real generated `firebase_options.dart` before production deployment.
<img width="2940" height="1912" alt="image" src="https://github.com/user-attachments/assets/26e9c08d-2106-4697-8cb8-015c28864f0f" />
<img width="2940" height="1912" alt="image" src="https://github.com/user-attachments/assets/e7872961-4df3-4ecb-86c6-bbc0e0abce00" />
<img width="2940" height="1912" alt="image" src="https://github.com/user-attachments/assets/1baae402-2296-4e79-875d-11755869e995" />
<img width="2940" height="1912" alt="image" src="https://github.com/user-attachments/assets/02aed7b2-cac8-449a-b6d4-8f358ea75256" />
<img width="2940" height="1912" alt="image" src="https://github.com/user-attachments/assets/849abfef-83dd-4d14-8e66-f20e0d80cff8" />




