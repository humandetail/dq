import assert from 'node:assert/strict';
import {mkdir, writeFile} from 'node:fs/promises';
import {join} from 'node:path';
import {createServer} from 'vite';
import {createChrome} from '/Users/laihanbin/.agents/skills/oil-ui/scripts/chrome.mjs';
const mobile = process.env.M2_MOBILE_VERIFY === '1';
const buttonAudit = process.env.M2_BUTTON_AUDIT === '1';
const m3 = process.env.M3_VERIFY === '1';
// These saved fixtures use the previous battlefield's exact coordinates.
const server = process.env.M2_ORIGIN ? undefined : await createServer({
  cacheDir:'node_modules/.vite-command-ui',
  server:{host:'127.0.0.1',port:0,watch:null},
  resolve:{conditions:['td3-legacy-battlefield','module','browser','development|production']},
});
await server?.listen();
const base = (process.env.M2_ORIGIN ?? server.resolvedUrls.local[0]).replace(/\/$/,'');
const saveFactory = m3 ? 'createM3SaveStore' : 'createM2SaveStore';
const initialMigration = m3 ? ', { source: "none" }' : '';
const evidenceDirectory = process.env.M2_EVIDENCE_DIR;
async function capture(filename) {
  if (!evidenceDirectory) return;
  await mkdir(evidenceDirectory, {recursive:true});
  await evaluate('Promise.all(document.getAnimations().map(animation => animation.finished.catch(() => {})))');
  const {data} = await cmd('Page.captureScreenshot',{format:'png'});
  await writeFile(join(evidenceDirectory,filename),Buffer.from(data,'base64'));
}
const browser=createChrome({prefix:'td3-design-check-'});
const ws=new WebSocket(await browser.launch());
await new Promise(resolve=>ws.addEventListener('open',resolve,{once:true}));
let seq=0;const pending=new Map();const errors=[];
ws.addEventListener('message',event=>{const data=JSON.parse(event.data);if(data.method==='Runtime.exceptionThrown')errors.push(data.params.exceptionDetails.text);const p=pending.get(data.id);if(p){pending.delete(data.id);data.error?p.reject(new Error(data.error.message)):p.resolve(data.result);}});
function send(method,params={},sessionId){return new Promise((resolve,reject)=>{const id=++seq;pending.set(id,{resolve,reject});ws.send(JSON.stringify({id,method,params,sessionId}));});}
const {targetId}=await send('Target.createTarget',{url:'about:blank'});
const {sessionId}=await send('Target.attachToTarget',{targetId,flatten:true});
const cmd=(method,params={})=>send(method,params,sessionId);
async function evaluate(expression){const r=await cmd('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});if(r.exceptionDetails)throw Error(JSON.stringify(r.exceptionDetails));return r.result.value;}
async function until(expression) {
  let failure;
  for (let i = 0; i < 150; i++) {
    try {
      if (await evaluate(expression)) return;
    } catch (error) {
      failure = error;
    }
    await new Promise(resolve => setTimeout(resolve, 150));
  }
  throw new Error('timeout ' + expression, {cause: failure});
}
async function openShopCatalog() {
  await evaluate('document.querySelector(".command-tools button").click()');
  await until('document.querySelector("[data-command=商品图鉴]") !== null');
  await evaluate('document.querySelector("[data-command=商品图鉴]").click()');
}
async function key(key,code,modifiers=0){await cmd('Input.dispatchKeyEvent',{type:'keyDown',key,code,modifiers});await cmd('Input.dispatchKeyEvent',{type:'keyUp',key,code,modifiers});}
async function assertClearBattlefield() {
  const { covering, height, canPointAtCenter, centerElement } = await evaluate(`(() => {
    const field = document.querySelector('#field'), bounds = field.getBoundingClientRect();
    const controls = document.querySelectorAll('.command-tools button, .hero-shortcuts button, .battlefield-tools button, .placement-bar, .command-status, .touch-actions, .command-dock');
    // Desktop HUD controls occupy the top, left and bottom edges. Keep the
    // central play area clear and the dock entirely outside the canvas.
    const desktop = matchMedia('(min-width: 901px) and (pointer: fine)').matches;
    const playArea = {left: bounds.left + 72, right: bounds.right, top: bounds.top + 54, bottom: bounds.bottom - 70};
    const covering = [...controls].filter(control => {
      const area = desktop && !control.matches('.command-dock') ? playArea : bounds;
      const rect = control.getBoundingClientRect();
      return rect.width > 0 && rect.height > 0 &&
        Math.min(rect.right, area.right) - Math.max(rect.left, area.left) > 1 &&
        Math.min(rect.bottom, area.bottom) - Math.max(rect.top, area.top) > 1;
    }).map(control => control.className || control.textContent.trim());
    return { covering, height: bounds.height, centerElement: document.elementFromPoint(bounds.x + bounds.width / 2, bounds.y + bounds.height / 2)?.outerHTML.slice(0,300),
      canPointAtCenter: document.elementFromPoint(bounds.x + bounds.width / 2, bounds.y + bounds.height / 2) === field };
  })()`);
  assert.deepEqual(covering, [], 'Main interface covers the battlefield');
  assert.ok(height >= 150 && canPointAtCenter, 'Battlefield must have a visible, actionable play area: '+JSON.stringify({height,canPointAtCenter,centerElement}));
}
async function assertLongLabelsFit() {
  const clipped = await evaluate(`(() => {
    const labels = {
      '.hero-shortcuts button:last-child': '熊猫酒仙<SSR>',
      '.unit-info h2': '大地风暴烈火<SSR>',
      '.unit-info p': '等级 100 · 经验 123456789 · 技能点 12345 · 射程 750 · 魔法 100000000000000/100000000000000',
      '.twelve-slots button:first-child': '召唤风暴、烈火和大地之灵',
      '.touch-actions p': '等待工人完成当前建造，再选择接收装备的友方单位，或取消操作。',
      '#feedback': '此处不可放置 · 避开道路、障碍及已有塔，并留出完整底座空间。金币、木材或人口不足时，请换一座塔或补足资源。'
    };
    return Object.entries(labels).filter(([selector, text]) => {
      const node = document.querySelector(selector);
      const actions = node.closest('.touch-actions');
      const wasHidden = actions?.hidden;
      if (actions) actions.hidden = false;
      const label = [...node.childNodes].find(child => child.nodeType === Node.TEXT_NODE);
      const original = label?.data;
      const sample = label ?? node.appendChild(document.createTextNode(''));
      sample.data = text;
      const range = document.createRange();
      range.selectNodeContents(sample);
      const box = node.getBoundingClientRect();
      const style = getComputedStyle(node);
      const cropped = [...range.getClientRects()].some(rect => rect.left < box.left - 1 || rect.right > box.right + 1 ||
        rect.top < box.top - 1 || (style.overflowY !== 'auto' && rect.bottom > box.bottom + 1));
      if (label) label.data = original;
      else sample.remove();
      if (actions) actions.hidden = wasHidden;
      return cropped;
    }).map(([selector]) => selector);
  })()`);
  assert.deepEqual(clipped, [], 'Long labels overflow their containers');
}
async function auditButtonLabels() {
  const issues = new Map();
  let checked = 0;
  let iconsChecked = 0;
  async function click(selector) {
    await evaluate(`document.querySelector(${JSON.stringify(selector)}).click()`);
  }
  async function scan(viewport, state) {
    const result = await evaluate(`(() => {
      const overflow = [];
      let count = 0;
      let icons = 0;
      for (const button of document.querySelectorAll('button, [role="button"], summary')) {
        if (!button.checkVisibility()) continue;
        const bounds = button.getBoundingClientRect();
        if (bounds.width === 0 || bounds.height === 0) continue;
        if (button.dataset.commandIcon) {
          icons++;
          const graphic = getComputedStyle(button, '::before');
          const iconOnly = button.classList.contains('command-icon-only');
          const original = button.classList.contains('original-command');
          const art = button.closest('.twelve-slots') ? getComputedStyle(button) : graphic;
          const missing = original ? !art.backgroundImage.includes('url(') :
            graphic.maskImage === 'none' || parseFloat(graphic.width) <= 0;
          if (missing ||
            iconOnly && (!button.getAttribute('aria-label') || getComputedStyle(button).fontSize !== '0px')) {
            overflow.push({label: button.textContent.trim(), container: 'invalid icon button', width: Math.round(bounds.width)});
          }
        }
        const walker = document.createTreeWalker(button, NodeFilter.SHOW_TEXT);
        const range = document.createRange();
        let text;
        let hasLabel = false;
        let clipped = false;
        while ((text = walker.nextNode())) {
          if (!text.data.trim() || !text.parentElement.checkVisibility() ||
            getComputedStyle(text.parentElement).fontSize === '0px') continue;
          range.selectNodeContents(text);
          const lines = [...range.getClientRects()];
          hasLabel ||= lines.length > 0;
          clipped ||= lines.some(line =>
            line.left < bounds.left - 1 || line.right > bounds.right + 1 ||
            line.top < bounds.top - 1 || line.bottom > bounds.bottom + 1);
        }
        if (!hasLabel) continue;
        count++;
        const scrollRow = button.closest('.touch-actions div, .hero-shortcuts, .selection-strip');
        if (clipped || scrollRow && bounds.width > scrollRow.clientWidth + 1) {
          overflow.push({label: button.getAttribute('aria-label') ?? button.innerText.trim(),
            container: button.parentElement.id || button.parentElement.className || button.parentElement.tagName,
            width: Math.round(bounds.width)});
        }
      }
      return {count, icons, overflow};
    })()`);
    checked += result.count;
    iconsChecked += result.icons;
    for (const item of result.overflow) {
      const {label, container} = item;
      const key = `${container} / ${label}`;
      const issue = issues.get(key) ?? {label, container, states: []};
      issue.states.push(`${viewport} ${state} (${item.width}px)`);
      issues.set(key, issue);
    }
  }
  for (const [width, height, touch] of [[320, 568, true], [360, 640, true], [390, 844, true], [430, 932, true],
    [280, 653, true], [480, 320, true], [568, 320, true], [844, 390, true], [901, 768, false], [1024, 768, false], [1440, 900, false]]) {
    await cmd('Emulation.setDeviceMetricsOverride', {width, height, deviceScaleFactor: 1, mobile: touch});
    await cmd('Emulation.setTouchEmulationEnabled', {enabled: touch});
    await until('innerWidth === ' + width);
    const viewport = `${width}×${height}`;
    await click('.hero-shortcuts button:first-child');
    await until('document.querySelector(".unit-info h2").textContent === "工人"');
    await scan(viewport, 'worker');
    if (touch) {
      await click('.touch-tools button:nth-child(2)');
      await scan(viewport, 'worker inventory');
      await click('.touch-tools button:nth-child(2)');
    }
    await click('.hero-shortcuts button:nth-child(2)');
    await until('document.querySelector("[data-skill=A068]") !== null');
    await scan(viewport, 'hero');
    await click('.hero-shortcuts button:nth-child(3)');
    await until('document.querySelector(".unit-info h2").textContent.includes("食人魔魔法师")');
    await until('getComputedStyle(document.querySelector("[data-skill=A060]")).backgroundImage.includes("DuoChongShiFa.png")');
    await scan(viewport, 'long hero name');
    if (width === 280) await capture('long-hero-280.png');
    await click('.twelve-slots button:nth-child(4)');
    await until('getComputedStyle(document.querySelector("[data-skill=A060]")).backgroundImage.includes("XueXiDCSF.png")');
    await scan(viewport, 'original learning icon');
    if (width === 1440) await capture('original-learning-icons.png');
    await click('.twelve-slots button:nth-child(4)');
    await click('.hero-shortcuts button:nth-child(2)');
    await until('document.querySelector("[data-skill=A068]") !== null');
    await click('.twelve-slots button:nth-child(4)');
    await until('document.querySelector(".twelve-slots").textContent.includes("返回")');
    await scan(viewport, 'skill learning');
    await click('.twelve-slots button:nth-child(4)');
    if (touch) {
      await click('.touch-tools button:nth-child(2)');
      await scan(viewport, 'hero inventory');
      await click('#touch-more');
      await click('.six-slots button:nth-child(3)');
      await scan(viewport, 'item transfer');
      if (width === 480) await capture('item-transfer-480.png');
      await click('.six-slots button:nth-child(2)');
      assert.equal(await evaluate('document.querySelectorAll(".touch-actions div button").length'), 2);
      await scan(viewport, 'active item alternatives');
      await click('.touch-actions > button');
      await click('.touch-tools button:nth-child(2)');
    }
    for (const [index, name] of ['商店', '合成', '图鉴', '对局'].entries()) {
      if (index === 0) await openShopCatalog();
      else await click(`.command-tools button:nth-child(${index + 1})`);
      await evaluate('document.querySelectorAll(".command-content details").forEach(detail => { detail.open = true; })');
      await scan(viewport, name);
    }
    if (await evaluate('!document.querySelector("#choices").closest("section").hidden')) {
      await scan(viewport, 'opening hero choices');
    }
    await click('#builds button:first-child');
    await until('!document.querySelector("#cancel-placement").hidden');
    await scan(viewport, 'tower placement');
    await click('#cancel-placement');
  }
  assert.deepEqual(errors, []);
  assert.ok(iconsChecked > 0, 'Icon controls must appear in the audit');
  console.log(`Checked ${checked} labels and ${iconsChecked} icons across 11 viewports`);
  assert.deepEqual([...issues.values()], [], 'Button labels are clipped or exceed their available width');
}
async function project(x,z,y=0) {
  return evaluate(`(() => {
    const field = document.querySelector('#field');
    const m = field.dataset.cameraProjection.split(',').map(Number);
    const rect = field.getBoundingClientRect();
    const x = ${x}/100, y = ${y}, z = ${z}/100;
    const w = m[3]*x+m[7]*y+m[11]*z+m[15];
    return {x:rect.left+(1+(m[0]*x+m[4]*y+m[8]*z+m[12])/w)*rect.width/2,
      y:rect.top+(1-(m[1]*x+m[5]*y+m[9]*z+m[13])/w)*rect.height/2};
  })()`);
}
async function groundPosition(id) {
  // The nameplate is hidden until hover. Aim at the rendered item itself.
  await until('document.querySelector("#field").dataset.groundItemModels.split(",").includes("' + id + '")');
  const point = await evaluate(`(async () => {
    const { ${saveFactory}: buildStore } = await import('/src/game/m2/save.ts');
    const {run} = await buildStore(()=>true,()=>true).read();
    return run.inventory.find(item => item.id === ${id}).point;
  })()`);
  return project(point.x, point.y, 0.18);
}
async function dialogAction(label) {
  return evaluate(`(() => {
    const buttons = [...document.querySelectorAll('.mobile-item-dialog button')];
    const button = buttons.find(node => node.textContent === ${JSON.stringify(label)});
    button.scrollIntoView({block:'nearest'});
    const rect = button.getBoundingClientRect();
    return {x:rect.x + rect.width / 2, y:rect.y + rect.height / 2};
  })()`);
}
async function checkSword() {
  const press = async (selector, button = 'left') => {
    const point = typeof selector === 'object' ? selector : await evaluate(`(() => {
      const rect = document.querySelector(${JSON.stringify(selector)}).getBoundingClientRect();
      return {x: rect.left + rect.width / 2, y: rect.top + rect.height / 2};
    })()`);
    if (mobile) {
      await cmd('Input.dispatchTouchEvent', {type:'touchStart', touchPoints:[{...point,id:1}]});
      await cmd('Input.dispatchTouchEvent', {type:'touchEnd', touchPoints:[]});
    } else {
      await cmd('Input.dispatchMouseEvent', {type:'mousePressed', ...point, button, clickCount:1});
      await cmd('Input.dispatchMouseEvent', {type:'mouseReleased', ...point, button, clickCount:1});
    }
  };
  const click = selector => evaluate(`document.querySelector(${JSON.stringify(selector)}).click()`);
  const checkpoint = expression => until(`(async () => {
    const { ${saveFactory}: buildStore } = await import('/src/game/m2/save.ts');
    const {run} = await buildStore(()=>true,()=>true).read();
    const sword = run.inventory.find(item => item.id === 910);
    return ${expression};
  })()`);
  const swordSlot = '.six-slots button[data-item-id="i131"]';
  async function takeSword() {
    if (mobile && !await evaluate('document.querySelector(".command-dock").classList.contains("show-inventory")')) {
      await press('.touch-tools button:nth-child(2)');
    }
    await until(`document.querySelector(${JSON.stringify(swordSlot)})?.checkVisibility()`);
    await press(swordSlot, 'right');
    if (mobile) {
      await until('document.querySelector(".mobile-item-dialog").open');
      return;
    }
    await until('document.querySelector(".touch-actions p").textContent.startsWith("选择能量圈吸魂")');
  }
  await click('#reset-view');
  await click('.hero-shortcuts button:first-child');
  await until('document.querySelector(".unit-info h2").textContent === "工人"');
  await takeSword();
  if (mobile) {
    await press('.mobile-item-dialog .item-dialog-actions button:first-of-type');
    await until(`document.querySelector('[data-receiver-id="900"]')?.disabled`);
    assert.match(await evaluate(`document.querySelector('[data-receiver-id="900"]').textContent`), /不符合装备条件/);
    await capture('item-ineligible.png');
    await cmd('Input.dispatchTouchEvent', {type:'touchStart', touchPoints:[{id:1,x:4,y:140}]});
    await cmd('Input.dispatchTouchEvent', {type:'touchEnd', touchPoints:[]});
    await until('!document.querySelector(".mobile-item-dialog").open');
    await checkpoint('sword?.slot === 4 && sword.towerId === undefined');
    await takeSword();
    await press('.mobile-item-dialog .item-dialog-actions button:first-of-type');
    await press(await dialogAction('返回物品'));
    await press(await dialogAction('放到脚下'));
  } else await press('.hero-shortcuts button:nth-child(2)');
  await until('document.querySelector("#feedback").textContent.includes("排队")');
  await press('#pause');
  await checkpoint('sword?.slot === null');
  await until(`document.querySelector('[data-ground-id="910"]')?.textContent.includes('破损的妖刀村正')`);
  await capture('sword-drop.png');
  await press(await groundPosition(910), mobile ? 'left' : 'right');
  await checkpoint('sword?.slot !== null && sword.towerId === undefined');
  await press('#pause');
  await until('document.querySelector("#pause").textContent === "继续"');
  await takeSword();
  if (mobile) {
    await press('.mobile-item-dialog .item-dialog-actions button:first-of-type');
    await press('[data-receiver-id="0"]');
  } else await press('[data-ground-id="0"]');
  await until('document.querySelector("#feedback").textContent.includes("排队")');
  await press('#pause');
  await checkpoint('sword?.towerId === 0');
  await press('[data-ground-id="0"]');
  await until('document.querySelector(".unit-info h2").textContent === "能量圈"');
  await click('#speed');
  await checkpoint('sword.charges > 0');
  await until('document.querySelector(".unit-info p").textContent.match(/妖刀吸魂 [1-9][0-9]* /)');
  await capture('sword-energy-circle.png');
  await press('#pause');
  await until('document.querySelector("#pause").textContent === "继续"');
}

async function advanceWhilePressed() {
  const wave = await evaluate('document.querySelector("#wave").textContent');
  await evaluate('document.querySelector("#pause").click()');
  await until('document.querySelector("#wave").textContent !== ' + JSON.stringify(wave));
  await evaluate('document.querySelector("#pause").click()');
  await until('document.querySelector("#pause").textContent === "继续"');
}

async function checkMobile() {
  const q = selector => 'document.querySelector(' + JSON.stringify(selector) + ')';
  async function touch(type, point) {
    await cmd('Input.dispatchTouchEvent', {type, touchPoints: point ? [{...point, id:1}] : []});
  }
  async function center(selector) {
    await evaluate(`(() => {
      const node = document.querySelector(${JSON.stringify(selector)});
      if (node?.closest('.extra-touch-tools')?.hidden) document.querySelector('#touch-tools-menu').click();
      if (node?.closest('.command-tools') && !node.getBoundingClientRect().width) document.querySelector('#mobile-menu').click();
    })()`);
    return evaluate(`(() => {
      const node = ${q(selector)};
      node.scrollIntoView({block:'nearest', inline:'nearest'});
      const rect = node.getBoundingClientRect(), x = rect.x + rect.width/2, y = rect.y + rect.height/2;
      if (!node.contains(document.elementFromPoint(x, y))) throw new Error(JSON.stringify({selector:${JSON.stringify(selector)},x,y,cover:document.elementFromPoint(x,y)?.outerHTML.slice(0,180),content:document.querySelector('.command-content').getBoundingClientRect(),scroll:document.querySelector('.command-content').scrollTop}));
      return {x, y};
    })()`);
  }
  async function tap(target) {
    await touch('touchStart', typeof target === 'string' ? await center(target) : target);
    await touch('touchEnd');
  }

  async function doubleTap(selector) {
    const point = await center(selector);
    await tap(point);
    await tap(point);
  }
  async function hold(selector) {
    await touch('touchStart', await center(selector));
    await new Promise(resolve => setTimeout(resolve, 600));
    await touch('touchEnd');
    assert.equal(await evaluate(q('.mobile-item-dialog')+'.open'), false);
  }
  const paused = q('#pause')+'.textContent === "继续"';
  const feedback = q('#feedback')+'.textContent';
  async function checkpoint(expression) {
    await until(`(async () => {
      const { ${saveFactory}: createSaveStore }=await import('/src/game/m2/save.ts');
      const {run}=await createSaveStore(()=>true,()=>true).read();
      return ${expression};
    })()`);
  }
  assert.equal(await evaluate(q('#pause') + '.dataset.commandIcon'), 'play');
  assert.equal(await evaluate(q('#pause') + '.getAttribute("aria-label")'), '继续');
  await capture('battle.png');
  await touch('touchStart', await center('[data-command="塔卡"]'));
  await advanceWhilePressed();
  await touch('touchEnd');
  await until(q('[data-command="返回"]') + ' !== null');
  await tap('[data-command="返回"]');
  await until(q('[data-command="建造"]') + ' !== null');
  await tap('#touch-help');
  await tap('.twelve-slots button:first-child');
  await until(q('.mobile-item-dialog')+'.open');
  assert.match(await evaluate(q('.mobile-item-dialog')+'.textContent'), /工人到达后施工/);
  assert.equal(await evaluate(q('.twelve-slots')+'.textContent.includes("返回")'), false);
  await capture('help-build.png');
  await tap('.mobile-item-dialog button:last-child');
  await tap('#touch-help');
  await tap('.hero-shortcuts button:nth-child(2)');
  await until(q('[data-skill=A069]')+' !== null');
  assert.equal(await evaluate(q('[data-command="升级"]')+'.disabled'), true);
  await tap('#touch-help');
  await until('!'+q('[data-skill=A069]')+'.disabled');
  const beforeInspect = await evaluate(feedback);
  await evaluate(q('[data-skill=A068]')+'.dispatchEvent(new MouseEvent("contextmenu", {bubbles:true,cancelable:true}))');
  assert.equal(await evaluate(feedback), beforeInspect);
  await tap('[data-skill=A069]');
  await until(q('.mobile-item-dialog')+'.open');
  assert.match(await evaluate(q('.mobile-item-dialog')+'.textContent'), /未学习/);
  assert.doesNotMatch(await evaluate(q('.mobile-item-dialog')+'.textContent'), /快捷键|右键/);
  assert.equal(await evaluate('document.querySelectorAll(".mobile-item-dialog button").length'), 1);
  await capture('help-skill.png');
  await tap('.mobile-item-dialog button:last-child');
  await tap('[data-command="升级"]');
  assert.match(await evaluate(q('.mobile-item-dialog')+'.textContent'), /消耗对应资源升级/);
  await tap('.mobile-item-dialog button:last-child');
  await tap('.touch-tools button:nth-child(2)');
  await tap('.six-slots button:nth-child(2)');
  assert.match(await evaluate(q('.mobile-item-dialog')+'.textContent'), /合成材料/);
  await capture('help-item.png');
  await tap('.mobile-item-dialog button:last-child');
  await tap('#touch-help');
  await until(q('[data-command="升级"]')+'.disabled');
  await tap('.hero-shortcuts button:first-child');
  await tap('.touch-tools button:nth-child(2)');
  await tap('.twelve-slots button:first-child');
  await until(q('.mobile-item-dialog')+'.open');
  assert.match(await evaluate(q('.mobile-item-dialog')+'.textContent'), /工人到达后施工/);
  await tap('.mobile-item-dialog button:last-child');
  await doubleTap('.twelve-slots button:first-child');
  await until(q('.twelve-slots')+'.textContent.includes("返回")');
  assert.equal(await evaluate(q('.command-backdrop')+'.hidden'), true);
  await capture('worker-builds.png');
  await doubleTap('.twelve-slots button:first-child');
  await until(q('.command-backdrop')+'.hidden && '+q('#cancel-placement')+'.hidden === false');
  const focus=q('#field')+'.dataset.cameraFocus';
  const before = await evaluate(focus);
  await touch('touchStart',{x:190,y:245});
  await touch('touchMove',{x:239,y:252});
  await new Promise(resolve => setTimeout(resolve, 500));
  await touch('touchEnd');
  await assertClearBattlefield();
  await until(focus+' !== '+JSON.stringify(before));
  assert.doesNotMatch(await evaluate(feedback), /排队/);
  assert.equal(await evaluate(q('.selection-box')+'.hidden'), true);
  const field = await evaluate(q('#field')+'.getBoundingClientRect().toJSON()');
  const y = field.top + field.height / 2, x = field.left + field.width / 2;
  await cmd('Input.dispatchTouchEvent', {type:'touchStart', touchPoints:[{id:1,x:x-25,y},{id:2,x:x+25,y}]});
  await cmd('Input.dispatchTouchEvent', {type:'touchMove', touchPoints:[{id:1,x:x-55,y:y-20},{id:2,x:x+55,y:y+20}]});
  await cmd('Input.dispatchTouchEvent', {type:'touchEnd', touchPoints:[]});
  await until(q('#field')+'.dataset.cameraYaw === "180" && Number('+q('#field')+'.dataset.cameraZoom) > 1.45');
  assert.doesNotMatch(await evaluate(feedback), /排队/);
  await tap('.mobile-camera-menu');
  await tap('#reset-view');
  await tap('.mobile-camera-menu');
  await tap(await project(-192, -128));
  await until(feedback+'.includes("排队")');
  await tap('#pause');
  await until(q('#pause') + '.dataset.commandIcon === "pause" && ' + q('#pause') + '.getAttribute("aria-label") === "暂停"');
  await until(q('#cancel-placement')+'.hidden');
  await checkpoint('run.structures.length === 2');
  await tap('#pause');
  await until(paused);
  await tap(await groundPosition(903));
  await until(feedback+'.includes("排队")');
  await tap('#pause');
  await checkpoint('run.inventory.some(item => item.id === 903 && item.slot !== null)');
  await tap('#pause');
  await until(paused);
  await tap('.hero-shortcuts button:nth-child(2)');
  await until(q('.unit-info h2')+'.textContent.includes("小小")');
  await hold('[data-skill=A068]');
  await until(feedback+'.includes("排队")');
  await tap('#pause');
  await until('!'+q('[data-skill=A068]')+'.classList.contains("auto")');
  await tap('#pause');
  await until(paused);
  await doubleTap('[data-skill=A068]');
  await until(feedback+'.includes("排队")');
  await doubleTap('.twelve-slots [data-command=攻击]');
  await until(q('.touch-actions p')+'.textContent.includes("攻击")');
  await assertClearBattlefield();
  await capture('aiming.png');
  await tap(await project(-192,-128));
  await until(feedback+'.includes("请选择敌方目标")');
  await hold('#field');
  await until(q('.touch-actions')+'.hidden');
  await tap('#touch-more');
  await tap('.touch-tools button:nth-child(2)');
  await assertClearBattlefield();
  await tap('.six-slots button:nth-child(2)');
  await until(q('.mobile-item-dialog')+'.open');
  await capture('item-detail.png');
  await tap('.mobile-item-dialog .item-dialog-actions button:nth-child(2)');
  await tap('#pause');
  await checkpoint('run.structures.find(tower => tower.id === 900).autoModes.i193 === false');
  await tap('#pause');
  await until(paused);
  await tap('.six-slots button:nth-child(2)');
  const necromancyBeforeUse = await evaluate(`(async () => {
    const { ${saveFactory}: createSaveStore } = await import('/src/game/m2/save.ts');
    return (await createSaveStore(()=>true,()=>true).read()).run.structures.find(tower => tower.id === 900).necromancyReadyUs ?? 0;
  })()`);
  await until(q('.mobile-item-dialog')+'.open');
  await tap('.mobile-item-dialog .item-dialog-actions button:first-child');
  await tap('#pause');
  await checkpoint(`run.structures.find(tower => tower.id === 900).necromancyReadyUs > ${necromancyBeforeUse}`);
  await tap('#pause');
  await until(paused);
  await tap('.six-slots button:nth-child(3)');
  await until(q('.mobile-item-dialog')+'.open');
  await tap('.mobile-item-dialog .item-dialog-actions button:first-child');
  await until(q('.touch-actions p')+'.textContent.includes("选择目标")');
  await capture('item-target.png');
  await tap('.touch-actions > button');
  await until(q('.touch-actions')+'.hidden');
  await tap('.six-slots button:nth-child(2)');
  await until(q('.mobile-item-dialog')+'.open');
  await tap(await dialogAction('交给…'));
  await until(q('[data-receiver-id="-1"]')+' !== null');
  await capture('item-recipients.png');
  await tap('[data-receiver-id="-1"]');
  await until(feedback+'.includes("排队")');
  await tap('.command-tools button:first-child');
  await until(q('[data-command=商品图鉴]')+' !== null');
  await tap('[data-command=商品图鉴]');
  await tap('.live-shop input');
  await cmd('Input.insertText',{text:'不存在的商品'});
  await until(q('.live-goods')+'.textContent === "没有匹配的商品" && '+q('.goods-detail')+'.hidden');
  await evaluate(q('.live-shop input')+'.select()');
  await cmd('Input.insertText',{text:'艺人面罩'});
  await until('document.querySelectorAll(".live-goods article").length===1');
  await tap('.live-goods article');
  await capture('shop.png');
  await tap('.goods-detail button');
  await until(feedback+'.includes("排队")');
  assert.equal(await evaluate(q('.command-window > #feedback')+'?.checkVisibility()'),true);
  await tap('.command-window>nav button:last-child');
  await tap('#pause');
  await checkpoint('run.inventory.some(item => item.id >= 1000 && item.itemId === "i101")');
  await checkpoint('run.structures.find(tower => tower.id === 900)?.treeGrab?.readyUs > 0');
  await checkpoint('run.inventory.some(item => item.id === 902 && item.towerId === undefined)');
  await tap('#pause');
  await until(paused);
  await checkpoint('run.clock.paused && run.structures.find(tower => tower.id === 900)?.autoModes?.A068 === false');
  await evaluate(q('#field')+'.dataset.ready = "reloading"');
  await cmd('Page.reload');
  await until(q('#field')+'.dataset.ready === "true" && '+paused);
  await tap('.hero-shortcuts button:nth-child(2)');
  await until(q('[data-skill=A068]')+' && !'+q('[data-skill=A068]')+'.classList.contains("auto")');
  await capture('hero.png');
  await tap('.touch-tools button:nth-child(2)');
  await hold('.six-slots [data-item-id=i101]');
  await until('!'+q('.touch-actions')+'.hidden');
  await tap('.touch-actions > button');
  await tap('.six-slots [data-item-id=i101]');
  await until(q('.mobile-item-dialog')+'.open');
  assert.match(await evaluate(q('[data-sell-item]')+'.textContent'), /312 金/);
  await tap('[data-sell-item]');
  await tap('#pause');
  await checkpoint('!run.inventory.some(item => item.itemId === "i101")');
  await tap('#pause');
  await until(paused);
  await tap('.touch-tools button:nth-child(2)');
  // While aiming, shop signs must let taps reach the field even on small screens.
  await doubleTap('.twelve-slots [data-command=攻击]');
  await until(q('.touch-actions p')+'.textContent.includes("攻击")');
  for (const [width,height] of [[320,568],[430,932],[844,390]]) {
    await cmd('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:true});
    await until('innerWidth === '+width);
    await evaluate('new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)))');
    assert.equal(await evaluate('document.documentElement.scrollWidth <= innerWidth'),true);
    await assertClearBattlefield();
    await assertLongLabelsFit();
    await center('.twelve-slots button:first-child');
    await center('.mobile-camera-menu');
    await tap('#mobile-menu');
    if (width === 320 || width === 844) await capture('battle-'+width+'.png');
  }
  await cmd('Emulation.setDeviceMetricsOverride',{width:390,height:844,deviceScaleFactor:1,mobile:true});
  await until('innerWidth === 390');
  await tap('.touch-actions > button');
  await checkSword();
  const workerBeforeMove = await evaluate(`(async () => {
    const { ${saveFactory}: createSaveStore } = await import('/src/game/m2/save.ts');
    return (await createSaveStore(()=>true,()=>true).read()).run.worker;
  })()`);
  await tap('.hero-shortcuts button:first-child');
  // The old destination now hits the weapon shop sign. Tap open ground.
  await tap(await project(-720, -650));
  await until(feedback+'.includes("排队")');
  await tap('#pause');
  await checkpoint(`Math.hypot(run.worker.x - ${workerBeforeMove.x}, run.worker.y - ${workerBeforeMove.y}) > 32`);
  await tap('#pause');
  await until(paused);
  await checkpoint('run.clock.paused');
  // Fill every worker slot to verify the receiver list uses actual shared capacity.
  await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
  await until('document.readyState === "complete"');
  await evaluate(`(async () => {
    const { ${saveFactory}: createSaveStore } = await import('/src/game/m2/save.ts');
    await createSaveStore(()=>true,()=>true).withWriter(async writer => {
      const saved = writer.checkpoint, run = saved.run;
      for (let slot = 0; slot < 6; slot++) {
        if (run.cards.some(card => card.slot === slot) || run.books?.some(book => book.slot === slot) ||
            run.inventory.some(item => item.towerId === undefined && item.slot === slot)) continue;
        run.inventory.push({id:run.nextId++,itemId:'i101',slot,charges:0,point:{...run.worker}});
      }
      await writer.commit(saved, saved.profile, run);
    });
  })()`);
  await cmd('Page.navigate',{url:base+'/m2.html'});
  await until(q('#field')+'.dataset.ready === "true" && '+paused);
  await tap('.hero-shortcuts button:nth-child(2)');
  await tap('.touch-tools button:nth-child(2)');
  await tap('.six-slots button:first-child');
  await until(q('.mobile-item-dialog')+'.open');
  await tap('.mobile-item-dialog .item-dialog-actions button:first-of-type');
  assert.equal(await evaluate(q('[data-receiver-id="-1"]')+'.disabled'),true);
  assert.match(await evaluate(q('[data-receiver-id="-1"]')+'.textContent'), /背包已满/);
  await capture('item-full.png');
  await tap('.mobile-item-dialog .item-dialog-actions button:last-child');
  await checkpoint('run.inventory.find(item => item.id === 901).towerId === 900');
  assert.deepEqual(errors,[]);
  console.log('PASSED: touch pan and rotation-free pinch during placement, worker panel, pickup, item transfer, sword absorption, casting, shop and save/reload');
}
try{
await cmd('Runtime.enable');await cmd('Page.enable');await cmd('Emulation.setFocusEmulationEnabled',{enabled:true});await cmd('Emulation.setDeviceMetricsOverride',mobile
  ? {width:390,height:844,deviceScaleFactor:1,mobile:true}
  : {width:1440,height:900,deviceScaleFactor:1,mobile:false});
if (mobile) await cmd('Emulation.setTouchEmulationEnabled',{enabled:true,maxTouchPoints:5});
await cmd('Page.navigate',{url:base+'/src/game/m2/save.ts'});
await until('location.pathname.endsWith("/save.ts") && document.readyState === "complete"');
await evaluate(`(async()=>{
 const {newMatch,creditTime,drain}=await import('/src/game/m2/match.ts');
 const {newHero}=await import('/src/game/m2/hero.ts');
 const { ${saveFactory}: createSaveStore }=await import('/src/game/m2/save.ts');
 const state=newMatch('ui-acceptance',42);state.gold=20000;state.lumber=1000;
 const hero=newHero('H021');hero.level=18;hero.points=4;hero.ranks={A067:3,A068:3,A069:2};
 state.structures=[{id:900,templateId:'H021',x:288,y:128,radius:72,population:20,qualification:null,pending:null,hero}];
 state.population=20;state.inventory=[{id:901,itemId:'i109',slot:0,charges:0,point:state.worker,towerId:900},{id:902,itemId:'i193',slot:1,charges:0,point:state.worker,towerId:900}];state.nextId=1000;
 creditTime(state,40000);while(drain(state,10000)==='pending'){}state.clock.paused=true;
 if (${buttonAudit}) {
   const { challengeGoods } = await import('/src/game/m2/shops.ts');
   const ogre = newHero('H018');
   ogre.level = 18;
   ogre.points = 4;
   state.structures.push({id:906,templateId:'H018',x:288,y:-128,radius:72,population:20,qualification:null,pending:null,hero:ogre});
   state.population += 20;
   state.inventory.push({id:904,itemId:'i303',slot:2,charges:0,point:state.worker,towerId:900});
   state.inventory.push({id:905,itemId:'i271',slot:0,charges:0,point:state.worker});
   state.openingChoicesUnlocked=true;
   state.overdraftOpen=true;
   state.mysteryShopOpen=true;
   state.challengeShopOpen=true;
   state.qualificationShopOpen=true;
   state.mysteryStock={i303:4,i311:3};
   state.challengeStock=Object.fromEntries(challengeGoods.map(id=>[id,1]));
 }
 if (${mobile}) {
   delete state.structures[0].treeGrab;
   state.structures[0].hero.ranks.A069 = 0;
   state.inventory.push({id:904,itemId:'i276',slot:2,charges:0,point:state.worker,towerId:900});
   state.inventory.push({id:903,itemId:'i102',slot:null,charges:0,point:{x:-192,y:128}});
 }
 if (!${buttonAudit}) state.inventory.push({id:910,itemId:'i131',slot:4,charges:0,point:state.worker});
 const store=createSaveStore(()=>true,()=>true);await store.withWriter(async writer=>{await writer.commit(undefined,{score:0,claims:[]},state${initialMigration});});
 return true;
})()`);
await cmd('Page.navigate',{url:base+'/m2.html'});
await until('document.querySelector("#field")?.dataset.ready === "true" && document.querySelector(".hero-shortcuts")?.children.length==='+ (buttonAudit ? 3 : 2) + ' && !document.querySelector("#pause").disabled && document.querySelector("#pause").textContent === "继续"');
assert.deepEqual(await evaluate(`(() => {
  const {terrainGrid, terrainDoodads, assetError} = document.querySelector('#field').dataset;
  return [terrainGrid, terrainDoodads, assetError ?? null];
})()`), ['88x86', '29+29', null]);
if (buttonAudit) {
  if (await evaluate('!document.querySelector(".command-backdrop").hidden')) {
    await evaluate('document.querySelector(".command-window>nav button:last-child").click()');
  }
  await auditButtonLabels();
} else if (mobile) {
  await capture('initial.png');
  await assertClearBattlefield();
  await checkMobile();
} else {
await assertClearBattlefield();
await assertLongLabelsFit();
await evaluate('document.querySelectorAll(".hero-shortcuts button")[1].click()');
await until('document.querySelector(".unit-info h2").textContent.includes("小小")');
await until('document.querySelector("#field").dataset.attackRange === "750"');
const toggleTarget = await evaluate(`(() => {
  const button = document.querySelector('[data-skill="A068"]');
  const rect = button.getBoundingClientRect();
  return {x:rect.x + rect.width / 2,y:rect.y + rect.height / 2,enabled:!button.disabled,automatic:button.classList.contains("auto")};
})()`);
assert.ok(toggleTarget.enabled && toggleTarget.automatic);
// Prove the right-click reaches the live button while paused before testing drain.
const {x, y} = toggleTarget;
await cmd('Input.dispatchMouseEvent',{type:'mousePressed',x,y,button:'right',buttons:2,clickCount:1});
await cmd('Input.dispatchMouseEvent',{type:'mouseReleased',x,y,button:'right',clickCount:1});
await until('document.querySelector("#feedback").textContent === "指令已排队，继续后执行。"');
assert.equal(await evaluate('document.querySelector("[data-skill=A068]").classList.contains("auto")'),true);
await evaluate('document.querySelector("#pause").click()');
await until('document.querySelector("#pause").textContent === "暂停" && document.querySelector("#feedback").textContent === "操作已执行。" && !document.querySelector("[data-skill=A068]").classList.contains("auto")');
await evaluate('document.querySelector("#pause").click()');
await until('document.querySelector("#pause").textContent === "继续" && !document.querySelector("[data-skill=A068]").classList.contains("auto")');
await evaluate('document.querySelector(".twelve-slots [data-command=学习技能]").click()');
await until('document.querySelector(".twelve-slots").textContent.includes("返回")');
await evaluate('document.querySelector("[data-skill=A067]").click()');await evaluate('document.querySelector("#pause").click()');await until('document.querySelector("[data-skill=A067]").textContent.includes("4")');await evaluate('document.querySelector("#pause").click()');
await openShopCatalog();
assert.equal(await evaluate('document.querySelector(".command-backdrop").hidden'),false);
await evaluate('document.querySelector(".live-shop input").value="欢欣之刃";document.querySelector(".live-shop input").dispatchEvent(new Event("input"));document.querySelector(".live-goods article").click()');
const expectedItemIcons = await evaluate(`(async()=>{
  const {items}=await import('/src/game/m2/content.ts');const {originalIconUrl}=await import('/src/m2-icons.ts');
  return Object.fromEntries(['欢欣之刃','狂战斧'].map(name=>[name,originalIconUrl([...items.values()].find(item=>item.name===name).id)]));
})()`);
assert.deepEqual(await evaluate(`Promise.all([...document.querySelectorAll('.live-goods .goods-art, .goods-detail .goods-art')].map(async element => {
  const icon = new Image();
  icon.src = element.style.getPropertyValue('--original-icon').slice(5, -2);
  await icon.decode();
  return [icon.src === ${JSON.stringify(expectedItemIcons['欢欣之刃'])}, icon.naturalWidth];
}))`), [[true, 64], [true, 64]]);
const paused=await evaluate('document.querySelector("#pause").textContent');await evaluate('document.querySelector("#pause").click()');await until('document.querySelector("#pause").textContent !== '+JSON.stringify(paused));await evaluate('document.querySelector("#pause").click()');
await evaluate('document.querySelector(".live-shop input").value="艺人面罩";document.querySelector(".live-shop input").dispatchEvent(new Event("input"))');
assert.equal(await evaluate('document.querySelectorAll(".live-goods article").length'),1);
assert.equal(await evaluate('document.querySelector(".live-goods .goods-art").textContent'), '艺人');
await evaluate('document.querySelector(".live-shop input").value="欢欣之刃";document.querySelector(".live-shop input").dispatchEvent(new Event("input"))');
await evaluate(`(() => {
  const select = document.querySelector('#owned-choice-stock select');
  select.scrollIntoView({block:'center'});
  select.selectedIndex = 1;
  select.dataset.beforePurchase = 'true';
  select.focus();
})()`);
assert.equal(await evaluate('document.activeElement.dataset.beforePurchase'), 'true');
await evaluate('document.querySelector(".live-goods article").click();document.querySelector(".goods-detail button").click()');await evaluate('document.querySelector("#pause").click()');await until(`(async () => {
  const { ${saveFactory}: createSaveStore } = await import('/src/game/m2/save.ts');
  const {items} = await import('/src/game/m2/content.ts');
  const {run} = await createSaveStore(()=>true,()=>true).read();
  return run.inventory.some(item => items.get(item.itemId)?.name === '欢欣之刃');
})()`);await evaluate('document.querySelector("#pause").click()');
assert.equal(await evaluate('document.querySelector("#owned-choice-stock select")?.dataset.beforePurchase'), 'true');
await evaluate('document.querySelector("#owned-choice-stock select").blur()');
await until('!document.querySelector("#owned-choice-stock select").dataset.beforePurchase');
assert.equal(await evaluate('document.querySelector("#owned-choice-stock select").selectedIndex'), 1);
const recipeCount = m3 ? await evaluate('import("/src/game/m2/content.ts").then(({recipes}) => recipes.size)') : 72;
await evaluate('document.querySelectorAll(".command-window>nav button")[1].click()');assert.equal(await evaluate('document.querySelectorAll(".recipe-entry").length'),recipeCount);
assert.ok(await evaluate(`[...document.querySelectorAll('.recipe-entry img')].some(image=>image.src===${JSON.stringify(expectedItemIcons['狂战斧'])})`));
await evaluate('document.querySelectorAll(".command-window>nav button")[2].click()');assert.ok(await evaluate('document.querySelectorAll(".live-codex article").length')>202);
assert.ok(await evaluate(`[...document.querySelectorAll('.live-codex img')].some(image=>image.src===${JSON.stringify(expectedItemIcons['欢欣之刃'])})`));
await evaluate('document.querySelectorAll(".command-window>nav button")[3].click();document.querySelector(".original-map-reference").open = true');
assert.deepEqual(await evaluate('Promise.all([...document.querySelectorAll(".original-map-images img")].map(async image => { await image.decode(); return image.naturalWidth; }))'), [256, 256]);
await key('Escape','Escape');assert.equal(await evaluate('document.querySelector(".command-backdrop").hidden'),true);
await evaluate('document.querySelectorAll(".hero-shortcuts button")[1].click()');
await until(`[...document.querySelectorAll('.six-slots .original-icon-tile')].some(slot =>
  slot.textContent.includes('欢欣之刃') && getComputedStyle(slot).backgroundImage.includes(${JSON.stringify(expectedItemIcons['欢欣之刃'])}))`);
await evaluate('document.querySelectorAll(".hero-shortcuts button")[1].click()');
await until('document.querySelector(".unit-info h2").textContent.includes("小小")');
const salePoint = await evaluate(`(() => {
  const slot = [...document.querySelectorAll('.six-slots button')].find(node => node.textContent.includes('欢欣之刃'));
  const rect = slot.getBoundingClientRect();
  return {x:rect.x + rect.width / 2, y:rect.y + rect.height / 2};
})()`);
await cmd('Input.dispatchMouseEvent',{type:'mousePressed',...salePoint,button:'right',buttons:2,modifiers:8,clickCount:1});
await cmd('Input.dispatchMouseEvent',{type:'mouseReleased',...salePoint,button:'right',modifiers:8,clickCount:1});
await evaluate('document.querySelector("#pause").click()');
await until('!document.querySelector(".six-slots").textContent.includes("欢欣之刃")');
await evaluate('document.querySelector("#pause").click()');
await until('document.querySelector("#pause").textContent === "继续"');
// Desktop command loop: submenus stay on the battlefield and cancel keeps selection.
await evaluate('document.querySelector(".hero-shortcuts button:first-child").click()');
await until('document.querySelector(".unit-info h2").textContent === "工人"');
const buildPoint = await evaluate(`(() => {
  const rect = document.querySelector('[data-command="建造"]').getBoundingClientRect();
  return {x:rect.x + rect.width / 2, y:rect.y + rect.height / 2};
})()`);
await cmd('Input.dispatchMouseEvent',{type:'mousePressed',...buildPoint,button:'left',buttons:1,clickCount:1});
await advanceWhilePressed();
await cmd('Input.dispatchMouseEvent',{type:'mouseReleased',...buildPoint,button:'left',clickCount:1});
await until('document.querySelector(".twelve-slots").textContent.includes("返回")');
assert.equal(await evaluate('document.querySelector(".command-backdrop").hidden'), true);
await evaluate('document.querySelector("#field").dispatchEvent(new MouseEvent("contextmenu",{bubbles:true,cancelable:true,clientX:500,clientY:250}))');
await until('document.querySelector(".twelve-slots [data-command=" + JSON.stringify("建造") + "]") !== null');
await key('c','KeyC');
await until('document.querySelector(".twelve-slots").textContent.includes("返回")');
await key('Escape','Escape');
await until('document.querySelector(".twelve-slots [data-command=" + JSON.stringify("建造") + "]") !== null');
await key('b','KeyB');
await until('document.querySelector(".twelve-slots [data-hotkey=q]") !== null');
await key('q','KeyQ');
await until('!document.querySelector("#cancel-placement").hidden');
await evaluate('document.querySelector("#field").dispatchEvent(new MouseEvent("contextmenu",{bubbles:true,cancelable:true,clientX:500,clientY:250}))');
await until('document.querySelector("#cancel-placement").hidden');
const focusBeforeEdge = await evaluate('document.querySelector("#field").dataset.cameraFocus');
const edge = await evaluate('(() => {const r=document.querySelector("#field").getBoundingClientRect();return {x:r.left+2,y:r.top+r.height/2};})()');
await cmd('Input.dispatchMouseEvent',{type:'mouseMoved',...edge});
await until('document.querySelector("#field").dataset.cameraFocus !== '+JSON.stringify(focusBeforeEdge));
await cmd('Input.dispatchMouseEvent',{type:'mouseMoved',x:500,y:250});
const pauseBeforeSpace = await evaluate('document.querySelector("#pause").textContent');
await key(' ','Space');
assert.equal(await evaluate('document.querySelector("#pause").textContent'), pauseBeforeSpace);
const zoomBeforeWheel = await evaluate('document.querySelector("#field").dataset.cameraZoom');
await evaluate('document.querySelector("#field").dispatchEvent(new WheelEvent("wheel",{deltaY:-100,cancelable:true}))');
await until('document.querySelector("#field").dataset.cameraZoom !== '+JSON.stringify(zoomBeforeWheel));
await evaluate('document.querySelector("#reset-view").click();document.querySelectorAll(".hero-shortcuts button")[1].click()');
await until('document.querySelector(".unit-info h2").textContent.includes("小小")');
await key('1','Digit1',2);await evaluate('document.querySelectorAll(".hero-shortcuts button")[0].click()');await key('1','Digit1');await until('document.querySelector(".unit-info h2").textContent.includes("小小")');
const markerBefore=await evaluate('parseFloat(document.querySelector(".unit-marker").style.left)');
await cmd('Input.dispatchMouseEvent',{type:'mousePressed',x:600,y:300,button:'middle',clickCount:1});await cmd('Input.dispatchMouseEvent',{type:'mouseMoved',x:680,y:300,button:'middle',buttons:4});await cmd('Input.dispatchMouseEvent',{type:'mouseReleased',x:680,y:300,button:'middle',clickCount:1});await until('Math.abs(parseFloat(document.querySelector(".unit-marker").style.left)-'+markerBefore+')>10');await evaluate('document.querySelector("#reset-view").click()');
await evaluate('document.querySelector("#orbit-view").click()');
await cmd('Input.dispatchMouseEvent',{type:'mousePressed',x:600,y:300,button:'left',buttons:1,clickCount:1});
await cmd('Input.dispatchMouseEvent',{type:'mouseMoved',x:680,y:180,button:'left',buttons:1});
await cmd('Input.dispatchMouseEvent',{type:'mouseReleased',x:680,y:180,button:'left',clickCount:1});
await until('Number(document.querySelector("#field").dataset.cameraPitch) < 30 && document.querySelector("#field").dataset.cameraYaw !== "180"');
assert.equal(await evaluate('document.querySelector("#field").dataset.attackRange'), '750');
await evaluate('document.querySelector("#reset-view").click()');
await evaluate('document.querySelector(".twelve-slots [data-command=攻击]").click()');await cmd('Input.dispatchMouseEvent',{type:'mousePressed',x:500,y:130,button:'left',clickCount:1});await cmd('Input.dispatchMouseEvent',{type:'mouseReleased',x:500,y:130,button:'left',clickCount:1});assert.match(await evaluate('document.querySelector("#feedback").textContent'),/请选择/);await key('Escape','Escape');
await capture('battle.png');
await evaluate('document.querySelector("#view-top").click()');
await until('document.querySelector("#field").dataset.cameraPitch === "90"');
await capture('terrain-overhead.png');
await evaluate('document.querySelector("#reset-view").click()');
await openShopCatalog();
await evaluate('document.querySelector(".live-shop input").value="";document.querySelector(".live-shop input").dispatchEvent(new Event("input"))');await capture('shop.png');await key('Escape','Escape');
await until(`(async () => {
  const { ${saveFactory}: createSaveStore }=await import('/src/game/m2/save.ts');
  const checkpoint=await createSaveStore(()=>true,()=>true).read();
  return checkpoint.run.structures.find(tower => tower.id === 900)?.autoModes?.A068 === false && checkpoint.run.clock.paused;
})()`);
await evaluate('document.querySelector("#field").dataset.ready="reloading"');await cmd('Page.reload');await until('document.querySelector("#field").dataset.ready === "true" && document.querySelector(".hero-shortcuts").children.length===2');await evaluate('document.querySelectorAll(".hero-shortcuts button")[1].click()');await until('document.querySelector("[data-skill=A068]") !== null');assert.equal(await evaluate('document.querySelector("[data-skill=A068]").classList.contains("auto")'),false);
assert.equal(await evaluate('document.documentElement.scrollWidth<=innerWidth'),true);
await checkSword();
assert.deepEqual(errors,[]);console.log(`PASSED: live hero selection, attack range, free camera, learning, shop, ${recipeCount} recipes, codex, sword drop/pickup/absorption and save/reload`);
}
}catch(error){await capture('failure.png');console.error(await evaluate('({feedback:document.querySelector("#feedback")?.textContent,save:document.querySelector("#save")?.textContent,pause:document.querySelector("#pause")?.textContent,skill:document.querySelector("[data-skill=A068]")?.outerHTML})'));throw error;}finally{await browser.stop(ws);await server?.close();}
