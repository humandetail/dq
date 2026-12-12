import { mapObjects } from './game/v17/catalog.ts';
import { cardTemplates, items, prayerBooks, qualificationChains, recipes, shopGoods } from './game/m2/content.ts';
import { heroExchangeOffers } from './game/m2/hero-exchange.ts';
import { itemSaleQuote, spendableScore, type Match, type Action } from './game/m2/match.ts';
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
        return [{ label: '闪烁匕首', icon: 'i234', help: price + ' 金', disabled: state.gold < price,
            run: () => send({ type: 'buy-special', shop: 'abyss', itemId: 'i234', towerId: buyer }) }];
    }
    if (id === 'w120') return [...scoreShop].map(([itemId, {reward, gold}]) => ({
        label: items.get(reward)!.name, icon: itemId,
        help: `${gold} 金 · ${scoreShopCost} 积分\n每局限购一件`,
        disabled: state.wave < 35 || state.scoreShopClaimed || state.gold < gold || spendableScore(state) < scoreShopCost,
        run: () => send({type: 'buy-special', shop: 'score', itemId, towerId: buyer}),
    }));
    if (stocks[id]) return panelCommands(stocks[id]);
    if (id === 'w021') return [
        ...panelCommands('worker-benefits'), ...panelCommands('wave-rewards'), ...panelCommands('event-boxes'),
    ];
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
        const ids = id === 'w013' ? [...heroExchangeOffers].filter(([, entry]) => entry.cost).map(([key]) => key)
            : shop.pages[0];
        const offers = ids.map(offer => {
            const source = document.querySelector<HTMLButtonElement>(`[data-hero-exchange="${offer}"]`)!;
            return { label: source.textContent!.split(' · ')[0], icon: source.dataset.icon,
                help: source.textContent!, disabled: source.disabled, run: () => source.click() };
        });
        return id === 'w013' ? [...offers, ...panelCommands('hero-upgrade-stock')] : offers;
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
