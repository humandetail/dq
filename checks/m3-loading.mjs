import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { mkdir, readFile, readdir, writeFile } from 'node:fs/promises';
import { preview } from 'vite';
import { createChrome } from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
import { m3Persistence } from '../src/game/m2/m3-version.ts';
import bindings from '../src/assets/m2/bindings.json' with { type: 'json' };

const server = process.env.M2_ORIGIN ? undefined : await preview({ preview: { host: '127.0.0.1', port: 4197, strictPort: true } });
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/, '');
const output = process.env.M3_LOADING_EVIDENCE ?? '/tmp/td3-loading-evidence';
const browser = createChrome({ prefix: 'td3-loading-check-' });
const ws = new WebSocket(await browser.launch());
await new Promise(resolve => ws.addEventListener('open', resolve, { once: true }));
let sequence = 0;
const pending = new Map(), requests = new Map(), exceptions = [];
let heldRequest, heldSince;
ws.addEventListener('message', event => {
  const message = JSON.parse(event.data), promise = pending.get(message.id);
  if (promise) {
    pending.delete(message.id);
    message.error ? promise.reject(new Error(message.error.message)) : promise.resolve(message.result);
  }
  const data = message.params;
  if (message.method === 'Network.requestWillBeSent') {
    requests.set(data.requestId, { url: data.request.url, start: data.timestamp });
  }
  if (message.method === 'Network.loadingFinished' && requests.has(data.requestId)) {
    Object.assign(requests.get(data.requestId), { bytes: data.encodedDataLength, end: data.timestamp });
  }
  if (message.method === 'Network.responseReceived' && requests.has(data.requestId)) {
    requests.get(data.requestId).cached = data.response.fromDiskCache || data.response.fromServiceWorker || false;
  }
  if (message.method === 'Runtime.exceptionThrown') exceptions.push(data.exceptionDetails.text);
  if (message.method === 'Fetch.requestPaused') {
    heldRequest = data.requestId;
    heldSince = Date.now();
  }
});
function send(method, params = {}, sessionId) {
  return new Promise((resolve, reject) => {
    const id = ++sequence;
    pending.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params, sessionId }));
  });
}
const { targetId } = await send('Target.createTarget', { url: 'about:blank' });
const { sessionId } = await send('Target.attachToTarget', { targetId, flatten: true });
const cmd = (method, params = {}) => send(method, params, sessionId);
async function evaluate(expression) {
  const result = await cmd('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true });
  if (result.exceptionDetails) throw new Error(JSON.stringify(result.exceptionDetails));
  return result.result.value;
}
async function until(expression, timeoutMs = 15_000) {
  const start = Date.now();
  let error;
  while (Date.now() - start < timeoutMs) {
    try {
      if (typeof expression === 'function' ? await expression() : await evaluate(expression)) return;
    } catch (failure) { error = failure; }
    await new Promise(resolve => setTimeout(resolve, 100));
  }
  throw new Error('Timeout: ' + expression, { cause: error });
}
async function capture(name) {
  const { data } = await cmd('Page.captureScreenshot', { format: 'png' });
  await writeFile(`${output}/${name}.png`, Buffer.from(data, 'base64'));
}
const stateExpression = `(() => {
  const screen = document.querySelector('#loading-screen');
  const progress = document.querySelector('#loading-progress');
  return {
    visible: !!screen && !screen.hidden && screen.getBoundingClientRect().height > 0,
    title: document.querySelector('#loading-title')?.textContent,
    detail: document.querySelector('#loading-detail')?.textContent,
    value: progress?.hasAttribute('value') ? progress.value : null,
    max: progress?.max,
    ready: document.querySelector('#field')?.dataset.ready === 'true',
    simulationReady: document.querySelector('#field')?.dataset.simulationReady === 'true',
    enabled: !!document.querySelector('#choices button:not([disabled])'),
    wave: document.querySelector('#wave')?.textContent,
    save: document.querySelector('#save')?.textContent,
    feedback: document.querySelector('#feedback')?.textContent,
    choices: document.querySelectorAll('#choices button').length,
    overflow: document.documentElement.scrollWidth > innerWidth,
  };
})()`;
const sceneReadyExpression = `document.querySelector('#field')?.dataset.ready === 'true' &&
  document.querySelector('#field')?.dataset.simulationReady === 'true' &&
  document.querySelector('#loading-screen')?.hidden`;
const readyExpression = `${sceneReadyExpression} && !!document.querySelector('#choices button:not([disabled])')`;
const failedExpression = `!document.querySelector('#loading-screen')?.hidden &&
  /失败|超时|中断/.test(document.querySelector('#loading-title')?.textContent ?? '') &&
  !document.querySelector('#loading-retry')?.hidden && !document.querySelector('#loading-retry')?.disabled`;
async function snapshot() {
  return evaluate(`new Promise((resolve, reject) => {
    const open = indexedDB.open(${JSON.stringify(m3Persistence.database)});
    open.onerror = () => reject(open.error);
    open.onsuccess = () => {
      const db = open.result, tx = db.transaction('profiles');
      const read = tx.objectStore('profiles').get(${JSON.stringify(m3Persistence.slot)});
      tx.oncomplete = () => { db.close(); const run = read.result?.run;
        resolve(run && { matchId: run.matchId, wave: run.wave, nowUs: run.queue.nowUs, phase: run.phase, openingCard: run.openingCard }); };
      tx.onabort = () => reject(tx.error);
    };
  })`);
}
async function freshPage() {
  await cmd('Page.navigate', { url: 'about:blank' });
  await until('location.href === "about:blank"');
  await cmd('Storage.clearDataForOrigin', { origin: new URL(base).origin, storageTypes: 'indexeddb' });
  await cmd('Network.clearBrowserCache');
  await cmd('Page.navigate', { url: base + '/m2.html' });
}
async function measure(name, navigate) {
  requests.clear();
  const start = Date.now(), samples = [];
  await navigate();
  await until('!!document.querySelector("#loading-progress") && !document.querySelector("#loading-screen").hidden', 5000);
  do {
    const sample = { ms: Date.now() - start, ...await evaluate(stateExpression) };
    samples.push(sample);
    if (sample.ready && sample.simulationReady && sample.enabled && !sample.visible) break;
    if (Date.now() - start > 45_000) throw new Error(`${name}: still unable to start after 45 seconds`);
    await new Promise(resolve => setTimeout(resolve, 100));
  } while (true);
  const files = [...requests.values()].filter(request => request.url.startsWith(base));
  const result = {
    name, readyMs: Date.now() - start, requests: files.length,
    bytes: files.reduce((sum, request) => sum + (request.bytes ?? 0), 0),
    assetBytes: files.filter(request => /\.(mdx|blp|png)(\?|$)/.test(request.url)).reduce((sum, request) => sum + (request.bytes ?? 0), 0),
    samples, files: files.map(request => ({ ...request, url: request.url.replace(base, '') })),
  };
  assert.equal(samples[0].visible, true, 'Loading screen must precede the application becoming usable');
  assert.equal(samples.some(sample => sample.overflow), false, 'Mobile loading screen must fit the viewport');
  await writeFile(`${output}/${name}.json`, JSON.stringify(result, null, 2));
  console.log(JSON.stringify({ name, readyMs: result.readyMs, requests: result.requests, bytes: result.bytes, assetBytes: result.assetBytes }));
  return result;
}

try {
  await mkdir(output, { recursive: true });
  await cmd('Runtime.enable');
  await cmd('Network.enable');
  await cmd('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 1, mobile: true });
  await cmd('Network.emulateNetworkConditions', {
    offline: false, latency: 120, downloadThroughput: 500_000, uploadThroughput: 100_000, connectionType: 'cellular4g',
  });
  const cold = await measure('cold', freshPage);
  assert.ok(cold.samples.some(sample => sample.visible && sample.value > 0), 'Resources must report genuine completed-file progress');
  assert.ok(new Set(cold.samples.filter(sample => sample.visible).map(sample => sample.detail)).size > 1, 'Download detail must update during loading');
  assert.ok(cold.samples.some(sample => /MB|MiB/.test(sample.detail ?? '')), 'Received download amount must be visible');
  if (!process.env.M2_ORIGIN) {
    const sha256 = bytes => createHash('sha256').update(bytes).digest('hex');
    const extraIds = ['H021', 'H029', 'H038', 'H044', 'n001', 'n006', 'n021', bindings.nsha.asset];
    const unnecessaryModels = new Set(await Promise.all(extraIds.map(async id => sha256(await readFile(`src/assets/m2/${id}/model.mdx`)))));
    for (const file of await readdir('dist/assets')) {
      if (!file.endsWith('.mdx')) continue;
      if (unnecessaryModels.has(sha256(await readFile(`dist/assets/${file}`)))) {
        assert.equal(cold.files.some(request => request.url.endsWith('/' + file)), false, `Unused startup model: ${file}`);
      }
    }
  }
  await capture('ready-mobile');
  const firstMatch = await snapshot();
  const warm = await measure('warm', () => cmd('Page.reload'));
  assert.equal((await snapshot()).matchId, firstMatch.matchId, 'Reload must retain the existing match');
  assert.ok(warm.assetBytes < cold.assetBytes / 2, 'Re-entry must reuse downloaded model and terrain assets');

  await cmd('Network.emulateNetworkConditions', { offline: false, latency: 0, downloadThroughput: -1, uploadThroughput: -1 });
  await cmd('Network.setCacheDisabled', { cacheDisabled: true });
  await cmd('Network.setBlockedURLs', { urls: ['*grass-*.png'] });
  await freshPage();
  await until(failedExpression);
  const failed = await evaluate(stateExpression);
  assert.equal(failed.enabled, false, 'A failed terrain load must not enable a match');
  assert.equal((await snapshot()).nowUs, 1, 'A failed load must retain the opening-card initialization tick');
  await capture('failed-mobile');
  await cmd('Network.setBlockedURLs', { urls: [] });
  await evaluate('document.querySelector("#loading-retry").click()');
  await until(readyExpression, 30_000);
  assert.ok((await snapshot()).nowUs < 5_000_000, 'Retry must not credit time spent waiting for resources');
  console.log('PASS: required resource failure stays outside the game; retry restores a playable match');

  for (const [name, urlPattern] of [['map', '*grass-*.png'], ['worker', '*m2-simulation-worker-*.js']]) {
    heldRequest = undefined;
    heldSince = undefined;
    await cmd('Fetch.enable', { patterns: [{ urlPattern, requestStage: 'Request' }] });
    await freshPage();
    await until('document.querySelector("#loading-progress")?.hasAttribute("value")');
    await capture(`${name}-loading-mobile`);
    await until(failedExpression, 50_000);
    assert.ok(heldRequest, `${name}: request must actually be held open to exercise the inactivity timeout`);
    assert.ok(Date.now() - heldSince >= 29_000, `${name}: timeout must wait for the actual 30-second network deadline`);
    assert.equal((await snapshot()).nowUs, 1, `${name}: stalled download must retain the opening-card initialization tick`);
    assert.equal((await evaluate(stateExpression)).enabled, false);
    await capture(`${name}-timeout-mobile`);
    await cmd('Fetch.disable');
    await evaluate('document.querySelector("#loading-retry").click()');
    await until(readyExpression, 30_000);
    const recovered = await snapshot();
    assert.ok(recovered.nowUs < 5_000_000, `${name}: timeout recovery must start without catch-up simulation`);
    assert.equal(recovered.wave, 0);
    console.log(`PASS: ${name} inactivity timeout, frozen match clock and retry recovery`);
  }
  await evaluate('document.querySelector("#choices button:not([disabled])").click()');
  await until(async () => !!(await snapshot())?.openingCard);
  const chosen = await snapshot();
  await cmd('Page.reload');
  await until(sceneReadyExpression, 30_000);
  const resumed = await snapshot();
  assert.equal(resumed.matchId, chosen.matchId, 'A played match must retain its identity after reload');
  assert.equal(resumed.openingCard, chosen.openingCard, 'The opening hero choice must survive reload');
  console.log('PASS: real opening hero command commits and the same match resumes after reload');
  assert.deepEqual(exceptions, []);
  await writeFile(`${output}/acceptance.json`, JSON.stringify({ coldMs: cold.readyMs, coldBytes: cold.bytes, coldRequests: cold.requests,
    warmMs: warm.readyMs, warmBytes: warm.bytes, requiredFailureRetry: true, mapInactivityTimeoutRetry: true,
    workerInactivityTimeoutRetry: true, frozenClock: true, openingCommandSavedAndRestored: true, exceptions }, null, 2));
  console.log('PASS: mobile weak-network progress, current assets only, cache reuse, failed request retry and inactivity timeout recovery');
} catch (error) {
  await capture('failure').catch(() => {});
  console.error(await evaluate(stateExpression).catch(() => undefined));
  console.error({ exceptions });
  throw error;
} finally {
  await browser.stop(ws);
  await new Promise(resolve => server ? server.httpServer.close(resolve) : resolve());
}
