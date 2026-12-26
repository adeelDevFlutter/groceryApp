// send-order-notification — Appwrite Function (Node.js).
//
// Customer order notifications — SIRF 2 auto + cancel:
//   placed    : order place hote hi (app call karti hai)
//   onTheWay  : panel mein status onTheWay ho to (panel call karta hai)
//   cancelled : panel se cancel ho to
// Aur restock alert (admin, per-product topic) — pehle ye panel
// mein hardcoded FCM chabi se jata tha, ab yahin se jata hai taaki
// chabi code/repo mein kahin na ho.
//
// SECRETS (Function -> Settings -> Environment variables, Secret):
//   FCM_SERVICE_ACCOUNT_JSON : Firebase service account JSON poora
//   APPWRITE_API_KEY         : scope databases.read (order parhne ke liye)
//   ADMIN_USER_ID            : admin ka Appwrite user ID
// Execute access: All users (Any NAHI).
//
// SPAM ROK: caller session se pehchana jata hai
// (x-appwrite-user-id). placed sirf order ke malik se, sirf
// pending aur 60 minute se naye order par. onTheWay/cancelled/
// restock sirf admin se, aur order ki asal haalat status se
// match kare tab hi notification jati hai.

import { Client, Databases } from 'node-appwrite';
import crypto from 'node:crypto';

const DATABASE_ID = '6a14c8ec001f0b6a8a86';
const ORDERS_COLLECTION = 'orders';
// Token orders par nahi (row size limit poori) — alag
// chhoti collection, document ID = user ID.
const USER_TOKENS_COLLECTION = 'user_tokens';
// APP KA NAAM BADLE TO SIRF YAHAN BADLEIN.
const APP_NAME = 'Grocery Ghar';

const TEXTS = {
  placed: 'Aap ka order mil gaya hai, tayyar ho raha hai.',
  onTheWay: 'Aap ka order raaste mein hai.',
  cancelled: 'Aap ka order cancel kar diya gaya hai.',
};

function b64url(buf) {
  return Buffer.from(buf).toString('base64url');
}

async function fcmAccessToken(sa) {
  const now = Math.floor(Date.now() / 1000);
  const header = b64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claims = b64url(JSON.stringify({
    iss: sa.client_email,
    scope: 'https://www.googleapis.com/auth/firebase.messaging',
    aud: 'https://oauth2.googleapis.com/token',
    iat: now,
    exp: now + 3600,
  }));
  const signer = crypto.createSign('RSA-SHA256');
  signer.update(`${header}.${claims}`);
  const signature = signer.sign(sa.private_key).toString('base64url');
  const jwt = `${header}.${claims}.${signature}`;
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion: jwt,
    }),
  });
  const body = await res.json();
  if (!res.ok) throw new Error(`FCM auth failed: ${res.status}`);
  return body.access_token;
}

async function sendFcm(sa, message) {
  const token = await fcmAccessToken(sa);
  const res = await fetch(
    `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`,
    {
      method: 'POST',
      headers: {
        'content-type': 'application/json',
        authorization: `Bearer ${token}`,
      },
      body: JSON.stringify({ message }),
    },
  );
  const body = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(`FCM send failed: ${res.status} ${JSON.stringify(body)}`);
  return body;
}

export default async ({ req, res, log, error }) => {
  const caller = req.headers['x-appwrite-user-id'];
  if (!caller) return res.json({ ok: false, error: 'unauthenticated' }, 401);

  const apiKey = process.env.APPWRITE_API_KEY;
  const endpoint = process.env.APPWRITE_FUNCTION_API_ENDPOINT;
  const projectId = process.env.APPWRITE_FUNCTION_PROJECT_ID;
  const adminId = process.env.ADMIN_USER_ID;
  let sa;
  try {
    sa = JSON.parse(process.env.FCM_SERVICE_ACCOUNT_JSON || '');
  } catch (_) {
    sa = null;
  }
  if (!apiKey || !endpoint || !projectId || !adminId || !sa?.private_key) {
    error('Function secrets missing — APPWRITE_API_KEY, ADMIN_USER_ID, FCM_SERVICE_ACCOUNT_JSON set karein.');
    return res.json({ ok: false, error: 'server_misconfigured' }, 500);
  }

  let payload = {};
  try {
    payload = typeof req.body === 'string' ? JSON.parse(req.body || '{}') : (req.body ?? {});
  } catch (_) {
    return res.json({ ok: false, error: 'bad_body' }, 400);
  }
  const type = payload.type;
  const isAdmin = caller === adminId;

  try {
    // ── RESTOCK (admin only, per-product topic) ──
    if (type === 'restock') {
      if (!isAdmin) return res.json({ ok: false, error: 'forbidden' }, 403);
      const productId = String(payload.productId || '');
      const productName = String(payload.productName || 'Product');
      if (!productId) return res.json({ ok: false, error: 'productId_required' }, 400);
      await sendFcm(sa, {
        topic: `restock_${productId}`,
        notification: {
          title: APP_NAME,
          body: `${productName} wapas stock mein aa gaya hai.`,
        },
        data: { type: 'restock', productId },
        android: { priority: 'high', notification: { channel_id: 'restock_channel' } },
      });
      log(`Restock sent for ${productId}`);
      return res.json({ ok: true });
    }

    // ── ORDER notifications ──
    if (!TEXTS[type]) return res.json({ ok: false, error: 'bad_type' }, 400);
    const orderId = String(payload.orderId || '');
    if (!orderId) return res.json({ ok: false, error: 'orderId_required' }, 400);

    const client = new Client().setEndpoint(endpoint).setProject(projectId).setKey(apiKey);
    const db = new Databases(client);
    const order = await db.getDocument(DATABASE_ID, ORDERS_COLLECTION, orderId);

    if (type === 'placed') {
      if (caller !== order.userId) return res.json({ ok: false, error: 'forbidden' }, 403);
      if (order.status !== 'pending') return res.json({ ok: false, error: 'not_pending' }, 409);
      const ageMin = (Date.now() - new Date(order.$createdAt).getTime()) / 60000;
      if (ageMin > 60) return res.json({ ok: false, error: 'too_old' }, 409);
    } else {
      if (!isAdmin) return res.json({ ok: false, error: 'forbidden' }, 403);
      if (order.status !== type) return res.json({ ok: false, error: 'status_mismatch' }, 409);
    }

    let fcmToken = null;
    try {
      const tokenDoc = await db.getDocument(
        DATABASE_ID, USER_TOKENS_COLLECTION, order.userId,
      );
      fcmToken = tokenDoc.fcmToken;
    } catch (_) {
      fcmToken = null;
    }
    if (!fcmToken) {
      log(`User ${order.userId} ka token user_tokens mein nahi — notification skip`);
      return res.json({ ok: true, skipped: 'no_token' });
    }

    await sendFcm(sa, {
      token: fcmToken,
      notification: { title: APP_NAME, body: TEXTS[type] },
      data: { type: 'order', orderId, status: type },
      android: { priority: 'high' },
    });
    log(`Order ${orderId} ${type} notification sent`);
    return res.json({ ok: true });
  } catch (e) {
    error(String(e?.message ?? e));
    return res.json({ ok: false, error: 'send_failed' }, 500);
  }
};
