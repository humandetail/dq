import originalIcons from './assets/original-icons/index.json' with { type: 'json' };

const icons: Readonly<Record<string, { default: string; learn?: string }>> = originalIcons;

export function originalIconUrl(id: string, learning = false) {
    const icon = icons[id];
    if (!icon) return;
    const filename = (learning ? icon.learn : undefined) ?? icon.default;
    const basename = filename.slice(0, -'.png'.length);
    return new URL(`./assets/original-icons/${basename}.png?no-inline`, import.meta.url).href;
}

export function prependOriginalIcon(element: HTMLElement, id: string, learning = false) {
    const url = originalIconUrl(id, learning);
    if (!url) return;
    const image = document.createElement('img');
    image.className = 'original-icon-inline';
    image.src = url;
    image.alt = '';
    image.loading = 'lazy';
    element.prepend(image);
}

const paths = {
    pause: 'M9 5v14M15 5v14',
    play: 'M8 5v14l11-7z',
    oblique: 'M12 3 3 8v8l9 5 9-5V8zM3 8l9 5 9-5M12 13v8',
    overhead: 'M4 4h16v16H4zM4 12h16M12 4v16',
    'rotate-left': 'M4 10a8 8 0 1 1 3 8M4 4v6h6',
    'rotate-right': 'M20 10a8 8 0 1 0-3 8M20 4v6h-6',
    'zoom-in': 'M16 10a6 6 0 1 1-12 0 6 6 0 0 1 12 0zM14.5 14.5 20 20M7 10h6m-3-3v6',
    'zoom-out': 'M16 10a6 6 0 1 1-12 0 6 6 0 0 1 12 0zM14.5 14.5 20 20M7 10h6',
    recenter: 'M3 9V3h6m6 0h6v6m0 6v6h-6m-6 0H3v-6M12 9v6m-3-3h6',
    info: 'M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0zM12 11v5m0-8h.01',
    more: 'M6 12h.8m5.6 0h.8m5.6 0h.8',
    retry: 'M20 10a8 8 0 1 0-2 8m2-14v6h-6',
    order: 'M6 21V4m0 1c4-3 8 3 13 0v10c-5 3-9-3-13 0',
    inventory: 'M6 8h12a2 2 0 0 1 2 2v10H4V10a2 2 0 0 1 2-2zM9 8V6a3 3 0 0 1 6 0v2m-7 5h8m-8 3h8',
    commands: 'M4 5h6v6H4zM14 5h6v6h-6zM4 15h6v5H4zM14 15h6v5h-6z',
} as const;

const originalCommands = {
    back: new URL('./assets/original-map/ui/command-cancel.png', import.meta.url).href,
    close: new URL('./assets/original-map/ui/command-cancel.png', import.meta.url).href,
    learn: new URL('./assets/original-map/ui/command-learn.png', import.meta.url).href,
    shop: new URL('./assets/original-map/ui/command-shop.png', import.meta.url).href,
    codex: new URL('./assets/original-map/ui/command-codex.png', import.meta.url).href,
    combine: new URL('./assets/original-map/ui/command-combine.png', import.meta.url).href,
    move: new URL('./assets/original-map/ui/command-move.png', import.meta.url).href,
    attack: new URL('./assets/original-map/ui/command-attack.png', import.meta.url).href,
    stop: new URL('./assets/original-map/ui/command-stop.png', import.meta.url).href,
    hold: new URL('./assets/original-map/ui/command-hold.png', import.meta.url).href,
    patrol: new URL('./assets/original-map/ui/command-patrol.png', import.meta.url).href,
    build: new URL('./assets/original-map/ui/command-build.png', import.meta.url).href,
};

type CommandIcon = keyof typeof originalCommands | keyof typeof paths;

export function setCommandIcon(button: HTMLElement, icon: CommandIcon, label?: string) {
    if (button.dataset.commandIcon !== icon) {
        button.classList.toggle('original-command', icon in originalCommands);
        if (icon in originalCommands) {
            const url = originalCommands[icon as keyof typeof originalCommands];
            button.style.setProperty('--original-command', `url("${url}")`);
        } else {
            const path = paths[icon as keyof typeof paths];
            const svg = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="black" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="${path}"/></svg>`;
            button.style.setProperty('--command-icon', `url("data:image/svg+xml,${encodeURIComponent(svg)}")`);
        }
        button.dataset.commandIcon = icon;
    }
    button.classList.toggle('command-icon-only', label !== undefined);
    button.classList.toggle('command-icon-label', label === undefined);
    if (label !== undefined && button.getAttribute('aria-label') !== label) {
        button.setAttribute('aria-label', label);
        button.title = label;
    }
}
