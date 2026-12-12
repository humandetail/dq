import { seatOf } from "./game/m2/coop.ts";
import { shops, shopUnlockWave, shopVisible, type Shop } from './game/m2/shops.ts';
import { marketCommands, panelCommands, pawnCommands, type MarketCommand } from './m2-market.ts';
import { masteryHeroes, masteryProgress, eliteRewards } from "./game/m2/progression.ts";
import { isDivineBook } from "./game/m2/divine.ts";
import choiceRewards from "./game/v17/choice-rewards.json" with { type: "json" };
import itemDescriptions from "./game/v17/item-descriptions.json" with { type: "json" };
import skillDescriptions from "./game/v17/skill-descriptions.json" with { type: "json" };
import originalHotkeys from "./game/v17/hotkeys.json" with { type: "json" };
import originalUnitNames from "./game/v17/unit-names.json" with { type: "json" };
import originalBuffLabels from "./game/v17/buff-labels.json" with { type: "json" };
import { eventBoxes } from "./game/m2/event-boxes.ts";
import { cardTemplates, items, ordinaryGoods, shopGoods, prayerBooks, qualificationChains, recipes, summonCards, towerLevels } from './game/m2/content.ts';
import { waves } from './game/m2/waves.ts';
import { nearestSpawn } from './game/m2/pathfinding.ts';
import { welfareGold } from './game/m2/combat.ts';
import { learnableSkills, learningLevel } from './game/m2/hero.ts';
import { pointTowerSpell, pointTowerSpellRange, towerSpells } from './game/m2/tower-spells.ts';
import { heroSweepGeometry, stormHammerRadius, transverseSpellWave, pointSpellRadius, zoneGeometry, monkeyFormation, serpentWardRadius, marchGeometry, wildAxesGeometry, ghostFleetGeometry, calldownSlowRadius } from './game/m2/spell-geometry.ts';
import { heroAutoCastOrder, heroSpellTargetMode, isCastableHeroSkill, heroSpells, invokerSkillNames, invokerSequenceSkills } from './game/m2/hero-spells.ts';
import { hasScepter, combatAttributes, towerDps, heroSkins, heroSkinBase, activeHeroSkill, attackOrb, attackRange, bearAbilities, bloodlustTargets, canChooseOpening, canMoveItem, equipmentAllowed, freeItemSlot, itemOwner, canSeeEnemy, circleId, controlEquipmentTargets, doomAbilities, flameArrowTargets, heroAllySpellTargets, heroSpellTargets, isActiveTowerEquipment, isBrokenSword, isKnowledgeBook, isPointTargetedTowerEquipment, isTargetedEquipment, itemSaleQuote, qualified, relocationDestination, towerSpellTargets, transmuteTargets, usableWorkerItem, type Action, type Match } from './game/m2/match.ts';
import type { createM2Scene, M2TargetPreview, M2TargetShape } from './m2-scene.ts';
import { contains, map, terrainAllowsConstruction, type Point } from './game/m2/map.ts';
import './m2-command.css';
import { originalIconUrl, prependOriginalIcon, setCommandIcon } from './m2-icons.ts';
import { createM2Portrait } from './m2-portrait.ts';
import { appearanceChoice } from './game/m2/appearance.ts';
type Scene = Awaited<ReturnType<typeof createM2Scene>>;
type Unit = Match['structures'][number];
type Target = {
    action: (point: Point, id?: number) => Action | Action[];
    kind: 'point' | 'enemy' | 'ally';
    label: string;
    eligibleIds?: (state: Match) => readonly number[];
    preview?: (state: Match, point?: Point) => M2TargetPreview | undefined;
    command?: string;
};
const commandKeys: Record<string, string> = { '攻击': 'a', '停止': 's', '升级': 'u', '回收': 't', '学习技能': 'o', '建造': 'b', '塔卡': 'c', '抽卡': 'd', '天赋': 'f', '移动': 'm', '驻守': 'h', '巡逻': 'p', '能量圈': 'v', '闪烁': 'q', '传送': 'q', '一键出售': 'x', '更多': 'g' };
const skillKeys: Record<string, { cast?: string; learn?: string }> = originalHotkeys;
const itemKeys = ['q', 'w', 'e', 'a', 's', 'd'];
const explanations: Record<string, string> = {
    '商店': '点击地图上的商店购买物品。按住 Alt 显示店名。',
    '闪烁': '立即移动到指定地点。取消工人当前的移动指令。',
    '传送': '将能量圈移到指定地点。冷却 1 秒。',
    '一键出售': '出售目标周围 600 × 600 内的地面物品和塔卡，返还一半金币。冷却 3 秒。',
    '攻击': '点选敌人集火；可移动单位也可以点地面，沿途攻击遇到的敌人。',
    '停止': '停止当前指令和施法。',
    '驻守': '守住当前位置，不追击离开的敌人。',
    '巡逻': '点选目的地，在当前位置和目的地之间巡逻。',
    '移动': '点选地面，工人移动到目的地。触屏也可以直接点地面移动。',
    '升级': '消耗对应资源升级当前塔；升级期间无法执行其他操作。',
    '回收': '回收当前单位；建造或升级中则取消施工。英雄需再次点击确认。',
    '学习技能': '进入技能学习界面，选择技能消耗技能点；说明中可查看等级要求和下一级效果。',
    '建造': '选择要建造的塔，再点建造区的位置；工人到达后施工。',
    '塔卡': '查看工人携带的塔卡，选择卡片后点建造区放置。',
    '抽卡': '打开抽卡面板，查看资源消耗并抽取塔卡。',
    '天赋': '打开工人天赋面板，选择或升级天赋。',
    '能量圈': '选择能量圈，查看存放的物品；破损武器可放入吸魂。',
    '返回': '返回上一级指令。',
    '上一页': '查看上一页塔卡。',
    '下一页': '查看下一页塔卡。',
};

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
    let skinMenuOwner: number | undefined;
    let workerMenu: 'build' | 'cards' | 'more' | undefined;
    let cardPage = 0;
    let market: Shop | '商店' | '抽卡' | '天赋' | '奖励' | undefined;
    let marketPage = 0;
    let selling = false;
    let target: Target | undefined;
    let targetIds: Set<number> | undefined;
    let targetIdsAt = -Infinity;
    let carrying: number | undefined;
    let itemResult: { command: string; message: string } | undefined;
    let inspectedItemId: number | undefined;
    let modal = '';
    let touchMode: 'order' | 'more' | 'item' | 'help' | undefined;
    let matchId = '';
    let openingShown = false;
    let lastRender = '';
    let codexProgression = '';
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
    const clickSound = new Audio(new URL('./assets/original-map/audio/mouseclick1.wav', import.meta.url).href);
    const selectSound = new Audio(new URL('./assets/original-map/audio/subgroupselectionchange1.wav', import.meta.url).href);
    const soundControl = button('关闭操作音效', () => {
        const muted = !clickSound.muted;
        clickSound.muted = selectSound.muted = muted;
        soundControl.textContent = muted ? '开启操作音效' : '关闭操作音效';
        soundControl.setAttribute('aria-pressed', String(!muted));
    });
    soundControl.setAttribute('aria-pressed', 'true');
    get('battle-music').after(soundControl);
    document.addEventListener('click', event => {
        if (!event.isTrusted || clickSound.muted || !(event.target instanceof Element)) return;
        const node = event.target.closest('button, #field');
        if (!node) return;
        const audio = node.matches('#field, .shop-sign, .hero-shortcuts button') ? selectSound : clickSound;
        audio.volume = .32;
        audio.currentTime = 0;
        void audio.play().catch(() => { /* Browser audio permission is optional. */ });
    }, true);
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
    tools.querySelector('button')!.onclick = () => {
        if (options.match()?.workerHidden) open('商店');
        else visit('商店');
    };
    const vitalsButton = button('血蓝条', () => {
        const hidden = document.body.classList.toggle('hide-vitals');
        vitalsButton.setAttribute('aria-pressed', String(!hidden));
    });
    vitalsButton.id = 'toggle-vitals';
    vitalsButton.title = '显示或隐藏全部血蓝条';
    vitalsButton.setAttribute('aria-pressed', 'true');
    tools.append(vitalsButton);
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
    const shopSigns = shops.map(shop => {
        const sign = button(shop.name, () => visit(shop));
        sign.className = 'shop-sign';
        sign.dataset.shop = shop.id;
        sign.hidden = true;
        battlefield.append(sign);
        return { shop, sign };
    });
    const shortcuts = document.createElement('div');
    shortcuts.className = 'hero-shortcuts';
    toolbar.append(shortcuts, cameraTools, tools);
    const dock = document.createElement('section');
    dock.className = 'command-dock';
    const portrait = document.createElement('div');
    portrait.className = 'unit-portrait';
    const vitals = document.createElement('div');
    vitals.className = 'portrait-vitals';
    const health = document.createElement('span');
    const mana = document.createElement('span');
    vitals.append(health, mana);
    const portraitView = createM2Portrait(portrait, asset => options.scene()?.modelSource(asset));
    const unitBuffs = document.createElement('div');
    unitBuffs.className = 'unit-buffs';
    const buffDetails = document.createElement('div');
    buffDetails.className = 'unit-buff-details';
    buffDetails.hidden = true;
    let inspectedBuff: string | undefined;
    let buffOwner = '';
    dock.addEventListener('click', event => {
        if (event.target !== minimap && (event.target as HTMLElement).closest('button')?.dataset.command !== '回收') recycleConfirmation = undefined;
    }, true);
    dock.innerHTML = '<div class="selection-strip"></div><div class="dock-body"><section class="unit-info"></section><section class="unit-inventory"><h3>物品栏 <small>小键盘 7/8/4/5/1/2</small></h3><div class="six-slots"></div></section><section class="unit-commands"><h3>指令</h3><div class="twelve-slots"></div></section></div>';
    const minimap = document.createElement('canvas');
    minimap.className = 'command-minimap';
    minimap.width = 192; minimap.height = 192;
    minimap.tabIndex = 0;
    minimap.setAttribute('aria-label', '小地图：点击定位，右键下令');
    const mapTools = document.createElement('div');
    mapTools.className = 'minimap-tools';
    for (const [control, icon, label] of [
        ['zoom-in', 'zoom-in', '拉近镜头'], ['zoom-out', 'zoom-out', '拉远镜头'],
        ['view-top', 'overhead', '俯视'], ['view-oblique', 'oblique', '斜俯视'],
        ['reset-view', 'recenter', '复位视角'],
    ] as const) {
        const node = button(label, () => get(control).click());
        setCommandIcon(node, icon, label);
        mapTools.append(node);
    }
    dock.querySelector('.dock-body')!.prepend(minimap, mapTools, vitals);
    const minimapPoint = (event: MouseEvent): Point => {
        const rect = minimap.getBoundingClientRect();
        return { x: map.bounds.minX + Math.max(0, Math.min(1, (event.clientX - rect.left) / rect.width)) * (map.bounds.maxX - map.bounds.minX),
            y: map.bounds.maxY - Math.max(0, Math.min(1, (event.clientY - rect.top) / rect.height)) * (map.bounds.maxY - map.bounds.minY) };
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
    let minimapDrag = false;
    minimap.addEventListener('pointerdown', event => {
        if (event.button !== 0 || target || touchMode === 'order') return;
        minimapDrag = true;
        minimap.setPointerCapture(event.pointerId);
        options.scene()?.focusAt(minimapPoint(event));
    });
    minimap.addEventListener('pointermove', event => {
        if (minimapDrag) options.scene()?.focusAt(minimapPoint(event));
    });
    minimap.addEventListener('pointerup', () => { minimapDrag = false; });
    minimap.addEventListener('pointercancel', () => { minimapDrag = false; });
    minimap.addEventListener('lostpointercapture', () => { minimapDrag = false; });
    globalThis.addEventListener('blur', () => { minimapDrag = false; });
    let minimapAt = -1;
    function drawMinimap(state: Match) {
        if (performance.now() - minimapAt < 150) return;
        minimapAt = performance.now();
        const ctx = minimap.getContext('2d')!;
        const x = (value: number) => (value - map.bounds.minX) / (map.bounds.maxX - map.bounds.minX) * 192;
        const y = (value: number) => (map.bounds.maxY - value) / (map.bounds.maxY - map.bounds.minY) * 192;
        ctx.fillStyle = '#14251a'; ctx.fillRect(0, 0, 192, 192);
        const terrain = options.scene()?.minimapTerrain();
        if (terrain) ctx.drawImage(terrain, 0, 0, 192, 192);
        for (const shop of shops) {
            if (!shopVisible(shop, state)) continue;
            ctx.fillStyle = market === shop ? '#fff' : '#ffca59';
            ctx.fillRect(x(shop.x) - 1, y(shop.y) - 1, 3, 3);
        }
        for (const object of objects(state)) {
            ctx.fillStyle = object.kind === 'enemy' ? '#f06e53' : object.kind === 'ally' ? selection.includes(object.id) ? '#fff1aa' : '#8bce74' : '#e9bb54';
            ctx.fillRect(x(object.point.x) - 2, y(object.point.y) - 2, 4, 4);
        }
        if (state.partner) {
            ctx.fillStyle = '#64dfff';
            ctx.fillRect(x(state.partner.worker.x) - 3, y(state.partner.worker.y) - 3, 6, 6);
            for (const tower of state.structures) {
                if (tower.seat !== state.seat) ctx.fillRect(x(tower.x)-2, y(tower.y)-2, 4, 4);
            }
        }
        const footprint = options.scene()?.viewFootprint() ?? [];
        if (footprint.length) {
            ctx.strokeStyle = '#fff7ce'; ctx.lineWidth = 1.5;
            ctx.beginPath();
            footprint.forEach((point, index) => index === 0 ? ctx.moveTo(x(point.x), y(point.y)) : ctx.lineTo(x(point.x), y(point.y)));
            ctx.closePath(); ctx.stroke();
        }
        minimap.dataset.terrain = String(!!terrain);
        minimap.dataset.viewFootprint = JSON.stringify(footprint);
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
            selection = (groups.get(groupSelect.value) ?? []).filter(id => id === -1 || id === circleId || !!unit(id));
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
    const helpButton = button('说明', () => setTouchMode(touchMode === 'help' ? undefined : 'help'));
    helpButton.id = 'touch-help';
    helpButton.setAttribute('aria-pressed', 'false');
    touchTools.append(orderButton, inventoryButton, helpButton, extraButton, extraTools);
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
        if (!node || modal || dockBody.hidden || target || carrying !== undefined || touchMode || options.placing() ||
            node.dataset.buff !== undefined && node.dataset.buff === inspectedBuff) {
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
    const itemDialog = document.createElement('dialog');
    itemDialog.className = 'mobile-item-dialog';
    itemDialog.setAttribute('aria-label', '物品详情');
    document.body.append(itemDialog);
    function closeItemDialog() { itemDialog.close(); inspectedItemId = undefined; }
    itemDialog.addEventListener('close', () => { inspectedItemId = undefined; });
    itemDialog.addEventListener('click', event => {
        if (event.target === itemDialog) {
            const bounds = itemDialog.getBoundingClientRect();
            if (event.clientX < bounds.left || event.clientX > bounds.right || event.clientY < bounds.top || event.clientY > bounds.bottom) closeItemDialog();
        }
    });
    const saleShop = ordinaryGoods.values().next().value!.shop;
    function showItemDialog(slot: number, recipients = false) {
        const state = options.match()!;
        const owner = current === -1 ? undefined : current;
        const book = owner === undefined ? state.books?.find(entry => entry.slot === slot) : undefined;
        const item = state.inventory?.find(entry => entry.towerId === owner && entry.slot === slot) ??
            (book && { ...book, itemId: book.bookId, towerId: undefined });
        if (!item) { closeItemDialog(); return; }
        const movable = canMoveItem(item.itemId) && !itemOwner(state, owner)?.summon?.arcDouble;
        inspectedItemId = item.id;
        const name = (items.get(item.itemId) ?? eventBoxes.get(item.itemId) ?? prayerBooks.find(entry => entry.id === item.itemId))!.name;
        const heading = document.createElement('h2');
        heading.textContent = recipients ? `将${name}交给…` : name;
        const description = document.createElement('p');
        const materials = recipes.get(item.itemId);
        description.textContent = [(itemDescriptions as Record<string, string>)[item.itemId] ?? '',
            isBrokenSword(item.itemId) ? `吸魂进度 ${item.charges} / 1400` : item.itemId === 'i284' ? `BOSS魂魄 ${item.charges}/45` : item.charges > 0 ? `剩余充能 ${item.charges}` : '',
            materials ? `合成材料：${materials.map(id => items.get(id)!.name).join(' ＋ ')}` : '',
            movable ? '' : '不可转交或丢弃'].filter(Boolean).join('\n\n');
        description.hidden = recipients;
        itemDialog.setAttribute('aria-label', heading.textContent);
        const actions = document.createElement('div');
        actions.className = 'item-dialog-actions';
        const submit = (action: Action, message: string) => {
            const command = sendCommand(action);
            if (command) itemResult = { command, message };
            closeItemDialog();
        };
        if (recipients) {
            const source = itemOwner(state, owner) ?? state.worker;
            for (const id of [-1, circleId, ...state.structures.map(entry => entry.id), ...(state.summons ?? []).filter(entry => entry.bear).map(entry => entry.id)]) {
                const receiverId = id === -1 ? undefined : id;
                if (receiverId === owner) continue;
                const receiver = itemOwner(state, receiverId);
                const label = id === -1 ? '工人' : id === circleId ? '能量圈' : (receiver!.bear ? '熊灵' : towerLevels.get(receiver!.templateId)!.name).replace(/<[^>]+>/g, '');
                const capacity = receiver?.templateId === 'n208' ? 5 : 6;
                const used = state.inventory?.filter(entry => entry.towerId === receiverId && entry.slot !== null).length ?? 0;
                const free = capacity - used - (id === -1 ? state.cards.filter(entry => entry.slot !== null).length + (state.books?.filter(entry => entry.slot !== null).length ?? 0) : 0);
                const reason = receiver?.pending || itemOwner(state, owner)?.pending ? '建造或升级中' :
                    receiver?.summon?.arcDouble ? '不能取得物品' : freeItemSlot(state, receiver) === null ? '背包已满' :
                    receiver && !equipmentAllowed(state, item.itemId, receiver) ? '不符合装备条件' :
                    owner !== undefined && receiverId !== undefined && Math.hypot(source.x - receiver!.x, source.y - receiver!.y) > 1000 ? '距离太远' : '';
                const choice = button(`${label} · ${reason || `空位 ${free}/${capacity}`}`, () =>
                    submit({ type: 'transfer-item', itemId: item.id, towerId: receiverId }, `${name}已交给${label}`), !!reason || !options.writable());
                choice.dataset.receiverId = String(id);
                const portrait = document.createElement('span');
                portrait.className = 'item-recipient-portrait';
                painted(portrait, receiver?.templateId ?? 'w001');
                choice.prepend(portrait);
                actions.append(choice);
            }
            actions.append(button('返回物品', () => showItemDialog(slot)));
        } else {
            const tower = itemOwner(state, owner);
            const usable = current !== circleId && (isDivineBook(item.itemId) || isKnowledgeBook(item.itemId) || prayerBooks.some(entry => entry.id === item.itemId) ||
                (current === -1 ? usableWorkerItem(item.itemId) : isTargetedEquipment(item.itemId) || isPointTargetedTowerEquipment(item.itemId) || isActiveTowerEquipment(item.itemId) || item.itemId === 'i235'));
            const rewards = (choiceRewards.items as Record<string,string[]>)[item.itemId];
            if (rewards) {
                const minimumWave = item.itemId === 'i299' ? 19 : item.itemId === 'i298' ? 21 : 0;
                for (const resultId of rewards) actions.append(button(items.get(resultId)!.name,
                    ()=>submit({type:'choose-item-reward',itemId:item.id,resultId},'已领取自选奖励'),
                    state.wave<minimumWave || !!state.itemRewardClaims?.includes(item.itemId)));
                if (state.wave<minimumWave) {const hint=document.createElement('p');hint.textContent=`第${minimumWave}波开放`;actions.append(hint);}
            } else if (item.itemId === 'i292' || item.itemId === 'i297') {
                const directions = item.itemId === 'i297' ? ['scepter'] as const : ['STR','AGI','INT','attack'] as const;
                for (const direction of directions) actions.append(button(direction === 'scepter' ? '觉醒神杖技能' : direction === 'attack' ? '觉醒：攻击 +500' : `觉醒：${direction} +100`,()=>{
                    closeItemDialog();
                    aim({kind:'ally',label:'选择30级且已突破的英雄',
                        eligibleIds:state=>state.structures.filter(unit=>unit.hero?.level===30 && !unit.pending && !unit.abyssHidden && qualified(state,unit.id)).map(unit=>unit.id),
                        action:(_point,id)=>({type:'awaken-hero',itemId:item.id,towerId:id!,direction})});
                }));
            } else if (item.itemId === 'i285') {
                const evolutions: Record<string,string[]> = {i132:['i350','i351'],i134:['i352','i353'],i263:['i354','i355','i356']};
                for (const sword of state.inventory!.filter(entry=>entry.slot===null && evolutions[entry.itemId])) {
                    for (const resultId of evolutions[sword.itemId]) actions.append(button(`${items.get(sword.itemId)!.name} → ${items.get(resultId)!.name}`,
                        ()=>submit({type:'evolve-sword',itemId:item.id,swordId:sword.id,resultId},'妖刀进化完成'),!!state.knifeUpgradeUsed));
                }
                if (!actions.childElementCount) {const hint=document.createElement('p');hint.textContent='将完美的妖刀放到地上后选择进化方向。';actions.append(hint);}
            } else if (item.itemId === 'y012' && current === -1) {
                for (const [index,flag] of (state.lanterns??[]).entries()) actions.append(button(`${index===0?'左':'右'}侧旗帜${flag.lit?' · 已挂灯笼':''}`,
                    ()=>submit({type:'use-item',itemId:item.id,targetId:flag.id},'挂上灯笼')));
            } else if (item.itemId === 'i329' && current === -1) {
                for (const sword of state.inventory!.filter(entry => isBrokenSword(entry.itemId)))
                    actions.append(button(`${items.get(sword.itemId)!.name} · ${sword.charges}/1400 → +100`,
                        () => submit({type:'use-item',itemId:item.id,targetId:sword.id},'注入魂魄')));
            } else if (item.itemId === 'i800' && tower) {
                actions.append(button('净化敌人', () => {closeItemDialog();useItem(slot);}));
                actions.append(button('净化友军', () => {
                    closeItemDialog();
                    aim({kind:'ally',label:'净化友军',eligibleIds:state=>[...state.structures,...(state.summons??[])].filter(unit=>!unit.abyssHidden && (unit.x-tower.x)**2+(unit.y-tower.y)**2<=700**2).map(unit=>unit.id),
                        action:(_point,id)=>({type:'cast-equipment',itemId:item.id,towerId:tower.id,targetId:id})});
                }));
            } else if (usable) actions.append(button('使用', () => { closeItemDialog(); useItem(slot); }));
            else {
                const passive = document.createElement('p');
                passive.textContent = item.itemId === 'i284' ? '放入能量圈吸取BOSS魂魄' : current === -1 && (isActiveTowerEquipment(item.itemId) || isTargetedEquipment(item.itemId) || isPointTargetedTowerEquipment(item.itemId)) ? '交给英雄后使用' :
                    isBrokenSword(item.itemId) ? '放入能量圈吸魂' : items.get(item.itemId)?.kind === '制作书' ? '集齐材料后自动合成' : '携带生效';
                actions.append(passive);
            }
            if (tower && (isActiveTowerEquipment(item.itemId) || ['i276', 'i281', 'i325'].includes(item.itemId))) {
                const enabled = tower.autoModes?.[item.itemId] !== false;
                const auto = button(`自动使用：${enabled ? '开' : '关'}`, () => submit({ type: 'set-auto-mode', towerId: tower.id, key: item.itemId, enabled: !enabled }, `${name}自动使用已${enabled ? '关闭' : '开启'}`));
                auto.setAttribute('aria-pressed', String(enabled));
                actions.append(auto);
            }
            if (movable && state.partner) actions.append(button('交给队友工人', () =>
                submit({ type: 'give-item', itemId: item.id }, `${name}已交给队友`)));
            if (movable) actions.append(button('交给…', () => showItemDialog(slot, true)),
                button('放到脚下', () => submit({ type: 'drop-item', itemId: item.id }, `${name}已放到脚下`)));
        }
        if (!recipients && !('bookId' in item)) {
            const quote = itemSaleQuote(state, item, saleShop);
            if (quote !== undefined) {
                const sell = button(`出售 · ${quote} 金`, () =>
                    submit({ type: 'sell-item', itemId: item.id, shop: saleShop }, `已出售${name}`), !options.writable());
                sell.dataset.sellItem = String(item.id);
                actions.append(sell);
            }
        }
        actions.append(button('关闭', closeItemDialog));
        itemDialog.replaceChildren(heading, description, actions);
        itemDialog.scrollTop = 0;
        if (!itemDialog.open) itemDialog.showModal();
    }

    function describeSlot(node: HTMLButtonElement) {
        if (touchMode !== 'help' && node.dataset.itemId) {
            if (target || carrying !== undefined || options.placing()) cancel();
            setTouchMode(undefined);
            showItemDialog(Array.from(node.parentElement!.children).indexOf(node));
            return;
        }
        const heading = document.createElement('h2');
        heading.textContent = node.dataset.tooltip?.split('\n')[0] ?? node.dataset.command ?? node.textContent!.replace(/Num[0-9]/g, '').trim();
        const description = document.createElement('p');
        const text = node.dataset.tooltip
            ? node.dataset.tooltip.split('\n').slice(1).join('\n').trim()
            : node.dataset.help ?? node.title;
        description.textContent = text.split('\n\n')
            .filter(line => !line.startsWith('快捷键') && !line.startsWith('右键拿起') && !line.startsWith('Shift＋右键') && !line.startsWith('Ctrl＋右键'))
            .join('\n\n').replace('左键选择目标使用 · 右键拿起交接或放置', '点“使用”后选择目标；点“交给…”转交物品。')
            .replace('点击施放 · Alt＋右键切换自动使用', '在物品详情中施放或切换自动使用。');
        const close = button('关闭', closeItemDialog);
        const actions = document.createElement('div');
        actions.className = 'item-dialog-actions';
        if (touchMode !== 'help' && !node.disabled) {
            actions.append(button(node.dataset.skill && !learning ? '施放' : heading.textContent, () => {
                closeItemDialog();
                node.click();
            }));
            if (node.dataset.autoToggle) {
                actions.append(button(`自动施法：${node.classList.contains('auto') ? '开' : '关'}`, () => {
                    closeItemDialog();
                    node.dispatchEvent(new MouseEvent('contextmenu', { cancelable: true }));
                }));
            }
        }
        actions.append(close);
        itemDialog.setAttribute('aria-label', '查看说明');
        itemDialog.replaceChildren(heading, description, actions);
        itemDialog.showModal();
    }

    const slotSelector = '.six-slots button, .twelve-slots button';
    // A native click needs the original control to survive from pointerdown through pointerup.
    let interaction: { pointerId: number; path: EventTarget[] } | undefined;
    function pressing(panel: Element) {
        return interaction?.path.includes(panel);
    }
    let press: PointerEvent | undefined;
    let holdTimer: number | undefined;
    let pendingTap: HTMLButtonElement | undefined;
    let tapTimer: number | undefined;
    let secondTap = false;
    let suppressTouchClick = false;
    function resetGesture() {
        clearTimeout(holdTimer);
        clearTimeout(tapTimer);
        press = undefined;
        pendingTap = undefined;
        secondTap = false;
    }
    globalThis.addEventListener('blur', () => {
        interaction = undefined;
        resetGesture();
    });
    globalThis.addEventListener('pointerdown', event => {
        if (event.isPrimary) interaction = { pointerId: event.pointerId, path: event.composedPath() };
        const node = event.target instanceof Element ? event.target.closest<HTMLButtonElement>(slotSelector) : null;
        const repeated = node === pendingTap;
        resetGesture();
        suppressTouchClick = false;
        if (event.pointerType !== 'touch') return;
        if (!event.isPrimary) {
            suppressTouchClick = true;
            return;
        }
        const surface = node ?? event.target;
        if (surface !== canvas && surface !== minimap && !node) return;
        if (touchMode === 'help' || touchMode === 'more' && node) return;
        if (node && ['返回', '上一页', '下一页', '商店', '抽卡', '天赋', '能量圈', '塔卡', '更多', '学习技能'].includes(node.dataset.command ?? '')) return;
        if (node && !node.dataset.goods && !node.dataset.skill && !node.dataset.itemId &&
            (!node.dataset.help || node.dataset.help === node.dataset.command)) return;
        secondTap = repeated;
        press = event;
        if (node && !node.oncontextmenu) return;
        holdTimer = globalThis.setTimeout(() => {
            suppressTouchClick = true;
            resetGesture();
            surface!.dispatchEvent(new MouseEvent('contextmenu', {
                bubbles: true, cancelable: true, button: 2, clientX: event.clientX, clientY: event.clientY,
            }));
        }, 450);
    }, true);
    globalThis.addEventListener('pointermove', event => {
        if (press && event.pointerId === press.pointerId &&
            Math.hypot(event.clientX - press.clientX, event.clientY - press.clientY) >= 8) {
            suppressTouchClick = true;
            resetGesture();
        }
    }, true);
    globalThis.addEventListener('pointercancel', event => {
        if (interaction?.pointerId === event.pointerId) interaction = undefined;
        resetGesture();
    }, true);
    globalThis.addEventListener('pointerup', event => {
        const released = interaction;
        if (released?.pointerId === event.pointerId) {
            globalThis.setTimeout(() => {
                if (interaction === released) interaction = undefined;
            }, 0);
        }
        if (event.pointerId !== press?.pointerId) return;
        const node = press.target instanceof Element ? press.target.closest<HTMLButtonElement>(slotSelector) : null;
        const execute = secondTap;
        resetGesture();
        if (!node) return;
        suppressTouchClick = true;
        if (execute) node.click();
        else {
            pendingTap = node;
            tapTimer = globalThis.setTimeout(() => {
                pendingTap = undefined;
                describeSlot(node);
            }, 320);
        }
    }, true);
    globalThis.addEventListener('click', event => {
        if (suppressTouchClick && event instanceof PointerEvent && event.pointerType === 'touch') {
            event.preventDefault();
            event.stopImmediatePropagation();
        }
    }, true);
    globalThis.addEventListener('contextmenu', event => {
        if (event instanceof PointerEvent && event.pointerType === 'touch') {
            event.preventDefault();
            event.stopImmediatePropagation();
        }
    }, true);
    dock.addEventListener('click', event => {
        if (touchMode !== 'help' || !(event.target instanceof Element)) return;
        const node = event.target.closest<HTMLButtonElement>(slotSelector);
        if (!node) return;
        event.stopImmediatePropagation();
        describeSlot(node);
    }, true);
    dock.addEventListener('contextmenu', event => {
        if (touchMode !== 'help') return;
        event.preventDefault();
        event.stopImmediatePropagation();
    }, true);
    function setTouchMode(mode: typeof touchMode) {
        if (mode && (target || carrying !== undefined || options.placing())) cancel();
        if (touchMode === 'help' || mode === 'help') lastRender = '';
        touchMode = mode;
        helpButton.setAttribute('aria-pressed', String(mode === 'help'));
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
    const invokerPanel = document.createElement('section');
    invokerPanel.id = 'invoker-sequence';
    aside.append(qualificationPanel, invokerPanel);
    const modeControls = document.querySelector('.mode-controls');
    if (modeControls) aside.append(modeControls);
    const sections = [...aside.children];
    const openingPanel = '选择开局英雄';
    const workerPanels = new Map([
        [openingPanel, get('opening')],
        ['工人建造', get('builds').closest('section')!],
        ['塔卡', get('cards').closest('section')!],
        ['抽卡', get('draws').closest('section')!],
        ['工人天赋', get('talents').closest('section')!],
        ['突破条件', qualificationPanel],
        ['序列施法', invokerPanel],
    ]);
    const sectionTab = new Map<Element, string>();
    for (const section of sections) {
        const name = section.querySelector('h2, summary')?.textContent ?? '';
        sectionTab.set(section, name === '商店' ? 'legacy' : ['神秘商店','挑战商店','英雄强化','自选兑换','SSR 兑换','开心转盘','聚灵塔','锻造台'].includes(name) ? '商店' : '对局');
    }
    sectionTab.set(qualificationPanel, '突破条件');
    sectionTab.set(invokerPanel, '序列施法');
    function showPawn(state: Match | undefined, shopName: string) {
        const writable = options.writable();
        const offers = state?.inventory?.flatMap(item => {
            const quote = itemSaleQuote(state, item, shopName);
            return quote === undefined ? [] : [{ item, quote }];
        }) ?? [];
        const signature = JSON.stringify([state?.matchId, shopName, writable, offers.map(({ item, quote }) => [item.id, item.towerId, quote])]);
        if (signature === pawnSignature || pressing(pawn)) return;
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
    let windowOpener: HTMLElement | undefined;
    function open(name: string) {
        if (openingRequired() && name !== openingPanel) return;
        if (!modal && document.activeElement instanceof HTMLElement) windowOpener = document.activeElement;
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
        if (market) visit(undefined);
        if (workerPanel || name === '对局' || name === '商店') options.refreshManagement();
        if (name === '商店' || name === openingPanel) {
            window.append(get('feedback'));
        } else {
            status.prepend(get('feedback'));
        }
        if (name === '商店') showShop();
        if (name === '图鉴') {
            codex.replaceChildren();
            const state=options.match();
            codexProgression = JSON.stringify(state?.progression);
            if (state?.progression) {
                const growth=state.progression;
                const summary=document.createElement('p');
                summary.textContent=`通用熟练度 ${growth.masteryPool} · 极限 ${growth.extremeCleared} · 精锐 ${growth.eliteCleared} · 无尽 ${growth.endlessBest} · 巨龙 ${growth.abyssBest}`;
                codex.append(summary);
                const portrait=document.createElement('label');
                const equipped=document.createElement('input');equipped.type='checkbox';equipped.checked=growth.firePortrait;
                equipped.disabled=!options.writable();
                equipped.onchange=()=>sendCommand({type:'set-mastery-portrait',enabled:equipped.checked});
                portrait.append(equipped,'使用火女头像 · 通关额外25通用熟练度');codex.append(portrait);
                for (const hero of masteryHeroes) {
                    const progress=masteryProgress(growth.heroMastery[hero.id] ?? 0);
                    const row=document.createElement('article');
                    row.textContent=`${hero.name} · 熟练度 ${progress.level}/10${progress.required?` · ${progress.points}/${progress.required}`:''}`;
                    row.append(button('提升熟练度',()=>{
                        sendCommand({type:'train-mastery',heroId:hero.id});
                    },!options.writable() || progress.level===10 || growth.masteryPool===0));
                    codex.append(row);
                }
                const rewards=document.createElement('details');
                const title=document.createElement('summary');title.textContent=`精锐奖励 ${growth.eliteItems.length}/54`;rewards.append(title);
                for (const reward of eliteRewards) {
                    const row=document.createElement('p');row.textContent=`${growth.eliteItems.includes(reward.id)?'已获得':'未获得'} · N${reward.level} ${reward.name} · ${reward.description}`;rewards.append(row);
                }
                codex.append(rewards);
            }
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
        if (windowOpener?.isConnected && windowOpener.getClientRects().length && !windowOpener.matches(':disabled')) windowOpener.focus();
        else canvas.focus();
        windowOpener = undefined;
    }
    backdrop.onclick = event => { if (event.target === backdrop)
        close(); };
    canvas.tabIndex = 0;
    const unit = (id = current) => [...(options.match()?.structures ?? []), ...(options.match()?.summons ?? [])].find(tower => tower.id === id);
    function selectedPoint() {
        if (current === -1) return options.match()?.worker;
        if (current === circleId) return options.match()?.circlePoint ?? map.energyCircle;
        return unit();
    }
    function visit(destination: typeof market, focus = false) {
        market = destination;
        marketPage = 0;
        selling = false;
        lastRender = '';
        if (!destination) return;
        if (target || options.placing()) options.cancel();
        target = undefined;
        carrying = undefined;
        skinMenuOwner = undefined;
        learning = false;
        workerMenu = undefined;
        setTouchMode(undefined);
        if (dockBody.hidden) collapseDock.click();
        showInventory(false);
        if (focus && typeof destination === 'object') options.scene()?.focusAt(destination);
        if (destination === '商店') options.scene()?.focusAt({ x: 0, y: 0 });
        canvas.focus();
    }
    function select(id: number, additive = false) {
        const state = options.match();
        if (state?.partner && id > 0 && seatOf(state, id) !== state.seat) {
            const ally = unit(id);
            if (ally) options.scene()?.focusAt(ally);
            return;
        }
        market = undefined;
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
        if (itemDialog.open) { closeItemDialog(); return; }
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
        if (market) {
            if (selling) selling = false;
            else visit(undefined);
            return;
        }
        if (workerMenu) {
            workerMenu = undefined;
            lastRender = '';
            return;
        }
        if (skinMenuOwner !== undefined) {
            skinMenuOwner = undefined;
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
    function confirmRecycle(tower: Unit) {
        if (!tower.hero) return true;
        if ((tower.life?.hp ?? 1) <= 0) return false;
        const now = performance.now();
        if (recycleConfirmation?.towerId === tower.id && now - recycleConfirmation.at <= 500) {
            recycleConfirmation = undefined;
            return true;
        }
        recycleConfirmation = { towerId: tower.id, at: now };
        announce('再次点击确认回收英雄');
        return false;
    }
    function aim(value: Target) {
        target = value;
        targetIdsAt = -Infinity;
        options.cancel();
        hoverPoint = undefined;
        skillTooltip.hidden = true;
        canvas.focus();
        announce('');
    }
    function heroTargetPreview(towerId: number, skillId: keyof typeof heroSpells): NonNullable<Target['preview']> {
        return (state, point) => {
            const caster = state.structures.find(entry => entry.id === towerId);
            if (!caster) return;
            const slot = skillId === 'A218' ? 'A217' : skillId;
            const rank = caster.hero?.ranks[slot] ?? doomAbilities(caster).find(ability => ability.id === skillId)?.rank ?? 1;
            const range = skillId === 'T312' ? [500, 1500, 2000, 2500][rank - 1] :
                skillId === 'A197' ? Infinity : heroSpells[skillId].range;
            const shapes: M2TargetShape[] = [];
            const relocating = skillId === 'T312' || skillId === 'A113' || skillId === 'A050' || skillId === 'A350';
            const strictTerrain = skillId === 'A113' || skillId === 'A350';
            if (point) {
                const distance = Math.hypot(point.x - caster.x, point.y - caster.y);
                const dx = distance ? (point.x - caster.x) / distance : 1;
                const dy = distance ? (point.y - caster.y) / distance : 0;
                const along = (forward: number, side = 0): Point => ({
                    x: caster.x + dx * forward - dy * side, y: caster.y + dy * forward + dx * side,
                });
                const sweep = heroSweepGeometry(skillId, rank);
                const radius = skillId === "A316" && hasScepter(state, caster) ? 600 : pointSpellRadius(skillId, rank, distance);
                if (sweep) shapes.push({ type: 'sweep', from: caster, to: point,
                    ...sweep, transverse: transverseSpellWave(skillId) });
                if (radius !== undefined) shapes.push({ type: 'circle', center: point, radius });
                if (skillId === 'A061' || skillId === 'A119' || skillId === 'A128')
                    shapes.push({ type: 'circle', center: point, radius: stormHammerRadius });
                if (skillId in zoneGeometry) {
                    const zone = zoneGeometry[skillId as keyof typeof zoneGeometry];
                    for (const offset of zone.distances)
                        shapes.push({ type: 'circle', center: along(offset), radius: zone.radius });
                }
                if (skillId === 'A152') shapes.push({ type: 'sweep', from: caster, to: point,
                    range: 700, radiusStart: 300, radiusEnd: 300 });
                if (skillId === 'A197') shapes.push({ type: 'circle', center: point, radius: calldownSlowRadius });
                if (skillId === 'A074') {
                    for (let index = 0; index < 24; index++) {
                        const side = -marchGeometry.halfWidth + marchGeometry.range * index / 23;
                        const from = { x: point.x - dx * marchGeometry.halfWidth - dy * side,
                            y: point.y - dy * marchGeometry.halfWidth + dx * side };
                        shapes.push({ type: 'sweep', from, to: { x: from.x + dx, y: from.y + dy },
                            range: marchGeometry.range, radiusStart: marchGeometry.radius, radiusEnd: marchGeometry.radius });
                    }
                }
                if (skillId === 'A214') {
                    const cross = along(wildAxesGeometry.range);
                    for (const side of [-wildAxesGeometry.turnOffset, wildAxesGeometry.turnOffset]) {
                        const turn = along(wildAxesGeometry.turnDistance, side);
                        for (const [from, to] of [[caster, turn], [turn, cross]]) shapes.push({
                            type: 'sweep', from, to, range: Math.hypot(to.x - from.x, to.y - from.y),
                            radiusStart: wildAxesGeometry.radius, radiusEnd: wildAxesGeometry.radius,
                        });
                    }
                }
                if (skillId === 'A079') for (const [count, ring] of monkeyFormation) {
                    for (let index = 1; index <= count; index++) {
                        const angle = 2 * Math.PI * index / count;
                        const ideal = { x: point.x + Math.cos(angle) * ring, y: point.y + Math.sin(angle) * ring };
                        const center = nearestSpawn(ideal, 1, 'ground');
                        shapes.push({ type: 'circle', center, radius: 20 });
                    }
                }
                if (skillId === 'A094') shapes.push({ type: 'circle', center: point, radius: serpentWardRadius });
                if (skillId === 'A082') {
                    const from = nearestSpawn({ x: point.x - dx * ghostFleetGeometry.startDistance, y: point.y - dy * ghostFleetGeometry.startDistance }, 0, 'ground');
                    shapes.push({ type: 'sweep', from, to: point, range: ghostFleetGeometry.range, radiusStart: ghostFleetGeometry.radius, radiusEnd: ghostFleetGeometry.radius });
                }
                if (relocating) {
                    const destination = skillId === 'A113' && !terrainAllowsConstruction(point) ? false :
                        relocationDestination(state, caster, point, !strictTerrain);
                    if (destination) shapes.push({ type: 'circle', center: destination, radius: caster.radius });
                }
                if (!shapes.length) shapes.push({ type: 'line', from: caster, to: point });
            }
            return { castRange: Number.isFinite(range) ? { center: caster, radius: range } : undefined,
                shape: shapes.length === 1 ? shapes[0] : { type: 'group', shapes }, buildOverlay: relocating,
                valid: !point || contains(map.bounds, point) && Math.hypot(point.x - caster.x, point.y - caster.y) <= range &&
                    (!relocating || (!strictTerrain || terrainAllowsConstruction(point)) &&
                        !!relocationDestination(state, caster, point, !strictTerrain)) };

        };
    }
    function holdSelection() {
        for (const unitId of orderSelection()) sendCommand({ type: 'unit-order', unitId, order: 'hold' });
    }
    function patrolSelection() {
        aim({ kind: 'point', label: '巡逻', action: point => orderSelection().filter(id => {
            const selected = unit(id);
            return id === -1 || selected?.abyssMobile || selected?.summon?.independent || selected?.summon?.mobile;
        }).map(unitId => ({ type: 'unit-order', unitId, order: 'patrol', point })) });
    }
    function stopSelection() {
        for (const id of orderSelection()) {
            const selected = unit(id);
            if (id === -1) sendCommand({ type: 'stop-worker' });
            else if (selected) {
                sendCommand((selected.abyssMobile || selected.summon?.independent || selected.summon?.mobile) ? { type: 'stop-wolf', unitId: id } : { type: 'focus-target', towerId: id });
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
        if (['i292','i297','i285','y012',...Object.keys(choiceRewards.items)].includes(item.itemId)) {showItemDialog(slot);return;}
        if (isDivineBook(item.itemId) || isKnowledgeBook(item.itemId)) {
            aim({kind:'ally',label:items.get(item.itemId)!.name,
                eligibleIds:state=>state.structures.filter(tower=>tower.hero && !tower.pending && !tower.abyssHidden).map(tower=>tower.id),
                action:(_point,id)=>({type:'use-book',itemId:item.id,towerId:id!})});
            return;
        }
        if (current === -1) {
            if (isBrokenSword(item.itemId))
                announce('放入能量圈吸魂');
            else if (item.itemId === 'i329') showItemDialog(slot);
            else if (item.itemId === 'i724')
                aim({ kind: 'ally', label: '巨魔飞斧转化', eligibleIds: state => state.structures.filter(unit => unit.templateId==='n182' && !unit.pending).map(unit => unit.id),
                    action: (_point, id) => ({ type: 'use-item', itemId: item.id, targetId: id }) });
            else if (item.itemId === 'i256')
                aim({ kind: 'enemy', label: '点金', eligibleIds: state => transmuteTargets(state).map(enemy => enemy.id),
                    action: (_point, id) => ({ type: 'use-item', itemId: item.id, targetId: id }) });
            else if (isPointTargetedTowerEquipment(item.itemId))
                announce('需要交接给可施法的塔');
            else
                sendCommand({ type: 'use-item', itemId: item.id });
            return;
        }
        if (isTargetedEquipment(item.itemId)) {
            const equipmentId = item.itemId;
            aim({ kind: 'enemy', label: items.get(equipmentId)!.name,
                eligibleIds: state => controlEquipmentTargets(state, current, equipmentId).map(enemy => enemy.id),
                action: (_point, id) => ({ type: 'cast-equipment', itemId: item.id, towerId: current, targetId: id }) });
        }
        else if (item.itemId === 'i234' || item.itemId === 'i236') {
            const radius = item.itemId === 'i234' ? 1000 : 1400;
            aim({ kind: 'point', label: items.get(item.itemId)!.name,
                preview: () => ({ valid: true, castRange: { center: unit()!, radius } }),
                action: point => ({ type: 'cast-equipment', itemId: item.id, towerId: current, point }) });
        }
        else if (isPointTargetedTowerEquipment(item.itemId) || item.itemId === 'i235')
            aim({ kind: 'point', label: items.get(item.itemId)!.name, action: point => item.itemId === 'i235' ? ({ type: 'place-scout-ward', itemId: item.id, towerId: current, point }) : ({ type: 'cast-equipment', itemId: item.id, towerId: current, point }) });
        else if (isActiveTowerEquipment(item.itemId))
            sendCommand({ type: 'cast-equipment', itemId: item.id, towerId: current });
        else
            announce('被动装备');
    }
    let statusAt = -Infinity;
    function updateDockStatus(state: Match) {
        if (performance.now() - statusAt < 100) return;
        statusAt = performance.now();
        const tower = unit();
        const enemy = state.enemies.find(entry => entry.id === enemyId);
        const life = enemy?.hp ?? tower?.life?.hp;
        const lifeMax = enemy?.maxHp ?? tower?.life?.maximum;
        const energy = enemy?.mana ?? tower?.mana;
        const energyMax = enemy?.manaMax ?? tower?.manaMaximum;
        for (const [bar, value, max] of [[health, life, lifeMax], [mana, energy, energyMax]] as const) {
            bar.hidden = value === undefined || !max;
            if (value !== undefined && max) {
                bar.textContent = `${Math.ceil(value)} / ${Math.ceil(max)}`;
                bar.style.setProperty('--fill', Math.min(100, value / max * 100) + '%');
            }
        }
        const owner = `${current}/${enemyId}`;
        if (owner !== buffOwner) { buffOwner = owner; inspectedBuff = undefined; }
        // Native buff art and labels come from units_commonabilitystrings.txt.
        // Durations are the simulator's current state; no inferred native effects are added.
        const timerEnd = (timerId: number | undefined) => timerId === undefined ? 0 :
            state.queue.pending.find(event => event.timerId === timerId)?.dueUs ?? 0;
        const statuses: { id: string; until: number; description: string; name?: string }[] = [
            { id: 'BPSE' as const, until: enemy?.stunUntilUs ?? tower?.stunnedUntilUs ?? 0, description: '受到眩晕控制。' },
            { id: 'Bblo' as const, until: tower?.bloodlust?.untilUs ?? (enemy?.speedBuff === 1.5 ? enemy.speedBuffUntilUs : 0) ?? 0,
                description: enemy ? '移动速度提高。' : '攻击速度提高。' },
            { id: 'B080' as const, until: tower?.spellImmunity?.untilUs ?? 0, description: '处于魔法免疫状态。' },
            { id: 'Bfro' as const, until: Math.max(enemy?.frost?.expiresUs ?? 0, enemy?.coldArrow?.expiresUs ?? 0, enemy?.dragonFrost?.expiresUs ?? 0), description: '受到冰霜减速。' },
            { id: tower?.godsStrength?.variant === 'A118' ? 'B129' : 'B046', until: tower?.godsStrength?.untilUs ?? 0, description: '攻击力提高。' },
            { id: 'B003', until: tower?.overpower?.untilUs ?? 0, description: '攻击速度提高。' },
            { id: 'B067', until: tower?.doomBloodlust?.untilUs ?? 0, description: '攻击速度提高。' },
            // The three accuracy variants share the original icon and label; recipient state does not store their source.
            { id: 'B057', until: Math.max(tower?.accuracySelfUntilUs ?? 0, tower?.accuracy?.untilUs ?? 0), description: '受到精准光环影响，攻击力提高。' },
            { id: 'B014', until: tower?.frenzyUntilUs ?? 0, description: '攻击速度提高。' },
            { id: enemy?.soulBurn?.itemId === 'i226' ? 'B050' : 'B049', until: enemy?.soulBurn?.untilUs ?? 0, description: '被沉默，承受灵魂燃烧效果。' },
            { id: 'B151', until: enemy?.doomCurse?.untilUs ?? 0, description: '受到末日影响，无法使用被封禁的技能。' },
            { id: 'B032', until: enemy?.corrosion?.untilUs ?? 0, description: '护甲降低。' },
            { id: 'BIcb', until: enemy?.nativeCorrosion?.untilUs ?? 0, description: '护甲降低。' },
            // Aven's Bpoi/Bpsd are the same visible poison state, with identical art and labels.
            { id: 'Bpoi', until: Math.max(enemy?.arcanePoisonUntilUs ?? 0, ...Object.values(enemy?.poison ?? {}).map(poison => poison.expiresUs),
                ...Object.values(enemy?.boarVenom ?? {}).map(venom => venom.untilUs)), description: '受到毒攻击效果。' },
            { id: 'BNht', until: enemy?.howlArmor?.expiresUs ?? 0, description: '护甲降低。' },
            { id: 'B103', until: enemy?.waveArmor?.expiresUs ?? 0, description: '护甲降低。' },
            { id: 'B005', until: tower?.enrageUntilUs ?? 0, description: '普通攻击附加伤害。' },
            { id: 'B052', until: tower?.runeBuffs?.i719 ?? 0, description: '物理伤害提高。' },
            { id: 'B053', until: tower?.runeBuffs?.i720 ?? 0, description: '法术伤害提高。' },
            { id: 'B051', until: tower?.runeBuffs?.i721 ?? 0, description: '攻击速度提高。' },
            { id: tower?.wispOverload?.buff === 'A142' ? 'B142' : tower?.wispOverload?.buff === 'A143' ? 'B143' : 'B113', until: tower?.wispOverload ? Infinity : 0, description: '过载已开启。' },
            { id: 'B060', until: tower?.focusFire?.untilUs ?? 0, description: '集中火力生效。' },
            { id: 'B163', until: timerEnd(tower?.empower?.timerId), description: '攻击力和分裂攻击得到强化。' },
            { id: 'B127', until: enemy?.lifeBreakSlowUs ?? 0, description: '移动速度降低。' },
            { id: 'B175', until: enemy?.overloadSlowUntilUs ?? 0, description: '移动速度降低80%。' },
            { id: 'B176', until: enemy?.doomTrack?.untilUs ?? 0, description: '被追踪。' },
            { id: 'B090', until: enemy?.bountyArmor?.untilUs ?? 0, description: '被追踪，护甲降低。' },
            { id: 'B100', until: enemy?.decrepifyUntilUs ?? 0, description: '处于衰老状态。' },
            { id: 'B173', until: enemy?.doomFrostUntilUs ?? 0, description: '受到冰霜减速。' },
            { id: 'B043', until: Object.keys(enemy?.doomPoison ?? {}).length ? Infinity : enemy?.axeBleed?.untilUs ?? 0, description: '持续受到伤害。' },
            { id: 'B149', until: enemy?.bristleGooSlow?.untilUs ?? 0, description: '移动速度降低。' },
            { id: 'B159', until: enemy?.searingChainsUntilUs ?? 0, description: '被炽热锁链束缚。' },
            { id: 'B216', until: enemy?.pitNetUntilUs ?? 0, description: '被怨念深渊束缚。' },
            { id: 'B215', until: enemy?.firestormBurn?.untilUs ?? 0, description: '持续受到火焰风暴伤害。' },
            { id: 'B136', until: enemy?.bearRootUntilUs ?? 0, description: '被缠绕，无法移动。' },
            { id: 'B138', until: enemy?.bearRoarUntilUs ?? 0, description: '受到野蛮咆哮控制。' },
            { id: 'B042', until: enemy?.doomRoarUntilUs ?? 0, description: '受到怒吼控制。' },
            { id: 'B116', until: enemy?.iceBindingUntilUs ?? 0, description: '被冰封。' },
            { id: 'B178', until: Math.max(enemy?.tideCorrosion?.untilUs ?? 0, enemy?.doomWave?.untilUs ?? 0), description: '受到巨浪影响，护甲和移动速度降低。' },
            { id: 'B132', until: enemy?.phantomSlow?.untilUs ?? 0, description: '移动和攻击速度降低。' },
            { id: 'B169', until: enemy?.calldownSlow?.untilUs ?? 0, description: '移动速度降低。' },
            { id: 'B174', until: enemy?.lichChainSlow?.untilUs ?? 0, description: '移动和攻击速度降低。' },
            { id: 'B218', until: enemy?.illuminateBlindUntilUs ?? 0, description: '受到致盲之光影响。' },
            { id: 'B168', until: enemy?.voidSlowUntilUs ?? 0, description: '移动速度降低。' },
            { id: 'Bslo', until: enemy?.nativeSlow?.untilUs ?? 0, description: '移动和攻击速度降低。' },
            { id: 'BCtc', until: enemy?.clapSlow?.untilUs ?? 0, description: '受到雷霆一击减速。' },
            { id: 'BOhx', until: enemy?.hexUntilUs ?? 0, description: '被妖术变形。' },
            { id: 'BUfa', until: enemy?.armorBuff?.value === 40 ? enemy.armorBuff.untilUs : 0, description: '护甲提高。' },
            { id: 'B020', until: enemy?.sprintUntilUs ?? 0, description: '移动速度提高。' },
            { id: 'B093', until: enemy?.evasionUntilUs ?? 0, description: '获得风行效果。' },
            { id: 'B028', until: enemy?.barrier?.hits !== undefined ? enemy.barrier.untilUs : 0, description: `折光护盾剩余 ${enemy?.barrier?.hits ?? 0} 次。` },
            { id: 'B095', until: enemy?.barrier?.damage !== undefined ? enemy.barrier.untilUs : 0, description: `护盾剩余 ${Math.ceil(enemy?.barrier?.damage ?? 0)}。` },
            { id: 'BOwk', until: enemy?.windwalk?.speed === 1.1 ? enemy.windwalk.endUs : 0, description: '处于疾步风状态。' },
            { id: 'BEme', until: enemy?.form ? Infinity : 0, description: '处于变身状态。' },
            { id: 'B023', until: tower?.weakAttackUntilUs ?? (current === -1 ? state.workerWeakUntilUs : current === circleId ? state.circleWeakUntilUs : 0) ?? 0, description: '处于虚弱状态。' },
            { id: 'B009', until: enemy?.wraithMarkUntilUs ?? 0, description: '受到冥火控制。' },
            { id: 'B001', until: enemy?.freezingFieldSlow ? Infinity : 0, description: '受到极寒领域减速。' },
            { id: 'B089', until: enemy?.shadowWindSlow ? Infinity : 0, description: '移动速度降低。' },
            { id: 'B161', until: enemy?.upheavalSlow !== undefined ? Infinity : 0, description: '受到剧变减速。' },
            { id: 'B013', until: tower?.strafeUntilUs ?? 0, description: '攻击速度提高。' },
            { id: 'B135', until: tower?.untouchable?.untilUs ?? 0, description: '攻击速度降低。' },
            { id: 'B182', until: tower?.thunderClap?.untilUs ?? 0, description: '受到重生减速。' },
            { id: 'B210', until: tower?.razorStormUntilUs ?? 0, description: '风暴之眼生效。' },
            { id: 'B172', until: tower?.fleetAura?.untilUs ?? 0, description: '受到朗姆酒影响。' },
            { id: 'B245', until: Math.max(0, ...Object.values(tower?.priestessBuffs?.A290 ?? {}).map(buff => buff.untilUs)), description: '跳跃光环提高攻击速度。' },
            ...[1,2,3,4,5,6].map(rank => ({ id: `B${245+rank}`,
                until: Math.max(0, ...Object.values(tower?.priestessBuffs?.A291 ?? {}).filter(buff => buff.rank === rank).map(buff => buff.untilUs)),
                description: `月之暗面提高${5*rank}%神圣伤害。` })),
            { id: 'B177', until: tower?.doomTotem?.untilUs ?? 0, description: '攻击得到强化。' },
            { id: 'B164', until: tower?.chakraToken?.untilUs ?? 0, description: '下一次技能获得查克拉魔法效果。' },
            { id: 'B167', until: tower?.chakraHasteUntilUs ?? 0, description: '查克拉魔法强化生效。' },
            { id: 'B144', until: enemy?.stormHammerMarkUntilUs ?? 0, description: '被风暴之锤标记。' },
            { id: 'B181', until: enemy?.doomUntilUs ?? 0, description: '受到冥火诅咒控制。' },
            { id: 'Bapl', until: Math.max(0, ...Object.values(enemy?.diseaseClouds ?? {}).map(cloud => cloud.expiresUs)), description: '持续受到疾病伤害。' },
            { id: 'Bprg', until: enemy?.purge?.endUs ?? 0, description: '受到净化减速。' },
            { id: 'Bmlt', until: enemy?.leashes?.length ? Infinity : 0, description: '被枷锁束缚。' },
            { id: 'B134', until: enemy?.duelLockUntilUs ?? tower?.duel?.untilUs ?? 0, description: '处于决斗。' },
            { id: 'BIrm', until: tower?.manaPotionUntilUs ?? 0, description: '持续恢复魔法。' },
            { id: 'B220', until: tower?.axeBloodlustUntilUs ?? 0, description: '攻击速度提高。' },
            { id: 'B137', until: tower?.bearFrenzyBonus ? Infinity : timerEnd(tower?.bearFrenzy?.timerId), description: '狂猛效果生效。' },
            { id: 'B048', until: tower?.treeGrab?.cleaveUntilUs ?? 0, description: '普通攻击获得额外分裂效果。' },
            { id: 'B031', until: timerEnd(tower?.dragonShape?.timerId), description: '处于古龙形态。' },
            { id: 'B102', until: timerEnd(tower?.alchemistShape?.timerId), description: '处于化学狂暴状态。' },
            { id: 'B154', until: timerEnd(tower?.lycanShape?.timerId), description: '处于狼人变身状态。' },
            // Script effects without a native BuffID remain text; no substitute buff art is invented.
            { id: 'overload', name: '超负荷', until: tower?.overload ? Infinity : 0, description: '下次普通攻击释放电能冲击。' },
            { id: 'flameGuard', name: '火焰壁垒', until: tower?.flameGuard ? Infinity : 0, description: '火焰壁垒持续生效。' },
            { id: 'pressTheAttack', name: '强攻', until: tower?.pressTheAttack?.untilUs ?? 0, description: '强攻效果生效。' },
            { id: 'divineEffects', name: '神书强化', until: Math.max(0, ...Object.values(tower?.divineEffects ?? {}).map(effect => effect.untilUs)), description: '神书触发的强化效果生效。' },
            { id: 'oracleEdict', name: '命运敕令', until: timerEnd(enemy?.oracleEdict?.timerId), description: '命运敕令生效。' },
            { id: 'doomWeave', name: '护甲削弱', until: enemy?.doomWeave?.untilUs ?? 0, description: '护甲降低。' },
            { id: 'bountyMark', name: '赏金标记', until: timerEnd(enemy?.bountyMark?.timerId), description: '被赏金标记。' },
            { id: 'bristleGooArmor', name: '鼻液减甲', until: enemy?.bristleGooArmor ? Infinity : 0, description: '粘稠鼻液降低护甲。' },
            { id: 'armorBuff', name: '护甲强化', until: enemy?.armorBuff?.value === 9999 ? enemy.armorBuff.untilUs : 0, description: '护甲提高。' },
            { id: 'windwalk', name: '隐形加速', until: enemy?.windwalk?.speed === 3 ? enemy.windwalk.endUs : 0, description: '处于隐形加速状态。' },
            { id: 'seal', name: '生命封印', until: enemy?.seal?.untilUs ?? 0, description: '部分生命被暂时封印。' },
            { id: 'spectreRefraction', name: '折射', until: tower?.spectreRefraction?.untilUs ?? 0, description: '折射效果生效。' },
            { id: 'lift', name: '被击飞', until: enemy?.torrentLift || enemy?.ravageLift || enemy?.impaleLift ? Infinity : 0, description: '无法移动。' },
            { id: 'nightHunter', name: '暗夜强化', until: tower?.nightHunter?.marks.length ? Infinity : 0, description: '暗夜状态强化生效。' },
            { id: 'oracleFlame', name: '涤罪之焰', until: timerEnd(enemy?.oracleFlame?.timerId), description: `涤罪之焰 ${enemy?.oracleFlame?.stacks ?? 0} 层。` },
            { id: 'quills', name: '刺针叠层', until: Object.keys(enemy?.quills ?? {}).length ? Infinity : 0, description: '受到刺针扫射叠层影响。' },
            { id: 'grave', name: '薄葬', until: enemy?.graveUntilUs ?? 0, description: '薄葬效果生效。' },
            { id: 'oraclePause', name: '无法行动', until: enemy?.oraclePauseUntilUs ?? 0, description: '受到控制，无法行动。' },
            { id: 'wispLink', name: '羁绊', until: tower?.wispLink || tower?.wispLinked ? Infinity : 0, description: '与精灵建立羁绊。' },
            { id: 'furySwipes', name: '怒意狂击', until: tower?.furySwipes?.untilUs ?? 0, description: `怒意狂击 ${tower?.furySwipes?.count ?? 0} 层。` },
            { id: 'razorStatic', name: '静电连接', until: tower?.razorStatic?.untilUs ?? 0, description: '静电连接效果生效。' },
            { id: 'doomDrain', name: '吸取强化', until: tower?.doomDrain?.untilUs ?? 0, description: '吸取带来的强化效果生效。' },
            { id: 'stoneGaze', name: '石化', until: enemy?.stoneGaze?.paused ? Infinity : 0, description: '被石化，无法行动。' },
            { id: 'innerVitality', name: '活血术', until: tower?.innerVitality ? Infinity : 0, description: '持续恢复生命。' },
        ];
        const effects = statuses.filter(effect => effect.until > state.queue.nowUs).map(effect => ({ ...effect,
            name: effect.name ?? (originalBuffLabels as Record<string, { Bufftip: string }>)[effect.id].Bufftip }));
        for (const child of [...unitBuffs.children]) {
            if (!effects.some(effect => effect.id === (child as HTMLElement).dataset.buff)) child.remove();
        }
        for (const effect of effects) {
            let node = unitBuffs.querySelector<HTMLButtonElement>(`[data-buff="${effect.id}"]`);
            if (!node) {
                node = button(effect.name, () => {
                    inspectedBuff = inspectedBuff === effect.id ? undefined : effect.id;
                    statusAt = -Infinity;
                    refreshSkillTooltip();
                });
                node.dataset.buff = effect.id;
                node.dataset.tooltipKey = `buff-${effect.id}`;
                if (originalIconUrl(effect.id)) painted(node, effect.id);
                else node.classList.add('text-buff');
                const duration = document.createElement('span');
                duration.className = 'buff-duration';
                node.append(duration);
                unitBuffs.append(node);
            }
            const remaining = Math.ceil((effect.until - state.queue.nowUs) / 1_000_000);
            const duration = Number.isFinite(remaining) ? `剩余 ${remaining} 秒` : '持续生效';
            node.dataset.tooltip = `${effect.name} · ${duration}\n\n${effect.description}`;
            node.setAttribute('aria-label', `${effect.name}，${duration}`);
            node.setAttribute('aria-expanded', String(inspectedBuff === effect.id));
            node.querySelector('.buff-duration')!.textContent = String(remaining);
            (node.querySelector('.buff-duration') as HTMLElement).hidden = !Number.isFinite(remaining);
        }
        const inspected = unitBuffs.querySelector<HTMLElement>(`[data-buff="${inspectedBuff}"]`);
        buffDetails.hidden = !inspected;
        if (inspected) buffDetails.textContent = inspected.dataset.tooltip!;
        for (const node of dock.querySelectorAll<HTMLElement>('[data-selection-id]')) {
            const entry = unit(Number(node.dataset.selectionId));
            for (const kind of ['health', 'mana'] as const) {
                const bar = node.querySelector<HTMLElement>('.selection-vital.' + kind)!;
                const value = kind === 'health' ? entry?.life?.hp : entry?.mana;
                const maximum = kind === 'health' ? entry?.life?.maximum : entry?.manaMaximum;
                bar.hidden = value === undefined || !maximum;
                if (value !== undefined && maximum) {
                    bar.style.setProperty('--vital', `${Math.max(0, Math.min(100, value / maximum * 100))}%`);
                    bar.setAttribute('aria-label', `${kind === 'health' ? '生命' : '魔法'} ${Math.ceil(value)} / ${Math.ceil(maximum)}`);
                }
            }
        }
        for (const node of dock.querySelectorAll<HTMLButtonElement>('[data-skill], [data-command=传送], [data-command=一键出售], .six-slots [data-item-id]')) {
            if (node.dataset.autoToggle === 'true') node.setAttribute('aria-pressed', String(node.classList.contains('auto')));
            const id = node.dataset.skill;
            let ready = 0;
            let mana = 0;
            let cooldown = 0;
            if (current === circleId && node.dataset.command === '传送') {
                ready = state.circleReadyUs ?? 0;
                cooldown = 1;
            } else if (current === circleId && node.dataset.command === '一键出售') {
                ready = state.saleReadyUs ?? 0;
                cooldown = 3;
            } else if (id && tower && !learning) {
                const slot = learnableSkills(tower.templateId).find(skill => activeHeroSkill(tower, skill.skillId) === id)?.skillId ?? id;
                const rank = tower.hero?.ranks[slot] ?? doomAbilities(tower).find(ability => ability.id === id)?.rank ?? 1;
                const heroSpell = heroSpells[id as keyof typeof heroSpells];
                const spell = towerSpells.get(tower.templateId)?.find(spell => spell.id === id);
                const bear = bearAbilities(tower).find(ability => ability.id === id);
                ready = tower.heroSpellReady?.[slot as keyof typeof heroSpells] ?? tower.towerSpellReady?.[id] ??
                    ((slot === 'A068' || slot === 'A149') ? tower.treeGrab?.readyUs : 0) ?? 0;
                mana = heroSpell ? heroSpell.mana[rank - 1] ?? heroSpell.mana[0] : spell?.cost ?? bear?.mana ?? 0;
                cooldown = heroSpell ? heroSpell.cooldown[rank - 1] ?? heroSpell.cooldown[0] : spell?.cooldown ?? bear?.cooldown ?? 0;
            } else if (node.dataset.itemId) {
                // These are the existing simulator's shared equipment clocks, not independent UI timers.
                const itemId = node.dataset.itemId;
                const clocks: Record<string, number | undefined> = tower ? {
                    i193: tower.necromancyReadyUs, i194: tower.necromancyReadyUs,
                    i195: tower.necromancyReadyUs, i196: tower.necromancyReadyUs,
                    i272: tower.mirrorReadyUs, i274: tower.mirrorReadyUs,
                    i224: tower.soulBurnReadyUs, i226: tower.soulBurnReadyUs,
                    i276: tower.controlEquipmentReady?.i276, i281: tower.controlEquipmentReady?.i281,
                    i325: tower.snowReadyUs, i255: tower.skullReadyUs,
                    i232: tower.blackKingBarReadyUs, i326: tower.manaPotionReadyUs,
                    i238: tower.soulRingReadyUs, i330: tower.demonflameReadyUs, i332: tower.demonflameReadyUs,
                    i207: tower.teleportReadyUs?.i207, i230: tower.teleportReadyUs?.i230, i234: tower.teleportReadyUs?.i234, i236: tower.teleportReadyUs?.i236,
                } : {};
                ready = clocks[itemId] ?? state.knowledgeReady?.[`${tower?.id ?? 'worker'}/${itemId}`] ?? 0;
            }
            const remaining = Math.max(0, ready - state.queue.nowUs);
            let timer = node.querySelector<HTMLElement>('.skill-cooldown');
            if (remaining > 0 && !timer) {
                timer = document.createElement('span');
                timer.className = 'skill-cooldown';
                node.append(timer);
            }
            if (timer) {
                timer.hidden = remaining === 0;
                const seconds = Math.ceil(remaining / 1_000_000);
                timer.textContent = String(seconds);
                timer.setAttribute('aria-label', `冷却 ${seconds} 秒`);
                timer.style.setProperty('--cooldown-angle', `${cooldown > 0 ? Math.min(1, remaining / 1_000_000 / cooldown) * 360 : 360}deg`);
            }
            const lacksMana = mana > (tower?.mana ?? 0) && !node.disabled;
            node.classList.toggle('lacks-mana', lacksMana);
            let label = node.querySelector<HTMLElement>('.mana-unavailable');
            if (lacksMana && !label) {
                label = document.createElement('span');
                label.className = 'mana-unavailable'; label.textContent = '缺魔';
                node.append(label);
            }
            if (label) label.hidden = !lacksMana;
        }
    }
    function renderDock(state: Match, range: number) {
        if (pendingTap || pressing(dock) || pressing(shortcuts) || pressing(aside)) return;
        const tower = unit();
        const enemy = state.enemies.find(enemy => enemy.id === enemyId);
        const equipped = state.inventory?.filter(item => item.slot !== null && item.towerId === (current === -1 ? undefined : current));
        const chain = qualificationChains.get(tower?.qualification ?? '');
        const breakthroughReady = !!tower?.hero && qualified(state, tower.id);
        const providers = chain ? state.structures.filter(provider =>
            chain.levels.some(level => level.id === provider.templateId) && (provider.life?.hp ?? 1) > 0) : [];
        if (skinMenuOwner !== current) skinMenuOwner = undefined;
        const signature = JSON.stringify([state.matchId, state.partner?.gold, state.partner?.population, state.abyss?.phase, state.appearance?.worker, selection, current, enemyId, learning, skinMenuOwner, workerMenu, cardPage,
            typeof market === 'object' ? market.id : market, marketPage, selling,
            current === circleId && [state.queue.nowUs < (state.circleReadyUs ?? 0), state.queue.nowUs < (state.saleReadyUs ?? 0)],
            market && [state.welfareGoldClaimed, state.appearance, tower?.templateId, state.fragments, state.mysteryRefreshClaims, state.scoreHeroClaimed, state.gold, state.lumber, state.wave, state.cards, state.shopRestock, state.mallHeroClaims, state.scoreShopClaimed, state.spentScore,
                state.mysteryStock, state.challengeStock, state.ownedChoiceClaims, state.talent, state.forgingTokens],
            tower?.hero,
            tower?.qualification, breakthroughReady, providers.map(provider => [provider.templateId, provider.pending]),
            modal === '突破条件' ? [state.cards, state.qualificationShopOpen] : null,
            tower?.templateId, tower?.autoModes, tower?.flameArrows, tower?.morphShift?.attribute, equipped,
            current === -1 ? [state.cards, state.books, state.gold, state.lumber] : null,
            options.writable(), range, enemy && Math.ceil(enemy.hp), tower?.life && Math.ceil(tower.life.hp), Math.floor(state.queue.nowUs / 1000000)]);
        if (signature === lastRender)
            return;
        lastRender = signature;
        statusAt = -Infinity;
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
            node.dataset.selectionId = String(id);
            node.setAttribute('aria-pressed', String(id === current));
            node.setAttribute('aria-label', node.textContent!);
            node.title = node.textContent!;
            painted(node, id === -1 ? appearanceChoice('worker', state.appearance?.worker)?.unitId ?? 'w001' : entry?.templateId ?? '');
            for (const kind of ['health', 'mana']) {
                const bar = document.createElement('span');
                bar.className = 'selection-vital ' + kind;
                node.append(bar);
            }
            node.ondblclick = () => options.scene()?.focusAt(id === -1 ? state.worker : id === circleId ? state.circlePoint ?? map.energyCircle : entry!);
            strip.append(node);
        }
        const info = dock.querySelector('.unit-info')!;
        const focusedBuff = document.activeElement instanceof HTMLElement ? document.activeElement.closest<HTMLElement>('[data-buff]')?.dataset.buff : undefined;
        info.replaceChildren();
        const detail = document.createElement('div');
        const title = document.createElement('h2');
        title.textContent = enemy ? (originalUnitNames as Record<string, string>)[enemy.unitId] ?? '敌方单位' : current === -1 ? '工人' : current === circleId ? '能量圈' : tower ? towerLevels.get(tower.templateId)?.name ?? (tower.bear ? '熊灵' : tower.templateId) : '未选择单位';
        detail.append(title);
        if (state.partner && current === -1) {
            const ally = button(`队友 · ${Math.floor(state.partner.gold)} 金 · ${state.partner.population}/${state.partner.populationLimit} 人口`,
                () => options.scene()?.focusAt(options.match()!.partner!.worker));
            ally.className = 'coop-ally';
            detail.append(ally);
        }
        if (state.endlessSelection && state.queue.nowUs >= state.endlessSelection.opensUs) {
            const choices = document.createElement('div');
            for (const wave of [1,50,100,150,200,250,300]) {
                choices.append(button(`无尽 ${wave} 波开始`, () => sendCommand({type:'select-endless-wave',wave}), !options.writable()));
            }
            detail.append(choices);
        }
        const stats = document.createElement('p');
        if (enemy)
            stats.textContent = `生命 ${Math.ceil(enemy.hp)} / ${Math.ceil(enemy.maxHp ?? enemy.hp)} · 速度 ${enemy.speed}` +
                (enemy.manaMax ? `\n魔法 ${Math.floor(enemy.mana)} / ${Math.floor(enemy.manaMax)}` : '');
        else if (tower) {
            const attributes = tower.hero ? combatAttributes(state, tower) : undefined;
            stats.textContent = `${tower.hero ? `等级 ${tower.hero.level} · 经验 ${tower.hero.xp} · 技能点 ${tower.hero.points}\n` : ''}${attributes ? `力量 ${Math.floor(attributes.STR)}　敏捷 ${Math.floor(attributes.AGI)}　智力 ${Math.floor(attributes.INT)}\n` : ''}射程 ${range}${tower.life ? ` · 生命 ${Math.ceil(tower.life.hp)}/${Math.ceil(tower.life.maximum)}` : ''}`;
        }
        else if (current === -1) {
            const cards = state.cards.filter(card => card.slot !== null);
            stats.textContent = cards.map(card => cardTemplates.get(card.card)!.name).join(' · ');
        }
        else if (current === circleId) {
            const sword = equipped?.filter(item => isBrokenSword(item.itemId)).sort((a, b) => a.slot! - b.slot!)[0];
            stats.textContent = sword ? `妖刀吸魂 ${sword.charges} / 1400` : '破损妖刀在这里吸魂';
        }
        if (tower?.mana !== undefined)
            stats.textContent += `\n魔法 ${Math.floor(tower.mana)}/${Math.floor(tower.manaMaximum ?? tower.mana)}`;
        const baseHero = tower?.hero ? heroSkinBase(tower.templateId) : undefined;
        const availableSkins = heroSkins.filter(skin => skin.from === baseHero);
        const choosingSkin = skinMenuOwner === current && availableSkins.length > 0;
        if (tower?.invoker?.sequence)
            stats.textContent += `\n序列下一项：${invokerSkillNames[invokerSequenceSkills[Number(tower.invoker.sequence[tower.invoker.sequenceIndex!])]]}`;
        const details = button('详情', () => open('对局'));
        setCommandIcon(details, 'info', '详情');
        if (tower) {
            stats.textContent += `\nDPS ${Math.floor(towerDps(state, tower.id)).toLocaleString()} · 累计 ${Math.floor(state.towerDamage?.[tower.id]?.total ?? 0).toLocaleString()}`;
            stats.title = 'DPS 为近 1 秒伤害；包含归属本塔的召唤伤害，打金按有效伤害统计';
        }
        detail.append(unitBuffs, buffDetails);
        detail.append(stats);
        if (state.abyss?.phase === 'preparing' && tower?.hero && !tower.pending)
            detail.append(button('选择深渊出战', () => sendCommand({type:'select-abyss-hero',towerId:tower.id}), !options.writable()));
        if (tower?.hero?.ranks.P100) detail.append(button('援助 · 解除负面状态',()=>aim({kind:'ally',label:'援助',
            eligibleIds:state=>heroAllySpellTargets(state,tower,'P100').map(unit=>unit.id),
            action:(_point,id)=>({type:'cast-hero',towerId:tower.id,skillId:'P100',targetId:id})}),!options.writable()));
        if (tower?.templateId === 'H068' || tower?.templateId === 'G102') {
            const sequence = button('序列施法', () => {
                const heading = document.createElement('h2');
                heading.textContent = '序列施法';
                const form = document.createElement('form');
                const label = document.createElement('label');
                label.textContent = '技能顺序 ';
                const input = document.createElement('input');
                input.name = 'invoker-sequence'; input.inputMode = 'numeric'; input.pattern = '[0-9]+'; input.required = true;
                input.value = tower.invoker?.sequence ?? ''; input.placeholder = '例如 135790';
                input.oninput = () => input.setCustomValidity(input.validity.patternMismatch ? '只输入 0–9。' : '');
                label.append(input);
                const apply = document.createElement('button');
                apply.type = 'submit'; apply.textContent = '应用'; apply.disabled = !options.writable();
                form.onsubmit = event => {
                    event.preventDefault();
                    sendCommand({ type: 'set-invoker-sequence', towerId: tower.id, sequence: input.value });
                    close();
                };
                const stop = button('停止序列', () => {
                    sendCommand({ type: 'set-invoker-sequence', towerId: tower.id, sequence: '' });
                    close();
                }, !options.writable() || !tower.invoker?.sequence);
                stop.type = 'button';
                const hint = document.createElement('p');
                hint.textContent = '按顺序循环施放。冷却或魔法不足时等待当前技能。';
                const table = document.createElement('table');
                for (let digit = 1; digit <= 10; digit++) {
                    const row = table.insertRow();
                    row.insertCell().textContent = String(digit % 10);
                    row.insertCell().textContent = invokerSkillNames[invokerSequenceSkills[digit % 10]];
                }
                form.append(label, apply, stop);
                invokerPanel.replaceChildren(heading, form, hint, table);
                open('序列施法');
                input.focus();
            });
            sequence.className = 'hero-qualification';
            detail.append(sequence);
        }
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
                exchange.textContent = `资格兑换${state.qualificationShopOpen ? '已开放' : '于第 15 波开放'}，消耗 5 张背包 R 卡（当前 ${materials}/5）。兑换对应塔卡后，建造并升级至 ${target}。`;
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
            if (card) node.dataset.help = '使用这张塔卡后，在建造区点选位置；工人到达后开始建造。';
            node.classList.toggle('touch-secondary', !!item);
            node.title = name + (item && isBrokenSword(item.itemId) ? '\n放入能量圈吸魂' : '') +
                (item && canMoveItem(item.itemId) && !tower?.summon?.arcDouble ? '\n右键拿起' : '');
            const iconId = book?.bookId ?? item?.itemId ?? card?.card;
            if (iconId) painted(node, iconId);
            if (item) {
                node.dataset.itemId = item.itemId;
                if (item.charges > 0 || isBrokenSword(item.itemId)) {
                    const charges = document.createElement('span');
                    charges.className = 'item-charges';
                    charges.textContent = String(item.charges);
                    charges.setAttribute('aria-label', `${isBrokenSword(item.itemId) ? '吸魂' : '剩余充能'} ${item.charges}`);
                    node.append(charges);
                }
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
                    canMoveItem(item.itemId) && !tower?.summon?.arcDouble ? '右键拿起后交给友方单位，或点击地面放置。' : '不可转交或丢弃');
                const quote = 'bookId' in item ? undefined : itemSaleQuote(state, item, saleShop);
                if (state.partner && canMoveItem(item.itemId)) lines.push('Ctrl＋右键交给队友工人');
                if (quote !== undefined) lines.push(`Shift＋右键出售 · ${quote} 金`);
                node.dataset.tooltip = lines.filter(Boolean).join('\n\n');
                node.removeAttribute('title');
                node.classList.toggle('auto', tower?.autoModes?.[item.itemId] !== false && isActiveTowerEquipment(item.itemId));
            }
            const key = document.createElement('kbd');
            key.textContent = ['Num7', 'Num8', 'Num4', 'Num5', 'Num1', 'Num2'][slot];
            node.append(key);
            if (item) {
                const movable = canMoveItem(item.itemId) && !tower?.summon?.arcDouble;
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
                if (toggleAuto) {
                    node.dataset.autoToggle = 'true';
                    node.classList.toggle('auto', tower!.autoModes?.[item.itemId] !== false);
                }
                node.oncontextmenu = event => {
                    event.preventDefault();
                    if (event.ctrlKey && state.partner && movable) sendCommand({ type: 'give-item', itemId: item.id });
                    else if (event.shiftKey) {
                        if ('bookId' in item || itemSaleQuote(state, item, saleShop) === undefined) announce('该物品不可出售');
                        else sendCommand({ type: 'sell-item', itemId: item.id, shop: saleShop, queued: false });
                    } else if (event.altKey && toggleAuto) toggleAuto();
                    else if (movable) transfer();
                };
                node.addEventListener('click', event => {
                    const touch = event instanceof PointerEvent && event.pointerType === 'touch';
                    if (touch) {
                        event.stopImmediatePropagation();
                        setTouchMode(undefined);
                        if (target || carrying !== undefined || options.placing()) cancel();
                        showItemDialog(slot);
                        return;
                    }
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
            node.dataset.help = explanations[label] ?? (workerMenu === 'build'
                ? '选择此塔后点选建造位置，工人到达后施工。按钮上显示建造所需资源。'
                : workerMenu === 'cards' ? '选择这张塔卡后，在建造区点选位置。' : label);
            if (label === '驻守') setCommandIcon(node, 'hold');
            if (label === '巡逻') setCommandIcon(node, 'patrol');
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
            if (toggle) {
                node.dataset.autoToggle = 'true';
                node.oncontextmenu = event => { event.preventDefault(); toggle(); };
            }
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
        dock.dataset.vendor = typeof market === 'object' ? market.id : '';
        const commandTitle = dock.querySelector('.unit-commands h3')!;
        commandTitle.textContent = '指令';
        dock.classList.toggle('shopping', !!market);
        if (market) {
            const buyer = current === circleId ? circleId : tower?.id;
            const vendor = typeof market === 'object' ? market : undefined;
            const name = vendor?.name ?? String(market);
            const stock: MarketCommand[] = [];
            const pawn = vendor ? pawnCommands(vendor, state, buyer, sendCommand) : [];
            if (market === '商店') {
                for (const shop of shops) {
                    if (!shopVisible(shop, state)) continue;
                    stock.push({ label: shop.name, icon: shop.id, run: () => visit(shop, true) });
                }
                stock.unshift({ label: '商品图鉴', run: () => open('商店') });
            } else {
                options.refreshManagement();
                if (vendor) stock.push(...(selling ? pawn : marketCommands(vendor, state, buyer, sendCommand)));
                else if (market === '奖励') stock.push(...panelCommands('wave-rewards'), ...panelCommands('worker-benefits'));
                else stock.push(...panelCommands(market === '天赋' ? 'talents' : 'draws'));
            }
            const canSell = pawn.length > 0 && !selling;
            const pageSize = stock.length > 11 || canSell ? 10 : 11;
            const pages = Math.max(1, Math.ceil(stock.length / pageSize));
            marketPage = Math.min(marketPage, pages - 1);
            const page = pages > 1 ? `  ${marketPage + 1}/${pages}` : '';
            commandTitle.textContent = (selling ? '出售' : name) + page;
            if (market === '天赋' && state.talent) stats.textContent = get('talents').querySelector('span')!.textContent;
            if (vendor) {
                const buyerName = buyer === circleId ? '能量圈' : tower ? title.textContent : '工人';
                title.textContent = vendor.name + page;
                stats.textContent = '购买单位：' + buyerName;
                if (vendor.id === 'w106' || vendor.id === 'w107') stats.textContent = '赛季收藏预览 · 未连接原平台';
                if (vendor.id === 'w120') stats.textContent = state.scoreShopClaimed ? '本局已购买' : '每局限购一件';
                if (vendor.id === 'w030') stats.textContent = get('forging-stock').querySelector('p')!.textContent;
                if (vendor.id === 'w101') stats.textContent = get('exchange-cost').textContent;
                if (vendor.id === 'w028') stats.textContent = get('kill-reward-stock').querySelector('p')!.textContent;
                if (vendor.id === 'w031') stats.textContent = get('lumber-mill').querySelector('span')?.textContent ?? '';
                const wave = shopUnlockWave(vendor.id, state);
                if (wave) stats.textContent = `第 ${wave} 波开放`;
                detail.replaceChildren(title, stats);
            }
            for (const entry of stock.slice(marketPage * pageSize, (marketPage + 1) * pageSize)) {
                const node = add(entry.label, entry.run, entry.disabled);
                if (entry.icon) {
                    painted(node, entry.icon);
                    if (market !== '商店') node.dataset.goods = entry.icon;
                }
                if (market === '商店' && !entry.icon) setCommandIcon(node, 'codex');
                node.dataset.tooltip = [entry.label, entry.help].filter(Boolean).join('\n\n');
                node.dataset.tooltipKey = 'market-' + commands.length;
            }
            if (pages > 1) painted(add('下一页', () => { marketPage = (marketPage + 1) % pages; }), 'i400');
            if (canSell && commands.length < 11) painted(add('出售', () => { selling = true; marketPage = 0; }), 'Asid');
            if (!stock.length) add(market === '天赋' ? '已学习' : '暂无商品', () => {}, true);
            setCommandIcon(add('返回', cancel), 'back', '返回指令');
        }
        else if (tower && baseHero && choosingSkin) {
            const choices = [{ choice: 'default', name: '默认皮肤', to: baseHero }, ...availableSkins];
            for (const skin of choices) {
                const active = skin.to === tower.templateId;
                const node = add(skin.name, () => {
                    skinMenuOwner = undefined;
                    sendCommand({ type: 'choose-skin', towerId: tower.id, choice: skin.choice });
                }, active || !!tower.pending);
                node.dataset.skin = skin.choice;
                node.setAttribute('aria-pressed', String(active));
                painted(node, skin.choice === 'default' ? baseHero : skin.choice);
            }
            const back = add('返回', () => { skinMenuOwner = undefined; });
            setCommandIcon(back, 'back', '返回英雄指令');
        }
        else if (tower) {
            const shownSkills = learnableSkills(tower.templateId).slice(0, tower.templateId === 'H068' || tower.templateId === 'G102' ? 4 : 3);
            const invokedSkills = learning ? [] : (tower.invoker?.slots ?? []).filter(isCastableHeroSkill)
                .map(skillId => ({ skillId, name: invokerSkillNames[skillId] }));
            for (const skill of [...shownSkills, ...invokedSkills]) {
                const rank = tower.hero?.ranks[skill.skillId] ?? 0;
                const required = tower.hero && learningLevel(tower.hero, tower.templateId, skill.skillId);
                const orb = rank && ['A083', 'A267', 'A274'].includes(skill.skillId) ? attackOrb(tower) : undefined;
                const spellId = activeHeroSkill(tower, skill.skillId);
                const castable = isCastableHeroSkill(spellId);
                const node = add(!learning && spellId === 'A261' ? '停止炙烤' : `${skill.name} ${rank}`, () => {
                    if (learning) {
                        sendCommand({ type: 'learn-skill', towerId: tower.id, skillId: skill.skillId });
                        learning = false;
                        lastRender = '';
                        return;
                    }
                    if (orb) {
                        aim({ kind: 'enemy', label: orb.name,
                            eligibleIds: state => (flameArrowTargets(state, tower.id) ?? []).map(enemy => enemy.id),
                            action: (_point, targetId) => ({ type: 'cast-flame-arrow', towerId: tower.id, targetId: targetId! }) });
                        return;
                    }
                    if (castable) {
                        const mode = heroSpellTargetMode(spellId);
                        if (mode === 'self')
                            sendCommand({ type: 'cast-hero', towerId: tower.id, skillId: spellId });
                        else
                            aim({ kind: mode === 'unit' ? 'enemy' : mode === 'ally' ? 'ally' : 'point', label: skill.name,
                                preview: heroTargetPreview(tower.id, spellId as keyof typeof heroSpells),
                                eligibleIds: mode === 'point' ? undefined : state => {
                                    const caster = state.structures.find(entry => entry.id === tower.id);
                                    return caster ? (mode === 'ally' ? heroAllySpellTargets(state, caster, spellId) :
                                        heroSpellTargets(state, tower.id, spellId as keyof typeof heroSpells)).map(entry => entry.id) : [];
                                },
                                action: (point, id) => ({ type: 'cast-hero', towerId: tower.id, skillId: spellId,
                                    ...(mode === 'point' ? { point } : { targetId: id }) }) });
                    }
                }, learning ? !tower.hero || !tower.hero.points || required === undefined || tower.hero.level < required : !rank || !castable && !orb, learning ? skill.skillId : spellId, orb ?
                    () => sendCommand({ type: 'toggle-flame-arrows', towerId: tower.id }) :
                    castable && !['A285', 'A286', 'A287', 'A288'].includes(skill.skillId) ? () => sendCommand({ type: 'set-auto-mode', towerId: tower.id, key: skill.skillId,
                        enabled: ['A091','A059'].includes(skill.skillId) ? tower.autoModes?.[skill.skillId] !== true : tower.autoModes?.[skill.skillId] === false }) : undefined);
                if (orb) node.classList.toggle('auto', !learning && (tower.flameArrows ?? orb.defaultAuto));
                if (skill.skillId === 'A091') node.classList.toggle('auto', !learning && tower.autoModes?.A091 === true);
                if (skill.skillId === 'A059') node.classList.toggle('auto', !learning && tower.autoModes?.A059 === true);
                node.title = `${skill.name} · ${castable || orb ? '主动' : '被动'} · ${rank ? `等级 ${rank}` : '未学习'}${required !== undefined ? `\n下一级需要英雄 ${required} 级` : ''}`;
                if (learning && skill.skillId === 'A067')
                    node.title += `\n伤害 ${[0, 150, 275, 420, 650, 860, 1120][rank]} → ${[0, 150, 275, 420, 650, 860, 1120][Math.min(6, rank + 1)]}`;
                if (learning && skill.skillId === 'A069')
                    node.title += `\n累计攻击加成 ${rank * 90} → ${(rank + 1) * 90}`;
                const profile = heroSpells[skill.skillId as keyof typeof heroSpells];
                if (learning && skill.skillId === 'A238') {
                    const fixedDamage = (level: number) => level === 0 ? 0 : 1000 + 500 * level;
                    node.title += `\n固定伤害 ${fixedDamage(rank)} → ${fixedDamage(Math.min(rank + 1, 6))}，另计生命比例和击杀层数伤害`;
                } else if (learning && profile && !['A247', 'A249', 'A258', 'A259', 'A260', 'A263', 'A265', 'A273', 'A269', 'A276', 'A268', 'A270', 'A285', 'A286', 'A287', 'A288'].includes(skill.skillId))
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
                        preview: heroTargetPreview(tower.id, id as keyof typeof heroSpells),
                        eligibleIds: mode === 'point' ? undefined : state => {
                            const caster = state.structures.find(entry => entry.id === tower.id);
                            return caster ? (mode === 'ally' ? heroAllySpellTargets(state, caster, id) :
                                heroSpellTargets(state, tower.id, id as keyof typeof heroSpells)).map(entry => entry.id) : [];
                        },
                        action: (point, targetId) => ({ ...action, ...(mode === 'point' ? { point } : { targetId }) }) });
                }, !castable, id, auto ? () => sendCommand({ type: 'set-auto-mode', towerId: tower.id, key: id,
                    enabled: tower.autoModes?.[id] === false }) : undefined);
            }
            if (tower.hero?.ranks.A106) {
                const cloud = add('雷云', () => aim({ kind: 'point', label: '雷云', preview: heroTargetPreview(tower.id, 'A106'), action: point =>
                    ({ type: 'cast-hero', towerId: tower.id, skillId: 'A106', point }) }), learning, 'A106',
                    () => sendCommand({ type: 'set-auto-mode', towerId: tower.id, key: 'A106', enabled: tower.autoModes?.A106 === false }));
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
                        if (pointTowerSpell(spell.id)) aim({ kind: 'point', label: name,
                            preview: (state, point) => {
                                const caster = state.structures.find(entry => entry.id === tower.id);
                                if (!caster) return;
                                const range = pointTowerSpellRange(spell.id), effect = spell.effect;
                                const shape: M2TargetPreview['shape'] = !point ? undefined : effect.kind === 'wave' ?
                                    { type: 'sweep', from: caster, to: point, range: effect.range, radiusStart: effect.radius, radiusEnd: effect.radius } :
                                    effect.kind === 'boulder' && effect.radius !== undefined ? { type: 'circle', center: point, radius: effect.radius } :
                                    { type: 'line', from: caster, to: point };
                                return { castRange: { center: caster, radius: range }, shape,
                                    valid: !point || contains(map.bounds, point) && Math.hypot(point.x - caster.x, point.y - caster.y) <= range };
                            }, action: point => ({ ...cast, point }) });
                        else if (spell.effect.kind === 'bloodlust') aim({ kind: 'ally', label: name,
                            eligibleIds: state => {
                                const caster = state.structures.find(entry => entry.id === tower.id);
                                return caster ? bloodlustTargets(state, caster).map(entry => entry.id) : [];
                            }, action: (_point, targetId) => ({ ...cast, targetId }) });
                        else if (spell.effect.kind === 'purge' || spell.effect.kind === 'slow' || spell.effect.kind === 'boulder')
                            aim({ kind: 'enemy', label: name, eligibleIds: state => {
                                const caster = state.structures.find(entry => entry.id === tower.id);
                                return caster ? towerSpellTargets(state, caster, spell.id).map(entry => entry.id) : [];
                            }, action: (_point, targetId) => ({ ...cast, targetId }) });
                        else sendCommand(cast);
                    }, false, spell.id, () => sendCommand({ type: 'set-auto-mode', towerId: tower.id, key: spell.id, enabled: tower.autoModes?.[spell.id] === false }));
                }
            while (commands.length < 3)
                add('', () => { }, true);
            const learn = add(learning ? '返回' : '学习技能', () => { learning = !learning; lastRender = ''; }, !tower.hero);
            if (!learning && availableSkins.length) {
                const skins = add('换肤', () => {
                    skinMenuOwner = tower.id;
                    announce('换肤后普通装备掉在脚边，资格物品保留。');
                }, !!tower.pending);
                painted(skins, 'S001');
            }
            if (learning) setCommandIcon(learn, 'back', '退出技能学习');
            else setCommandIcon(learn, 'learn');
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
                        return !selected ? [] : [(selected.abyssMobile || selected.summon?.independent || selected.summon?.mobile)
                            ? { type: 'attack-with-wolf', unitId: id, targetId }
                            : { type: 'focus-target', towerId: id, targetId }];
                    if (id === -1 || (selected?.abyssMobile || selected?.summon?.independent || selected?.summon?.mobile)) return [{ type: 'unit-order', unitId: id, order: 'attack-move', point: _point }];
                    return [];
                }) })), 'attack', '攻击／集火');
            const stop = add('停止', stopSelection);
            setCommandIcon(stop, 'stop', '停止');
            add('驻守', holdSelection);
            if (tower.abyssMobile || tower.summon?.independent || tower.summon?.mobile) add('巡逻', patrolSelection);
            const upgrade = towerLevels.get(tower.templateId)?.upgrade;
            const upgradeButton = add('升级', () => sendCommand({ type: 'upgrade-tower', towerId: tower.id }), !upgrade);
            if (upgrade) painted(upgradeButton, upgrade.to);
            const recycle = add('回收', () => {
                if (!tower.pending && !confirmRecycle(tower)) return;
                sendCommand({ type: tower.pending ? 'cancel-construction' : 'recycle-tower', towerId: tower.id });
            });
            if (tower.pending) setCommandIcon(recycle, 'close', '取消建造');
            else painted(recycle, 'A000');
        }
        else if (current === circleId) {
            painted(add('传送', () => aim({ kind: 'point', label: '传送',
                action: point => ({ type: 'blink-circle', point }) }), state.queue.nowUs < (state.circleReadyUs ?? 0)), 'J002');
            painted(add('一键出售', () => aim({ kind: 'point', label: '一键出售',
                preview: (_, point) => point && ({ valid: true, shape: {
                    type: 'sweep', from: { x: point.x - 300, y: point.y }, to: point,
                    range: 600, radiusStart: 300, radiusEnd: 300, transverse: true,
                } }),
                action: point => ({ type: 'sell-area', point }) }), state.queue.nowUs < (state.saleReadyUs ?? 0)), 'J099');
            painted(add('工人', () => select(-1)), 'w001');
            setCommandIcon(add('商店', () => visit('商店')), 'shop');
        }
        else if (current === -1) {
            if (workerMenu) {
                if (workerMenu === 'more') {
                    add('驻守', holdSelection);
                    add('巡逻', patrolSelection);
                    setCommandIcon(add('合成', () => open('合成')), 'combine');
                } else if (workerMenu === 'build') {
                    for (const source of get('builds').querySelectorAll<HTMLButtonElement>('button')) {
                        const node = add(source.textContent!, () => {
                            source.click();
                            workerMenu = undefined;
                            lastRender = '';
                            canvas.focus();
                        }, source.disabled);
                        painted(node, source.dataset.icon!);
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
                const cards = add('塔卡', () => { workerMenu = 'cards'; cardPage = 0; lastRender = ''; });
                painted(cards, state.cards.find(card => card.slot !== null)?.card ?? 'i001');
                painted(add('抽卡', () => visit('抽卡')), 'i002');
                painted(add('天赋', () => visit('天赋')), state.talent?.id ?? 'W001');
                const move = add('移动', () => aim({ kind: 'point', label: '移动工人', action: point => ({ type: 'move-worker', point }) }));
                setCommandIcon(move, 'move');
                setCommandIcon(add('停止', stopSelection), 'stop');
                const recycle = add('回收', () => aim({ kind: 'ally', label: '回收',
                    eligibleIds: state => state.structures.filter(tower => !tower.pending).map(tower => tower.id),
                    action: (_, id) => {
                        const tower = options.match()!.structures.find(entry => entry.id === id);
                        if (!tower || tower.pending) {
                            announce('请选择已建成的塔');
                            return [];
                        }
                        return confirmRecycle(tower) ? { type: 'recycle-tower', towerId: tower.id } : [];
                    } }));
                recycle.dataset.help = '选择 1000 范围内已建成的塔。回收英雄需双击确认。';
                painted(recycle, 'A000');
                setCommandIcon(add('更多', () => { workerMenu = 'more'; lastRender = ''; }), 'more', '更多指令');
                painted(add('能量圈', () => select(circleId)), 'w000');
                painted(add('闪烁', () => aim({ kind: 'point', label: '闪烁',
                    action: point => ({ type: 'blink-worker', point }) })), 'J000');
                setCommandIcon(add('商店', () => visit('商店')), 'shop', '商店');
                painted(add('奖励', () => visit('奖励')), 'J001');
            }
        }
        while (grid.children.length < 12) {
            const empty = document.createElement('div');
            empty.className = 'empty-command';
            grid.append(empty);
        }
        if (market || current === -1 && workerMenu) {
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
            if (id === 'A270' && tower?.walrusPunchRank) lines.push(`海象神拳已准备：下一击 ${16 + 4 * tower.walrusPunchRank} 倍暴击。`);
            if (id === 'A249') lines.push(`启动耗蓝 40＋最大魔法的5%（当前 ${Math.ceil(40 + (tower?.manaMaximum ?? 0) * .05)}）\n每飞行50距离消耗13＋最大魔法的0.5%`);
            else if (id === 'A261' && tower?.sunRay) lines.push('点击停止炙烤；切换攻击目标可缓慢转向。');
            else if (profile) lines.push(`耗蓝 ${profile.mana[Math.min(level - 1, profile.mana.length - 1)]} · 冷却 ${profile.cooldown[Math.min(level - 1, profile.cooldown.length - 1)]} 秒 · 施法距离 ${profile.range}`);
            else if (spell) lines.push(`耗蓝 ${spell.cost} · 冷却 ${spell.cooldown} 秒`);
            else if (bear) lines.push(`耗蓝 ${bear.mana} · 冷却 ${bear.cooldown} 秒`);
            lines.push(`快捷键 ${node.querySelector('kbd')!.textContent}${node.oncontextmenu ? ' · 右键切换自动施法' : ''}`);
            node.dataset.tooltip = lines.filter(Boolean).join('\n\n');
            node.dataset.tooltipKey = `skill-${id}`;
            node.removeAttribute('title');
        }
        if (touchMode === 'help') {
            for (const node of dock.querySelectorAll<HTMLButtonElement>('.six-slots button, .twelve-slots button')) {
                if (node.dataset.tooltip || node.dataset.help) node.disabled = false;
            }
        }
        if (focusedSkill) grid.querySelector<HTMLButtonElement>(`[data-skill="${focusedSkill}"]`)?.focus({ preventScroll: true });
        if (focusedItem) inventory.querySelector<HTMLButtonElement>(`[data-tooltip-key="${focusedItem}"]`)?.focus({ preventScroll: true });
        if (focusedBuff) unitBuffs.querySelector<HTMLButtonElement>(`[data-buff="${focusedBuff}"]`)?.focus({ preventScroll: true });
        refreshSkillTooltip();
        orderButton.disabled = !selection.length || !options.writable();
        moreButton.disabled = !dock.querySelector('.touch-secondary:not(:disabled)');
        const heroShortcuts = state.structures.filter(tower => tower.hero && !tower.abyssHidden && tower.seat === state.seat);
        const nextShortcutSignature = JSON.stringify([state.matchId, state.workerHidden, state.appearance?.worker, heroShortcuts.map(tower => [tower.id, tower.templateId])]);
        if (shortcutSignature !== nextShortcutSignature) {
            shortcutSignature = nextShortcutSignature;
            shortcuts.replaceChildren();
            for (const id of [...(state.workerHidden?[]:[-1]), ...heroShortcuts.map(tower => tower.id)]) {
                const entry = unit(id);
                const node = button(id === -1 ? '工人' : towerLevels.get(entry!.templateId)!.name.replace(/<[^>]+>/g, ''), () => select(id));
                node.title = node.textContent!;
                node.setAttribute('aria-label', node.textContent!);
                node.onclick = event => select(id, event.shiftKey);
                painted(node, id === -1 ? appearanceChoice('worker', state.appearance?.worker)?.unitId ?? 'w001' : entry!.templateId);
                node.ondblclick = () => options.scene()?.focusAt(id === -1 ? options.match()!.worker : unit(id)!);
                shortcuts.append(node);
            }
        }
    }
    function objects(state: Match) {
        const ground = !state.workerHidden;
        return [
            ...(ground ? [{id:-1,kind:'ally',point:state.worker},{id:circleId,kind:'ally',point:state.circlePoint ?? map.energyCircle}] : []),
            ...state.structures.filter(tower=>!tower.abyssHidden && tower.seat === state.seat).map(tower=>({id:tower.id,kind:'ally',point:tower})),
            ...(state.summons??[]).filter(unit=>!unit.abyssHidden && (!state.partner || seatOf(state, unit.id) === state.seat) && (unit.summon?.independent || unit.summon?.mobile || unit.bear)).map(unit=>({id:unit.id,kind:'ally',point:unit})),
            ...state.enemies.filter(enemy=>canSeeEnemy(state,enemy)).map(enemy=>({id:enemy.id,kind:'enemy',point:enemy})),
            ...(ground ? (state.inventory??[]).filter(item=>item.slot===null).map(item=>({id:item.id,kind:'item',point:item.point})) : []),
            ...(ground ? state.cards.filter(card=>card.slot===null).map(card=>({id:card.id,kind:'card',point:card.point})) : []),
        ];
    }
    type PointerPosition = Pick<MouseEvent, 'clientX' | 'clientY'>;
    const local = (event: PointerPosition) => { const box = canvas.getBoundingClientRect(); return { x: event.clientX - box.left, y: event.clientY - box.top }; };
    function pick(event: PointerPosition) {
        const state = options.match(), scene = options.scene();
        if (!state || !scene)
            return;
        const point = local(event);
        const candidates = objects(state);
        let circleHit: typeof candidates[number] | undefined;
        for (const object of candidates) {
            if (object.id !== circleId && (object.kind === 'ally' || object.kind === 'enemy' || current !== -1 || target || carrying !== undefined)) continue;
            const bounds = markers.get('ground' + object.id)?.getBoundingClientRect();
            if (bounds && event.clientX >= bounds.left && event.clientX <= bounds.right &&
                event.clientY >= bounds.top && event.clientY <= bounds.bottom) {
                if (object.id === circleId) circleHit = object;
                else return object;
            }
        }
        // A dropped item can sit directly behind the energy circle's label.
        const groundId = current === -1 && !target && carrying === undefined ? scene.groundItemAt(point) : undefined;
        if (groundId !== undefined) return candidates.find(object =>
            (object.kind === 'item' || object.kind === 'card') && object.id === groundId);
        if (circleHit) return circleHit;
        for (const object of candidates) {
            if (object.kind !== 'ally' && object.kind !== 'enemy') continue;
            const bounds = markers.get(object.kind + object.id)?.getBoundingClientRect();
            if (bounds && event.clientX >= bounds.left && event.clientX <= bounds.right &&
                event.clientY >= bounds.top && event.clientY <= bounds.bottom) return object;
        }
        const unitId = scene.unitAt(point, candidates.filter(object => object.kind === 'ally' || object.kind === 'enemy').map(object => object.id));
        if (unitId !== undefined) return candidates.find(object => object.id === unitId);
        return candidates.filter(object => object.id === circleId || object.kind === 'item' || object.kind === 'card')
            .map(object => ({ ...object, screen: scene.screenAt(object.point) }))
            .filter(object => Math.hypot(object.screen.x - point.x, object.screen.y - point.y) < 30)
            .sort((a, b) => Math.hypot(a.screen.x - point.x, a.screen.y - point.y) - Math.hypot(b.screen.x - point.x, b.screen.y - point.y))[0];
    }
    let fieldPointer: PointerPosition | undefined;
    let mouseHover = false;
    const coarsePointer = matchMedia('(pointer: coarse)');
    let showNames = false;
    globalThis.addEventListener('keydown', event => { if (event.key === 'Alt') showNames = true; });
    globalThis.addEventListener('keyup', event => { if (event.key === 'Alt') showNames = false; });
    globalThis.addEventListener('blur', () => { showNames = false; });
    canvas.addEventListener('pointermove', event => {
        fieldPointer = { clientX: event.clientX, clientY: event.clientY };
        mouseHover = event.pointerType !== 'touch';
    });
    canvas.addEventListener('pointerleave', () => { fieldPointer = undefined; });
    canvas.addEventListener('pointercancel', () => { fieldPointer = undefined; dragStart = undefined; box.hidden = true; });
    globalThis.addEventListener('blur', () => { fieldPointer = undefined; dragStart = undefined; box.hidden = true; });
    canvas.addEventListener('click', event => {
        if (target?.label !== '回收') recycleConfirmation = undefined;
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
                const state = options.match()!;
                const shop = shops.find(entry => shopVisible(entry, state) && Math.hypot(entry.x - point.x, entry.y - point.y) <= 134);
                if (shop) {
                    const vendor = shopGoods.get(shop.pages[0][0])?.shop;
                    const item = state.inventory?.find(entry => entry.id === carrying);
                    const price = item && vendor ? itemSaleQuote(state, item, vendor) : undefined;
                    if (price === undefined) {
                        announce('该商店不收购此物品');
                        return;
                    }
                    sendCommand({ type: 'sell-item', itemId: carrying, shop: vendor! });
                    carrying = undefined;
                    return;
                }
                sendCommand({ type: 'drop-item', itemId: carrying, point });
                carrying = undefined;
                announce('已下达放置物品指令');
            } else announce('请选择友方单位，或点击空地放置物品。');
            return;
        }
        if (touchMode === 'more' || touchMode === 'help') return;
        if (target) {
            event.stopImmediatePropagation();
            if ((target.kind === 'enemy' && hit?.kind !== 'enemy') || (target.kind === 'ally' && (hit?.kind !== 'ally' || hit.id===-1))) {
                announce(target.kind === 'ally' ? '请选择友方目标' : '请选择敌方目标');
                return;
            }
            const actions = target.action(point, hit?.id);
            if (target.kind !== 'ally' && Array.isArray(actions) && actions.length === 0) announce("请选择敌方目标");
            for (const action of Array.isArray(actions) ? actions : [actions]) target.command = sendCommand(action);
            return;
        }
        if (options.placing())
            return;
        if (!hit) {
            const shop = shops.find(entry => shopVisible(entry, options.match()!) &&
                Math.hypot(entry.x - point.x, entry.y - point.y) <= 134);
            if (shop) {
                event.stopImmediatePropagation();
                visit(shop);
                return;
            }
        }
        if (market) visit(undefined);
        if (event.pointerType === 'touch' && options.writable() && selection.length > 0 &&
            (!hit || hit.kind === 'enemy' || current === -1 && (hit.kind === 'item' || hit.kind === 'card'))) {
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
        if (target || carrying !== undefined || options.placing() || market || workerMenu || learning || skinMenuOwner !== undefined) {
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
        const mobile = orderSelection().filter(id => id === -1 || (unit(id)?.abyssMobile || unit(id)?.summon?.independent || unit(id)?.summon?.mobile));
        for (const id of orderSelection()) {
            const tower = unit(id);
            const index = mobile.indexOf(id);
            const columns = Math.ceil(Math.sqrt(mobile.length));
            const destination = !hit && mobile.length > 1 ? {
                x: point.x + ((index % columns) - (columns - 1) / 2) * 64,
                y: point.y + (Math.floor(index / columns) - (Math.ceil(mobile.length / columns) - 1) / 2) * 64,
            } : point;
            if (hit?.kind === 'ally' && hit.id !== id && (id === -1 || (tower?.abyssMobile || tower?.summon?.independent || tower?.summon?.mobile)))
                sendCommand({ type: 'unit-order', unitId: id, order: 'follow', targetId: hit.id });
            else if (id === -1)
                sendCommand(hit?.kind === 'item' ? { type: 'pick-up-item', itemId: hit.id } : hit?.kind === 'card' ? { type: 'pick-up-card', cardId: hit.id } : { type: 'move-worker', point: destination });
            else if (hit?.kind === 'enemy') {
                if (tower)
                    sendCommand((tower.abyssMobile || tower.summon?.independent || tower.summon?.mobile) ? { type: 'attack-with-wolf', unitId: id, targetId: hit.id } : { type: 'focus-target', towerId: id, targetId: hit.id });
            }
            else if ((tower?.abyssMobile || tower?.summon?.independent || tower?.summon?.mobile))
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
        if (document.querySelector('dialog[open]') || event.metaKey) return;
        shiftHeld = event.shiftKey;
        subgroupOnly = event.ctrlKey;
        const typing = event.target instanceof HTMLInputElement || event.target instanceof HTMLSelectElement || event.target instanceof HTMLTextAreaElement ||
            event.target instanceof HTMLElement && event.target.isContentEditable;
        if (event.key === 'Escape') {
            event.preventDefault();
            event.stopImmediatePropagation();
            cancel();
            return;
        }
        if (modal && event.key === 'Tab') {
            const controls = [...window.querySelectorAll<HTMLElement>('button:not(:disabled), input, select, textarea, [tabindex="0"]')]
                .filter(node => node.getClientRects().length > 0);
            const index = controls.indexOf(document.activeElement as HTMLElement);
            if (controls.length && (index < 0 || event.shiftKey && index === 0 || !event.shiftKey && index === controls.length - 1)) {
                event.preventDefault();
                controls[event.shiftKey ? controls.length - 1 : 0].focus();
            }
            return;
        }
        if (typing)
            return;
        if (modal)
            return;
        if (event.code === 'Space') {
            event.preventDefault();
            if (!modal) {
                const entry = selectedPoint();
                if (entry) options.scene()?.focusAt(entry);
            }
            return;
        }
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
                selection = [...(groups.get(event.key) ?? [])].filter(id => id === -1 || id === circleId || !!unit(id));
                current = selection[0] ?? -2;
                enemyId = undefined;
                lastRender = '';
                if (lastGroup.key === event.key && performance.now() - lastGroup.at < 350) {
                    const entry = selectedPoint();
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
        if (current === -1 && !market && !workerMenu && options.writable() && (key === 'h' || key === 'p')) {
            event.preventDefault();
            if (key === 'h') holdSelection();
            else patrolSelection();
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
        managementVisible: () => !pressing(aside) && (modal === '对局' || modal === '商店' || workerPanels.has(modal)),
        update(state: Match | undefined) {
            if (!state)
                return;
            if (modal === '图鉴' && !pressing(codex) && codexProgression !== JSON.stringify(state.progression)) open('图鉴');
            if (matchId !== state.matchId) {
                matchId = state.matchId;
                recycleConfirmation = undefined;
                selection = [-1];
                current = -1;
                enemyId = undefined;
                target = undefined;
                market = undefined;
                workerMenu = undefined;
                carrying = undefined;
                itemResult = undefined;
                closeItemDialog();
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
            if (inspectedItemId !== undefined && !state.inventory?.some(item => item.id === inspectedItemId && item.slot !== null) &&
                !state.books?.some(book => book.id === inspectedItemId)) closeItemDialog();
            if (itemResult && state.commandResults[itemResult.command]) {
                const result = state.commandResults[itemResult.command];
                announce(result.ok ? itemResult.message : '物品操作未完成，请重新选择目标');
                itemResult = undefined;
            }
            battleStats.hidden = !!target || options.placing();
            if (typeof market === 'object' && !shopVisible(market, state)) visit(undefined);
            const view = options.scene();
            if (view) {
                const bounds = canvas.getBoundingClientRect();
                const labels: { x: number; y: number }[] = [];
                const cursor = fieldPointer && mouseHover && view.pointAt(fieldPointer);
                for (const { shop, sign } of shopSigns) {
                    const point = view.screenAt(shop, 2.15);
                    const nearby = cursor && Math.hypot(shop.x - cursor.x, shop.y - cursor.y) <= 165;
                    sign.hidden = !(market === shop || nearby || showNames || coarsePointer.matches) || !shopVisible(shop, state) || point.x < 0 || point.x > bounds.width ||
                        point.y < 0 || point.y > bounds.height || (market !== shop &&
                        labels.some(other => Math.abs(other.x - point.x) < 62 && Math.abs(other.y - point.y) < 21));
                    if (sign.hidden) continue;
                    labels.push(point);
                    sign.style.left = point.x + 'px';
                    sign.style.top = point.y + 'px';
                    sign.classList.toggle('selected', market === shop);
                    const wave = shopUnlockWave(shop.id, state);
                    const label = wave ? `${shop.name} · ${wave}波` : shop.name;
                    if (sign.textContent !== label) sign.textContent = label;
                    sign.style.pointerEvents = !showNames && mouseHover || target || carrying !== undefined || options.placing() || touchMode ||
                        canvas.dataset.orbit === 'true' ? 'none' : 'auto';
                }
            }
            drawMinimap(state);
            selection = selection.filter(id => id === -1 ? !state.workerHidden : id === circleId ? !state.workerHidden : unit(id) && !unit(id)!.abyssHidden);
            if (state.workerHidden && (current === -1 || current === circleId || unit()?.abyssHidden)) {
                current = state.abyss?.heroId ?? -2;
                selection = current === -2 ? [] : [current];
            }
            if (enemyId !== undefined && !state.enemies.some(enemy => enemy.id === enemyId && canSeeEnemy(state, enemy))) {
                enemyId = undefined;
                current = -2;
                lastRender = '';
            }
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
                touchMode === 'help' ? '点按技能、物品或操作查看说明' :
                touchMode === 'more' ? '点按高亮技能或切换物品栏' : touchMode === 'item' ? '物品操作' : learning ? '选择要学习的技能' : '';
            if (touchPrompt.textContent !== prompt) touchPrompt.textContent = prompt;
            touchActions.hidden = !prompt;
            const range = tower && !tower.pending ? attackRange(state, tower) : 0;
            renderDock(state, range);
            updateDockStatus(state);
            const selectedEnemy = state.enemies.find(enemy => enemy.id === enemyId);
            const hexed = selectedEnemy && (selectedEnemy.hexSourceId !== undefined || state.queue.nowUs < (selectedEnemy.hexUntilUs ?? 0));
            const portraitId = typeof market === 'object' ? market.id : selectedEnemy ? hexed ? selectedEnemy.hexForm ?? 'nsha' : selectedEnemy.unitId :
                current === -1 ? appearanceChoice('worker', state.appearance?.worker)?.unitId ?? 'w001' : current === circleId ? appearanceChoice('circle', state.appearance?.circle)?.unitId ?? 'w000' : tower?.templateId;
            if (portrait.dataset.contentId !== (portraitId ?? '')) {
                portrait.dataset.contentId = portraitId ?? '';
                portrait.classList.remove('original-icon-tile', 'painted');
                portrait.style.removeProperty('--original-icon');
                if (portraitId) painted(portrait, portraitId);
            }
            portraitView.update(portraitId, state.queue.nowUs / 1000, {
                hidden: dockBody.hidden || !portrait.getClientRects().length,
                team: typeof market === 'object' && market.id !== 'w031' ? 'neutral' : selectedEnemy ? undefined : 'player',
                stone: selectedEnemy?.stoneGaze?.frozenFrameUs !== undefined && !selectedEnemy.stoneGaze.crystalline,
                frozenAtMs: selectedEnemy?.stoneGaze?.frozenFrameUs === undefined ? undefined : selectedEnemy.stoneGaze.frozenFrameUs / 1000,
                blue: !market && tower?.godsStrength?.variant === 'A063' && state.queue.nowUs >= tower.godsStrength.untilUs,
                translucent: !!(tower?.sleight || selectedEnemy?.replica),
            });
            const hovered = fieldPointer && pick(fieldPointer);
            if (!target?.eligibleIds) targetIds = undefined;
            else if (performance.now() - targetIdsAt >= 100) {
                targetIdsAt = performance.now();
                targetIds = new Set(target.eligibleIds(state));
            }
            const targetPoint = target?.kind !== 'point' && hovered ? hovered.point : fieldPointer && options.scene()?.pointAt(fieldPointer);
            const targetPreview = target?.preview?.(state, targetPoint);
            const invalid = target && (targetPreview?.valid === false || target.kind !== 'point' &&
                (hovered?.kind !== target.kind || target.kind === 'ally' && hovered.id === -1 ||
                    targetIds !== undefined && (!hovered || !targetIds.has(hovered.id))));
            canvas.dataset.commandMode = modal || options.placing() || canvas.dataset.orbit === 'true' ? '' :
                carrying !== undefined ? hovered && hovered.kind !== 'ally' ? 'invalid' : 'carrying' :
                target ? invalid ? 'invalid' : 'target' : hovered ? 'selectable' : '';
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
            if (statisticsKey !== statisticsSignature && !pressing(rankingBody)) {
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
            if (typeof market === 'object') scene.showAttackRange(market, 145);
            else scene.showAttackRange(tower, range);
            scene.showTargetPreview(target && !modal ? { ...targetPreview, eligibleIds: targetIds && [...targetIds],
                targetId: hovered?.id, valid: !invalid } : undefined);
            const live = new Set<string>();
            const stack = new Map<string, number>();
            const hoveredDrop = mouseHover && fieldPointer && !modal && canvas.dataset.orbit !== 'true'
                ? scene.groundItemAt(local(fieldPointer)) : undefined;
            function groundMarker(id: number, point: Point, label: string) {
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
                if (node.textContent !== label) node.textContent = label;
                node.hidden = id !== circleId && id !== hoveredDrop;
                node.classList.toggle('energy-marker', id === circleId);
                node.classList.toggle('selected', current === circleId && id === circleId);
                const p = scene!.screenAt(point);
                const position = `${point.x},${point.y}`;
                const index = stack.get(position) ?? 0;
                stack.set(position, index + 1);
                node.style.left = p.x + 'px';
                node.style.top = (p.y + 10 + index * 23) + 'px';
            }
            groundMarker(circleId, state.circlePoint ?? map.energyCircle, '能量圈');
            for (const item of state.inventory ?? []) {
                if (item.slot === null)
                    groundMarker(item.id, item.point, (eventBoxes.get(item.itemId) ?? items.get(item.itemId))!.name);
            }
            for (const card of state.cards) {
                if (card.slot === null) groundMarker(card.id, card.point, cardTemplates.get(card.card)!.name);
            }
            function refreshMarker(key: string, point: Point, ratio: number, enemy: boolean, selected: boolean, title: string) {
                live.add(key);
                let node = markers.get(key);
                if (!node) {
                    node = document.createElement('div');
                    node.className = 'unit-marker';
                    node.dataset.unitId = key;
                    overlay.append(node);
                    markers.set(key, node);
                }
                const p = scene!.screenAt(point);
                node.style.left = p.x + 'px';
                node.style.top = p.y + 'px';
                node.classList.toggle('enemy', enemy);
                node.classList.toggle('selected', selected);
                node.classList.toggle('hover-target', !!target && !invalid && !!hovered && key === hovered.kind + hovered.id);
                node.style.setProperty('--hp', String(Math.max(0, ratio) * 100) + '%');
                if (node.title !== title) node.title = title;
            }
            if (state.partner && !state.partner.workerHidden) {
                refreshMarker('partner', state.partner.worker, 1, false, false, '队友工人');
                markers.get('partner')!.classList.add('partner');
            }
            refreshMarker('ally-1', state.worker, 1, false, selection.includes(-1), '工人');
            for (const tower of [...state.structures, ...(state.summons ?? []).filter(unit => (unit.summon?.independent || unit.summon?.mobile) || unit.bear)]) {
                refreshMarker('ally' + tower.id, tower, tower.life ? tower.life.hp / tower.life.maximum : 1, false,
                    selection.includes(tower.id), towerLevels.get(tower.templateId)?.name ?? (tower.bear ? '熊灵' : '灵兽'));
                if (state.partner) markers.get('ally' + tower.id)!.classList.toggle('partner', seatOf(state, tower.id) !== state.seat);
            }
            for (const enemy of state.enemies) {
                if (canSeeEnemy(state, enemy)) refreshMarker('enemy' + enemy.id, enemy, enemy.hp / (enemy.maxHp ?? enemy.hp),
                    true, enemy.id === enemyId, (originalUnitNames as Record<string, string>)[enemy.unitId] ?? '敌方单位');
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
