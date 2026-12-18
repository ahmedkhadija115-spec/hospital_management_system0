# LumaCare Hospital Management

A responsive Flutter web application for hospital administrators, clinicians, and patients. Firebase Authentication and Cloud Firestore are the default data mode. The fictional in-memory demo is available only when explicitly selected at build time.

This compact repository targets Flutter Web only. Native Android, iOS, Linux, macOS, and Windows scaffolding is intentionally omitted; Firebase options are configured for the web app.

## Run in Chrome

```powershell
flutter pub get
flutter run -d chrome
```

Demo mode is opt-in with `flutter run -d chrome --dart-define=USE_FIREBASE=false`. Demo edits are temporary. Do not enter real patient information in demo mode.

## Deploy on Vercel

Push the contents of this folder to the root of your GitHub repository, then import that repository into Vercel. Set Vercel's **Root Directory** to the repository root (the folder containing `vercel.json`); do not select a parent folder. The included `vercel.json` sets the build command to `bash ./vercel-build.sh` and the output directory to `build/web`. In Vercel, keep **Framework Preset** as **Other** and leave the **Install Command** empty. The build script installs/uses the stable Flutter SDK, resolves packages against the installed stable Flutter/Dart SDK, and builds the Flutter web app.

After deployment, add the Vercel production domain and any custom domain under **Firebase Console → Authentication → Settings → Authorized domains**. Also confirm that Email/Password sign-in is enabled and Cloud Firestore has been created.

## Firebase project setup

The web app is configured for the supplied Firebase project in [`lib/firebase_options.dart`](lib/firebase_options.dart). FlutterFire CLI is the source of truth for regenerating this file after signing into the Google account that owns the project:

```powershell
firebase login --reauth
firebase projects:list
dart pub global run flutterfire_cli:flutterfire configure `
  --project=hospital-management-syst-8a839 `
  --platforms=web `
  --web-app-id=1:669931794765:web:3f5a3fbb830682c5fb0704 `
  --out=lib/firebase_options.dart `
  --yes
```

In the Firebase console, open the project and complete these steps:

1. Go to **Build → Authentication → Get started → Sign-in method**. Enable **Email/Password** (not email-link sign-in) and save.
2. Go to **Build → Firestore Database → Create database**. Choose **Production mode**, select the appropriate data location, and create the database. The location cannot be changed later.
3. From the project root, publish the included rules with `firebase deploy --only firestore:rules`.
4. Run `flutter run -d chrome`. The app uses Firebase by default; it does not silently fall back to demo data if a Firebase operation fails.

Email/Password Authentication and Cloud Firestore work on Firebase's no-cost Spark plan. This project does not use Firebase Storage or require a Storage bucket.

### First administrator and linked accounts

Self-registration creates a **Patient** Authentication account and linked `users/{uid}` and `patients/{uid}` documents. To bootstrap the first administrator:

1. Register your own account in the app.
2. In **Firestore Database → Data**, open `users/{your-uid}` and change `role` from `patient` to `administrator`. Do not let users choose their own elevated role.
3. In **Authentication → Users**, add the clinician account. In Firestore, create `users/{clinician-uid}` with `name`, `email`, `role: "doctor"`, and `createdAt`.
4. Sign in as the administrator. Add a doctor record and set **Linked account ID** to the clinician's Authentication UID. Linked doctor and patient records use the UID as their document ID.
5. Link patients through **Assigned doctor account ID**. Patients can book only doctors with linked accounts.

Additional administrator accounts must also be provisioned by a trusted administrator in Firebase Authentication and Firestore. The application does not permit staff self-registration.

The rules restrict access using the signed-in role and linked Firebase UIDs. Doctors can access only assigned patients and related records; patients can access only their own records; staff directories and administrative collections are restricted by role. Rules are a starting point, not a substitute for clinical privacy/security review, compliance work, server-side audit logging, or production threat modeling. Review the system before storing protected health information.

## Current modules

- Registration with full name, phone number, email, password, and password confirmation; patient phone details are saved to Firestore.
- Separate administrator, doctor, and patient navigation and dashboards.
- Doctor and patient directories, appointments, departments, services, staff, medical records, and notifications. Doctor cards include locally bundled portraits, specialty, experience, qualifications, languages, consultation hours, availability, and a sample display rating.
- Search, status filtering, record details, validated create/edit forms, status updates, and administrator delete actions.
- Responsive layouts, patient-facing doctor cards, dashboard charts, profile editing, account settings, and password reset.
- Firebase Authentication and Cloud Firestore are the default data mode; the temporary demo mode is opt-in. No Firebase Storage dependency is used.

## Firebase collections

The app uses `users`, `doctors`, `patients`, `appointments`, `departments`, `services`, `staff`, `medicalRecords`, and `notifications`. Appointment and medical-record documents use `patientId` and `doctorId` Firebase UIDs. Patient profiles use `accountId` and `assignedDoctorId`; doctor profiles use `accountId`. Documents are loaded only for the signed-in role and linked user.

The locally bundled hospital and clinician photographs are sourced from Unsplash and are used as presentation assets; profile initials remain available as a fallback.

## Verify Firestore rules locally

With Node.js and the Firebase CLI installed, run the Auth and Firestore emulator smoke tests:

```powershell
firebase emulators:exec --only auth,firestore --project demo-hospital-management "node test/firestore_rules_smoke.mjs"
```
