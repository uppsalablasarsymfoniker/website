// Previous and next buttons for rows that scroll sideways, such as the
// "Sagt om oss" quotes on the home page. Markup: an element with
// data-carousel holding a data-carousel-track that scrolls, and a hidden
// data-carousel-buttons with data-carousel-previous and data-carousel-next.
// Without this script the row still scrolls by swiping or with the keyboard,
// so the buttons are only shown once it runs.

(() => {
  const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)");

  document.querySelectorAll("[data-carousel]").forEach((carousel) => {
    const track = carousel.querySelector("[data-carousel-track]");
    const buttons = carousel.querySelector("[data-carousel-buttons]");
    const previous = carousel.querySelector("[data-carousel-previous]");
    const next = carousel.querySelector("[data-carousel-next]");
    if (!track || !buttons || !previous || !next) return;

    // The button at an end is marked aria-disabled rather than disabled, so
    // it keeps keyboard focus after the step that reached the end.
    const step = (button, direction) => {
      if (button.getAttribute("aria-disabled") === "true") return;
      track.scrollBy({
        left: direction * track.clientWidth,
        behavior: reducedMotion.matches ? "auto" : "smooth",
      });
    };

    // A pixel of slack, since scroll positions can land on fractions.
    const update = () => {
      const max = track.scrollWidth - track.clientWidth;
      previous.setAttribute("aria-disabled", String(track.scrollLeft <= 1));
      next.setAttribute("aria-disabled", String(track.scrollLeft >= max - 1));
      buttons.hidden = max <= 1;
    };

    // The buttons take over from the scrollbar, which would otherwise show
    // under the cards after each step.
    track.style.scrollbarWidth = "none";

    previous.addEventListener("click", () => step(previous, -1));
    next.addEventListener("click", () => step(next, 1));
    track.addEventListener("scroll", update, { passive: true });
    window.addEventListener("resize", update);
    update();
  });
})();
