// «О проекте»: главное из фрейма about/mobile
import { h } from "./dom.js";

const label = (text) => h("p", { class: "label" }, text);
const accent = (text) => h("span", { class: "accent" }, text);

const PROBLEMS = [
  ["overpay", "Переплата за лишнее", "Функции, которые не понадобятся, уже включены в счёт"],
  ["hidden-savings", "Экономия на незаметном", "Без резервных копий и защиты сейчас — дорогой ремонт потом"],
  ["no-breakdown", "Сумма без расшифровки", "Видна только итоговая цифра — не с чем согласиться и не о чем спорить"],
];

const PRINCIPLES = [
  ["Наш принцип — достаточность", "Минимальный набор технологий, который решает задачу. Поэтому нам интереснее уменьшить смету, чем раздуть её"],
  ["Польза без договора", "Материалы полезны сами по себе — даже если вы никогда не станете нашим клиентом"],
];

export function about() {
  const term = (text, filled) => h("span", { class: filled ? "term term--accent" : "term" }, text);
  const op = (text) => h("span", { class: "accent" }, text);

  return [
    h("img", { class: "hero", src: "./art/hero.svg", alt: "", width: 345, height: 250 }),
    h("h1", {}, "Расскажем, из чего складывается ", accent("цена сайтов и приложений")),
    h("p", { class: "sub" }, "«Терракот» — медиа-сервис для тех, кто заказывает разработку и не обязан разбираться в технике."),
    h("p", { class: "sub" }, "Разбираем сметы и кейсы, объясняем, за что берут деньги, и даём чек-листы: что проверить и о чём спросить студию до договора."),
    h(
      "section",
      { class: "list" },
      label("Почему смету трудно проверить"),
      h("h2", { class: "title" }, "Одна цифра вместо состава работ"),
      PROBLEMS.map(([art, title, text]) =>
        h(
          "article",
          { class: "problem" },
          h("img", { src: `./art/${art}.svg`, alt: "", width: 112, height: 128 }),
          h("div", {}, h("h3", {}, title), h("p", {}, text))
        )
      )
    ),
    h(
      "section",
      { class: "list" },
      label("Как мы считаем"),
      h("h2", { class: "title" }, "Любую сумму можно ", accent("разложить на части")),
      h(
        "p",
        { class: "formula", "aria-label": "Смета = часы × ставка + резерв + хостинг на год" },
        term("смета", true), op("="), term("часы"), op("×"), term("ставка"), op("+"), term("резерв"), op("+"), term("хостинг на год")
      )
    ),
    h(
      "section",
      { class: "list" },
      label("Кто делает"),
      h("h2", { class: "title" }, "Медиа-сервис издаёт ", accent("IT-бюро Терракот")),
      PRINCIPLES.map(([title, text]) => h("div", { class: "rule" }, h("h3", {}, title), h("p", {}, text)))
    ),
  ];
}
