// Бургер-меню на <dialog>: фокус и Esc браузер обрабатывает сам
const menu = document.querySelector(".menu");

export function closeMenu() {
  if (!menu.open || menu.classList.contains("menu--closing")) return;

  menu.classList.add("menu--closing");
  // таймер, а не animationend: без анимаций (настройка системы) событие не придёт
  setTimeout(() => {
    menu.close();
    menu.classList.remove("menu--closing");
  }, 180);
}

export function markSection(section) {
  for (const link of menu.querySelectorAll("a")) {
    if (link.dataset.section === section) link.setAttribute("aria-current", "page");
    else link.removeAttribute("aria-current");
  }
}

document.querySelector(".burger").addEventListener("click", () => menu.showModal());
menu.querySelector(".menu__close").addEventListener("click", closeMenu);
menu.addEventListener("click", (event) => {
  // нажатие мимо белой панели или по пункту меню
  if (event.target === menu || event.target.closest("a")) closeMenu();
});
menu.addEventListener("cancel", (event) => {
  event.preventDefault();
  closeMenu();
});
