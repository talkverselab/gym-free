// Gym Free API — replaces the Supabase project `gym-free` (auth + per-user sync).
// D1 `gymfree-db` (schema_0002_app.sql). The app is lib/services/api_client.dart.
//
// Auth: login + password checked here (PBKDF2-SHA256), answered with a random
// bearer token whose SHA-256 is kept in `tokens`. Every /me/* route reads and
// writes only the token's user_id — that is what Supabase's "own rows" RLS did.

import { privacyPage } from './privacy.js';
import { guidePage } from './guide.js';
import { trainers, myTrainer, photo } from './trainers.js';

const PBKDF2_ITER = 100000; // Workers' WebCrypto upper limit
const FAIL_WINDOW_MIN = 15;
const FAIL_LIMIT = 10;
const MAX_BODY = 2 * 1024 * 1024;

const json = (body, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8' },
  });
const now = () => new Date().toISOString();

const b64 = (buf) => btoa(String.fromCharCode(...new Uint8Array(buf)));
const unb64 = (s) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));
const hex = (buf) =>
  [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, '0')).join('');

async function pbkdf2(password, salt, iter) {
  const key = await crypto.subtle.importKey(
    'raw', new TextEncoder().encode(password), 'PBKDF2', false, ['deriveBits']);
  return crypto.subtle.deriveBits(
    { name: 'PBKDF2', hash: 'SHA-256', salt, iterations: iter }, key, 256);
}

async function verifyPassword(password, stored) {
  const [kind, iter, salt, hash] = stored.split('$');
  if (kind !== 'pbkdf2') return false;
  const got = new Uint8Array(await pbkdf2(password, unb64(salt), Number(iter)));
  const want = unb64(hash);
  if (got.length !== want.length) return false;
  let diff = 0;
  for (let i = 0; i < got.length; i++) diff |= got[i] ^ want[i];
  return diff === 0;
}

const sha256 = async (s) =>
  hex(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s)));

async function login(env, req) {
  const { login, password } = await req.json().catch(() => ({}));
  if (typeof login !== 'string' || typeof password !== 'string' || !login)
    return json({ error: 'bad request' }, 400);
  const since = new Date(Date.now() - FAIL_WINDOW_MIN * 60000).toISOString();
  const fails = await env.DB.prepare(
    'select count(*) n from login_fail where login = ? and at > ?')
    .bind(login, since).first('n');
  if (fails >= FAIL_LIMIT) return json({ error: 'too many attempts' }, 429);

  const user = await env.DB.prepare('select id, pw_hash from users where login = ?')
    .bind(login).first();
  if (!user || !(await verifyPassword(password, user.pw_hash))) {
    await env.DB.batch([
      env.DB.prepare('insert into login_fail (login, at) values (?, ?)').bind(login, now()),
      env.DB.prepare('delete from login_fail where at < ?').bind(since),
    ]);
    return json({ error: 'Invalid login credentials' }, 401);
  }
  return issueToken(env, user.id, login);
}

async function issueToken(env, userId, login) {
  const raw = new Uint8Array(32);
  crypto.getRandomValues(raw);
  const token = hex(raw);
  await env.DB.prepare('insert into tokens (hash, user_id, created_at) values (?, ?, ?)')
    .bind(await sha256(token), userId, now()).run();
  return json({ token, user_id: userId, login });
}

// ---- Sign in with Apple / Google -------------------------------------------
// The app sends the provider's ID token (a signed JWT). We check the signature
// against the provider's public keys, the issuer, the audience (our app) and
// the expiry, then find or create the user `apple:<sub>` / `google:<sub>`.
// No email or name is stored — the provider's stable subject id is the login.
const PROVIDERS = {
  apple: {
    jwks: 'https://appleid.apple.com/auth/keys',
    iss: ['https://appleid.apple.com'],
    aud: (env) => (env.APPLE_AUDIENCES || 'com.gymfree.gymfree').split(','),
  },
  google: {
    jwks: 'https://www.googleapis.com/oauth2/v3/certs',
    iss: ['https://accounts.google.com', 'accounts.google.com'],
    aud: (env) => (env.GOOGLE_CLIENT_IDS || '').split(','),
  },
};
const jwksCache = {};
async function jwksOf(url) {
  const hit = jwksCache[url];
  if (hit && Date.now() - hit.at < 3600000) return hit.keys;
  const r = await fetch(url, { cf: { cacheTtl: 3600 } });
  if (!r.ok) throw new Error('jwks ' + r.status);
  const keys = (await r.json()).keys || [];
  jwksCache[url] = { at: Date.now(), keys };
  return keys;
}
const unb64url = (s) =>
  unb64(s.replace(/-/g, '+').replace(/_/g, '/') + '==='.slice((s.length + 3) % 4));

async function verifyIdToken(env, provider, idToken) {
  const p = PROVIDERS[provider];
  const auds = p.aud(env).map((a) => a.trim()).filter(Boolean);
  if (!auds.length) return { error: 'provider not configured', status: 503 };
  const parts = String(idToken || '').split('.');
  if (parts.length !== 3) return { error: 'bad token', status: 400 };
  let head, body;
  try {
    head = JSON.parse(new TextDecoder().decode(unb64url(parts[0])));
    body = JSON.parse(new TextDecoder().decode(unb64url(parts[1])));
  } catch {
    return { error: 'bad token', status: 400 };
  }
  if (head.alg !== 'RS256') return { error: 'bad token', status: 400 };
  const jwk = (await jwksOf(p.jwks)).find((k) => k.kid === head.kid);
  if (!jwk) return { error: 'unknown key', status: 401 };
  const key = await crypto.subtle.importKey(
    'jwk', jwk, { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' }, false, ['verify']);
  const ok = await crypto.subtle.verify(
    'RSASSA-PKCS1-v1_5', key, unb64url(parts[2]),
    new TextEncoder().encode(parts[0] + '.' + parts[1]));
  if (!ok) return { error: 'bad signature', status: 401 };
  const audOk = [].concat(body.aud || []).some((a) => auds.includes(a));
  if (!p.iss.includes(body.iss) || !audOk) return { error: 'wrong app', status: 401 };
  if (!body.exp || body.exp * 1000 < Date.now() - 60000)
    return { error: 'expired', status: 401 };
  if (typeof body.sub !== 'string' || !body.sub) return { error: 'bad token', status: 400 };
  return { sub: body.sub };
}

async function socialLogin(env, req, provider) {
  const { id_token } = await req.json().catch(() => ({}));
  const v = await verifyIdToken(env, provider, id_token);
  if (v.error) return json({ error: v.error }, v.status);
  const login = `${provider}:${v.sub}`;
  let user = await env.DB.prepare('select id from users where login = ?').bind(login).first();
  if (!user) {
    user = { id: crypto.randomUUID() };
    // pw_hash '' never matches verifyPassword, so there is no password login
    await env.DB.prepare('insert into users (id, login, pw_hash) values (?, ?, ?)')
      .bind(user.id, login, '').run();
  }
  return issueToken(env, user.id, login);
}

// Account deletion (both stores require it in-app): every row and file that
// belongs to the user, then the user itself. Cannot be undone.
async function deleteAccount(env, uid) {
  for (const prefix of [`trainer-photos/${uid}/`, `poses/${uid}/`]) {
    let cursor;
    do {
      const page = await env.FILES.list({ prefix, cursor });
      if (page.objects.length) await env.FILES.delete(page.objects.map((o) => o.key));
      cursor = page.truncated ? page.cursor : undefined;
    } while (cursor);
  }
  const del = (sql) => env.DB.prepare(sql).bind(uid);
  await env.DB.batch([
    del('delete from reviews where customer_id = ? or trainer_id = ?1'),
    del('delete from contracts where customer_id = ? or trainer_id = ?1'),
    del('delete from trainer_plans where trainer_id = ?'),
    del('delete from trainer_photos where trainer_id = ?'),
    del('delete from trainers where user_id = ?'),
    del('delete from workout_sessions where user_id = ?'),
    del('delete from performance_logs where user_id = ?'),
    del('delete from schedule_changes where user_id = ?'),
    del('delete from exercise_prefs where user_id = ?'),
    del('delete from schedules where user_id = ?'),
    del('delete from profiles where user_id = ?'),
    del('delete from tokens where user_id = ?'),
    del('delete from users where id = ?'),
  ]);
  return json({ ok: true });
}

async function userOf(env, req) {
  const m = /^Bearer ([0-9a-f]{64})$/.exec(req.headers.get('authorization') || '');
  if (!m) return null;
  const hash = await sha256(m[1]);
  const row = await env.DB.prepare(
    'select t.user_id, u.login from tokens t join users u on u.id = t.user_id where t.hash = ?')
    .bind(hash).first();
  if (!row) return null;
  await env.DB.prepare('update tokens set last_used = ? where hash = ?').bind(now(), hash).run();
  return { id: row.user_id, login: row.login, tokenHash: hash };
}

async function bodyData(req) {
  const len = Number(req.headers.get('content-length') || 0);
  if (len > MAX_BODY) return null;
  const text = await req.text();
  if (text.length > MAX_BODY) return null;
  try {
    const v = JSON.parse(text);
    return v && typeof v === 'object' ? v : null;
  } catch {
    return null;
  }
}

const parse = (rows) => rows.map((r) => JSON.parse(r.data));

async function all(env, uid) {
  const one = (t) => env.DB.prepare(`select data from ${t} where user_id = ?`).bind(uid);
  const [p, s, x, l, w] = await env.DB.batch([
    one('profiles'), one('schedules'), one('exercise_prefs'),
    one('performance_logs'), one('workout_sessions'),
  ]);
  const first = (r) => (r.results.length ? JSON.parse(r.results[0].data) : null);
  return {
    profile: first(p), schedule: first(s), prefs: first(x),
    logs: parse(l.results), sessions: parse(w.results),
  };
}

const upsertOne = (env, table, uid, data) =>
  env.DB.prepare(
    `insert into ${table} (user_id, data, updated_at) values (?, ?, ?)
     on conflict (user_id) do update set data = excluded.data, updated_at = excluded.updated_at`)
    .bind(uid, JSON.stringify(data), now());

// Joint-coordinate recordings (.gfpose: gzip JSON, no video) the user chose to send
// from Profile — research data for the counting algorithms. R2 poses/<user_id>/<name>.
const MAX_POSE = 8 * 1024 * 1024;
async function poses(env, req, uid, name) {
  const prefix = `poses/${uid}/`;
  if (req.method === 'GET' && !name) {
    const names = [];
    let cursor;
    do {
      const page = await env.FILES.list({ prefix, cursor });
      for (const o of page.objects) names.push(o.key.slice(prefix.length));
      cursor = page.truncated ? page.cursor : undefined;
    } while (cursor);
    return json({ names });
  }
  if (req.method === 'PUT' && name && /^\d{10,16}_[a-z0-9_]{1,60}\.gfpose$/.test(name)) {
    if (Number(req.headers.get('content-length') || 0) > MAX_POSE) return json({ error: 'too large' }, 413);
    const buf = new Uint8Array(await req.arrayBuffer());
    if (buf.length > MAX_POSE) return json({ error: 'too large' }, 413);
    if (buf.length < 20 || buf[0] !== 0x1f || buf[1] !== 0x8b) return json({ error: 'not a recording' }, 400);
    await env.FILES.put(prefix + name, buf, { httpMetadata: { contentType: 'application/gzip' } });
    return json({ ok: true });
  }
  return json({ error: 'not found' }, 404);
}

async function me(env, req, user, parts, url) {
  const uid = user.id;
  const [what, key] = parts;
  const m = req.method;

  if (what === 'trainer') return myTrainer(env, req, user, parts.slice(1), url);
  if (what === 'poses') return poses(env, req, uid, key);

  if (what === 'all' && m === 'GET') return json(await all(env, uid));
  if (what === 'logout' && m === 'POST') {
    await env.DB.prepare('delete from tokens where hash = ?').bind(user.tokenHash).run();
    return json({ ok: true });
  }
  if (!what && m === 'DELETE') return deleteAccount(env, uid);
  if (what === 'whoami' && m === 'GET') return json({ user_id: uid, login: user.login });

  if (m === 'DELETE') {
    if (what === 'schedule' && !key) {
      await env.DB.prepare('delete from schedules where user_id = ?').bind(uid).run();
      return json({ ok: true });
    }
    if (what === 'logs' && key) {
      await env.DB.prepare('delete from performance_logs where user_id = ? and date_key = ?')
        .bind(uid, key).run();
      return json({ ok: true });
    }
    return json({ error: 'not found' }, 404);
  }

  if (m !== 'PUT') return json({ error: 'method not allowed' }, 405);
  const body = await bodyData(req);
  if (!body) return json({ error: 'bad body' }, 400);

  if ((what === 'profile' || what === 'prefs') && !key) {
    await upsertOne(env, what === 'profile' ? 'profiles' : 'exercise_prefs', uid, body.data ?? body).run();
    return json({ ok: true });
  }
  if (what === 'schedule' && !key) {
    const data = body.data;
    const reason = typeof body.reason === 'string' ? body.reason.slice(0, 200) : 'update';
    if (!data || typeof data !== 'object') return json({ error: 'bad body' }, 400);
    await env.DB.batch([
      upsertOne(env, 'schedules', uid, data),
      env.DB.prepare(
        'insert into schedule_changes (user_id, reason, data, changed_at) values (?, ?, ?, ?)')
        .bind(uid, reason, JSON.stringify(data), now()),
    ]);
    return json({ ok: true });
  }
  if (what === 'logs' && key) {
    await env.DB.prepare(
      `insert into performance_logs (user_id, date_key, data, updated_at) values (?, ?, ?, ?)
       on conflict (user_id, date_key) do update set data = excluded.data, updated_at = excluded.updated_at`)
      .bind(uid, key, JSON.stringify(body.data ?? body), now()).run();
    return json({ ok: true });
  }
  if (what === 'sessions' && key) {
    const at = typeof body.session_at === 'string' ? body.session_at : now();
    await env.DB.prepare(
      `insert into workout_sessions (user_id, id, session_at, data, updated_at) values (?, ?, ?, ?, ?)
       on conflict (user_id, id) do update set session_at = excluded.session_at,
         data = excluded.data, updated_at = excluded.updated_at`)
      .bind(uid, key, at, JSON.stringify(body.data ?? body), now()).run();
    return json({ ok: true });
  }
  return json({ error: 'not found' }, 404);
}

export default {
  async fetch(req, env) {
    const url = new URL(req.url);
    const parts = url.pathname.split('/').filter(Boolean).map(decodeURIComponent);
    try {
      if (parts[0] === 'health') return json({ ok: true });
      if (parts[0] === 'privacy' && req.method === 'GET') return privacyPage();
      if (parts[0] === 'guide' && req.method === 'GET') return guidePage(parts, url);
      if (parts[0] === 'auth' && parts[1] === 'login' && req.method === 'POST')
        return await login(env, req);
      if (parts[0] === 'auth' && (parts[1] === 'apple' || parts[1] === 'google') &&
          req.method === 'POST')
        return await socialLogin(env, req, parts[1]);
      if (parts[0] === 'me') {
        const user = await userOf(env, req);
        if (!user) return json({ error: 'unauthorized' }, 401);
        return await me(env, req, user, parts.slice(1), url);
      }
      if (parts[0] === 'trainer-photos' && req.method === 'GET') return await photo(env, parts);
      if (parts[0] === 'trainers') {
        const user = await userOf(env, req);
        if (!user) return json({ error: 'unauthorized' }, 401);
        return await trainers(env, req, user, parts.slice(1));
      }
      return json({ error: 'not found' }, 404);
    } catch (e) {
      return json({ error: 'server error', detail: String(e).slice(0, 200) }, 500);
    }
  },
};
