// Eighth notes that trail the mouse pointer. Decoration only: the notes are
// hidden from assistive technology, never catch clicks, and stay off for
// touch screens and for visitors who ask for reduced motion.

(() => {
  const finePointer = window.matchMedia("(pointer: fine)");
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
  if (!finePointer.matches || reducedMotion.matches) return;

  const glyphs = ["♪", "♫", "♪", "♬"];
  const spacing = 28; // pixels of pointer travel between two notes
  const lifetime = 1100; // milliseconds a note stays on screen
  const maxNotes = 24;

  let last = null;
  let live = 0;

  const spawn = (x, y) => {
    if (live >= maxNotes) return;
    live += 1;

    const note = document.createElement("span");
    note.textContent = glyphs[Math.floor(Math.random() * glyphs.length)];
    note.setAttribute("aria-hidden", "true");
    const size = 16 + Math.random() * 10;
    Object.assign(note.style, {
      position: "fixed",
      left: "0",
      top: "0",
      zIndex: "50",
      pointerEvents: "none",
      userSelect: "none",
      fontSize: `${size}px`,
      lineHeight: "1",
      color: "var(--color-primary, currentColor)",
      willChange: "transform, opacity",
    });
    document.body.append(note);

    const drift = (Math.random() - 0.5) * 40;
    const tilt = (Math.random() - 0.5) * 50;
    const from = `translate(${x - size / 3}px, ${y - size}px)`;
    const to = `translate(${x - size / 3 + drift}px, ${y - size - 48}px) rotate(${tilt}deg)`;

    note
      .animate(
        [
          { transform: `${from} scale(0.6)`, opacity: 0 },
          { transform: `${from} scale(1)`, opacity: 0.9, offset: 0.15 },
          { transform: to, opacity: 0 },
        ],
        { duration: lifetime, easing: "cubic-bezier(.2,.7,.3,1)" },
      )
      .finished.finally(() => {
        note.remove();
        live -= 1;
      });
  };

  document.addEventListener(
    "pointermove",
    (event) => {
      if (event.pointerType !== "mouse") return;
      const { clientX: x, clientY: y } = event;
      if (last && Math.hypot(x - last.x, y - last.y) < spacing) return;
      last = { x, y };
      spawn(x, y);
    },
    { passive: true },
  );
})();
