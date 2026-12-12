// Ubbe Undulaten, the orchestra's budgerigar, perched in the bottom right
// corner. Clicking him opens a speech bubble; feeding him seeds makes him
// whistle "Gubben Noak" (Bellman, public domain) through the Web Audio API.
// Sound only ever starts from a click. With reduced motion he still sings,
// but nothing moves.

(() => {
  const swedish = document.documentElement.lang !== "en";
  const text = swedish
    ? {
        name: "Ubbe Undulaten",
        hello: "Pip! Jag är Ubbe Undulaten, orkesterns undulat. Har du några frön?",
        feed: "Ge Ubbe frön",
        eating: "Mums, mums …",
        singing: "♪ Gubben Noak, gubben Noak … ♪",
        thanks: "Tack för fröna! Vill du höra en till?",
        hide: "Göm Ubbe",
      }
    : {
        name: "Ubbe the Budgie",
        hello: "Tweet! I'm Ubbe the Budgie, the orchestra's budgerigar. Got any seeds?",
        feed: "Feed Ubbe seeds",
        eating: "Nom, nom …",
        singing: "♪ Gubben Noak, gubben Noak … ♪",
        thanks: "Thanks for the seeds! Want to hear another?",
        hide: "Hide Ubbe",
      };

  try {
    if (sessionStorage.getItem("ubbe-hidden") === "1") return;
  } catch {}

  const reducedMotion = window.matchMedia(
    "(prefers-reduced-motion: reduce)",
  ).matches;

  // The page's theme tokens, with fallbacks in case Tailwind left one out.
  const token = (name, fallback) => `var(--color-${name}, ${fallback})`;

  // STYLES ------------------------------------------------------------------

  const style = document.createElement("style");
  style.textContent = `
    .ubbe { position: fixed; right: 16px; bottom: 16px; z-index: 40;
      display: flex; flex-direction: column; align-items: flex-end; gap: 8px;
      font-family: var(--font-body, system-ui, sans-serif); }
    .ubbe-bird { width: 72px; height: 88px; padding: 0; border: 0;
      background: none; cursor: pointer; border-radius: 12px; }
    .ubbe-bird:focus-visible { outline: 2px solid ${token("primary", "#B2292E")};
      outline-offset: 4px; }
    .ubbe-bird svg { width: 100%; height: 100%; overflow: visible; }
    .ubbe-bubble { position: relative; width: 240px; padding: 12px 16px;
      border-radius: 12px; background: ${token("card", "#fff")};
      color: ${token("base-content", "#1A1A1A")};
      border: 1px solid ${token("base-300", "#E0DDD8")};
      box-shadow: 0 8px 24px rgb(0 0 0 / 0.12); font-size: 15px; line-height: 1.5; }
    .ubbe-bubble[hidden] { display: none; }
    .ubbe-bubble::after { content: ""; position: absolute; right: 28px; bottom: -7px;
      width: 12px; height: 12px; background: inherit; transform: rotate(45deg);
      border-right: inherit; border-bottom: inherit; }
    .ubbe-bubble p { margin: 0 24px 12px 0; }
    .ubbe-feed { padding: 8px 16px; border: 0; border-radius: 8px; cursor: pointer;
      font: inherit; font-weight: 600;
      background: ${token("primary", "#B2292E")};
      color: ${token("primary-content", "#fff")}; }
    .ubbe-feed:hover { background: ${token("primary-hover", "#8B1A2B")}; }
    .ubbe-feed:disabled { opacity: 0.6; cursor: default; }
    .ubbe-feed:focus-visible, .ubbe-hide:focus-visible {
      outline: 2px solid ${token("primary", "#B2292E")}; outline-offset: 2px; }
    .ubbe-hide { position: absolute; top: 4px; right: 4px; width: 32px; height: 32px;
      border: 0; border-radius: 8px; background: none; cursor: pointer;
      font-size: 20px; line-height: 1; color: ${token("muted", "#6B6460")}; }
    .ubbe-seed, .ubbe-note { position: fixed; left: 0; top: 0; z-index: 41;
      pointer-events: none; }
    .ubbe-seed { width: 6px; height: 9px; border-radius: 50%; background: #B8863B; }
    .ubbe-note { font-size: 20px; line-height: 1; color: ${token("primary", "#B2292E")}; }
    @media (max-width: 640px) {
      .ubbe { right: 8px; bottom: 8px; }
      .ubbe-bird { width: 56px; height: 68px; }
    }
  `;
  document.head.append(style);

  // THE BIRD ----------------------------------------------------------------

  // Drawn facing left, towards the page, in budgerigar colours: a green body,
  // a yellow face with black barring, a blue cere and violet cheek spots.
  const bird = `
    <svg viewBox="0 0 100 124" aria-hidden="true">
      <line x1="8" y1="112" x2="96" y2="112" stroke="#7A5230" stroke-width="5" stroke-linecap="round"/>
      <path d="M62 92 L88 122 L80 123 L56 98 Z" fill="#2F5E9E"/>
      <path d="M58 94 L78 124 L71 124 L53 99 Z" fill="#3B7BC8"/>
      <g class="ubbe-body">
        <ellipse cx="52" cy="74" rx="25" ry="31" fill="#6DBE45"/>
        <path d="M54 52 C76 56 80 84 66 100 C62 86 56 70 54 52 Z" fill="#E8D44D"/>
        <g stroke="#1A1A1A" stroke-width="2.2" fill="none" stroke-linecap="round">
          <path d="M57 58 q6 2 10 8"/><path d="M58 66 q6 2 10 8"/>
          <path d="M59 74 q5 2 8 8"/><path d="M60 82 q4 2 6 7"/>
        </g>
        <g class="ubbe-head">
          <circle cx="44" cy="36" r="21" fill="#F4DE52"/>
          <g stroke="#1A1A1A" stroke-width="2" fill="none" stroke-linecap="round">
            <path d="M48 18 q8 2 13 9"/><path d="M52 25 q6 2 10 8"/>
            <path d="M54 33 q5 2 8 7"/>
          </g>
          <path d="M25 33 q-2 -6 4 -8 q4 1 3 6 Z" fill="#4A7BD0"/>
          <path d="M24 35 q-10 4 -6 14 q3 -4 9 -5 Z" fill="#E9A23B"/>
          <circle cx="36" cy="32" r="4.5" fill="#fff"/>
          <circle cx="35.5" cy="32" r="2.8" fill="#1A1A1A"/>
          <ellipse cx="34" cy="49" rx="4" ry="3" fill="#6B4FC8"/>
          <circle cx="30" cy="55" r="1.8" fill="#1A1A1A"/>
          <circle cx="38" cy="56" r="1.8" fill="#1A1A1A"/>
        </g>
      </g>
      <g stroke="#8C8C8C" stroke-width="3" stroke-linecap="round" fill="none">
        <path d="M44 102 l-3 10"/><path d="M56 102 l2 10"/>
      </g>
    </svg>`;

  // ELEMENTS ----------------------------------------------------------------

  const root = document.createElement("div");
  root.className = "ubbe";
  root.innerHTML = `
    <div class="ubbe-bubble" id="ubbe-bubble" hidden>
      <button type="button" class="ubbe-hide" aria-label="${text.hide}">×</button>
      <p aria-live="polite">${text.hello}</p>
      <button type="button" class="ubbe-feed">${text.feed}</button>
    </div>
    <button type="button" class="ubbe-bird" aria-label="${text.name}"
      aria-expanded="false" aria-controls="ubbe-bubble">${bird}</button>`;
  document.body.append(root);

  const bubble = root.querySelector(".ubbe-bubble");
  const message = bubble.querySelector("p");
  const feedButton = root.querySelector(".ubbe-feed");
  const birdButton = root.querySelector(".ubbe-bird");
  const head = root.querySelector(".ubbe-head");
  const body = root.querySelector(".ubbe-body");

  const toggle = (open) => {
    bubble.hidden = !open;
    birdButton.setAttribute("aria-expanded", String(open));
  };

  birdButton.addEventListener("click", () => {
    toggle(bubble.hidden);
    if (!bubble.hidden) chirp();
  });
  root.querySelector(".ubbe-hide").addEventListener("click", () => {
    try {
      sessionStorage.setItem("ubbe-hidden", "1");
    } catch {}
    root.remove();
    style.remove();
  });
  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape" && !bubble.hidden) {
      toggle(false);
      birdButton.focus();
    }
  });

  // SOUND -------------------------------------------------------------------

  let audio = null;
  const context = () => {
    audio ??= new (window.AudioContext || window.webkitAudioContext)();
    if (audio.state === "suspended") audio.resume();
    return audio;
  };

  // One whistled note: a sine that slides up into pitch, with a fast vibrato,
  // which sounds more like a bird than a plain tone.
  const whistle = (frequency, start, length) => {
    const ctx = context();
    const t = ctx.currentTime + start;
    const tone = ctx.createOscillator();
    const vibrato = ctx.createOscillator();
    const depth = ctx.createGain();
    const volume = ctx.createGain();

    tone.type = "sine";
    tone.frequency.setValueAtTime(frequency * 0.94, t);
    tone.frequency.exponentialRampToValueAtTime(frequency, t + 0.04);
    vibrato.frequency.value = 28;
    depth.gain.value = frequency * 0.012;
    vibrato.connect(depth).connect(tone.frequency);

    volume.gain.setValueAtTime(0, t);
    volume.gain.linearRampToValueAtTime(0.16, t + 0.02);
    volume.gain.setValueAtTime(0.16, t + length * 0.7);
    volume.gain.exponentialRampToValueAtTime(0.0001, t + length);
    tone.connect(volume).connect(ctx.destination);

    tone.start(t);
    vibrato.start(t);
    tone.stop(t + length + 0.02);
    vibrato.stop(t + length + 0.02);
  };

  const chirp = () => {
    whistle(2400, 0, 0.07);
    whistle(2900, 0.09, 0.09);
  };

  const crunch = () => {
    const ctx = context();
    const length = 0.05;
    const buffer = ctx.createBuffer(1, ctx.sampleRate * length, ctx.sampleRate);
    const data = buffer.getChannelData(0);
    for (let i = 0; i < data.length; i += 1) {
      data[i] = (Math.random() * 2 - 1) * (1 - i / data.length);
    }
    const source = ctx.createBufferSource();
    const volume = ctx.createGain();
    volume.gain.value = 0.08;
    source.buffer = buffer;
    source.connect(volume).connect(ctx.destination);
    source.start();
  };

  // "Gubben Noak" in G, an octave up: [semitones above G5, beats].
  const melody = [
    [0, 1], [0, 1], [0, 1], [4, 1],
    [2, 1], [2, 1], [2, 1], [5, 1],
    [4, 1], [4, 1], [2, 1], [2, 1], [0, 2],
  ];
  const beat = 0.3;
  const g5 = 784;

  const sing = () => {
    let at = 0.1;
    melody.forEach(([step, beats]) => {
      const frequency = g5 * 2 ** (step / 12);
      whistle(frequency, at, beats * beat * 0.85);
      setTimeout(note, at * 1000);
      at += beats * beat;
    });
    return at;
  };

  // MOTION ------------------------------------------------------------------

  const beak = () => {
    const box = birdButton.getBoundingClientRect();
    return { x: box.left + box.width * 0.2, y: box.top + box.height * 0.36 };
  };

  const animate = (element, frames, options) =>
    reducedMotion || !element.animate
      ? Promise.resolve()
      : element.animate(frames, options).finished;

  const peck = () =>
    animate(
      head,
      [
        { transform: "rotate(0deg)" },
        { transform: "rotate(-14deg) translate(-2px, 4px)" },
        { transform: "rotate(0deg)" },
      ],
      { duration: 220, easing: "ease-in-out" },
    );

  const note = () => {
    if (reducedMotion) return;
    const { x, y } = beak();
    const element = document.createElement("span");
    element.className = "ubbe-note";
    element.setAttribute("aria-hidden", "true");
    element.textContent = Math.random() < 0.5 ? "♪" : "♫";
    document.body.append(element);
    const drift = -20 - Math.random() * 30;
    animate(
      element,
      [
        { transform: `translate(${x}px, ${y}px) scale(0.6)`, opacity: 0 },
        { transform: `translate(${x - 6}px, ${y - 12}px)`, opacity: 1, offset: 0.2 },
        { transform: `translate(${x + drift}px, ${y - 70}px) rotate(-20deg)`, opacity: 0 },
      ],
      { duration: 1400, easing: "ease-out" },
    ).then(() => element.remove());
  };

  const seed = (delay) =>
    new Promise((resolve) => {
      setTimeout(() => {
        const from = feedButton.getBoundingClientRect();
        const to = beak();
        const x0 = from.left + from.width / 2 + (Math.random() - 0.5) * 40;
        const y0 = from.top;
        const element = document.createElement("span");
        element.className = "ubbe-seed";
        element.setAttribute("aria-hidden", "true");
        document.body.append(element);
        const arc = Math.min(y0, to.y) - 40;
        animate(
          element,
          [
            { transform: `translate(${x0}px, ${y0}px) rotate(0deg)` },
            {
              transform: `translate(${(x0 + to.x) / 2}px, ${arc}px) rotate(180deg)`,
              offset: 0.5,
            },
            { transform: `translate(${to.x}px, ${to.y}px) rotate(360deg)` },
          ],
          { duration: 600, easing: "ease-in" },
        ).then(() => {
          element.remove();
          crunch();
          peck().then(resolve);
        });
      }, delay);
    });

  const sway = (seconds) =>
    animate(
      body,
      [
        { transform: "rotate(0deg)" },
        { transform: "rotate(-4deg)" },
        { transform: "rotate(4deg)" },
        { transform: "rotate(0deg)" },
      ],
      {
        duration: beat * 4000,
        iterations: Math.ceil(seconds / (beat * 4)),
        easing: "ease-in-out",
      },
    );

  head.style.transformOrigin = "44px 50px";
  head.style.transformBox = "view-box";
  body.style.transformOrigin = "52px 105px";
  body.style.transformBox = "view-box";

  feedButton.addEventListener("click", async () => {
    feedButton.disabled = true;
    context();
    message.textContent = text.eating;
    await Promise.all([0, 180, 360, 540].map(seed));
    message.textContent = text.singing;
    const seconds = sing();
    sway(seconds);
    setTimeout(() => {
      message.textContent = text.thanks;
      feedButton.disabled = false;
    }, seconds * 1000 + 300);
  });
})();
