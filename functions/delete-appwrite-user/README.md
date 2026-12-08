# delete-appwrite-user — Appwrite Function (groceryApp Fix 37)

Deletes the **calling user's own** Appwrite user record when the user
deletes their account in the app. The Flutter client SDK has no
`account.delete()` (appwrite 24.2.0), so without this function the
Appwrite user record survived account deletion and its lingering
OAuth identity made re-registration with the same Google ID fail
with `400 general_bad_request`.

Free tier: this is the project's **1st of 2 allowed functions**
(Appwrite Cloud Free: 2 functions/project, 750K executions/month,
100 GB-hours/month). One account deletion = 1 execution.

## How it works

1. The app (`AuthController.deleteAccount()`) deletes Appwrite orders
   and the Firestore profile, then calls this function **while the
   user session is still alive**, and only then deletes the session
   and the Firebase account.
2. The function reads the caller from the `x-appwrite-user-id` header
   that Appwrite sends with every authenticated execution. It **never**
   takes a userId from the request body, so nobody can delete anyone
   else's account.
3. It deletes that user with the server-side Users API
   (`users.delete`), using an API key that lives only in a function
   variable — never in app code or in this repo.
4. If the function fails or is not set up yet, the app still deletes
   the Firebase account and the session (the user is never stuck),
   but the "all data deleted" message is not fully true in that case
   — see the `FIX 37` comments in the app code.

## Console setup (do once, in this order)

### 1. Create an API key (scope: `users.write` only)

1. Appwrite console → your project → **API Keys** (left sidebar) →
   **Create API key**.
2. Name: `delete-appwrite-user-function`.
3. Scopes: tick **only** `users.write` (create, update and delete
   users). Nothing else.
4. **Copy the key immediately** — it is shown once. Never share it
   in chat.

### 2. Create the function

1. Appwrite console → **Functions** → **Create function**.
2. Function ID: `delete-appwrite-user` (type it in the ID field;
   the app calls the function by this ID, and the app's constant
   `AppwriteConstants.deleteAccountFunctionId` must match it).
3. Name: `delete-appwrite-user`.
4. Runtime: **Node.js 22** (or later).
5. Entrypoint: `src/main.js`.
6. Execute access: **Users** (any signed-in user — the function
   itself only ever deletes the caller, so this is safe). Do NOT
   use "Any": anonymous callers must get 401.
7. Create the function.

### 3. Connect the code (Git deployment, recommended)

1. Function → **Settings** → **Version control (Git)** → connect
   repository `adeelDevFlutter/groceryApp`.
2. Root directory: `functions/delete-appwrite-user`.
3. Production branch: `muse` for now (after groceryApp PR #1 is
   merged, switch it to `main`).
4. Keep **Deploy on push** ON. The first deployment is created
   automatically; wait until its status is **Ready** (green).

Alternative without Git: **Deployments** tab → **Create deployment**
→ upload this folder as a `.tar.gz`, then **Activate** it.

### 4. Set the API key variable (Secret)

1. Function → **Settings** → **Environment variables** →
   **Create variable**.
2. Key: `APPWRITE_API_KEY`, value: the key from step 1, tick
   **Secret**.
3. **Redeploy** the function after adding the variable (variables
   only apply from the next deployment).

### 5. Put the Function ID in the app

In `lib/core/constants/appwrite_constants.dart`, set:

```dart
static const String deleteAccountFunctionId = 'delete-appwrite-user';
```

(replacing the `REPLACE_WITH_FUNCTION_ID` placeholder), then build
and ship a new app version. Until then the app skips the function
call and logs a warning — account delete still works for Firebase
and the session, it just does not delete the Appwrite user record.

## Test

1. Log in to the app with a test Google ID, then delete the account
   from the app (Profile → Delete account).
2. Appwrite console → **Auth → Users**: the test user must be gone.
   Function → **Executions**: the execution must show status
   `completed` and response `{"ok": true, ...}`.
3. Register again with the same Google ID: login must work (no 400).
   Note: right after deletion the OAuth identity can linger a few
   minutes server-side; if re-registration still returns 400
   immediately, wait a few minutes and retry.

## Files

- `src/main.js` — the function (ES module, `node-appwrite`).
- `package.json` — `node-appwrite@^33.0.0`, Node `>= 20`.
