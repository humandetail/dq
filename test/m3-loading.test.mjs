import assert from 'node:assert/strict';
import {test} from 'node:test';
Object.defineProperty(globalThis, 'caches', {value:undefined,writable:true,configurable:true});

// Each test gets the same production implementation with an empty request cache.
let instance = 0;
const fresh = () => import(`../src/m2-loading.ts?case=${++instance}`);
const flush = () => new Promise(resolve => setImmediate(resolve));

test('concurrent readers share one download and later reads use HTTP cache without double counting', async t => {
  const {readAsset, subscribeAssets} = await fresh();
  let stream, calls = 0;
  t.mock.method(globalThis, 'fetch', async (url, options) => {
    calls++;
    assert.equal(url, '/assets/unit-abcd1234.mdx');
    assert.equal(options.cache, 'force-cache');
    if (calls > 1) return new Response(new Uint8Array([1, 2, 3, 4, 5]));
    return new Response(new ReadableStream({start(controller) { stream = controller; }}));
  });
  const progress = [];
  const unsubscribe = subscribeAssets(state => progress.push(state));
  const first = readAsset('/assets/unit-abcd1234.mdx', '工人模型');
  const second = readAsset('/assets/unit-abcd1234.mdx', '工人模型');
  assert.equal(first, second);
  await flush();
  stream.enqueue(new Uint8Array([1, 2]));
  await flush();
  assert.deepEqual(progress.at(-1), {total: 1, completed: 0, bytes: 2, pending: 1, failures: []});
  stream.enqueue(new Uint8Array([3, 4, 5]));
  stream.close();
  assert.deepEqual([...new Uint8Array(await first)], [1, 2, 3, 4, 5]);
  assert.deepEqual(progress.at(-1), {total: 1, completed: 1, bytes: 5, pending: 0, failures: []});
  const cached = readAsset('/assets/unit-abcd1234.mdx', '工人模型');
  assert.notEqual(cached, first);
  assert.equal(progress.at(-1).total, 1);
  assert.equal(progress.at(-1).completed, 1);
  assert.deepEqual([...new Uint8Array(await cached)], [1, 2, 3, 4, 5]);
  assert.equal(calls, 2);
  assert.deepEqual(progress.at(-1), {total: 1, completed: 1, bytes: 10, pending: 0, failures: []});
  unsubscribe();
});

test('only production hashed URLs force HTTP cache; development files revalidate normally', async t => {
  const {readAsset} = await fresh();
  const modes = [];
  t.mock.method(globalThis, 'fetch', async (_, options) => {
    modes.push(options.cache);
    return new Response(new Uint8Array([1]));
  });
  for (const url of [
    '/assets/terrain-AbCD123_.png',
    'https://example.test/td3/assets/unit-AbCD12-_.mdx?version=1',
    './assets/m2-simulation-worker-AbCD1234.js',
    '/src/assets/original-map/terrain/grass.png',
    '/src/assets/terrain-AbCD1234.png',
    '/td3/src/assets/terrain-AbCD1234.png',
    '/assets/terrain.png',
    'data:application/octet-stream;base64,AQ==',
  ]) await readAsset(url, '资源');
  assert.deepEqual(modes, ['force-cache', 'force-cache', 'force-cache',
    'default', 'default', 'default', 'default', 'default']);
});

test('a cacheable HTTP failure remains visible and retries bypass cache before recovering', async t => {
  const {readAsset, subscribeAssets, retryFailedAssets} = await fresh();
  let calls = 0, state;
  const modes = [];
  t.mock.method(globalThis, 'fetch', async (_, options) => {
    modes.push(options.cache);
    return ++calls <= 2 ? new Response('unavailable', {status: 404, headers: {'Cache-Control': 'max-age=86400'}}) :
      new Response(new Uint8Array([7, 8]));
  });
  subscribeAssets(next => { state = next; });
  await assert.rejects(readAsset('/assets/grass-abcd1234.png', '地形贴图'), /HTTP 404/);
  assert.equal(calls, 2);
  assert.equal(state.pending, 0);
  assert.equal(state.completed, 0);
  assert.equal(state.failures[0].label, '地形贴图');
  assert.match(state.failures[0].message, /HTTP 404/);
  await retryFailedAssets();
  assert.equal(calls, 3);
  assert.deepEqual(state, {total: 1, completed: 1, bytes: 2, pending: 0, failures: []});
  await readAsset('/assets/grass-abcd1234.png', '地形贴图');
  assert.deepEqual(modes, ['force-cache', 'reload', 'reload', 'force-cache']);
});

test('a cached 404 is checked once against the network and can succeed after a page reload', async t => {
  const {readAsset, subscribeAssets} = await fresh();
  const modes = [];
  let state;
  t.mock.method(globalThis, 'fetch', async (_, options) => {
    modes.push(options.cache);
    return modes.length === 1 ? new Response('old missing asset', {status: 404}) :
      new Response(new Uint8Array([6]));
  });
  subscribeAssets(next => { state = next; });
  assert.deepEqual([...new Uint8Array(await readAsset('/assets/terrain-abcd1234.png', '地形贴图'))], [6]);
  assert.deepEqual(modes, ['force-cache', 'reload']);
  assert.deepEqual(state, {total: 1, completed: 1, bytes: 1, pending: 0, failures: []});
});

test('persistent 503 errors stop after one cache revalidation instead of retrying forever', async t => {
  const {readAsset, retryFailedAssets} = await fresh();
  const modes = [];
  t.mock.method(globalThis, 'fetch', async (_, options) => {
    modes.push(options.cache);
    return new Response('service unavailable', {status: 503});
  });
  await assert.rejects(readAsset('/assets/unit-abcd1234.mdx', '单位模型'), /HTTP 503/);
  await flush();
  assert.deepEqual(modes, ['force-cache', 'reload']);
  await assert.rejects(retryFailedAssets(), /HTTP 503/);
  assert.deepEqual(modes, ['force-cache', 'reload', 'reload']);
});

test('a stalled response header aborts after 30 seconds and direct read retries it', async t => {
  const {readAsset, subscribeAssets} = await fresh();
  t.mock.timers.enable({apis: ['setTimeout']});
  let signal, state;
  const request = t.mock.method(globalThis, 'fetch', (_, options) => {
    signal = options.signal;
    return new Promise((resolve, reject) => signal.addEventListener('abort', () => reject(signal.reason)));
  });
  subscribeAssets(next => { state = next; });
  const download = readAsset('/assets/worker-abcd.mdx', '工人模型');
  const rejected = assert.rejects(download, /30 秒没有响应/);
  await flush();
  t.mock.timers.tick(29_999);
  assert.equal(signal.aborted, false);
  t.mock.timers.tick(1);
  await rejected;
  assert.equal(signal.aborted, true);
  assert.equal(state.failures.length, 1);
  request.mock.mockImplementation(async (_, options) => {
    assert.equal(options.cache, 'reload');
    return new Response(new Uint8Array([9]));
  });
  assert.deepEqual([...new Uint8Array(await readAsset('/assets/worker-abcd.mdx', '工人模型'))], [9]);
  assert.equal(state.completed, 1);
  assert.equal(state.failures.length, 0);
});

test('body progress resets the timeout, but a stalled stream fails without marking completion', async t => {
  const {readAsset, subscribeAssets} = await fresh();
  t.mock.timers.enable({apis: ['setTimeout']});
  let stream, signal, state;
  t.mock.method(globalThis, 'fetch', async (_, options) => {
    signal = options.signal;
    return new Response(new ReadableStream({start(controller) {
      stream = controller;
      signal.addEventListener('abort', () => controller.error(signal.reason));
    }}));
  });
  subscribeAssets(next => { state = next; });
  const download = readAsset('/assets/large-abcd.blp', '英雄贴图');
  const rejected = assert.rejects(download, /30 秒没有响应/);
  await flush();
  for (let index = 0; index < 3; index++) {
    t.mock.timers.tick(25_000);
    stream.enqueue(new Uint8Array([index]));
    await flush();
    assert.equal(signal.aborted, false);
    assert.equal(state.pending, 1);
  }
  assert.equal(state.bytes, 3);
  t.mock.timers.tick(29_000);
  stream.enqueue(new Uint8Array());
  await flush();
  t.mock.timers.tick(1_000);
  await rejected;
  assert.equal(state.completed, 0);
  assert.equal(state.pending, 0);
  assert.equal(state.failures.length, 1);
});

test('hashed model bytes survive loader recreation and version changes fetch a new file', async t => {
  const entries = new Map();
  t.mock.property(globalThis, 'caches', {open: async name => {
    assert.equal(name, 'td3-model-assets-v1');
    return {
      match: async url => entries.get(url)?.clone(),
      put: async (url, response) => entries.set(url, response.clone()),
    };
  }});
  let calls = 0;
  t.mock.method(globalThis, 'fetch', async () => new Response(new Uint8Array([++calls])));
  const first = await fresh();
  assert.deepEqual([...new Uint8Array(await first.readAsset('/assets/unit-abcd1234.mdx', '模型'))], [1]);
  const reopened = await fresh();
  assert.deepEqual([...new Uint8Array(await reopened.readAsset('/assets/unit-abcd1234.mdx', '模型'))], [1]);
  assert.equal(calls, 1);
  assert.deepEqual([...new Uint8Array(await reopened.readAsset('/assets/unit-abcd5678.mdx', '模型'))], [2]);
  await reopened.readAsset('/src/assets/texture-abcd1234.png', '开发贴图');
  assert.equal(entries.size, 2, 'Development resources must not enter persistent cache');
});

test('failed responses are not persisted and successful retry populates local storage', async t => {
  const entries = new Map();
  t.mock.property(globalThis, 'caches', {open: async () => ({
    match: async url => entries.get(url)?.clone(),
    put: async (url, response) => entries.set(url, response.clone()),
  })});
  let failing = true;
  const modes = [];
  t.mock.method(globalThis, 'fetch', async (_, options) => {
    modes.push(options.cache);
    return failing ? new Response('unavailable', {status:503}) : new Response(new Uint8Array([9]));
  });
  const {readAsset} = await fresh();
  await assert.rejects(readAsset('/assets/unit-abcd1234.blp', '贴图'), /HTTP 503/);
  assert.equal(entries.size, 0);
  failing = false;
  await readAsset('/assets/unit-abcd1234.blp', '贴图');
  assert.deepEqual(modes, ['force-cache', 'reload', 'reload']);
  assert.equal(entries.size, 1);
});

test('storage access and quota failures preserve successful asset loading', async t => {
  let unavailable = true;
  t.mock.property(globalThis, 'caches', {open: async () => {
    if (unavailable) throw new DOMException('Denied', 'SecurityError');
    return {match: async () => undefined, put: async () => {throw new DOMException('Full', 'QuotaExceededError');}};
  }});
  t.mock.method(globalThis, 'fetch', async () => new Response(new Uint8Array([7])));
  const {readAsset} = await fresh();
  assert.deepEqual([...new Uint8Array(await readAsset('/assets/unit-abcd1234.mdx', '模型'))], [7]);
  unavailable = false;
  assert.deepEqual([...new Uint8Array(await readAsset('/assets/unit-abcd5678.mdx', '模型'))], [7]);
});
