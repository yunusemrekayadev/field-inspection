import assert from 'node:assert/strict';
import { once } from 'node:events';
import { randomBytes } from 'node:crypto';
import { readFile } from 'node:fs/promises';
import { setTimeout } from 'node:timers/promises';
import test from 'node:test';
import { infrastructure } from './aws.mjs';
import { digest, reportInput } from './protocol.mjs';
import { createApi } from './server.mjs';

const photo = await readFile(new URL('fixtures/evidence.jpg', import.meta.url));
const key = randomBytes(32).toString('hex');
function draft() {
  return {
    id: randomBytes(16).toString('hex'), site: ' Valve room ', notes: 'Flange\r\nshows corrosion.',
    category: 'maintenance', severity: 'medium', observedAt: new Date().toISOString(),
    photo: { sha256: digest(photo), bytes: photo.length },
  };
}

async function serving(t, storage) {
  const server = createApi(storage,key);
  server.listen(0,'127.0.0.1');
  await once(server,'listening');
  t.after(() => new Promise((resolve) => server.close(resolve)));
  const origin = `http://127.0.0.1:${server.address().port}`;
  return async (path, body, authorized = true) => {
    const headers = authorized ? { authorization: `Bearer ${key}` } : {};
    if (body !== undefined) headers['content-type'] = 'application/json';
    return fetch(origin + path, { method: body === undefined ? 'GET' : 'POST',
      headers, body: JSON.stringify(body),
    });
  };
}

test('normalizes report text and rejects unsafe input', () => {
  const sample = draft();
  const normalized = reportInput(sample, Date.now());
  assert.equal(normalized.site, 'Valve room');
  assert.equal(normalized.notes, 'Flange\nshows corrosion.');
  for (const change of [
    { site: 'a\u0000b' }, { notes: ' ' }, { observedAt: '1900-01-01T00:00:00Z' },
    { category: 'unknown' }, { photo: { bytes: 1200001, sha256: normalized.photo.sha256 } },
    { photo: { bytes: 900, sha256: 'abc=' } }, { id: '../other' },
  ]) assert.throws(() => reportInput({ ...sample, ...change }, Date.now()), { status: 400 });
});

test('authenticates before allowing prepare and complete', async (t) => {
  const call = await serving(t, {
    prepare: () => { throw new Error('Unauthorized request reached storage'); },
    complete: () => { throw new Error('Unauthorized request reached storage'); },
  });
  for (const [path, body] of [['/v1/session'], ['/v1/prepare',draft()], ['/v1/complete',{ id: draft().id }]]) {
    assert.equal((await call(path,body,false)).status,401);
  }
  assert.equal((await call('/v1/session')).status,200);
  assert.equal((await call('/v1/prepare',{ id: '../x' })).status,400);
  assert.equal((await call('/v1/complete',{ id: '../x' })).status,400);
});

test('private evidence and one stable receipt across concurrent completion and retry',
  { skip: process.env.INSPECTION_LIVE_TEST !== '1' }, async (t) => {
    const storage = infrastructure({ ...process.env, INSPECTION_S3_SIGN_ENDPOINT: '',
      INSPECTION_TEAM: 'test-' + randomBytes(6).toString('hex'),
    });
    t.after(() => storage.close());
    const call = await serving(t,storage);
    const sample = draft();
    const prepared = await call('/v1/prepare',sample);
    assert.equal(prepared.status,200);
    const ticket = await prepared.json();
    assert.equal(ticket.stage,'upload');
    assert.equal((await call('/v1/complete',{ id: sample.id })).status,409);
    const unsigned = new URL(ticket.url);
    unsigned.search = '';
    const anonymous = await fetch(unsigned,{ method:'HEAD' });
    assert.equal(anonymous.status,403);
    const altered = Buffer.from(photo);
    altered[100] ^= 1;
    const put = (upload,body,headers=upload.headers) => fetch(upload.url,{ method:'PUT',headers,body });
    const rejected = await put(ticket,altered);
    const rejectedBody = await rejected.text();
    assert.equal(rejected.ok,false, 'A checksum mismatch must be rejected');
    assert.ok(rejectedBody.length > 0);
    const upload = await put(ticket,photo);
    assert.ok(upload.ok, await upload.text());
    assert.equal((await put(ticket,photo)).status,412);
    assert.equal((await fetch(unsigned,{ method:'HEAD' })).status,403);
    const ready = await call('/v1/prepare',sample);
    assert.deepEqual(await ready.json(), { stage:'ready' });
    const results = await Promise.all(Array.from({length:6},() => call('/v1/complete',{ id:sample.id })));
    for (const result of results) assert.equal(result.status,200);
    const [first,...rest] = await Promise.all(results.map((result) => result.json()));
    assert.equal(first.receipt.id,sample.id);
    assert.ok(Number.isFinite(Date.parse(first.receipt.submittedAt)));
    for (const result of rest) assert.deepEqual(result,first);
    assert.deepEqual(await (await call('/v1/prepare',sample)).json(),{ stage:'submitted', ...first });
    assert.equal((await call('/v1/prepare',{ ...sample, notes:'Changed notes' })).status,409);

    const delayed = draft();
    const shortTicket = await storage.prepare(reportInput(delayed,Date.now()),1);
    await setTimeout(2200);
    assert.equal((await put(shortTicket,photo)).status,403);
    const fresh = await (await call('/v1/prepare',delayed)).json();
    assert.ok((await put(fresh,photo)).ok);
    assert.equal((await call('/v1/complete',{id:delayed.id})).status,200);
  });
