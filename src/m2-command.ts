import itemDescriptions from "./game/m2/item-descriptions.json" with { type: "json" };
import skillDescriptions from "./game/m2/skill-descriptions.json" with { type: "json" };
import originalHotkeys from "./game/m2/original-hotkeys.json" with { type: "json" };
import { eventBoxes } from "./game/m2/event-boxes.ts";
import { cardTemplates, items, ordinaryGoods, prayerBooks, qualificationChains, recipes, summonCards, towerLevels } from './game/m2/content.ts';
import { waves } from './game/m2/waves.ts';
import { effectiveAttributes, welfareGold } from './game/m2/combat.ts';
import { learnableSkills, learningLevel } from './game/m2/hero.ts';
import { pointTowerSpell, towerSpells } from './game/m2/tower-spells.ts';
import { heroAutoCastOrder, heroSpellTargetMode, isCastableHeroSkill, heroSpells } from './game/m2/hero-spells.ts';
import { towerDps, activeHeroSkill, attackOrb, attackRange, bearAbilities, canChooseOpening, canMoveItem, canSeeEnemy, circleId, doomAbilities, isActiveTowerEquipment, isBrokenSword, isPointTargetedTowerEquipment, isTargetedEquipment, itemSaleQuote, qualified, usableWorkerItem, type Action, type Match } from './game/m2/match.ts';
import type { createM2Scene } from './m2-scene.ts';
import { map, type Point } from './game/m2/map.ts';
import './m2-command.css';
import { originalIconUrl, prependOriginalIcon, setCommandIcon } from './m2-icons.ts';
type Scene = Awaited<ReturnType<typeof createM2Scene>>;
type Unit = Match['structures'][number];
type Target = {
    action: (point: Point, id?: number) => Action | Action[];
    kind: 'point' | 'enemy' | 'ally';
    label: string;
    command?: string;
};
const commandKeys: Record<string, string> = { '攻击': 'a', '停止': 's', '升级': 'u', '回收': 't', '学习技能': 'o', '建造': 'b', '塔卡': 'c', '抽卡': 'd', '天赋': 'f', '移动': 'm', '驻守': 'h', '巡逻': 'p', '能量圈': 'v' };
const skillKeys: Record<string, { cast?: string; learn?: string }> = originalHotkeys;
const itemKeys = ['q', 'w', 'e', 'a', 's', 'd'];
const portraitById: Record<string, number> = { H021: 0, G059: 0, H044: 1, H029: 2, nsha: 3 };
export function createCommandUI(options: {
    match: () => Match | undefined;
    scene: () => Scene | undefined;
    send: (action: Action) => string | undefined;
    writable: () => boolean;
    refreshManagement: () => void;
    cancel: () => void;
    placing: () => boolean;
    placeCard: (id: number, card: string) => void;
}) {
    const get = (id: string) => document.getElementById(id)!;
    const canvas = get('field') as HTMLCanvasElement;
    let shiftHeld = false;
    let subgroupOnly = false;
    let queueMode = false;
    let addSelection = false;
    const sendCommand = (action: Action) => options.send({ ...action, queued: action.queued ?? (shiftHeld || queueMode) });
    const orderSelection = () => subgroupOnly ? selection.filter(id => unit(id)?.templateId === unit()?.templateId) : selection;
    globalThis.addEventListener('keyup', event => { shiftHeld = event.shiftKey; subgroupOnly = event.ctrlKey; });
    globalThis.addEventListener('blur', () => { shiftHeld = false; subgroupOnly = false; });
    const aside = document.querySelector('aside')!;
    const main = document.querySelector('main')!;
    let selection: number[] = [-1];
    let current = -1;
    let enemyId: number | undefined;
    let learning = false;
    let workerMenu: 'build' | 'cards' | undefined;
    let cardPage = 0;
    let target: Target | undefined;
    let carrying: number | undefined;
    let modal = '';
    let touchMode: 'order' | 'more' | 'item' | undefined;
    let matchId = '';
    let openingShown = false;
    let lastRender = '';
    let shortcutSignature = '';
    let commands: (() => void)[] = [];
    let dragStart: {
        x: number;
        y: number;
    } | undefined;
    let suppressClick = false;
    const groups = new Map<string, number[]>();
    let lastGroup = { key: '', at: 0 };
    let recycleConfirmation: { towerId: number; at: number } | undefined;
    let damageTimestamp = -1;
    let damageAtTimestamp = 0;
    let usesDamageEvents = false;
    const markers = new Map<string, HTMLElement>();
    const floating: {
        node: HTMLElement;
        point: Point;
        start: number;
        lane: number;
    }[] = [];
    const announce = (message: string) => { get('feedback').textContent = message; };
    const button = (label: string, action: () => void, disabled = false) => {
        const element = document.createElement('button');
        element.textContent = label;
        element.disabled = disabled;
        element.onclick = action;
        return element;
    };
    const painted = (element: HTMLElement, id: string, learning = false) => {
        const url = originalIconUrl(id, learning);
        if (url) {
            element.classList.add('original-icon-tile');
            element.style.setProperty('--original-icon', `url("${url}")`);
            return true;
        }
        const index = portraitById[id];
        if (index !== undefined) {
            element.classList.add('painted');
            element.style.backgroundPosition = `${index % 4 * 100 / 3}% ${Math.floor(index / 4) * 100 / 3}%`;
        }
        return false;
    };
    document.body.classList.add('command-ui');
    const header = document.querySelector('header')!;
    header.querySelector('h1')!.textContent = 'TD3';
    header.querySelector('p')!.remove();
    header.append(get('resources'), get('wave'), get('boss'));
    const tools = document.createElement('nav');
    tools.className = 'command-tools';
    const managementTabs = ['商店', '合成', '图鉴', '对局'] as const;
    const managementButton = (name: typeof managementTabs[number]) => {
        const entry = button(name, () => open(name));
        if (name === '商店') setCommandIcon(entry, 'shop', name);
        if (name === '合成') setCommandIcon(entry, 'combine');
        if (name === '图鉴') setCommandIcon(entry, 'codex', name);
        return entry;
    };
    tools.append(...managementTabs.map(managementButton));
    const cameraMenu = button('镜头', () => {
        const expanded = toolbar.classList.toggle('camera-expanded');
        cameraMenu.setAttribute('aria-expanded', String(expanded));
    });
    cameraMenu.className = 'mobile-camera-menu';
    cameraMenu.setAttribute('aria-expanded', 'false');
    tools.append(cameraMenu);
    const menuButton = button('菜单', () => {
        const expanded = tools.classList.toggle('menu-expanded');
        menuButton.setAttribute('aria-expanded', String(expanded));
    });
    menuButton.id = 'mobile-menu';
    menuButton.setAttribute('aria-expanded', 'false');
    tools.append(menuButton);
    tools.addEventListener('click', event => {
        if ((event.target as HTMLElement).closest('button') === menuButton) return;
        tools.classList.remove('menu-expanded');
        menuButton.setAttribute('aria-expanded', 'false');
    });
    const battlefield = main.querySelector('.battlefield')!;
    const toolbar = document.createElement('div');
    toolbar.className = 'command-toolbar';
    battlefield.before(toolbar);
    const cameraTools = battlefield.querySelector('.battlefield-tools')!;
    const placementBar = battlefield.querySelector('.placement-bar')!;
    toolbar.append(cameraTools);
    const context = document.createElement('div');
    context.className = 'command-context';
    battlefield.after(context);
    const overlay = document.createElement('div');
    overlay.className = 'unit-overlay';
    battlefield.append(overlay);
    const shortcuts = document.createElement('div');
    shortcuts.className = 'hero-shortcuts';
    toolbar.append(shortcuts, cameraTools, tools);
    const dock = document.createElement('section');
    dock.className = 'command-dock';
    dock.addEventListener('click', event => {
        if ((event.target as HTMLElement).closest('button')?.dataset.command !== '回收') recycleConfirmation = undefined;
    }, true);
    dock.innerHTML = '<div class="selection-strip"></div><div class="dock-body"><section class="unit-info"></section><section class="unit-inventory"><h3>物品栏 <small>小键盘 7/8/4/5/1/2</small></h3><div class="six-slots"></div></section><section class="unit-commands"><h3>指令</h3><div class="twelve-slots"></div></section></div>';
    const minimap = document.createElement('canvas');
    minimap.className = 'command-minimap';
    minimap.width = 192; minimap.height = 192;
    minimap.tabIndex = 0;
    minimap.setAttribute('aria-label', '小地图：点击定位，右键下令');
    dock.querySelector('.dock-body')!.prepend(minimap);
    const minimapPoint = (event: MouseEvent): Point => {
        const rect = minimap.getBoundingClientRect();
        return { x: map.bounds.minX + (event.clientX - rect.left) / rect.width * (map.bounds.maxX - map.bounds.minX),
            y: map.bounds.maxY - (event.clientY - rect.top) / rect.height * (map.bounds.maxY - map.bounds.minY) };
    };
    minimap.onclick = event => {
        const point = minimapPoint(event);
        const state = options.match();
        const hit = state && objects(state).filter(object => object.kind === 'enemy' || object.kind === 'ally')
            .sort((a, b) => Math.hypot(a.point.x - point.x, a.point.y - point.y) - Math.hypot(b.point.x - point.x, b.point.y - point.y))
            .find(object => Math.hypot(object.point.x - point.x, object.point.y - point.y) < 90);
        if (target && (target.kind === 'point' || hit?.kind === target.kind)) {
            const actions = target.action(point, hit?.id);
            for (const action of Array.isArray(actions) ? actions : [actions]) target.command = sendCommand(action);
        } else if (touchMode === 'order') {
            issueOrder(hit, point);
            if (!queueMode) setTouchMode(undefined);
        } else options.scene()?.focusAt(point);
    };
    minimap.oncontextmenu = event => {
        event.preventDefault();
        shiftHeld = event.shiftKey; subgroupOnly = event.ctrlKey;
        const point = minimapPoint(event);
        const hit = options.match() && objects(options.match()!).find(object => Math.hypot(object.point.x - point.x, object.point.y - point.y) < 90);
        issueOrder(hit, point);
    };
    let minimapAt = -1;
    function drawMinimap(state: Match) {
        if (performance.now() - minimapAt < 150) return;
        minimapAt = performance.now();
        const ctx = minimap.getContext('2d')!;
        const x = (value: number) => (value - map.bounds.minX) / (map.bounds.maxX - map.bounds.minX) * 192;
        const y = (value: number) => (map.bounds.maxY - value) / (map.bounds.maxY - map.bounds.minY) * 192;
        ctx.fillStyle = '#14251a'; ctx.fillRect(0, 0, 192, 192);
        ctx.strokeStyle = '#66734a'; ctx.lineWidth = 3;
        for (const point of map.waypoints) for (const next of point.next) {
            const end = map.waypoints[next];
            ctx.beginPath(); ctx.moveTo(x(point.x), y(point.y)); ctx.lineTo(x(end.x), y(end.y)); ctx.stroke();
        }
        for (const object of objects(state)) {
            ctx.fillStyle = object.kind === 'enemy' ? '#f06e53' : object.kind === 'ally' ? selection.includes(object.id) ? '#fff1aa' : '#8bce74' : '#e9bb54';
            ctx.fillRect(x(object.point.x) - 2, y(object.point.y) - 2, 4, 4);
        }
    }
    const touchTools = document.createElement('div');
    touchTools.className = 'touch-tools';
    const orderButton = button('下令', () => setTouchMode(touchMode === 'order' ? undefined : 'order'), true);
    const moreButton = button('更多', () => setTouchMode(touchMode === 'more' ? undefined : 'more'), true);
    moreButton.id = 'touch-more';
    const inventoryButton = button('物品', () => showInventory(!dock.classList.contains('show-inventory')));
    function showInventory(inventory: boolean) {
        dock.classList.toggle('show-inventory', inventory);
        inventoryButton.textContent = inventory ? '指令' : '物品';
        setCommandIcon(inventoryButton, inventory ? 'commands' : 'inventory');
    }
    setCommandIcon(orderButton, 'order');
    setCommandIcon(inventoryButton, 'inventory');
    setCommandIcon(moreButton, 'more', '更多操作');
    const queueButton = button('连续', () => {
        queueMode = !queueMode;
        queueButton.setAttribute('aria-pressed', String(queueMode));
        announce(queueMode ? '连续下令已开启' : '连续下令已关闭');
    });
    const selectButton = button('多选', () => {
        addSelection = !addSelection;
        selectButton.setAttribute('aria-pressed', String(addSelection));
    });
    const mapButton = button('地图', () => {
        const showing = dock.classList.toggle('show-minimap');
        mapButton.setAttribute('aria-pressed', String(showing));
    });
    const groupDialog = document.createElement('dialog');
    groupDialog.className = 'command-group-dialog';
    groupDialog.setAttribute('aria-label', '编队');
    const groupSelect = document.createElement('select');
    groupSelect.setAttribute('aria-label', '编队编号');
    for (let index = 1; index <= 10; index++) {
        const option = document.createElement('option');
        option.value = String(index % 10); option.textContent = `编队 ${index % 10}`;
        groupSelect.append(option);
    }
    const groupResult = (append: boolean) => {
        groups.set(groupSelect.value, [...new Set([...(append ? groups.get(groupSelect.value) ?? [] : []), ...selection])].slice(0, 12));
        groupDialog.close(); announce(`已保存编队 ${groupSelect.value}`);
    };
    groupDialog.append(groupSelect, button('设为编队', () => groupResult(false)), button('追加到编队', () => groupResult(true)),
        button('选择编队', () => {
            selection = (groups.get(groupSelect.value) ?? []).filter(id => id === -1 || !!unit(id));
            current = selection[0] ?? -2; enemyId = undefined; lastRender = ''; groupDialog.close();
        }), button('关闭', () => groupDialog.close()));
    document.body.append(groupDialog);
    const groupButton = button('编队', () => groupDialog.showModal());
    mapButton.id = 'touch-map';
    const extraTools = document.createElement('div');
    extraTools.className = 'extra-touch-tools';
    extraTools.id = 'extra-touch-tools';
    extraTools.hidden = true;
    const extraButton = button('更多', () => {
        extraTools.hidden = !extraTools.hidden;
        extraButton.setAttribute('aria-expanded', String(!extraTools.hidden));
    });
    extraButton.id = 'touch-tools-menu';
    extraButton.setAttribute('aria-controls', extraTools.id);
    extraButton.setAttribute('aria-expanded', 'false');
    moreButton.textContent = '技能操作';
    moreButton.title = '自动施法与物品次级操作';
    const statsButton = button('属性', () => {
        const expanded = dock.classList.toggle('show-stats');
        statsButton.setAttribute('aria-pressed', String(expanded));
    });
    extraTools.append(moreButton, selectButton, queueButton, groupButton, mapButton, statsButton);
    extraTools.addEventListener('click', () => {
        extraTools.hidden = true;
        extraButton.setAttribute('aria-expanded', 'false');
    });
    touchTools.append(orderButton, inventoryButton, extraButton, extraTools);
    const heading = document.createElement('div');
    heading.className = 'dock-heading';
    const cameraHint = document.createElement('span');
    cameraHint.className = 'camera-hint';
    cameraHint.textContent = '滚轮缩放 · 边缘滚屏 · 中键平移';
    cameraHint.title = '触屏拖动平移、捏合缩放；方向键移动；Home 复位；空格定位；Esc 取消';
    const dockBody = dock.querySelector<HTMLElement>('.dock-body')!;
    dockBody.id = 'command-dock-body';
    const collapseDock = button('收起面板', () => {
        skillTooltip.hidden = true;
        dockBody.hidden = !dockBody.hidden;
        dock.classList.toggle('collapsed', dockBody.hidden);
        collapseDock.textContent = dockBody.hidden ? '展开指令' : '收起面板';
        extraTools.hidden = true;
        extraButton.setAttribute('aria-expanded', 'false');
        collapseDock.setAttribute('aria-expanded', String(!dockBody.hidden));
    });
    collapseDock.id = 'toggle-dock';
    collapseDock.setAttribute('aria-controls', dockBody.id);
    collapseDock.setAttribute('aria-expanded', 'true');
    extraTools.append(collapseDock);
    heading.append(dock.querySelector('.selection-strip')!, cameraHint, touchTools);
    dock.prepend(heading);
    const skillTooltip = document.createElement('div');
    skillTooltip.id = 'skill-tooltip';
    skillTooltip.className = 'skill-tooltip';
    skillTooltip.setAttribute('role', 'tooltip');
    skillTooltip.hidden = true;
    document.body.append(skillTooltip);
    let tooltipKey = '';
    let hoverPoint: { x: number; y: number } | undefined;
    function refreshSkillTooltip() {
        const focused = document.activeElement;
        const hovered = hoverPoint && document.elementFromPoint(hoverPoint.x, hoverPoint.y);
        const node = ((hovered && skillTooltip.contains(hovered)
            ? dock.querySelector<HTMLElement>(`[data-tooltip-key="${tooltipKey}"]`)
            : hovered?.closest<HTMLElement>('[data-tooltip-key]')) ??
            (focused instanceof HTMLElement && focused.closest<HTMLElement>('[data-tooltip-key]'))) || undefined;
        if (!node || modal || dockBody.hidden || target || carrying !== undefined || touchMode || options.placing()) {
            skillTooltip.hidden = true;
            return;
        }
        tooltipKey = node.dataset.tooltipKey!;
        const text = node.dataset.tooltip!;
        if (skillTooltip.textContent !== text) skillTooltip.textContent = text;
        node.setAttribute('aria-describedby', skillTooltip.id);
        skillTooltip.hidden = false;
        const bounds = node.getBoundingClientRect();
        const aboveDock = Math.min(bounds.top, dock.getBoundingClientRect().top);
        const beside = aboveDock < skillTooltip.offsetHeight + 8 && bounds.left >= skillTooltip.offsetWidth + 16;
        const left = beside ? bounds.left - skillTooltip.offsetWidth - 8 : bounds.right - skillTooltip.offsetWidth;
        const top = beside ? Math.min(bounds.top, innerHeight - skillTooltip.offsetHeight - 8) : aboveDock - skillTooltip.offsetHeight - 8;
        skillTooltip.style.left = `${Math.max(8, Math.min(left, innerWidth - skillTooltip.offsetWidth - 8))}px`;
        skillTooltip.style.top = `${Math.max(8, top)}px`;
    }
    dock.addEventListener('pointermove', event => {
        if (event.pointerType === 'touch') return;
        hoverPoint = { x: event.clientX, y: event.clientY };
        refreshSkillTooltip();
    });
    dock.addEventListener('pointerleave', event => {
        if (event.relatedTarget instanceof Node && skillTooltip.contains(event.relatedTarget)) return;
        hoverPoint = undefined;
        refreshSkillTooltip();
    });
    skillTooltip.addEventListener('pointerleave', event => {
        if (event.relatedTarget instanceof Node && dock.contains(event.relatedTarget)) return;
        hoverPoint = undefined;
        skillTooltip.hidden = true;
    });
    dock.addEventListener('focusin', refreshSkillTooltip);
    dock.addEventListener('focusout', () => { skillTooltip.hidden = true; });
    globalThis.addEventListener('blur', () => { hoverPoint = undefined; skillTooltip.hidden = true; });
    globalThis.addEventListener('resize', refreshSkillTooltip);
    const touchActions = document.createElement('div');
    touchActions.className = 'touch-actions';
    const touchPrompt = document.createElement('p');
    touchPrompt.setAttribute('role', 'status');
    const touchChoices = document.createElement('div');
    const cancelTarget = button('取消', cancel);
    setCommandIcon(cancelTarget, 'close', '取消当前操作');
    touchActions.append(touchPrompt, touchChoices, cancelTarget);
    context.append(placementBar, touchActions);
    function setTouchMode(mode: typeof touchMode) {
        if (mode && (target || carrying !== undefined || options.placing())) cancel();
        touchMode = mode;
        if (mode) {
            hoverPoint = undefined;
            skillTooltip.hidden = true;
        }
        dock.dataset.touchMode = mode ?? '';
        orderButton.setAttribute('aria-pressed', String(mode === 'order'));
        moreButton.setAttribute('aria-pressed', String(mode === 'more'));
        touchChoices.replaceChildren();
    }
    main.append(dock);
    const backdrop = document.createElement('div');
    backdrop.className = 'command-backdrop';
    backdrop.hidden = true;
    const window = document.createElement('section');
    window.className = 'command-window';
    window.setAttribute('role', 'dialog');
    window.setAttribute('aria-modal', 'true');
    window.setAttribute('aria-label', '管理窗口');
    const tabs = document.createElement('nav');
    tabs.append(...managementTabs.map(managementButton));
    const closeWindow = button('关闭', close);
    setCommandIcon(closeWindow, 'close', '关闭窗口');
    tabs.append(closeWindow);
    const content = document.createElement('div');
    content.className = 'command-content';
    const shop = document.createElement('section');
    shop.className = 'live-shop';
    const search = document.createElement('input');
    search.placeholder = '搜索商品名称';
    search.setAttribute('aria-label', '搜索商品');
    const goods = document.createElement('div');
    goods.className = 'live-goods';
    const shopBody = document.createElement('div'); shopBody.className = 'shop-body';
    const goodsDetail = document.createElement('section'); goodsDetail.className = 'goods-detail';
    shopBody.append(goods, goodsDetail); shop.append(search, shopBody);
    const pawn = document.createElement('section');
    let pawnSignature = '';
    let selectedGood = 'i110';
    const codex = document.createElement('section');
    codex.className = 'live-codex';
    const recipe = document.createElement('section');
    recipe.className = 'live-recipes';
    content.append(shop, recipe, codex, aside);
    window.append(tabs, content);
    backdrop.append(window);
    document.body.append(backdrop);
    const status = document.createElement('div');
    status.className = 'command-status';
    status.append(get('feedback'), get('save'));
    context.append(status);
    const battleStats = document.createElement('section');
    battleStats.className = 'battle-statistics';
    battleStats.setAttribute('aria-label', '打金与伤害统计');
    const welfareStatus = document.createElement('p');
    const welfareNotice = document.createElement('p');
    welfareNotice.setAttribute('role', 'status');
    const ranking = document.createElement('details');
    const rankingTitle = document.createElement('summary');
    rankingTitle.textContent = '塔伤害排行';
    const rankingBody = document.createElement('div');
    ranking.append(rankingTitle, rankingBody);
    battleStats.append(welfareStatus, welfareNotice, ranking);
    battlefield.append(battleStats);
    let statisticsSignature = '';
    let welfareStarted = '';

    // Existing progression and special transactions keep their original event handlers.
    const qualificationPanel = document.createElement('section');
    qualificationPanel.id = 'hero-qualification';
    aside.append(qualificationPanel);
    const sections = [...aside.children];
    const openingPanel = '选择开局英雄';
    const workerPanels = new Map([
        [openingPanel, get('opening')],
        ['工人建造', get('builds').closest('section')!],
        ['塔卡', get('cards').closest('section')!],
        ['抽卡', get('draws').closest('section')!],
        ['工人天赋', get('talents').closest('section')!],
        ['突破条件', qualificationPanel],
    ]);
    const sectionTab = new Map<Element, string>();
    for (const section of sections) {
        const name = section.querySelector('h2')?.textContent;
        sectionTab.set(section, name === '商店' ? 'legacy' : name === '神秘商店' || name === '挑战商店' ? '商店' : '对局');
    }
    sectionTab.set(qualificationPanel, '突破条件');
    function showPawn(state: Match | undefined, shopName: string) {
        const writable = options.writable();
        const offers = state?.inventory?.flatMap(item => {
            const quote = itemSaleQuote(state, item, shopName);
            return quote === undefined ? [] : [{ item, quote }];
        }) ?? [];
        const signature = JSON.stringify([state?.matchId, shopName, writable, offers.map(({ item, quote }) => [item.id, item.towerId, quote])]);
        if (signature === pawnSignature) return;
        pawnSignature = signature;
        pawn.hidden = !offers.length;
        pawn.replaceChildren();
        if (!offers.length) return;
        const title = document.createElement('h2');
        title.textContent = '出售物品';
        const choices = document.createElement('div');
        choices.className = 'controls';
        for (const { item, quote } of offers) {
            const owner = item.towerId === undefined ? '工人' : item.towerId === circleId ? '能量圈' : towerLevels.get(unit(item.towerId)?.templateId ?? '')?.name ?? '灵兽';
            const sale = button(`出售 ${items.get(item.itemId)!.name} · ${quote} 金 · ${owner}`,
                () => sendCommand({ type: 'sell-item', itemId: item.id, shop: shopName }), !writable);
            prependOriginalIcon(sale, item.itemId);
            choices.append(sale);
        }
        pawn.append(title, choices);
    }
    function showShop() {
        const state = options.match();
        goods.replaceChildren();
        let selectedVisible = false;
        for (const entry of ordinaryGoods.values()) {
            if (!entry.name.includes(search.value) || !entry.shop || prayerBooks.some(book => book.id === entry.id) || ['i001', 'i002', 'i003', 'i005'].includes(entry.id))
                continue;
            const card = document.createElement('article');
            const icon = document.createElement('div');
            icon.className = 'goods-art';
            if (!painted(icon, entry.id))
                icon.textContent = entry.name.slice(0, 2);
            const name = document.createElement('strong');
            name.textContent = entry.name;
            const price = document.createElement('span');
            price.textContent = `${entry.gold} 金${entry.lumber ? ` · ${entry.lumber} 木` : ''}`;
            const selected = selectedGood === entry.id;
            if (selected) selectedVisible = true;
            card.classList.toggle('selected', selected);
            card.tabIndex=0; card.setAttribute('role','button');card.setAttribute('aria-label',entry.name);
            const choose=()=>{selectedGood=entry.id;showShop();};card.onclick=choose;card.onkeydown=event=>{if(event.key==='Enter'){event.preventDefault();choose();}};
            card.append(icon, name, price);
            goods.append(card);
        }
        if (!goods.children.length) goods.textContent = '没有匹配的商品';
        goodsDetail.replaceChildren();
        goodsDetail.hidden = !selectedVisible;
        if (!selectedVisible) return;
        const selected=ordinaryGoods.get(selectedGood)!;
        const icon = document.createElement('div');
        icon.className = 'goods-art';
        if (!painted(icon, selected.id)) icon.textContent = selected.name.slice(0, 2);
        const title=document.createElement('h2');title.textContent=selected.name;
        const source=document.createElement('p');source.textContent=selected.shop;
        const description=document.createElement('p');description.textContent=recipes.has(selected.id)?'配方：'+recipes.get(selected.id)!.map(id=>items.get(id)!.name).join(' ＋ '):isActiveTowerEquipment(selected.id)||isTargetedEquipment(selected.id)||isPointTargetedTowerEquipment(selected.id)?'主动装备 · 携带后在物品栏使用。':'携带生效；可交接给英雄或用于合成。';
        const price=document.createElement('p');price.className='detail-price';price.textContent=`${selected.gold} 金${selected.lumber?' · '+selected.lumber+' 木':''}`;
        const buyer = current === circleId ? circleId : unit()?.id;
        const buy=button('购买',()=>sendCommand({type:'buy-item',itemId:selected.id,towerId:buyer}),!options.writable()||!state||state.gold<selected.gold||state.lumber<selected.lumber);
        buy.classList.add('original-shop-buy');
        const hint=document.createElement('small');hint.textContent=buyer === undefined ? '购买后放入工人物品栏。' : '购买后放入所选单位物品栏。';
        goodsDetail.append(icon,title,source,description,price,buy,hint,pawn);
        showPawn(state, selected.shop);
    }
    search.oninput = showShop;
    function openingRequired() {
        const state = options.match();
        return !!state && canChooseOpening(state);
    }
    function open(name: string) {
        if (openingRequired() && name !== openingPanel) return;
        recycleConfirmation = undefined;
        lastRender = '';
        skillTooltip.hidden = true;
        setTouchMode(undefined);
        modal = name;
        tabs.hidden = name === openingPanel && openingRequired();
        backdrop.hidden = false;
        window.setAttribute('aria-label', name);
        shop.hidden = name !== '商店';
        recipe.hidden = name !== '合成';
        codex.hidden = name !== '图鉴';
        const workerPanel = workerPanels.get(name);
        window.classList.toggle('worker-dialog', !!workerPanel);
        for (const section of sections)
            section.classList.toggle('outside-tab', workerPanel ? section !== workerPanel : sectionTab.get(section) !== name);
        aside.hidden = name === '图鉴' || name === '合成';
        tabs.querySelectorAll('button').forEach(node => node.classList.toggle('active', node.textContent === name));
        if (workerPanel || name === '对局' || name === '商店') options.refreshManagement();
        if (name === '商店' || name === openingPanel) {
            window.append(get('feedback'));
        } else {
            status.prepend(get('feedback'));
        }
        if (name === '商店') showShop();
        if (name === '图鉴') {
            codex.replaceChildren();
            for (const entry of towerLevels.values()) {
                const row = document.createElement('article');
                row.textContent = `${entry.name} · ${entry.id ?? ''}`;
                if (entry.bindings.length) {
                    const skills = document.createElement('div');
                    skills.className = 'original-icon-list';
                    for (const binding of entry.bindings) {
                        const skill = document.createElement('span');
                        skill.textContent = binding.name;
                        prependOriginalIcon(skill, binding.skillId);
                        skills.append(skill);
                    }
                    row.append(skills);
                }
                codex.append(row);
            }
            for (const entry of items.values()) {
                const row = document.createElement('article');
                row.textContent = `${entry.name} · ${entry.id}`;
                prependOriginalIcon(row, entry.id);
                codex.append(row);
            }
        }
        if (name === '合成') {
            recipe.replaceChildren();
            const title = document.createElement('h2');
            title.textContent = '制作书合成';
            const copy = document.createElement('p');
            copy.textContent = '同一背包集齐配方材料，拾取最后一件时自动合成。';
            recipe.append(title, copy);
            for (const [result, materials] of recipes) {
                const row = document.createElement('article');
                row.className = 'recipe-entry';
                const name = document.createElement('h3');
                name.textContent = items.get(result)!.name;
                prependOriginalIcon(name, result);
                const material = document.createElement('p');
                material.className = 'original-icon-list';
                for (const id of materials) {
                    if (material.childNodes.length) material.append(' ＋ ');
                    const entry = document.createElement('span');
                    entry.textContent = items.get(id)?.name ?? id;
                    prependOriginalIcon(entry, id);
                    material.append(entry);
                }
                row.append(name, material);
                recipe.append(row);
            }
            // The original worker inventory includes the authoritative use-book transactions.
            recipe.append(button('打开工人物品与制作书', () => { select(-1); open('对局'); get('worker-items').scrollIntoView({ block: 'center' }); }));
        }
        content.scrollTop = 0;
        const firstControl = name === openingPanel ? get('choices').querySelector<HTMLButtonElement>('button:enabled') :
            tabs.querySelector<HTMLButtonElement>('.active');
        (firstControl ?? closeWindow).focus();
    }
    function close() {
        if (openingRequired()) return;
        modal = '';
        backdrop.hidden = true;
        status.prepend(get('feedback'));
        canvas.focus();
    }
    backdrop.onclick = event => { if (event.target === backdrop)
        close(); };
    canvas.tabIndex = 0;
    const unit = (id = current) => [...(options.match()?.structures ?? []), ...(options.match()?.summons ?? [])].find(tower => tower.id === id);
    function select(id: number, additive = false) {
        recycleConfirmation = undefined;
        setTouchMode(undefined);
        if (carrying !== undefined) {
            sendCommand({ type: 'transfer-item', itemId: carrying, towerId: id === -1 ? undefined : id });
            carrying = undefined;
            return;
        }
        if (id === circleId) showInventory(true);
        else if (current === circleId) showInventory(false);
        enemyId = undefined;
        if (additive) {
            selection = selection.includes(id) ? selection.filter(entry => entry !== id) : [...selection, id].slice(0, 12);
            current = selection.includes(id) ? id : selection[0] ?? -2;
        }
        else {
            selection = [id];
            current = id;
        }
        learning = false;
        workerMenu = undefined;
        lastRender = '';
    }
    function cancel() {
        recycleConfirmation = undefined;
        hoverPoint = undefined;
        skillTooltip.hidden = true;
        if (modal) {
            close();
            return;
        }
        if (canvas.dataset.orbit === 'true') {
            get('orbit-view').click();
            return;
        }
        if (touchMode) {
            setTouchMode(undefined);
            return;
        }
        if (target || carrying !== undefined || options.placing()) {
            target = undefined;
            carrying = undefined;
            options.cancel();
            canvas.focus();
            announce('已取消操作');
            return;
        }
        if (workerMenu) {
            workerMenu = undefined;
            lastRender = '';
            return;
        }
        if (learning) {
            learning = false;
            lastRender = '';
            return;
        }
        selection = [];
        current = -2;
        enemyId = undefined;
        lastRender = '';
    }
    function aim(value: Target) {
        target = value;
        options.cancel();
        hoverPoint = undefined;
        skillTooltip.hidden = true;
        canvas.focus();
        announce('');
    }
    function stopSelection() {
        for (const id of orderSelection()) {
            const selected = unit(id);
            if (id === -1) sendCommand({ type: 'stop-worker' });
            else if (selected) {
                sendCommand(selected.summon?.independent ? { type: 'stop-wolf', unitId: id } : { type: 'focus-target', towerId: id });
                sendCommand({ type: 'stop-tower-cast', towerId: id });
            }
        }
    }
    function useItem(slot: number) {
        const state = options.match();
        const item = state?.inventory?.find(item => item.slot === slot && item.towerId === (current === -1 ? undefined : current));
        const book = current === -1 ? state?.books?.find(book=>book.slot===slot) : undefined;
        const prayerBook = prayerBooks.find(entry => entry.id === (book?.bookId ?? item?.itemId));
        if (prayerBook && current !== circleId) {
            aim({ kind: 'ally', label: prayerBook.name,
                action: (_point, id) => ({ type: 'use-book', itemId: book?.id ?? item!.id, towerId: id! }) });
            return;
        }
        if (!item || current === circleId) return;
        if (current === -1) {
            if (isBrokenSword(item.itemId))
                announce('放入能量圈吸魂');
            else if (item.itemId === 'i256')
                aim({ kind: 'enemy', label: '点金', action: (_point, id) => ({ type: 'use-item', itemId: item.id, targetId: id }) });
            else if (isPointTargetedTowerEquipment(item.itemId))
                announce('需要交接给可施法的塔');
            else
                sendCommand({ type: 'use-item', itemId: item.id });
            return;
        }
        if (isTargetedEquipment(item.itemId))
            aim({ kind: 'enemy', label: items.get(item.itemId)!.name, action: (_point, id) => ({ type: 'cast-equipment', itemId: item.id, towerId: current, targetId: id }) });
        else if (isPointTargetedTowerEquipment(item.itemId) || item.itemId === 'i235')
            aim({ kind: 'point', label: items.get(item.itemId)!.name, action: point => item.itemId === 'i235' ? ({ type: 'place-scout-ward', itemId: item.id, towerId: current, point }) : ({ type: 'cast-equipment', itemId: item.id, towerId: current, point }) });
        else if (isActiveTowerEquipment(item.itemId))
            sendCommand({ type: 'cast-equipment', itemId: item.id, towerId: current });
        else
            announce('被动装备');
    }
    function renderDock(state: Match, range: number) {
        const tower = unit();
        const enemy = state.enemies.find(enemy => enemy.id === enemyId);
        const equipped = state.inventory?.filter(item => item.slot !== null && item.towerId === (current === -1 ? undefined : current));
        const chain = qualificationChains.get(tower?.qualification ?? '');
        const breakthroughReady = !!tower?.hero && qualified(state, tower.id);
        const providers = chain ? state.structures.filter(provider =>
            chain.levels.some(level => level.id === provider.templateId) && (provider.life?.hp ?? 1) > 0) : [];
        const signature = JSON.stringify([state.matchId, selection, current, enemyId, learning, workerMenu, cardPage, tower?.hero,
            tower?.qualification, breakthroughReady, providers.map(provider => [provider.templateId, provider.pending]),
            modal === '突破条件' ? [state.cards, state.qualificationShopOpen] : null,
            tower?.templateId, tower?.autoModes, tower?.flameArrows, tower?.morphShift?.attribute, equipped,
            current === -1 ? [state.cards, state.books, state.gold, state.lumber] : null,
            options.writable(), range, enemy && Math.ceil(enemy.hp), tower?.life && Math.ceil(tower.life.hp), Math.floor(state.queue.nowUs / 1000000)]);
        if (signature === lastRender)
            return;
        lastRender = signature;
        const strip = dock.querySelector('.selection-strip')!;
        strip.replaceChildren();
        for (const id of selection) {
            const entry = unit(id);
            const node = button(id === -1 ? '工人' : id === circleId ? '能量圈' : towerLevels.get(entry?.templateId ?? '')?.name ?? '灵兽', () => {
                recycleConfirmation = undefined;
                current = id;
                learning = false;
                lastRender = '';
            });
            node.classList.toggle('active', id === current);
            node.ondblclick = () => options.scene()?.focusAt(id === -1 ? state.worker : id === circleId ? map.energyCircle : entry!);
            strip.append(node);
        }
        const info = dock.querySelector('.unit-info')!;
        info.replaceChildren();
        const portrait = document.createElement('div');
        portrait.className = 'unit-portrait';
        painted(portrait, current === -1 ? 'nsha' : tower?.templateId ?? '');
        const detail = document.createElement('div');
        const title = document.createElement('h2');
        title.textContent = enemy ? `${enemy.unitId} #${enemy.id}` : current === -1 ? '工人' : current === circleId ? '能量圈' : tower ? towerLevels.get(tower.templateId)?.name ?? (tower.bear ? '熊灵' : tower.templateId) : '未选择单位';
        detail.append(title);
        const stats = document.createElement('p');
        if (enemy)
            stats.textContent = `生命 ${Math.ceil(enemy.hp)} · 速度 ${enemy.speed}`;
        else if (tower) {
            const gear = state.inventory?.filter(item => item.towerId === tower.id).map(item => item.itemId) ?? [];
            const attributes = tower.hero ? effectiveAttributes(tower.hero, gear) : undefined;
            stats.textContent = `${tower.hero ? `等级 ${tower.hero.level} · 经验 ${tower.hero.xp} · 技能点 ${tower.hero.points}\n` : ''}${attributes ? `力量 ${Math.floor(attributes.STR)}　敏捷 ${Math.floor(attributes.AGI)}　智力 ${Math.floor(attributes.INT)}\n` : ''}射程 ${range}${tower.life ? ` · 生命 ${Math.ceil(tower.life.hp)}/${Math.ceil(tower.life.maximum)}` : ''}`;
        }
        else if (current === circleId) {
            const sword = equipped?.filter(item => isBrokenSword(item.itemId)).sort((a, b) => a.slot! - b.slot!)[0];
            stats.textContent = sword ? `妖刀吸魂 ${sword.charges} / 1400` : '破损妖刀在这里吸魂';
        }
        if (tower?.mana !== undefined)
            stats.textContent += `\n魔法 ${Math.floor(tower.mana)}/${Math.floor(tower.manaMaximum ?? tower.mana)}`;
        const details = button('详情', () => open('对局'));
        setCommandIcon(details, 'info', '详情');
        if (tower) {
            stats.textContent += `\nDPS ${Math.floor(towerDps(state, tower.id)).toLocaleString()} · 累计 ${Math.floor(state.towerDamage?.[tower.id]?.total ?? 0).toLocaleString()}`;
            stats.title = 'DPS 为近 1 秒伤害；包含归属本塔的召唤伤害，打金按有效伤害统计';
        }
        detail.append(stats);
        if (tower?.hero) {
            const condition = button(`突破条件 · ${breakthroughReady ? '已满足' : '未满足'}`, () => open('突破条件'));
            condition.className = 'hero-qualification';
            condition.title = chain ? `需要场上保有 ${towerLevels.get(chain.requireUnit)!.name}` : '当前英雄尚未分配突破资格';
            detail.append(condition);
            const heading = document.createElement('h2');
            heading.textContent = `${title.textContent} · 突破条件`;
            qualificationPanel.replaceChildren(heading);
            const requirements = document.createElement('p');
            if (chain) {
                const target = towerLevels.get(chain.requireUnit)!.name;
                const best = providers.sort((a, b) => chain.levels.findIndex(level => level.id === b.templateId) - chain.levels.findIndex(level => level.id === a.templateId))[0];
                const progress = best ? `${towerLevels.get(best.templateId)!.name}${best.pending ? '（建造或升级中）' : ''}` : '尚未建造';
                requirements.textContent = `需要场上保有：${target}\n当前进度：${progress}\n${breakthroughReady ? '已满足，可以突破 20 级；继续获得经验升级。' : '未满足，英雄等级上限为 20 级。'}\n资格生效后可装备橙色及以上品质装备；所需塔被回收或死亡后资格会失效。`;
                const route = document.createElement('p');
                route.textContent = `升级路线：${chain.levels.map(level => level.name).join(' → ')}`;
                const materials = state.cards.filter(card => card.slot !== null && summonCards.get(card.card)?.itemFields.Level === 12).length;
                const exchange = document.createElement('p');
                exchange.textContent = `资格兑换${state.qualificationShopOpen ? '已开放' : '于第 20 波开放'}，消耗 5 张背包 R 卡（当前 ${materials}/5）。兑换对应塔卡后，建造并升级至 ${target}。`;
                const go = button('前往资格兑换', () => {
                    (get('qualification') as HTMLSelectElement).value = chain.id;
                    open('对局');
                    get('exchanges').scrollIntoView({ block: 'start' });
                }, !state.qualificationShopOpen);
                qualificationPanel.append(requirements, route, exchange, go);
            } else {
                requirements.textContent = '当前英雄尚未分配突破资格。';
                qualificationPanel.append(requirements);
            }
        }
        if (tower || enemy) detail.append(details);
        info.append(portrait, detail);
        const inventory = dock.querySelector('.six-slots')!;
        const focusedItem = document.activeElement instanceof HTMLElement
            ? document.activeElement.closest<HTMLElement>('[data-item-id]')?.dataset.tooltipKey : undefined;
        inventory.replaceChildren();
        for (let slot = 0; slot < 6; slot++) {
            const book = current === -1 ? state.books?.find(book=>book.slot===slot) : undefined;
            const item = state.inventory?.find(item => item.slot === slot && item.towerId === (current === -1 ? undefined : current)) ??
                (book && { ...book, itemId: book.bookId });
            const card = current === -1 ? state.cards.find(card => card.slot === slot) : undefined;
            const name = book ? prayerBooks.find(entry=>entry.id===book.bookId)!.name : item ? (eventBoxes.get(item.itemId) ?? items.get(item.itemId))!.name : card ? cardTemplates.get(card.card)!.name : '';
            const node = button(name, () => card ? options.placeCard(card.id, card.card) : useItem(slot),
                !name || !options.writable() || !!enemy || current === -2);
            node.classList.toggle('touch-secondary', !!item);
            node.title = name + (item && isBrokenSword(item.itemId) ? '\n放入能量圈吸魂' : '') +
                (item && canMoveItem(item.itemId) ? '\n右键拿起' : '');
            const iconId = book?.bookId ?? item?.itemId ?? card?.card;
            if (iconId) painted(node, iconId);
            if (item) {
                node.dataset.itemId = item.itemId;
                node.dataset.tooltipKey = `item-${item.id}`;
                const entry = items.get(item.itemId);
                const active = isActiveTowerEquipment(item.itemId) || isTargetedEquipment(item.itemId) || isPointTargetedTowerEquipment(item.itemId);
                let usage = '按物品效果使用';
                if (prayerBooks.some(entry => entry.id === item.itemId)) usage = '左键选择目标使用 · 右键拿起交接或放置';
                else if (active) usage = current === -1 ? '交给英雄后使用；可在英雄物品栏切换自动使用。' : '点击施放 · Alt＋右键切换自动使用';
                else if (current === -1 && usableWorkerItem(item.itemId)) usage = '点击使用';
                else if (entry?.kind === '制作书') usage = '集齐配方材料后自动合成';
                else if (entry?.kind === '局内装备／组件') usage = '携带生效';
                const lines = [name + (entry ? ` · ${entry.kind}` : ''),
                    (itemDescriptions as Record<string, string>)[item.itemId] ?? '',
                    isBrokenSword(item.itemId) ? `吸魂进度 ${item.charges} / 1400 · 放入能量圈吸魂` :
                    item.charges > 0 ? `剩余充能 ${item.charges}` : '',
                    usage];
                const materials = recipes.get(item.itemId);
                if (materials) lines.push(`合成材料：${materials.map(id => items.get(id)!.name).join(' ＋ ')}`);
                lines.push(`快捷键 小键盘 ${[7, 8, 4, 5, 1, 2][slot]} / Alt＋${itemKeys[slot].toUpperCase()}`,
                    canMoveItem(item.itemId) ? '右键拿起后交给友方单位，或点击地面放置。' : '不可转交或丢弃');
                node.dataset.tooltip = lines.filter(Boolean).join('\n\n');
                node.removeAttribute('title');
                node.classList.toggle('auto', tower?.autoModes?.[item.itemId] !== false && isActiveTowerEquipment(item.itemId));
            }
            const key = document.createElement('kbd');
            key.textContent = ['Num7', 'Num8', 'Num4', 'Num5', 'Num1', 'Num2'][slot];
            node.append(key);
            if (item) {
                const movable = canMoveItem(item.itemId);
                const usable = prayerBooks.some(entry => entry.id === item.itemId) || (current === -1 ? usableWorkerItem(item.itemId) :
                    !!tower && (isTargetedEquipment(item.itemId) || isPointTargetedTowerEquipment(item.itemId) ||
                        isActiveTowerEquipment(item.itemId) || item.itemId === 'i235'));
                const transfer = () => {
                    setTouchMode(undefined);
                    options.cancel();
                    target = undefined;
                    carrying = item.id;
                    hoverPoint = undefined;
                    skillTooltip.hidden = true;
                    canvas.focus();
                    announce('');
                };
                const toggleAuto = tower && (isActiveTowerEquipment(item.itemId) || item.itemId === 'i276' || item.itemId === 'i281' || item.itemId === 'i325')
                    ? () => sendCommand({ type: 'set-auto-mode', towerId: tower.id, key: item.itemId, enabled: tower.autoModes?.[item.itemId] === false })
                    : undefined;
                node.oncontextmenu = event => {
                    event.preventDefault();
                    if (event.altKey && toggleAuto) toggleAuto();
                    else if (movable) transfer();
                };
                node.addEventListener('click', event => {
                    const touch = event instanceof PointerEvent && event.pointerType === 'touch';
                    if ((!touch && touchMode !== 'more') || (!movable && !toggleAuto && !usable)) return;
                    event.stopImmediatePropagation();
                    const more = touchMode === 'more';
                    setTouchMode(more ? 'more' : 'item');
                    if (movable) touchChoices.append(button('拿起', transfer), button('放到脚下', () => {
                        setTouchMode(undefined);
                        sendCommand({ type: 'drop-item', itemId: item.id });
                    }));
                    if (toggleAuto) touchChoices.append(button('切换自动使用', () => {
                        setTouchMode(undefined);
                        toggleAuto();
                    }));
                    if (!more && usable) touchChoices.append(button('使用', () => {
                        setTouchMode(undefined);
                        useItem(slot);
                    }));
                }, true);
            }
            inventory.append(node);
        }
        const grid = dock.querySelector('.twelve-slots')!;
        const focusedSkill = document.activeElement instanceof HTMLElement
            ? document.activeElement.closest<HTMLElement>('[data-skill]')?.dataset.skill : undefined;
        grid.replaceChildren();
        commands = [];
        const add = (label: string, action: () => void, disabled = false, id?: string, toggle?: () => void) => {
            commands.push(action);
            const node = button(label, action, disabled || !options.writable());
            node.dataset.command = label;
            const key = document.createElement('kbd');
            const hotkey = id ? skillKeys[id]?.[learning ? 'learn' : 'cast'] : commandKeys[label];
            key.textContent = hotkey?.toUpperCase() ?? '';
            if (hotkey) node.dataset.hotkey = hotkey;
            node.append(key);
            if (id) {
                painted(node, id, learning);
                node.dataset.skill = id;
                node.classList.toggle('auto', !learning && !!toggle && tower?.autoModes?.[id] !== false);
            }
            if (toggle) node.oncontextmenu = event => { event.preventDefault(); toggle(); };
            if (toggle && !learning) {
                node.classList.add('touch-secondary');
                node.addEventListener('click', event => {
                    if (touchMode !== 'more') return;
                    event.stopImmediatePropagation();
                    setTouchMode(undefined);
                    toggle();
                }, true);
            }
            grid.append(node);
            return node;
        };
        if (tower) {
            for (const skill of learnableSkills(tower.templateId).slice(0, 3)) {
                const rank = tower.hero?.ranks[skill.skillId] ?? 0;
                const required = tower.hero && learningLevel(tower.hero, tower.templateId, skill.skillId);
                const orb = rank && skill.skillId === 'A083' ? attackOrb(tower) : undefined;
                const spellId = activeHeroSkill(tower, skill.skillId);
                const castable = isCastableHeroSkill(spellId);
                const node = add(`${skill.name} ${rank}`, () => {
                    if (learning) {
                        sendCommand({ type: 'learn-skill', towerId: tower.id, skillId: skill.skillId });
                        learning = false;
                        lastRender = '';
                        return;
                    }
                    if (orb) {
                        aim({ kind: 'enemy', label: orb.name,
                            action: (_point, targetId) => ({ type: 'cast-flame-arrow', towerId: tower.id, targetId: targetId! }) });
                        return;
                    }
                    if (castable) {
                        const mode = heroSpellTargetMode(spellId);
                        if (mode === 'self')
                            sendCommand({ type: 'cast-hero', towerId: tower.id, skillId: spellId });
                        else
                            aim({ kind: mode === 'unit' ? 'enemy' : mode === 'ally' ? 'ally' : 'point', label: skill.name,
                                action: (point, id) => ({ type: 'cast-hero', towerId: tower.id, skillId: spellId,
                                    ...(mode === 'point' ? { point } : { targetId: id }) }) });
                    }
                }, learning ? !tower.hero || !tower.hero.points || required === undefined || tower.hero.level < required : !rank || !castable && !orb, learning ? skill.skillId : spellId, orb ?
                    () => sendCommand({ type: 'toggle-flame-arrows', towerId: tower.id }) :
                    castable ? () => sendCommand({ type: 'set-auto-mode', towerId: tower.id, key: skill.skillId,
                        enabled: skill.skillId === 'A091' ? tower.autoModes?.A091 !== true : tower.autoModes?.[skill.skillId] === false }) : undefined);
                if (orb) node.classList.toggle('auto', !learning && (tower.flameArrows ?? orb.defaultAuto));
                if (skill.skillId === 'A091') node.classList.toggle('auto', !learning && tower.autoModes?.A091 === true);
                node.title = `${skill.name} · ${castable || orb ? '主动' : '被动'} · ${rank ? `等级 ${rank}` : '未学习'}${required !== undefined ? `\n下一级需要英雄 ${required} 级` : ''}`;
                const ready = tower.heroSpellReady?.[skill.skillId as keyof typeof heroSpells] ?? tower.towerSpellReady?.[skill.skillId] ?? ((skill.skillId === 'A068' || skill.skillId === 'A149') ? tower.treeGrab?.readyUs : 0) ?? 0;
                if (!learning && ready > state.queue.nowUs) {
                    const timer = document.createElement('span');
                    timer.className = 'skill-cooldown';
                    timer.textContent = String(Math.ceil((ready - state.queue.nowUs) / 1000000));
                    node.append(timer);
                }
                if (learning && skill.skillId === 'A067')
                    node.title += `\n伤害 ${[0, 150, 275, 420, 650, 860, 1120][rank]} → ${[0, 150, 275, 420, 650, 860, 1120][Math.min(6, rank + 1)]}`;
                if (learning && skill.skillId === 'A069')
                    node.title += `\n累计攻击加成 ${rank * 90} → ${(rank + 1) * 90}`;
                const profile = heroSpells[skill.skillId as keyof typeof heroSpells];
                if (learning && skill.skillId === 'A238') {
                    const fixedDamage = (level: number) => level === 0 ? 0 : 1000 + 500 * level;
                    node.title += `\n固定伤害 ${fixedDamage(rank)} → ${fixedDamage(Math.min(rank + 1, 6))}，另计生命比例和击杀层数伤害`;
                } else if (learning && profile)
                    node.title += `\n伤害 ${profile.damage[Math.min(Math.max(0, rank - 1), profile.damage.length - 1)]} → ${profile.damage[Math.min(rank, profile.damage.length - 1)]}`;
            }
            if (!learning) for (const { id, rank, name } of doomAbilities(tower)) {
                const castable = isCastableHeroSkill(id);
                const auto = castable && heroAutoCastOrder.includes(id as keyof typeof heroSpells);
                const node = add(`${name} ${rank}`, () => {
                    if (!castable) return;
                    const mode = heroSpellTargetMode(id);
                    const action = { type: 'cast-hero' as const, towerId: tower.id, skillId: id };
                    if (mode === 'self') sendCommand(action);
                    else aim({ kind: mode === 'unit' ? 'enemy' : mode === 'ally' ? 'ally' : 'point', label: name,
                        action: (point, targetId) => ({ ...action, ...(mode === 'point' ? { point } : { targetId }) }) });
                }, !castable, id, auto ? () => sendCommand({ type: 'set-auto-mode', towerId: tower.id, key: id,
                    enabled: tower.autoModes?.[id] === false }) : undefined);
                const ready = tower.heroSpellReady?.[id as keyof typeof heroSpells] ?? 0;
                if (ready > state.queue.nowUs) {
                    const timer = document.createElement('span');
                    timer.className = 'skill-cooldown';
                    timer.textContent = String(Math.ceil((ready - state.queue.nowUs) / 1000000));
                    node.append(timer);
                }
            }
            if (tower.hero?.ranks.A106) {
                const cloud = add('雷云', () => aim({ kind: 'point', label: '雷云', action: point =>
                    ({ type: 'cast-hero', towerId: tower.id, skillId: 'A106', point }) }), learning, 'A106',
                    () => sendCommand({ type: 'set-auto-mode', towerId: tower.id, key: 'A106', enabled: tower.autoModes?.A106 === false }));
                const ready = tower.heroSpellReady?.A106 ?? 0;
                if (!learning && ready > state.queue.nowUs) {
                    const timer = document.createElement('span');
                    timer.className = 'skill-cooldown';
                    timer.textContent = String(Math.ceil((ready - state.queue.nowUs) / 1000000));
                    cloud.append(timer);
                }
            }
            if (!learning && tower.hero?.ranks.A225) {
                for (const [attribute, label] of [['AGI', '敏捷'], ['STR', '力量']] as const) {
                    const active = tower.morphShift?.attribute === attribute;
                    add(active ? '停止转' + label : '转为' + label, () => sendCommand({ type: 'toggle-morph', towerId: tower.id, attribute }),
                        false, attribute === 'AGI' ? active ? 'A227' : 'A226' : active ? 'A229' : 'A228');
                }
            }
            for (const ability of bearAbilities(tower)) {
                add(ability.name, () => sendCommand({ type: 'cast-tower', towerId: tower.id, skillId: ability.id }),
                    false, ability.id, ability.mana > 0 ? () => sendCommand({ type: 'set-auto-mode', towerId: tower.id,
                        key: ability.id, enabled: tower.autoModes?.[ability.id] === false }) : undefined);
            }
            if (!tower.hero)
                for (const spell of (towerSpells.get(tower.templateId) ?? []).slice(0, 3)) {
                    const name = towerLevels.get(tower.templateId)?.bindings.find(binding => binding.skillId === spell.id)?.name ?? spell.id;
                    const cast = { type: 'cast-tower' as const, towerId: tower.id, skillId: spell.id };
                    add(name, () => {
                        if (pointTowerSpell(spell.id)) aim({ kind: 'point', label: name, action: point => ({ ...cast, point }) });
                        else if (spell.effect.kind === 'bloodlust') aim({ kind: 'ally', label: name, action: (_point, targetId) => ({ ...cast, targetId }) });
                        else if (spell.effect.kind === 'purge' || spell.effect.kind === 'slow' || spell.effect.kind === 'boulder')
                            aim({ kind: 'enemy', label: name, action: (_point, targetId) => ({ ...cast, targetId }) });
                        else sendCommand(cast);
                    }, false, spell.id, () => sendCommand({ type: 'set-auto-mode', towerId: tower.id, key: spell.id, enabled: tower.autoModes?.[spell.id] === false }));
                }
            while (commands.length < 3)
                add('', () => { }, true);
            const learn = add(learning ? '返回' : '学习技能', () => { learning = !learning; lastRender = ''; }, !tower.hero);
            if (learning) setCommandIcon(learn, 'back', '退出技能学习');
            if (learning) {
                for (const skill of learnableSkills(tower.templateId).slice(3, 6)) {
                    const required = tower.hero && learningLevel(tower.hero, tower.templateId, skill.skillId);
                    add(skill.name, () => { sendCommand({ type: 'learn-skill', towerId: tower.id, skillId: skill.skillId }); learning = false; lastRender = ''; },
                        !tower.hero?.points || required === undefined || tower.hero.level < required, skill.skillId);
                }
            }
            setCommandIcon(add('攻击', () => aim({ kind: 'point', label: '攻击', action: (_point, targetId) =>
                orderSelection().flatMap((id): Action[] => {
                    const selected = unit(id);
                    if (targetId !== undefined && options.match()!.enemies.some(enemy => enemy.id === targetId))
                        return !selected ? [] : [selected.summon?.independent
                            ? { type: 'attack-with-wolf', unitId: id, targetId }
                            : { type: 'focus-target', towerId: id, targetId }];
                    if (id === -1 || selected?.summon?.independent) return [{ type: 'unit-order', unitId: id, order: 'attack-move', point: _point }];
                    return [];
                }) })), 'attack', '攻击／集火');
            const stop = add('停止', stopSelection);
            setCommandIcon(stop, 'stop', '停止');
            add('驻守', () => { for (const id of orderSelection()) sendCommand({ type: 'unit-order', unitId: id, order: 'hold' }); });
            if (tower.summon?.independent) add('巡逻', () => aim({ kind: 'point', label: '巡逻', action: point =>
                orderSelection().filter(id => id === -1 || unit(id)?.summon?.independent).map(unitId => ({ type: 'unit-order', unitId, order: 'patrol', point })) }));
            add('升级', () => sendCommand({ type: 'upgrade-tower', towerId: tower.id }), !towerLevels.get(tower.templateId)?.upgrade);
            add('回收', () => {
                if (tower.hero && !tower.pending) {
                    if ((tower.life?.hp ?? 1) <= 0) return;
                    const now = performance.now();
                    if (recycleConfirmation?.towerId !== tower.id || now - recycleConfirmation.at > 500) {
                        recycleConfirmation = { towerId: tower.id, at: now };
                        announce('再次点击回收以确认');
                        return;
                    }
                }
                recycleConfirmation = undefined;
                sendCommand({ type: tower.pending ? 'cancel-construction' : 'recycle-tower', towerId: tower.id });
            });
        }
        else if (current === -1) {
            if (workerMenu) {
                if (workerMenu === 'build') {
                    for (const source of get('builds').querySelectorAll<HTMLButtonElement>('button')) {
                        add(source.textContent!, () => {
                            source.click();
                            workerMenu = undefined;
                            lastRender = '';
                            canvas.focus();
                        }, source.disabled);
                    }
                } else {
                    const cards = state.cards.filter(card => card.slot !== null);
                    const pages = Math.max(1, Math.ceil(cards.length / 9));
                    cardPage = Math.min(cardPage, pages - 1);
                    for (const card of cards.slice(cardPage * 9, cardPage * 9 + 9)) {
                        const node = add(cardTemplates.get(card.card)!.name, () => {
                            options.placeCard(card.id, card.card);
                            workerMenu = undefined;
                            lastRender = '';
                            canvas.focus();
                        });
                        painted(node, card.card);
                    }
                    if (pages > 1) {
                        add('上一页', () => { cardPage--; lastRender = ''; }, cardPage === 0);
                        add('下一页', () => { cardPage++; lastRender = ''; }, cardPage === pages - 1);
                    }
                }
                const back = add('返回', () => { workerMenu = undefined; lastRender = ''; });
                setCommandIcon(back, 'back', '返回工人指令');
            } else {
                const build = add('建造', () => {
                    options.refreshManagement();
                    workerMenu = 'build';
                    lastRender = '';
                });
                setCommandIcon(build, 'build');
                add('塔卡', () => { workerMenu = 'cards'; cardPage = 0; lastRender = ''; });
                add('抽卡', () => open('抽卡'));
                add('天赋', () => open('工人天赋'));
                const move = add('移动', () => aim({ kind: 'point', label: '移动工人', action: point => ({ type: 'move-worker', point }) }));
                setCommandIcon(move, 'move');
                setCommandIcon(add('停止', stopSelection), 'stop');
                add('驻守', () => { for (const unitId of orderSelection()) sendCommand({ type: 'unit-order', unitId, order: 'hold' }); });
                add('巡逻', () => aim({ kind: 'point', label: '巡逻', action: point =>
                    orderSelection().filter(id => id === -1 || unit(id)?.summon?.independent).map(unitId => ({ type: 'unit-order', unitId, order: 'patrol', point })) }));
                add('能量圈', () => select(circleId));
            }
        }
        while (grid.children.length < 12) {
            const empty = document.createElement('div');
            empty.className = 'empty-command';
            grid.append(empty);
        }
        if (current === -1 && workerMenu) {
            const keys = 'qwerasdfzxc';
            const entries = grid.querySelectorAll<HTMLButtonElement>('button:not([data-command="返回"])');
            entries.forEach((node, index) => {
                node.dataset.hotkey = keys[index];
                node.querySelector('kbd')!.textContent = keys[index].toUpperCase();
            });
        }
        // One description path covers learned, unlearned, borrowed and tower skills.
        for (const node of grid.querySelectorAll<HTMLButtonElement>('[data-skill]')) {
            const id = node.dataset.skill!;
            const rank = tower?.hero?.ranks[id] ?? (/^A22[6-9]$/.test(id) ? tower?.hero?.ranks.A225 : undefined) ?? doomAbilities(tower!).find(ability => ability.id === id)?.rank ?? 0;
            const binding = towerLevels.get(tower!.templateId)?.bindings.find(skill => skill.skillId === id);
            const description = (skillDescriptions as Record<string, { effect: string; ranks: Record<string, string> }>)[id];
            const level = Math.max(1, rank);
            const profile = heroSpells[id as keyof typeof heroSpells];
            const spell = towerSpells.get(tower!.templateId)?.find(spell => spell.id === id);
            const bear = bearAbilities(tower!).find(ability => ability.id === id);
            const lines = [node.title || `${binding?.name ?? node.childNodes[0].textContent} · ${rank ? `等级 ${rank}` : tower!.hero ? '未学习' : '技能'}`];
            if (description) {
                lines.push(description.effect);
                if (description.ranks[level]) lines.push(`${rank ? '当前' : '1 级效果'}：${description.ranks[level]}`);
                if (learning && rank && description.ranks[rank + 1]) lines.push(`下一级：${description.ranks[rank + 1]}`);
            }
            if (profile) lines.push(`耗蓝 ${profile.mana[Math.min(level - 1, profile.mana.length - 1)]} · 冷却 ${profile.cooldown[Math.min(level - 1, profile.cooldown.length - 1)]} 秒 · 施法距离 ${profile.range}`);
            else if (spell) lines.push(`耗蓝 ${spell.cost} · 冷却 ${spell.cooldown} 秒`);
            else if (bear) lines.push(`耗蓝 ${bear.mana} · 冷却 ${bear.cooldown} 秒`);
            lines.push(`快捷键 ${node.querySelector('kbd')!.textContent}${node.oncontextmenu ? ' · 右键切换自动施法' : ''}`);
            node.dataset.tooltip = lines.filter(Boolean).join('\n\n');
            node.dataset.tooltipKey = `skill-${id}`;
            node.removeAttribute('title');
        }
        if (focusedSkill) grid.querySelector<HTMLButtonElement>(`[data-skill="${focusedSkill}"]`)?.focus({ preventScroll: true });
        if (focusedItem) inventory.querySelector<HTMLButtonElement>(`[data-tooltip-key="${focusedItem}"]`)?.focus({ preventScroll: true });
        refreshSkillTooltip();
        orderButton.disabled = !selection.length || !options.writable();
        moreButton.disabled = !dock.querySelector('.touch-secondary:not(:disabled)');
        const heroShortcuts = state.structures.filter(tower => tower.hero);
        const nextShortcutSignature = JSON.stringify([state.matchId, heroShortcuts.map(tower => [tower.id, tower.templateId])]);
        if (shortcutSignature !== nextShortcutSignature) {
            shortcutSignature = nextShortcutSignature;
            shortcuts.replaceChildren();
            for (const id of [-1, ...heroShortcuts.map(tower => tower.id)]) {
                const entry = unit(id);
                const node = button(id === -1 ? '工人' : towerLevels.get(entry!.templateId)!.name.replace(/<[^>]+>/g, ''), () => select(id));
                node.title = node.textContent!;
                node.setAttribute('aria-label', node.textContent!);
                node.onclick = event => select(id, event.shiftKey);
                painted(node, id === -1 ? 'nsha' : entry!.templateId);
                node.ondblclick = () => options.scene()?.focusAt(id === -1 ? options.match()!.worker : unit(id)!);
                shortcuts.append(node);
            }
        }
    }
    function objects(state: Match) {
        return [{ id: -1, kind: 'ally', point: state.worker }, { id: circleId, kind: 'ally', point: map.energyCircle }, ...state.structures.map(tower => ({ id: tower.id, kind: 'ally', point: tower })), ...(state.summons ?? []).filter(unit => unit.summon?.independent || unit.bear).map(unit => ({ id: unit.id, kind: 'ally', point: unit })), ...state.enemies.filter(enemy => canSeeEnemy(state, enemy)).map(enemy => ({ id: enemy.id, kind: 'enemy', point: enemy })), ...(state.inventory ?? []).filter(item => item.slot === null).map(item => ({ id: item.id, kind: 'item', point: item.point })), ...state.cards.filter(card => card.slot === null).map(card => ({ id: card.id, kind: 'card', point: card.point }))];
    }
    const local = (event: MouseEvent) => { const box = canvas.getBoundingClientRect(); return { x: event.clientX - box.left, y: event.clientY - box.top }; };
    function pick(event: MouseEvent) {
        const state = options.match(), scene = options.scene();
        if (!state || !scene)
            return;
        const point = local(event);
        const candidates = objects(state);
        for (const object of candidates) {
            if (object.id !== circleId && (object.kind === 'ally' || object.kind === 'enemy' || current !== -1 || target || carrying !== undefined)) continue;
            const bounds = markers.get('ground' + object.id)?.getBoundingClientRect();
            if (bounds && event.clientX >= bounds.left && event.clientX <= bounds.right &&
                event.clientY >= bounds.top && event.clientY <= bounds.bottom) return object;
        }
        const groundId = current === -1 && !target && carrying === undefined ? scene.groundItemAt(point) : undefined;
        if (groundId !== undefined) return candidates.find(object =>
            (object.kind === 'item' || object.kind === 'card') && object.id === groundId);
        return candidates.map(object => ({ ...object, screen: scene.screenAt(object.point) })).filter(object => Math.hypot(object.screen.x - point.x, object.screen.y - point.y) < 30).sort((a, b) => Math.hypot(a.screen.x - point.x, a.screen.y - point.y) - Math.hypot(b.screen.x - point.x, b.screen.y - point.y))[0];
    }
    canvas.addEventListener('click', event => {
        recycleConfirmation = undefined;
        if (suppressClick) {
            suppressClick = false;
            event.stopImmediatePropagation();
            return;
        }
        if (modal)
            return;
        shiftHeld = event.shiftKey || queueMode;
        subgroupOnly = event.ctrlKey;
        const hit = pick(event);
        const point = options.scene()?.pointAt(event);
        if (!point)
            return;
        if (touchMode === 'order') {
            event.stopImmediatePropagation();
            if (!queueMode) setTouchMode(undefined);
            issueOrder(hit, point);
            return;
        }
        if (carrying !== undefined && hit?.kind !== 'ally') {
            event.stopImmediatePropagation();
            if (!hit) {
                sendCommand({ type: 'drop-item', itemId: carrying, point });
                carrying = undefined;
                announce('已下达放置物品指令');
            } else announce('请选择友方单位，或点击空地放置物品。');
            return;
        }
        if (touchMode === 'more') return;
        if (target) {
            event.stopImmediatePropagation();
            if ((target.kind === 'enemy' && hit?.kind !== 'enemy') || (target.kind === 'ally' && (hit?.kind !== 'ally' || hit.id===-1))) {
                announce(target.kind === 'ally' ? '请选择友方目标' : '请选择敌方目标');
                return;
            }
            const actions = target.action(point, hit?.id);
            if (Array.isArray(actions) && actions.length === 0) announce("请选择敌方目标");
            for (const action of Array.isArray(actions) ? actions : [actions]) target.command = sendCommand(action);
            return;
        }
        if (options.placing())
            return;
        if (event.pointerType === 'touch' && current === -1 && options.writable() && (hit?.kind === 'item' || hit?.kind === 'card')) {
            issueOrder(hit, point);
            return;
        }
        if (hit?.kind === 'ally') {
            if (event.ctrlKey || event.detail === 2) selectSameType(hit.id, event.shiftKey || addSelection);
            else select(hit.id, event.shiftKey || addSelection);
        }
        else if (hit?.kind === 'enemy') {
            enemyId = hit.id;
            selection = [];
            current = -2;
            lastRender = '';
        }
    }, true);
    canvas.addEventListener('contextmenu', event => {
        event.preventDefault();
        if (modal || ('pointerType' in event && event.pointerType === 'touch'))
            return;
        shiftHeld = event.shiftKey;
        subgroupOnly = event.ctrlKey;
        if (target || carrying !== undefined || options.placing() || workerMenu || learning) {
            cancel();
            return;
        }
        const hit = pick(event);
        const point = options.scene()?.pointAt(event);
        if (point) issueOrder(hit, point);
    });
    function selectSameType(id: number, additive: boolean) {
        const state = options.match(), scene = options.scene();
        if (!state || !scene) return;
        const template = unit(id)?.templateId;
        const bounds = canvas.getBoundingClientRect();
        const same = objects(state).filter(object => object.kind === 'ally' &&
            (id === -1 ? object.id === -1 : !!template && unit(object.id)?.templateId === template)).filter(object => {
                const point = scene.screenAt(object.point);
                return point.x >= 0 && point.x <= bounds.width && point.y >= 0 && point.y <= bounds.height;
            }).map(object => object.id);
        selection = [...new Set([...(additive ? selection : []), ...same])].slice(0, 12);
        current = selection.includes(id) ? id : selection[0] ?? -2;
        enemyId = undefined;
        lastRender = '';
    }
    function issueOrder(hit: ReturnType<typeof pick>, point: Point) {
        const mobile = orderSelection().filter(id => id === -1 || unit(id)?.summon?.independent);
        for (const id of orderSelection()) {
            const tower = unit(id);
            const index = mobile.indexOf(id);
            const columns = Math.ceil(Math.sqrt(mobile.length));
            const destination = !hit && mobile.length > 1 ? {
                x: point.x + ((index % columns) - (columns - 1) / 2) * 64,
                y: point.y + (Math.floor(index / columns) - (Math.ceil(mobile.length / columns) - 1) / 2) * 64,
            } : point;
            if (hit?.kind === 'ally' && hit.id !== id && (id === -1 || tower?.summon?.independent))
                sendCommand({ type: 'unit-order', unitId: id, order: 'follow', targetId: hit.id });
            else if (id === -1)
                sendCommand(hit?.kind === 'item' ? { type: 'pick-up-item', itemId: hit.id } : hit?.kind === 'card' ? { type: 'pick-up-card', cardId: hit.id } : { type: 'move-worker', point: destination });
            else if (hit?.kind === 'enemy') {
                if (tower)
                    sendCommand(tower.summon?.independent ? { type: 'attack-with-wolf', unitId: id, targetId: hit.id } : { type: 'focus-target', towerId: id, targetId: hit.id });
            }
            else if (tower?.summon?.independent)
                sendCommand({ type: 'move-wolf', unitId: id, point: destination });
        }
    }
    const box = document.createElement('div');
    box.className = 'selection-box';
    box.hidden = true;
    overlay.append(box);
    canvas.addEventListener('pointerdown', event => { if (event.pointerType !== 'touch' && event.button === 0 && canvas.dataset.orbit !== 'true' && !target && !options.placing() && !modal)
        dragStart = local(event); });
    canvas.addEventListener('pointermove', event => { if (!dragStart)
        return; const end = local(event); if (Math.hypot(end.x - dragStart.x, end.y - dragStart.y) < 8)
        return; box.hidden = false; Object.assign(box.style, { left: Math.min(end.x, dragStart.x) + 'px', top: Math.min(end.y, dragStart.y) + 'px', width: Math.abs(end.x - dragStart.x) + 'px', height: Math.abs(end.y - dragStart.y) + 'px' }); });
    globalThis.addEventListener('pointerup', event => {
        if (dragStart && !box.hidden) {
            const end = local(event);
            const state = options.match(), scene = options.scene();
            if (state && scene) {
                const ids = objects(state).filter(object => object.kind === 'ally' && object.id !== circleId).filter(object => { const p = scene.screenAt(object.point); return p.x >= Math.min(end.x, dragStart!.x) && p.x <= Math.max(end.x, dragStart!.x) && p.y >= Math.min(end.y, dragStart!.y) && p.y <= Math.max(end.y, dragStart!.y); }).map(object => object.id);
                selection = (event.shiftKey || addSelection ? [...new Set([...selection, ...ids])] : ids).slice(0, 12);
                current = selection[0] ?? -2;
                enemyId = undefined;
                lastRender = '';
            }
            suppressClick = true;
        }
        dragStart = undefined;
        box.hidden = true;
    });
    globalThis.addEventListener('keydown', event => {
        if (document.querySelector('dialog[open]')) return;
        shiftHeld = event.shiftKey;
        subgroupOnly = event.ctrlKey;
        const typing = event.target instanceof HTMLInputElement || event.target instanceof HTMLSelectElement || event.target instanceof HTMLTextAreaElement;
        if (event.key === 'Escape') {
            event.preventDefault();
            event.stopImmediatePropagation();
            cancel();
            return;
        }
        if (typing)
            return;
        if (event.code === 'Space') {
            event.preventDefault();
            if (!modal) {
                const entry = current === -1 ? options.match()?.worker : current === circleId ? map.energyCircle : unit();
                if (entry) options.scene()?.focusAt(entry);
            }
            return;
        }
        if (modal)
            return;
        if (event.repeat) return;
        if (event.key === 'Tab') {
            recycleConfirmation = undefined;
            event.preventDefault();
            if (selection.length) {
                const templates = [...new Set(selection.map(id => id === -1 ? 'worker' : unit(id)?.templateId))];
                const next = templates[(templates.indexOf(current === -1 ? 'worker' : unit()?.templateId) + (event.shiftKey ? templates.length - 1 : 1)) % templates.length];
                current = selection.find(id => (id === -1 ? 'worker' : unit(id)?.templateId) === next)!;
                lastRender = '';
            }
            return;
        }
        if (/^F[123]$/.test(event.key) || event.key === 'F8') {
            event.preventDefault();
            const id = event.key === 'F8' ? -1 : options.match()?.structures.filter(unit => unit.hero)[Number(event.key.slice(1)) - 1]?.id;
            if (id !== undefined) {
                const repeated = current === id;
                select(id);
                if (repeated) options.scene()?.focusAt(id === -1 ? options.match()!.worker : unit(id)!);
            }
            return;
        }
        const itemSlot = ['Numpad7', 'Numpad8', 'Numpad4', 'Numpad5', 'Numpad1', 'Numpad2'].indexOf(event.code);
        if (itemSlot >= 0) {
            event.preventDefault();
            dock.querySelectorAll<HTMLButtonElement>('.six-slots button')[itemSlot].click();
            return;
        }
        if (/^[0-9]$/.test(event.key) && !event.code.startsWith('Numpad')) {
            recycleConfirmation = undefined;
            event.preventDefault();
            if (event.ctrlKey)
                groups.set(event.key, [...selection]);
            else if (event.shiftKey) groups.set(event.key, [...new Set([...(groups.get(event.key) ?? []), ...selection])].slice(0, 12));
            else {
                selection = [...(groups.get(event.key) ?? [])].filter(id => id === -1 || !!unit(id));
                current = selection[0] ?? -2;
                enemyId = undefined;
                lastRender = '';
                if (lastGroup.key === event.key && performance.now() - lastGroup.at < 350) {
                    const entry = current === -1 ? options.match()?.worker : unit();
                    if (entry)
                        options.scene()?.focusAt(entry);
                }
                lastGroup = { key: event.key, at: performance.now() };
            }
            return;
        }
        const key = event.key.toLowerCase();
        if (event.altKey) {
            const index = itemKeys.indexOf(key);
            if (index >= 0) {
                event.preventDefault();
                dock.querySelectorAll<HTMLButtonElement>('.six-slots button')[index].click();
            }
            return;
        }
        const command = [...dock.querySelectorAll<HTMLButtonElement>('.twelve-slots button')].find(node => node.dataset.hotkey === key && !node.disabled);
        if (command) {
            event.preventDefault();
            command.click();
        }
    }, true);
    // Choosing build cards in the management window returns to the battlefield.
    for (const id of ['builds', 'cards', 'structures'])
        get(id).addEventListener('click', () => { if (options.placing())
            close(); });
    return {
        queuedInput: () => shiftHeld || queueMode,
        selectedBuyer: () => current === circleId ? circleId : unit()?.id,
        managementVisible: () => modal === '对局' || modal === '商店' || workerPanels.has(modal),
        update(state: Match | undefined) {
            if (!state)
                return;
            if (matchId !== state.matchId) {
                matchId = state.matchId;
                recycleConfirmation = undefined;
                selection = [-1];
                current = -1;
                enemyId = undefined;
                target = undefined;
                workerMenu = undefined;
                carrying = undefined;
                setTouchMode(undefined);
                groups.clear();
                if (groupDialog.open) groupDialog.close();
                queueMode = false; addSelection = false;
                queueButton.setAttribute('aria-pressed', 'false');
                selectButton.setAttribute('aria-pressed', 'false');
                openingShown = false;
                if (modal === openingPanel) close();
                lastRender = '';
                damageTimestamp = -1;
                damageAtTimestamp = 0;
                usesDamageEvents = false;
                for (const entry of floating) entry.node.remove();
                floating.length = 0;
            }
            battleStats.hidden = !!target || options.placing();
            drawMinimap(state);
            selection = selection.filter(id => id === -1 || id === circleId || unit(id));
            const tower = unit();
            if (current !== -1 && current !== circleId && !tower && enemyId === undefined) {
                current = selection[0] ?? -2;
                lastRender = '';
            }
            if (target?.command && state.commandResults[target.command]) {
                if (state.commandResults[target.command].ok) {
                    if (queueMode || shiftHeld) delete target.command;
                    else target = undefined;
                }
                else {
                    announce('目标无效或技能未就绪，请重新选择');
                    target.command = undefined;
                }
            }
            if (!openingShown && canChooseOpening(state)) {
                openingShown = true;
                open(openingPanel);
            } else if (openingShown && state.openingCard !== null) {
                openingShown = false;
                if (modal === openingPanel || modal === '对局') close();
                carrying = undefined;
                select(-1);
                showInventory(true);
            }
            if (modal === '商店') showPawn(state, ordinaryGoods.get(selectedGood)!.shop);
            const carriedBook = state.books?.find(book => book.id === carrying);
            const held = carrying === undefined ? undefined : state.inventory?.find(item => item.id === carrying) ??
                (carriedBook && { itemId: carriedBook.bookId });
            const prompt = target ? target.label + ' · 选择目标' : held ?
                (isBrokenSword(held.itemId) ? '选择能量圈吸魂' : '选择接收物品的单位') + ' · 点击空地放置' :
                touchMode === 'order' ? '点按地面、掉落物或敌人下令' :
                touchMode === 'more' ? '点按高亮技能或切换物品栏' : touchMode === 'item' ? '物品操作' : learning ? '选择要学习的技能' : '';
            if (touchPrompt.textContent !== prompt) touchPrompt.textContent = prompt;
            touchActions.hidden = !prompt;
            const range = tower && !tower.pending ? attackRange(state, tower) : 0;
            renderDock(state, range);
            const now = state.queue.nowUs;
            const activeWelfare = waves.find(wave => wave.welfareUs !== null && now >= wave.welfareUs && now < wave.welfareUs + 20_000_000);
            const welfareKey = `${state.matchId}:${activeWelfare?.number ?? ''}`;
            if (welfareKey !== welfareStarted) {
                welfareStarted = welfareKey;
                if (state.phase === 'running' && activeWelfare) announce('打金开始，持续 20 秒');
            }
            const nextWelfare = waves.find(wave => wave.welfareUs !== null && wave.welfareUs > now);
            const number = (amount: number) => Math.floor(amount).toLocaleString();
            const seconds = (until: number) => Math.max(0, Math.ceil((until - now) / 1_000_000));
            const running = state.phase === 'running';
            welfareStatus.textContent = running && activeWelfare ?
                `打金中 · 剩余 ${seconds(activeWelfare.welfareUs! + 20_000_000)} 秒 · 伤害 ${number(state.welfareDamage ?? 0)} · 预计 ${number(welfareGold(activeWelfare.number, (state.welfareDamage ?? 0) * (1 + .08 * (state.overdraftPoints ?? 0)), state.rulesMode ?? "personal"))} 金` :
                running && nextWelfare ? `第 ${nextWelfare.number} 波打金 · ${seconds(nextWelfare.welfareUs!)} 秒后` : '打金已结束';
            const result = state.welfareResult;
            const notice = running && activeWelfare ? '攻击金币怪获取金币' :
                result ? `第 ${result.wave} 波打金完成 · 伤害 ${number(result.damage)} · +${number(result.gold)} 金` : '';
            if (welfareNotice.textContent !== notice) welfareNotice.textContent = notice;
            welfareNotice.hidden = !notice;
            const rows = state.structures.filter(entry => !entry.pending && !entry.summon && !entry.bear)
                .map(entry => ({ id: entry.id, name: towerLevels.get(entry.templateId)?.name ?? entry.templateId,
                    dps: towerDps(state, entry.id), total: state.towerDamage?.[entry.id]?.total ?? 0 }))
                .sort((a, b) => b.dps - a.dps || b.total - a.total || a.id - b.id);
            const statisticsKey = JSON.stringify([state.matchId, Math.floor(now / 1_000_000), rows]);
            if (statisticsKey !== statisticsSignature) {
                statisticsSignature = statisticsKey;
                rankingBody.replaceChildren();
                const note = document.createElement('p');
                note.textContent = '近 1 秒 DPS / 累计伤害 · 含召唤与打金';
                rankingBody.append(note);
                for (const row of rows) {
                    const entry = button(`${row.name} #${row.id}　${number(row.dps)} / ${number(row.total)}`, () => select(row.id));
                    rankingBody.append(entry);
                }
                if (!rows.length) rankingBody.append('建塔后显示伤害统计');
            }
            const scene = options.scene();
            if (!scene)
                return;
            scene.showAttackRange(tower, range);
            const live = new Set<string>();
            const stack = new Map<string, number>();
            function groundMarker(id: number, point: Point, label: string, iconId?: string) {
                const key = 'ground' + id;
                live.add(key);
                let node = markers.get(key);
                if (!node) {
                    node = document.createElement('div');
                    node.className = 'ground-marker';
                    node.dataset.groundId = String(id);
                    node.textContent = label;
                    overlay.append(node);
                    markers.set(key, node);
                }
                if (iconId && node.dataset.iconId !== iconId) {
                    node.textContent = label;
                    prependOriginalIcon(node, iconId);
                    node.dataset.iconId = iconId;
                }
                node.classList.toggle('energy-marker', id === circleId);
                node.classList.toggle('selected', current === circleId && id === circleId);
                const p = scene!.screenAt(point);
                const position = `${point.x},${point.y}`;
                const index = stack.get(position) ?? 0;
                stack.set(position, index + 1);
                node.style.left = p.x + 'px';
                node.style.top = (p.y + 10 + index * 23) + 'px';
            }
            groundMarker(circleId, map.energyCircle, '能量圈');
            for (const item of state.inventory ?? []) {
                if (item.slot === null)
                    groundMarker(item.id, item.point, (eventBoxes.get(item.itemId) ?? items.get(item.itemId))!.name, item.itemId);
            }
            for (const card of state.cards) {
                if (card.slot === null) groundMarker(card.id, card.point, cardTemplates.get(card.card)!.name, card.card);
            }
            function refreshMarker(key: string, point: Point, ratio: number, enemy: boolean, selected: boolean, title: string) {
                live.add(key);
                let node = markers.get(key);
                if (!node) {
                    node = document.createElement('div');
                    node.className = 'unit-marker';
                    overlay.append(node);
                    markers.set(key, node);
                }
                const p = scene!.screenAt(point);
                node.style.left = p.x + 'px';
                node.style.top = p.y + 'px';
                node.classList.toggle('enemy', enemy);
                node.classList.toggle('selected', selected);
                node.style.setProperty('--hp', String(Math.max(0, ratio) * 100) + '%');
                if (node.title !== title) node.title = title;
            }
            refreshMarker('ally-1', state.worker, 1, false, selection.includes(-1), '工人');
            for (const tower of [...state.structures, ...(state.summons ?? []).filter(unit => unit.summon?.independent || unit.bear)]) {
                refreshMarker('ally' + tower.id, tower, tower.life ? tower.life.hp / tower.life.maximum : 1, false,
                    selection.includes(tower.id), towerLevels.get(tower.templateId)?.name ?? (tower.bear ? '熊灵' : '灵兽'));
            }
            for (const enemy of state.enemies) {
                if (canSeeEnemy(state, enemy)) refreshMarker('enemy' + enemy.id, enemy, enemy.hp / (enemy.maxHp ?? enemy.hp),
                    true, false, '工人');
            }
            for (const [key, node] of markers)
                if (!live.has(key)) {
                    node.remove();
                    markers.delete(key);
                }
            if (!usesDamageEvents && state.damageEvents) {
                usesDamageEvents = true;
                damageTimestamp = -1;
                damageAtTimestamp = 0;
            }
            let previousTimestamp = -1;
            let occurrence = 0;
            for (const hit of state.damageEvents ?? state.recentHits ?? []) {
                if (hit.atUs !== previousTimestamp) {
                    previousTimestamp = hit.atUs;
                    occurrence = 0;
                }
                occurrence++;
                // Worker views clone the history. Its order within one game
                // timestamp distinguishes even identical damage packets.
                if (hit.atUs < damageTimestamp || (hit.atUs === damageTimestamp && occurrence <= damageAtTimestamp))
                    continue;
                damageTimestamp = hit.atUs;
                damageAtTimestamp = occurrence;
                if (state.queue.nowUs - hit.atUs > 1000000)
                    continue;
                const node = document.createElement('span');
                node.className = 'live-damage';
                node.textContent = String(Math.round(hit.amount));
                const lane = floating.filter(entry => Math.hypot(entry.point.x - hit.x, entry.point.y - hit.y) < 100).length;
                overlay.append(node);
                floating.push({ node, point: hit, start: performance.now(), lane });
            }
            const animationNow = performance.now();
            for (let i = floating.length - 1; i >= 0; i--) {
                const entry = floating[i];
                const age = animationNow - entry.start;
                if (age > 1000) {
                    entry.node.remove();
                    floating.splice(i, 1);
                    continue;
                }
                const p = scene.screenAt(entry.point);
                entry.node.style.left = p.x + 'px';
                entry.node.style.top = (p.y - 15 - entry.lane * 23 - age * .05) + 'px';
                entry.node.style.opacity = String(Math.min(1, (1000 - age) / 250));
            }
        }
    };
}
