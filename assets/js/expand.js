// Shortens texts marked data-expandable-text to a few lines and shows the
// button that expands them again (data-expandable-toggle, aria-controls
// pointing at the text). The shortening itself is CSS on the
// data-shortened attribute, so without this script every text shows in
// full. The button only appears when the text really is cut off.

(() => {
  document.querySelectorAll("[data-expandable-toggle]").forEach((button) => {
    const text = document.getElementById(button.getAttribute("aria-controls"));
    if (!text) return;

    const more = button.textContent;
    const less = button.dataset.labelLess || more;

    // While shortened, the button shows only if lines are hidden.
    const update = () => {
      if (text.hasAttribute("data-shortened")) {
        button.hidden = text.scrollHeight <= text.clientHeight + 1;
      }
    };

    button.addEventListener("click", () => {
      const expand = text.hasAttribute("data-shortened");
      text.toggleAttribute("data-shortened", !expand);
      button.setAttribute("aria-expanded", String(expand));
      button.textContent = expand ? less : more;
    });

    text.setAttribute("data-shortened", "");
    update();
    window.addEventListener("resize", update);
  });
})();
