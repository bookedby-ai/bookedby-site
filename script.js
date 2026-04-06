const yearEl = document.getElementById("year");
if (yearEl) {
  yearEl.textContent = String(new Date().getFullYear());
}

const heroRotate = document.getElementById("hero-rotate");
const heroRotateWrap = document.getElementById("hero-rotate-wrap");
const heroPhrases = [
  "For booking-driven businesses",
  "That fills your calendar 24/7",
  "That captures every opportunity",
];
let heroIndex = 0;

function cycleHeroPhrase() {
  if (!heroRotate || !heroRotateWrap) return;
  heroRotateWrap.classList.add("is-fading");
  window.setTimeout(() => {
    heroIndex = (heroIndex + 1) % heroPhrases.length;
    heroRotate.textContent = heroPhrases[heroIndex];
    heroRotateWrap.classList.remove("is-fading");
  }, 220);
}

if (heroRotate && heroRotateWrap) {
  window.setInterval(cycleHeroPhrase, 3800);
}

const toggle = document.querySelector(".menu-toggle");
const panel = document.getElementById("mobile-nav");
if (toggle && panel) {
  function setOpen(open) {
    toggle.setAttribute("aria-expanded", open ? "true" : "false");
    toggle.setAttribute("aria-label", open ? "Close menu" : "Open menu");
    panel.hidden = !open;
  }

  toggle.addEventListener("click", () => {
    const open = toggle.getAttribute("aria-expanded") === "true";
    setOpen(!open);
  });

  panel.querySelectorAll("a").forEach((link) => {
    link.addEventListener("click", () => setOpen(false));
  });

  window.matchMedia("(min-width: 768px)").addEventListener("change", (e) => {
    if (e.matches) setOpen(false);
  });
}
