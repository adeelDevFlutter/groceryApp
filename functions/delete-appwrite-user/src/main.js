// delete-appwrite-user — Appwrite Function (Node.js).
//
// Jab user app mein "Delete account" dabata hai, to app pehle
// Appwrite orders + Firestore profile delete karti hai, phir is
// Function ko call karti hai taaki Appwrite USER record bhi
// server-side delete ho jaye. Client SDK ke Account mein
// `delete()` hai hi nahi (appwrite 24.2.0), is liye Function ke
// baghair user record reh jata hai aur dobara usi Google ID se
// register par 400 general_bad_request aata hai (lingering OAuth
// identity — khadijaabbasikhadija28@gmail.com case, groceryApp
// Fix 37).
//
// SECURITY — ye Function kabhi bhi request body se userId NAHI
// leti. Delete sirf us user ka hota hai jis ke session se
// execution call hui hai: Appwrite har authenticated execution
// ke saath `x-appwrite-user-id` header bhejta hai. Header na ho
// (anonymous call, ya API key se call) to 401 — koi bhi kisi
// aur ka account delete nahi kar sakta.
//
// API KEY — sirf Function variable `APPWRITE_API_KEY` se aati hai
// (console: Function -> Settings -> Environment variables,
// Secret tick kar ke). Scope: `users.write` (user delete ke
// liye). Key kabhi code ya repo mein nahi likhni. Endpoint aur
// project ID Appwrite khud deta hai (APPWRITE_FUNCTION_* env).
//
// NOTE: user delete hone ke baad uski OAuth identity background
// mein clear hoti hai (Appwrite quirk) — foran dobara register
// par chand minute tak 400 aa sakta hai; thodi der baad retry
// karne se theek ho jata hai.

import { Client, Users } from 'node-appwrite';

export default async ({ req, res, log, error }) => {
  // 1. Caller ki pehchan — sirf session wale header se.
  const callerUserId = req.headers['x-appwrite-user-id'];

  if (!callerUserId) {
    return res.json(
      { ok: false, error: 'unauthenticated' },
      401,
    );
  }

  // 2. Server credentials — sirf environment variables se.
  const apiKey = process.env.APPWRITE_API_KEY;
  const endpoint = process.env.APPWRITE_FUNCTION_API_ENDPOINT;
  const projectId = process.env.APPWRITE_FUNCTION_PROJECT_ID;

  if (!apiKey || !endpoint || !projectId) {
    error(
      'APPWRITE_API_KEY / APPWRITE_FUNCTION_API_ENDPOINT / ' +
        'APPWRITE_FUNCTION_PROJECT_ID missing — set the APPWRITE_API_KEY ' +
        'function variable (Secret) and redeploy.',
    );
    return res.json({ ok: false, error: 'server_misconfigured' }, 500);
  }

  const client = new Client()
    .setEndpoint(endpoint)
    .setProject(projectId)
    .setKey(apiKey);

  const users = new Users(client);

  // 3. Sirf caller ko delete karo — kisi aur ka userId kabhi nahi.
  try {
    await users.delete(callerUserId);
    log(`Deleted Appwrite user ${callerUserId}`);
    return res.json({ ok: true, deletedUserId: callerUserId });
  } catch (e) {
    const status = e?.code;
    const message = String(e?.message ?? e);

    // 404 = user pehle se delete ho chuka — delete ka maqsad
    // poora hai, is liye ok maan lo (dobara delete dabane par bhi
    // fail nahi hona chahiye).
    if (status === 404 || message.includes('could not be found')) {
      log(`User ${callerUserId} already deleted (404) — treating as ok`);
      return res.json({
        ok: true,
        deletedUserId: callerUserId,
        alreadyDeleted: true,
      });
    }

    error(`users.delete failed for ${callerUserId}: ${message}`);
    return res.json({ ok: false, error: 'delete_failed' }, 500);
  }
};
