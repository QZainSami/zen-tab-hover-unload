// Hover Unload prototype for Zen 1.24.1b / Sine.
(() => {
  if (location.href !== 'chrome://browser/content/browser.xhtml') return;
  const key = '__hoverUnloadPrototype';
  window[key]?.();
  const doc = window.document;
  const style = doc.createElement('style');
  style.textContent = `
    .hover-unload-button {
      display: none !important;
      flex: 0 0 auto !important;
      align-items: center !important;
      justify-content: center !important;
      width: 24px !important;
      height: 24px !important;
      min-width: 0 !important;
      margin: 0 2px 0 0 !important;
      padding: 0 !important;
      border: 0 !important;
      border-radius: var(--border-radius-small, 5px) !important;
      background: transparent !important;
      color: inherit !important;
      opacity: 0.75 !important;
      cursor: pointer !important;
      -moz-appearance: none !important;
      appearance: none !important;
    }
    .tabbrowser-tab:hover:not([pending]):not([discarded]):not([busy]) .hover-unload-button,
    .hover-unload-button:focus-visible {
      display: inline-flex !important;
    }
    .hover-unload-button:hover {
      opacity: 1 !important;
      background: var(--toolbarbutton-hover-background, color-mix(in srgb, currentColor 14%, transparent)) !important;
    }
    .hover-unload-button:active {
      background: var(--toolbarbutton-active-background, color-mix(in srgb, currentColor 22%, transparent)) !important;
    }
    .tabbrowser-tab:is([pinned], [zen-essential]) .tab-content {
      position: relative !important;
    }
    .tabbrowser-tab:is([pinned], [zen-essential]) .hover-unload-button {
      position: absolute !important;
      top: 50% !important;
      left: 50% !important;
      transform: translate(-50%, -50%) !important;
      margin: 0 !important;
      z-index: 5 !important;
      background: var(--toolbar-bgcolor, #2b2b30) !important;
      opacity: 0.95 !important;
      box-shadow: 0 1px 4px rgba(0, 0, 0, 0.45) !important;
    }
    .tabbrowser-tab:is([pinned], [zen-essential]) .hover-unload-button:hover {
      opacity: 1 !important;
      background: color-mix(in srgb, var(--toolbar-bgcolor, #2b2b30), white 18%) !important;
    }
    .hover-unload-button svg {
      width: 14px !important;
      height: 14px !important;
      pointer-events: none !important;
      display: block !important;
    }
  `;
  doc.documentElement.append(style);
  const SVG_NS = 'http://www.w3.org/2000/svg';
  function createPowerIcon() {
    const svg = doc.createElementNS(SVG_NS, 'svg');
    svg.setAttribute('viewBox', '0 0 16 16');
    svg.setAttribute('fill', 'none');
    svg.setAttribute('stroke', 'currentColor');
    svg.setAttribute('stroke-width', '1.6');
    svg.setAttribute('stroke-linecap', 'round');
    svg.setAttribute('aria-hidden', 'true');
    const line = doc.createElementNS(SVG_NS, 'line');
    line.setAttribute('x1', '8');
    line.setAttribute('y1', '2.5');
    line.setAttribute('x2', '8');
    line.setAttribute('y2', '8');
    const arc = doc.createElementNS(SVG_NS, 'path');
    arc.setAttribute('d', 'M 5.13 4.4 A 5 5 0 1 0 10.87 4.4');
    svg.append(line, arc);
    return svg;
  }
  function add(tab) {
    if (!tab.matches?.('.tabbrowser-tab')) return;
    const content = tab.querySelector('.tab-content');
    if (!content || content.querySelector('.hover-unload-button')) return;
    const button = doc.createElementNS('http://www.w3.org/1999/xhtml', 'button');
    button.className = 'hover-unload-button';
    button.type = 'button';
    button.append(createPowerIcon());
    button.title = 'Unload tab';
    button.setAttribute('aria-label', 'Unload tab');
    for (const name of ['pointerdown', 'mousedown', 'dblclick', 'auxclick', 'dragstart']) {
      button.addEventListener(name, event => {
        event.stopPropagation();
        if (name === 'dragstart') event.preventDefault();
      });
    }
    button.addEventListener('click', async event => {
      event.preventDefault();
      event.stopPropagation();
      if (event.button !== 0 || tab.hasAttribute('pending')) return;
      try {
        await gBrowser.explicitUnloadTabs([tab]);
      } catch (error) {
        console.error('[Hover Unload] Native unload failed:', error);
      }
    });
    const closeButton = content.querySelector('.tab-close-button');
    if (closeButton) {
      closeButton.before(button);
    } else {
      content.append(button);
    }
  }
  function scan() { doc.querySelectorAll('.tabbrowser-tab').forEach(add); }
  scan();
  let queued = false;
  const observer = new MutationObserver(() => {
    if (queued) return;
    queued = true;
    window.queueMicrotask(() => { queued = false; scan(); });
  });
  observer.observe(gBrowser.tabContainer, { childList: true, subtree: true });
  const cleanup = () => {
    observer.disconnect();
    style.remove();
    doc.querySelectorAll('.hover-unload-button').forEach(button => button.remove());
    delete window[key];
  };
  window[key] = cleanup;
  window.addUnloadListener?.(cleanup);
  window.addEventListener('unload', cleanup, { once: true });
})();
