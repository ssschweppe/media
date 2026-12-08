// Роутинг по адресу после «#»: обновление страницы не теряет экран
import "./style.css";
import { feed, post, checklists, checklist } from "./screens.js";
import { about } from "./about.js";
import { closeMenu, markSection } from "./menu.js";
import { h, empty } from "./dom.js";

const screen = document.getElementById("screen");
let visit = 0;

// [раздел меню, адрес, экран]
const routes = [
  ["checklist", /^(#\/?|#\/checklist)?$/, checklists],
  ["checklist", /^#\/checklist\/([\w-]+)$/, checklist],
  ["project", /^#\/project$/, feed],
  ["project", /^#\/post\/([\w-]+)$/, post],
  ["about", /^#\/about$/, about],
];

// плавное появление экрана, блоки выезжают по очереди
function put(...content) {
  content.forEach((element, i) => element.style.setProperty("--i", Math.min(i, 6)));
  screen.replaceChildren(...content);
}

async function show() {
  const current = ++visit;
  const [section, pattern, render] = routes.find(([, p]) => p.test(location.hash)) || routes[0];
  const slug = location.hash.match(pattern)?.[1];

  markSection(section);
  closeMenu();
  // «Загружаем…» только если ответ задерживается, чтобы экран не мигал
  const loading = setTimeout(() => current === visit && put(empty("Загружаем…")), 250);

  try {
    const content = await render(slug);
    // Пока шёл запрос, могли открыть другой экран
    if (current !== visit) return;
    put(...content);
  } catch (error) {
    if (current !== visit) return;
    put(
      empty(error.message === "not_found" ? "Такой страницы нет." : "Не получилось загрузить. Проверьте связь."),
      h("button", { class: "button", type: "button", onclick: show }, "Повторить")
    );
  } finally {
    clearTimeout(loading);
  }
  window.scrollTo(0, 0);
}

window.addEventListener("hashchange", show);
show();
