const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const M = require('../lake-outlines.js');
const T = require('../typical.js');

const dir = path.join(__dirname, '..');
const read = f => fs.readFileSync(path.join(dir, f), 'utf8');
const html = read('index.html');

test('lake-outlines.js: every outline is a path with a box that has a size', () => {
  const ids = Object.keys(M.lakes);
  assert.ok(ids.length >= 150, `${ids.length} lakes`);
  for (const id of ids) {
    const l = M.lakes[id];
    assert.ok(l.name && l.county && l.acres > 0 && Array.isArray(l.species), id);
    assert.match(l.d, /^M[\d. -]+/, id);
    assert.ok(l.bbox[1][0] > l.bbox[0][0] && l.bbox[1][1] > l.bbox[0][1], id);
  }
});

test('lake-outlines.js: a site points at one lake that exists, and every lake has a site', () => {
  const sites = new Map(T.sites.map(s => [s.id, s]));
  for (const [sid, lid] of Object.entries(M.siteLake)) {
    assert.ok(sites.has(sid), `${sid} is on the page`);
    assert.ok(!sites.get(sid).area, `${sid} is not in a marine area`);
    assert.ok(M.lakes[lid], lid);
  }
  assert.deepEqual([...new Set(Object.values(M.siteLake))].sort(), Object.keys(M.lakes).sort());
});

test('lake-outlines.js is shipped, stays under 260 KB, and is wired under the river hit paths', () => {
  assert.ok(Buffer.byteLength(read('lake-outlines.js')) <= 260000);
  assert.ok(html.indexOf('<script src="lake-outlines.js"></script>') > html.indexOf('<script src="typical.js"></script>'));
  assert.ok(JSON.parse(read('artifact.json')).files.includes('lake-outlines.js'));
  assert.ok(html.indexOf("el('g', { id: 'ltap' }, vp)") < html.indexOf("el('g', { id: 'rtap' }, vp)"));
  assert.match(html, /if \(lk\) \{ openLake\(lk\.getAttribute\('data-lake'\)\); return; \}/);
});
