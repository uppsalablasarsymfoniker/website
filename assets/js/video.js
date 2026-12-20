// Plays a video in the page when its link (data-video, holding the YouTube
// ID) is pressed, by putting a youtube-nocookie.com player where the link
// was. Until then the page shows only our own thumbnail, so nothing is
// loaded from YouTube for visitors who never press play. Without this
// script the link opens the video on YouTube.

(() => {
  document.addEventListener("click", (event) => {
    const link = event.target.closest("a[data-video]");
    if (!link || event.metaKey || event.ctrlKey || event.shiftKey) return;
    event.preventDefault();

    const player = document.createElement("iframe");
    player.src =
      "https://www.youtube-nocookie.com/embed/" +
      encodeURIComponent(link.dataset.video) +
      "?autoplay=1&rel=0";
    player.title = link.dataset.title || "";
    player.allow = "autoplay; encrypted-media; picture-in-picture; fullscreen";
    player.allowFullscreen = true;
    player.referrerPolicy = "strict-origin-when-cross-origin";
    player.className = link.className;
    link.replaceWith(player);
    player.focus();
  });
})();
