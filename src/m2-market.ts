import { mapObjects } from './game/v17/catalog.ts';
import { towerLevels, cardTemplates, items, prayerBooks, qualificationChains, recipes, shopGoods } from './game/m2/content.ts';
import { heroExchangeOffers } from './game/m2/hero-exchange.ts';
import { appearanceChoices, appearanceUnlocked } from './game/m2/appearance.ts';
import { heroSkinBase, heroSkins, itemSaleQuote, spendableScore, type Match, type Action } from './game/m2/match.ts';
import { scoreShop, scoreShopCost, type Shop } from './game/m2/shops.ts';
import choiceRewards from './game/v17/choice-rewards.json' with { type: 'json' };
import descriptions from './game/v17/item-descriptions.json' with { type: 'json' };

export type MarketCommand = {
    label: string;
    icon?: string;
    help?: string;
    disabled?: boolean;
    run: () => void;
};

export function panelCommands(id: string): MarketCommand[] {
    const panel = document.getElementById(id)!;
    const status = panel.querySelector('p, span')?.textContent;
    return Array.from(panel.querySelectorAll('button'), source => ({
        label: source.textContent!.split(' · ')[0],
        icon: source.dataset.icon,
        help: [source.textContent, source.title, status].filter(Boolean).join('\n'),
        disabled: source.disabled,
        run: () => source.click(),
    }));
}

// Model_Score_Arr and the voucher handlers in model/item.lua.
const skinVouchers: Record<string, string> = {
    s001: 'S003', s002: 'S002', s003: 'S004', s004: 'S012', s005: 'S032',
    s006: 'S062', s007: 'S072', s008: 'S092', s009: 'S202', s010: 'S302',
    s011: 'S122', s012: 'S532', s013: 'S242', s014: 'S143', s015: 'S172',
    s016: 'S152', s017: 'S312', s018: 'S352', s022: 'S442', s024: 'S852',
};

const titleVouchers: Record<string, string> = {
    z009: 'S718', z010: 'S720', z011: 'S721', z012: 'S711', z013: 'S712', z014: 'S713',
};

const stocks: Record<string, string> = {
    w014: 'mystery-stock', w018: 'challenge-stock', w028: 'kill-reward-stock',
    w030: 'forging-stock', w031: 'lumber-mill',
};
const choices: Record<string, 'SR' | 'divine' | 'artifact'> = {
    w111: 'SR', w131: 'divine', w134: 'artifact',
};

export function marketCommands(shop: Shop, state: Match, buyer: number | undefined,
    send: (action: Action) => void): MarketCommand[] {
    const id = shop.id;
    if (id === 'w106' || id === 'w107') {
        return shop.pages.flat().map(itemId => {
            const profile = mapObjects.items[itemId].profile;
            const help = profile.Ubertip.replace(/\|c[0-9a-f]{8}|\|r|点击兑换/gi, '').replaceAll('|n', '\n');
            return { label: profile.Name, icon: itemId, help, disabled: true, run: () => {} };
        });
    }
    if (id === 'w015') {
        const price = Number(mapObjects.items.i234.goldcost);
        return [{ label: '闪烁匕首', icon: 'i234', help: price + ' 金 · 战斗阶段使用，距离 1000，冷却 5 秒', disabled: state.gold < price,
            run: () => send({ type: 'buy-special', shop: 'abyss', itemId: 'i234', towerId: buyer }) }];
    }
    if (id === 'w120') return [...scoreShop].map(([itemId, {reward, gold}]) => ({
        label: items.get(reward)!.name, icon: itemId,
        help: `${gold} 金 · ${scoreShopCost} 积分\n每局限购一件`,
        disabled: state.wave < 35 || state.scoreShopClaimed || state.gold < gold || spendableScore(state) < scoreShopCost,
        run: () => send({type: 'buy-special', shop: 'score', itemId, towerId: buyer}),
    }));
    if (stocks[id]) return panelCommands(stocks[id]);
    if (id === 'w021') {
        const gifts = shop.pages[0].map((icon): MarketCommand => {
            const profile = mapObjects.items[icon].profile;
            const label = profile.Name.replace(/\|c[0-9a-f]{8}|\|r|：|:/gi, '');
            if (icon === 's023') return { label, icon, help: state.welfareGoldClaimed ? '已领取' : '领取 100 金币，每局一次',
                disabled: state.welfareGoldClaimed, run: () => send({ type: 'claim-welfare-gold' }) };
            // Q18 already credits these two bundles in newMatch.
            if (icon === 's020' || icon === 's021') return { label, icon, disabled: true,
                help: icon === 's020' ? '开局已获得 300 金币' : '开局已获得 100 木材', run: () => {} };
            const title = titleVouchers[icon];
            const active = state.appearance?.title === title;
            return { label, icon, help: active ? '取消称号' : profile.Ubertip,
                run: () => send({ type: 'choose-appearance', slot: 'title', choice: active ? undefined : title }) };
        });
        return [...gifts, ...panelCommands('worker-benefits'), ...panelCommands('wave-rewards'), ...panelCommands('event-boxes')];
    }
    if (id === 'w101') {
        return [...qualificationChains.values()].map(chain => ({
            label: cardTemplates.get(chain.card)!.name, icon: chain.card,
            help: document.getElementById('exchange-cost')!.textContent!,
            disabled: document.getElementById('exchanges')!.hidden,
            run: () => send({ type: 'exchange', qualification: chain.id }),
        }));
    }
    const kind = choices[id];
    if (kind) {
        const source = document.querySelector<HTMLButtonElement>(`#owned-choice-stock [data-choice="${kind}"]`)!;
        return choiceRewards.owned[kind].map(resultId => ({
            label: kind === 'SR' ? cardTemplates.get(resultId)!.name : items.get(resultId)!.name,
            icon: resultId, disabled: source.disabled, help: source.textContent!,
            run: () => send({ type: 'claim-owned-choice', kind, resultId }),
        }));
    }
    if (id === 'w105' || id === 'w125' || id === 'w013') {
        const exchange = (offer: string): MarketCommand => {
            const source = document.querySelector<HTMLButtonElement>(`[data-hero-exchange="${offer}"]`)!;
            const name = source.textContent!.split(' · ')[0];
            return { label: offer === 'i546' ? '本周 · ' + name : name, icon: source.dataset.icon,
                help: source.textContent!, disabled: source.disabled, run: () => source.click() };
        };
        if (id !== 'w013') return shop.pages[0].map(exchange);
        const fragments = panelCommands('event-boxes');
        const selected = state.structures.find(tower => tower.id === buyer);
        const pages = shop.pages.map(page => page.map((voucher): MarketCommand => {
            if (heroExchangeOffers.has(voucher)) return exchange(voucher);
            const choice = skinVouchers[voucher];
            if (!choice) return fragments.find(command => command.icon === voucher)!;
            const appearance = appearanceChoices.find(entry => entry.id === choice);
            const label = mapObjects.items[voucher].profile.Name;
            if (appearance) {
                const active = state.appearance?.[appearance.slot] === choice;
                return { label, icon: voucher, help: active ? '恢复默认外观' : '切换外观',
                    disabled: !appearanceUnlocked(appearance, state.seasons),
                    run: () => send({ type: 'choose-appearance', slot: appearance.slot, choice: active ? undefined : choice }) };
            }
            const skin = heroSkins.find(entry => entry.choice === choice)!;
            const active = selected?.templateId === skin.to;
            return { label, icon: voucher, help: active ? '恢复默认外观' : '选中' + towerLevels.get(skin.from)!.name + '后切换外观',
                disabled: !selected || !!selected.pending || heroSkinBase(selected.templateId) !== skin.from,
                run: () => send({ type: 'choose-skin', towerId: buyer!, choice: active ? 'default' : choice }) };
        }));
        pages[1].push(exchange('i546'));
        pages[2].push(...panelCommands('hero-upgrade-stock'));
        return pages.flat();
    }
    const commands: MarketCommand[] = [];
    for (const itemId of shop.pages.flat()) {
        if (itemId === 'i284' || itemId === 'i285') {
            commands.push(panelCommands('hero-upgrade-stock').find(entry => entry.icon === itemId)!);
            continue;
        }
        const good = shopGoods.get(itemId)!;
        const book = prayerBooks.find(entry => entry.id === itemId);
        const draw = document.querySelector<HTMLButtonElement>(`#draws [data-icon="${itemId}"]`);
        const cost = [good.gold && good.gold + ' 金', good.lumber && good.lumber + ' 木'].filter(Boolean).join('  ');
        const materials = recipes.get(itemId);
        const restock = state.shopRestock?.[itemId]?.filter(time => time > state.queue.nowUs) ?? [];
        const soldOut = restock.length >= good.stock;
        const help = [cost, draw?.title, (descriptions as Record<string, string>)[itemId],
            materials && '合成材料：' + materials.map(part => items.get(part)!.name).join(' ＋ '),
            soldOut && Math.ceil((restock[0] - state.queue.nowUs) / 1e6) + ' 秒后补货'];
        commands.push({
            label: draw ? draw.textContent!.split(' · ')[0] : good.name, icon: itemId,
            help: help.filter(Boolean).join('\n'),
            disabled: soldOut || state.gold < good.gold || state.lumber < good.lumber,
            run: () => {
                if (draw) draw.click();
                else if (book) send({ type: 'buy-book', bookId: book.id });
                else send({ type: 'buy-item', itemId, towerId: buyer });
            },
        });
    }
    return commands;
}

export function pawnCommands(shop: Shop, state: Match, buyer: number | undefined,
    send: (action: Action) => void): MarketCommand[] {
    const vendor = shopGoods.get(shop.pages[0][0])?.shop;
    if (!vendor) return [];
    return (state.inventory ?? []).flatMap(item => {
        if (item.towerId !== buyer) return [];
        const gold = itemSaleQuote(state, item, vendor);
        if (gold === undefined) return [];
        return [{ label: items.get(item.itemId)!.name, icon: item.itemId, help: `出售获得 ${gold} 金`,
            run: () => send({ type: 'sell-item', shop: vendor, itemId: item.id }) }];
    });
}
