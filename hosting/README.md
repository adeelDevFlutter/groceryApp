# Firebase Hosting — password reset page

Ye folder sirf aik static page host karta hai: `reset-password/index.html`.
Appwrite ki recovery email ka link yahin khulta hai:

  https://grocery-app-26cc7.firebaseapp.com/reset-password?userId=...&secret=...

Page par user browser mein hi naya password laga leta hai (Appwrite JS SDK,
`account.updateRecovery`) — app khulna zaroori nahi. "Open in app" button se
app ki reset screen bhi khulti hai (purana custom-scheme deep link).

## Deploy (aik dafa, phir har page-change par)

```bash
cd <repo root>            # jahan firebase.json hai
firebase login            # pehli dafa — browser mein Google login
firebase deploy --only hosting --project grocery-app-26cc7
```

## Console step (deploy se pehle, warna page CORS error dega)

Appwrite Console → project `6a14bcf800093850cd34` → Overview → Add platform →
**Web app** → hostname: `grocery-app-26cc7.firebaseapp.com`
(sirf hostname — na `https://`, na path). Appwrite browser requests sirf
registered hostname se accept karta hai.

## Test

Deploy ke baad browser mein kholein (bina query ke invalid-link dikhana
chahiye, 404 nahi):

  https://grocery-app-26cc7.firebaseapp.com/reset-password
