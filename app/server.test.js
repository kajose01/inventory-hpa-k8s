const test = require('node:test');
const assert = require('node:assert');
const http = require('http');
const { server, burn } = require('./server');
let base;
test.before(async () => { await new Promise(r => server.listen(0, r)); base = `http://127.0.0.1:${server.address().port}`; });
test.after(() => new Promise(r => { server.closeIdleConnections(); server.close(r); }));
const get = (p) => new Promise((resolve, reject) => {
  http.get(base + p, { agent: false }, (r) => {
    let d = ''; r.on('data', c => d += c);
    r.on('end', () => resolve({ status: r.statusCode, body: JSON.parse(d) }));
  }).on('error', reject);
});
test('/health returns ok', async () => { const r = await get('/health'); assert.equal(r.status, 200); assert.equal(r.body.status, 'ok'); });
test('/items returns 3 items', async () => { const r = await get('/items'); assert.equal(r.status, 200); assert.equal(r.body.length, 3); });
test('/items/1 returns LAP-001', async () => { const r = await get('/items/1'); assert.equal(r.body.sku, 'LAP-001'); });
test('/items/999 returns 404', async () => { const r = await get('/items/999'); assert.equal(r.status, 404); });
test('unknown path returns 404', async () => { const r = await get('/nope'); assert.equal(r.status, 404); });
test('/cpu returns a sha256 hash', async () => { const r = await get('/cpu'); assert.equal(r.status, 200); assert.match(r.body.hash, /^[0-9a-f]{64}$/); });
test('burn() runs for about the requested time', () => { const t = Date.now(); burn(50); assert.ok(Date.now() - t >= 50); });
