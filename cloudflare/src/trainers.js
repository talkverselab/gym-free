// Trainer platform routes (intro · sign-up · reviews). Tables: schema_0003_trainers.sql,
// photos: R2 bucket `gymfree-files` under trainer-photos/<user_id>/.
//
// Rules the old Supabase RLS carried, now enforced here:
//  - a trainer row is written only by its owner; status / tier / commission /
//    cert.verified never come from the client (new rows start `pending`)
//  - everyone else sees only `active` trainers with fewer than 5 two-thumbs-down
//  - review text never goes to the trainer it is about — they get the numbers only
//  - a review needs a contract the trainer accepted (active or ended)

const json = (body, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8' },
  });
const now = () => new Date().toISOString();

const SPECIALTIES = ['bodyweight', 'machine', 'strength', 'diet', 'rehab', 'posture', 'senior', 'cardio'];
const MAX_PHOTO = 3 * 1024 * 1024;
const MAX_PHOTOS = 8;
const MAX_PLANS = 10;
const HIDE_AT_TWO_DOWN = 5;
const PHOTO_PREFIX = 'trainer-photos/';

const str = (v, max) => (typeof v === 'string' ? v.trim().slice(0, max) : '');
const int = (v, lo, hi, dflt) => {
  const n = Math.round(Number(v));
  return Number.isFinite(n) && n >= lo && n <= hi ? n : dflt;
};
const arr = (s) => {
  try {
    const v = JSON.parse(s);
    return Array.isArray(v) ? v : [];
  } catch {
    return [];
  }
};

async function readJson(req) {
  const text = await req.text();
  if (text.length > 64 * 1024) return null;
  try {
    const v = JSON.parse(text);
    return v && typeof v === 'object' ? v : null;
  } catch {
    return null;
  }
}

const trainerOut = (r) => ({
  user_id: r.user_id,
  display_name: r.display_name,
  bio: r.bio,
  specialties: arr(r.specialties),
  certs: arr(r.certs),
  status: r.status,
  tier: r.tier,
  commission_pct: r.commission_pct,
});
const planOut = (r) => ({ ...r, active: r.active === 1 });

// score = (Σ points + 7.5 × 3) / (counted + 3); two-down is counted apart.
const SCORE_SQL = `
  select count(case when thumb != -2 then 1 end) counted,
         count(case when thumb = -2 then 1 end) two_down,
         coalesce(sum(case thumb when 2 then 10.0 when 1 then 7.5 when -1 then 2.5 else 0 end), 0) pts
  from reviews where trainer_id = ?`;
const scoreOut = (trainerId, r) => ({
  trainer_id: trainerId,
  counted_reviews: r?.counted ?? 0,
  two_down_count: r?.two_down ?? 0,
  score: Math.round((((r?.pts ?? 0) + 22.5) / ((r?.counted ?? 0) + 3)) * 10) / 10,
});
const scoreOf = async (env, id) =>
  scoreOut(id, await env.DB.prepare(SCORE_SQL).bind(id).first());

// "jhaha84@…" -> "jh***": enough to tell reviewers apart, not enough to identify.
const mask = (login) => {
  const id = String(login || '').split('@')[0];
  return (id.slice(0, 2) || '·') + '***';
};

// ------------------------------------------------------------------ browse

async function list(env) {
  const rows = (await env.DB.prepare(
    `select t.*,
       (select count(*) from reviews r where r.trainer_id = t.user_id and r.thumb != -2) counted,
       (select count(*) from reviews r where r.trainer_id = t.user_id and r.thumb = -2) two_down,
       (select coalesce(sum(case thumb when 2 then 10.0 when 1 then 7.5 when -1 then 2.5 else 0 end), 0)
          from reviews r where r.trainer_id = t.user_id) pts,
       (select storage_path from trainer_photos p where p.trainer_id = t.user_id
          order by position, id limit 1) photo,
       (select min(price_krw) from trainer_plans pl where pl.trainer_id = t.user_id and pl.active = 1) lowest
     from trainers t where t.status = 'active' limit 200`).all()).results;
  return json({
    trainers: rows
      .filter((r) => r.two_down < HIDE_AT_TWO_DOWN)
      .map((r) => ({
        trainer: trainerOut(r),
        score: scoreOut(r.user_id, r),
        photo_path: r.photo,
        lowest_price_krw: r.lowest,
      })),
  });
}

async function detail(env, user, id) {
  const t = await env.DB.prepare('select * from trainers where user_id = ?').bind(id).first();
  const mine = user.id === id;
  if (!t || (!mine && t.status !== 'active')) return json({ error: 'not found' }, 404);
  const [photos, plans, score, reviews, contract, myReview] = await env.DB.batch([
    env.DB.prepare('select * from trainer_photos where trainer_id = ? order by position, id').bind(id),
    env.DB.prepare(
      `select * from trainer_plans where trainer_id = ? ${mine ? '' : 'and active = 1'} order by price_krw, id`).bind(id),
    env.DB.prepare(SCORE_SQL).bind(id),
    env.DB.prepare(
      `select r.thumb, r.body, r.updated_at, u.login from reviews r join users u on u.id = r.customer_id
       where r.trainer_id = ? order by r.updated_at desc limit 50`).bind(id),
    env.DB.prepare(
      `select id, status, plan_title from contracts where trainer_id = ? and customer_id = ?
       order by id desc limit 1`).bind(id, user.id),
    env.DB.prepare('select thumb, body from reviews where trainer_id = ? and customer_id = ?').bind(id, user.id),
  ]);
  const sc = scoreOut(id, score.results[0]);
  if (!mine && sc.two_down_count >= HIDE_AT_TWO_DOWN) return json({ error: 'not found' }, 404);
  const c = contract.results[0] || null;
  return json({
    trainer: trainerOut(t),
    score: sc,
    photos: photos.results,
    plans: plans.results.map(planOut),
    // the trainer's own account gets no review text, ever
    reviews: mine ? [] : reviews.results.map((r) => ({
      thumb: r.thumb, body: r.body, at: r.updated_at, author: mask(r.login),
    })),
    my: {
      is_me: mine,
      contract: c,
      review: myReview.results[0] || null,
      can_review: !mine && !!c && (c.status === 'active' || c.status === 'ended'),
    },
  });
}

async function requestContract(env, req, user, id) {
  if (user.id === id) return json({ error: 'own profile' }, 400);
  const body = await readJson(req);
  const t = await env.DB.prepare("select commission_pct from trainers where user_id = ? and status = 'active'")
    .bind(id).first();
  if (!t) return json({ error: 'not found' }, 404);
  const plan = await env.DB.prepare(
    'select id, title, price_krw from trainer_plans where id = ? and trainer_id = ? and active = 1')
    .bind(int(body?.plan_id, 1, 1e12, 0), id).first();
  if (!plan) return json({ error: 'no such plan' }, 400);
  const open = await env.DB.prepare(
    "select id from contracts where trainer_id = ? and customer_id = ? and status in ('requested','active')")
    .bind(id, user.id).first();
  if (open) return json({ error: 'already requested' }, 409);
  const at = now();
  await env.DB.prepare(
    `insert into contracts (customer_id, trainer_id, plan_id, plan_title, price_krw, commission_pct, status, created_at, updated_at)
     values (?, ?, ?, ?, ?, ?, 'requested', ?, ?)`)
    .bind(user.id, id, plan.id, plan.title, plan.price_krw, t.commission_pct, at, at).run();
  return json({ ok: true, status: 'requested' });
}

async function review(env, req, user, id) {
  if (user.id === id) return json({ error: 'own profile' }, 400);
  if (req.method === 'DELETE') {
    await env.DB.prepare('delete from reviews where trainer_id = ? and customer_id = ?').bind(id, user.id).run();
    return json({ ok: true });
  }
  const body = await readJson(req);
  const thumb = Number(body?.thumb);
  if (![2, 1, -1, -2].includes(thumb)) return json({ error: 'bad thumb' }, 400);
  const c = await env.DB.prepare(
    "select id from contracts where trainer_id = ? and customer_id = ? and status in ('active','ended') limit 1")
    .bind(id, user.id).first();
  if (!c) return json({ error: 'no contract' }, 403);
  const at = now();
  await env.DB.prepare(
    `insert into reviews (trainer_id, customer_id, thumb, body, created_at, updated_at) values (?, ?, ?, ?, ?, ?)
     on conflict (trainer_id, customer_id) do update set thumb = excluded.thumb, body = excluded.body,
       updated_at = excluded.updated_at`)
    .bind(id, user.id, thumb, str(body.body, 2000), at, at).run();
  return json({ ok: true });
}

/** /trainers… — every route needs a signed-in user. */
export async function trainers(env, req, user, parts) {
  const [id, what] = parts;
  const m = req.method;
  if (!id) return m === 'GET' ? list(env) : json({ error: 'method not allowed' }, 405);
  if (!what) return m === 'GET' ? detail(env, user, id) : json({ error: 'method not allowed' }, 405);
  if (what === 'contracts' && m === 'POST') return requestContract(env, req, user, id);
  if (what === 'review' && (m === 'PUT' || m === 'DELETE')) return review(env, req, user, id);
  return json({ error: 'not found' }, 404);
}

// --------------------------------------------------------------- my trainer

async function saveProfile(env, req, uid) {
  const body = await readJson(req);
  const name = str(body?.display_name, 40);
  if (!name) return json({ error: 'name required' }, 400);
  const old = await env.DB.prepare('select certs from trainers where user_id = ?').bind(uid).first();
  const verified = new Set(
    arr(old?.certs).filter((c) => c.verified === true).map((c) => `${c.name}\n${c.issuer}`));
  const certs = (Array.isArray(body.certs) ? body.certs : []).slice(0, 10)
    .map((c) => ({ name: str(c?.name, 80), issuer: str(c?.issuer, 80) }))
    .filter((c) => c.name)
    .map((c) => ({ ...c, verified: verified.has(`${c.name}\n${c.issuer}`) }));
  const specs = [...new Set((Array.isArray(body.specialties) ? body.specialties : [])
    .filter((s) => SPECIALTIES.includes(s)))];
  const at = now();
  await env.DB.prepare(
    `insert into trainers (user_id, display_name, bio, specialties, certs, created_at, updated_at)
     values (?, ?, ?, ?, ?, ?, ?)
     on conflict (user_id) do update set display_name = excluded.display_name, bio = excluded.bio,
       specialties = excluded.specialties, certs = excluded.certs, updated_at = excluded.updated_at`)
    .bind(uid, name, str(body.bio, 2000), JSON.stringify(specs), JSON.stringify(certs), at, at).run();
  return json({ ok: true });
}

const isImage = (b) =>
  (b[0] === 0xff && b[1] === 0xd8 && b[2] === 0xff) ||                       // jpeg
  (b[0] === 0x89 && b[1] === 0x50 && b[2] === 0x4e && b[3] === 0x47) ||      // png
  (b[0] === 0x52 && b[1] === 0x49 && b[8] === 0x57 && b[9] === 0x45);        // webp

async function addPhoto(env, req, uid, url) {
  if (Number(req.headers.get('content-length') || 0) > MAX_PHOTO) return json({ error: 'too large' }, 413);
  const buf = new Uint8Array(await req.arrayBuffer());
  if (buf.length > MAX_PHOTO) return json({ error: 'too large' }, 413);
  if (buf.length < 12 || !isImage(buf)) return json({ error: 'not an image' }, 400);
  const n = await env.DB.prepare('select count(*) n from trainer_photos where trainer_id = ?').bind(uid).first('n');
  if (n >= MAX_PHOTOS) return json({ error: 'too many photos' }, 409);
  const rnd = new Uint8Array(12);
  crypto.getRandomValues(rnd);
  const ext = buf[0] === 0x89 ? 'png' : buf[0] === 0x52 ? 'webp' : 'jpg';
  const type = ext === 'jpg' ? 'image/jpeg' : `image/${ext}`;
  const key = `${PHOTO_PREFIX}${uid}/${[...rnd].map((b) => b.toString(16).padStart(2, '0')).join('')}.${ext}`;
  await env.FILES.put(key, buf, { httpMetadata: { contentType: type } });
  const position = int(url.searchParams.get('position'), 0, 99, n);
  const row = await env.DB.prepare(
    'insert into trainer_photos (trainer_id, storage_path, position, created_at) values (?, ?, ?, ?) returning *')
    .bind(uid, key, position, now()).first();
  return json(row);
}

async function savePlan(env, req, uid) {
  const b = await readJson(req);
  const title = str(b?.title, 60);
  if (!title) return json({ error: 'title required' }, 400);
  const vals = [
    title, str(b.description, 1000), int(b.price_krw, 0, 100000000, 0), int(b.weeks, 1, 104, 4),
    b.sessions == null ? null : int(b.sessions, 1, 999, null), b.active === false ? 0 : 1,
  ];
  const id = int(b.id, 1, 1e12, 0);
  if (id) {
    const r = await env.DB.prepare(
      `update trainer_plans set title = ?, description = ?, price_krw = ?, weeks = ?, sessions = ?, active = ?
       where id = ? and trainer_id = ?`).bind(...vals, id, uid).run();
    return r.meta.changes ? json({ ok: true }) : json({ error: 'not found' }, 404);
  }
  const n = await env.DB.prepare('select count(*) n from trainer_plans where trainer_id = ?').bind(uid).first('n');
  if (n >= MAX_PLANS) return json({ error: 'too many plans' }, 409);
  await env.DB.prepare(
    `insert into trainer_plans (title, description, price_krw, weeks, sessions, active, trainer_id, created_at)
     values (?, ?, ?, ?, ?, ?, ?, ?)`).bind(...vals, uid, now()).run();
  return json({ ok: true });
}

// requested → active | declined ; active → ended. Only the trainer moves these.
const MOVES = { accept: ['requested', 'active'], decline: ['requested', 'declined'], end: ['active', 'ended'] };

async function moveContract(env, req, uid, id) {
  const move = MOVES[(await readJson(req))?.action];
  if (!move) return json({ error: 'bad action' }, 400);
  const r = await env.DB.prepare(
    'update contracts set status = ?, updated_at = ? where id = ? and trainer_id = ? and status = ?')
    .bind(move[1], now(), int(id, 1, 1e12, 0), uid, move[0]).run();
  return r.meta.changes ? json({ ok: true, status: move[1] }) : json({ error: 'not found' }, 404);
}

/** /me/trainer… — the signed-in user's own trainer side. */
export async function myTrainer(env, req, user, parts, url) {
  const uid = user.id;
  const [what, key] = parts;
  const m = req.method;
  const me = await env.DB.prepare('select * from trainers where user_id = ?').bind(uid).first();

  if (!what) {
    if (m === 'GET') return json({ trainer: me ? trainerOut(me) : null });
    if (m === 'PUT') return saveProfile(env, req, uid);
    return json({ error: 'method not allowed' }, 405);
  }
  // everything below hangs off the trainer row
  if (!me) return json({ error: 'not a trainer' }, 403);

  if (what === 'score' && m === 'GET') return json(await scoreOf(env, uid));
  if (what === 'photos') {
    if (m === 'GET' && !key)
      return json({ photos: (await env.DB.prepare(
        'select * from trainer_photos where trainer_id = ? order by position, id').bind(uid).all()).results });
    if (m === 'POST' && !key) return addPhoto(env, req, uid, url);
    if (m === 'DELETE' && key) {
      const row = await env.DB.prepare(
        'delete from trainer_photos where id = ? and trainer_id = ? returning storage_path')
        .bind(int(key, 1, 1e12, 0), uid).first();
      if (!row) return json({ error: 'not found' }, 404);
      await env.FILES.delete(row.storage_path);
      return json({ ok: true });
    }
  }
  if (what === 'plans') {
    if (m === 'GET' && !key)
      return json({ plans: (await env.DB.prepare(
        'select * from trainer_plans where trainer_id = ? order by price_krw, id').bind(uid).all()).results.map(planOut) });
    if (m === 'PUT' && !key) return savePlan(env, req, uid);
    if (m === 'DELETE' && key) {
      await env.DB.prepare('delete from trainer_plans where id = ? and trainer_id = ?')
        .bind(int(key, 1, 1e12, 0), uid).run();
      return json({ ok: true });
    }
  }
  if (what === 'contracts') {
    if (m === 'GET' && !key) {
      const rows = (await env.DB.prepare(
        `select c.id, c.status, c.plan_title, c.price_krw, c.created_at, u.login from contracts c
         join users u on u.id = c.customer_id where c.trainer_id = ?
         order by c.id desc limit 100`).bind(uid).all()).results;
      return json({ contracts: rows.map(({ login, ...c }) => ({ ...c, customer: mask(login) })) });
    }
    if (m === 'POST' && key) return moveContract(env, req, uid, key);
  }
  return json({ error: 'not found' }, 404);
}

/** GET /trainer-photos/<user_id>/<file> — public, like the old storage bucket. */
export async function photo(env, parts) {
  if (parts.length !== 3 || parts.some((p) => !/^[\w.-]+$/.test(p) || p.startsWith('.')))
    return json({ error: 'not found' }, 404);
  const obj = await env.FILES.get(parts.join('/'));
  if (!obj) return json({ error: 'not found' }, 404);
  return new Response(obj.body, {
    headers: {
      'content-type': obj.httpMetadata?.contentType || 'image/jpeg',
      'cache-control': 'public, max-age=31536000, immutable',
    },
  });
}
