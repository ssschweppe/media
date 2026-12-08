// Чек-листы и «Под мой проект». Каждый экран возвращает список элементов
import { get } from "./api.js";
import { h, meta, empty } from "./dom.js";
import { select } from "./select.js";
import { cover } from "./art.js";
import { icon } from "./icons.js";

const PROJECT_KEY = "terrakot.project";

function read(key, fallback) {
  try {
    return JSON.parse(localStorage.getItem(key)) || fallback;
  } catch {
    return fallback; // испорченное значение просто забываем
  }
}

const date = (iso) => iso && new Date(iso).toLocaleDateString("ru-RU", { day: "numeric", month: "long" });
const back = (href, text) => h("a", { class: "back", href }, icon("chevron"), text);

export async function checklists() {
  const { categories } = await get("/categories");

  return [
    h("h1", {}, "Что проверить в смете"),
    h("p", { class: "sub" }, "Выберите, что вы заказываете"),
    h(
      "div",
      { class: "list" },
      categories.map((c) =>
        h(
          "a",
          { class: "card row", href: `#/checklist/${c.slug}` },
          h("span", {}, h("h2", {}, c.name), c.description && h("p", { class: "hint" }, c.description)),
          icon("arrow")
        )
      )
    ),
  ];
}

// Отметки «сошлось» остаются в браузере, на сервер ничего не уходит
export async function checklist(slug) {
  const { category, blocks } = await get(`/checklists/${encodeURIComponent(slug)}`);
  const key = `terrakot.checklist.${slug}`;
  const found = new Set(read(key, []));
  const total = h("p", { class: "total__text" });
  const bar = h("span", {});
  const showTotal = () => {
    const done = blocks.filter((b) => found.has(b.code)).length;
    total.textContent = `Сошлось ${done} из ${blocks.length}`;
    bar.style.transform = `scaleX(${blocks.length ? done / blocks.length : 0})`;
  };
  showTotal();

  const item = (block) => {
    const box = h("input", {
      type: "checkbox",
      onchange: (event) => {
        if (event.target.checked) found.add(block.code);
        else found.delete(block.code);
        localStorage.setItem(key, JSON.stringify([...found]));
        showTotal();
      },
    });
    box.checked = found.has(block.code);
    const required = block.level === "required";

    return h(
      "div",
      { class: "card check" },
      h("span", { class: required ? "pill" : "pill pill--quiet" }, required ? "важное" : "желательно"),
      h("label", {}, box, h("h2", {}, block.title)),
      block.hint && h("p", { class: "hint" }, `В смете: ${block.hint}`),
      h("p", { class: "why" }, block.why_it_matters),
      h("p", { class: "ask" }, `(?) ${block.question}`)
    );
  };

  return [
    back("#/", "Другой тип продукта"),
    h("h1", {}, category),
    h("div", { class: "total" }, total, h("div", { class: "total__bar" }, bar)),
    h("div", { class: "list" }, blocks.map(item)),
  ];
}

// Лента под проект: выбранные тип и стадия запоминаются в браузере
export async function feed() {
  const project = read(PROJECT_KEY, {});
  const [{ categories }, { stages }] = await Promise.all([get("/categories"), get("/about")]);
  const list = h("div", { class: "list feed" });
  let request = 0;

  const load = async () => {
    const current = ++request;
    list.classList.add("feed--loading");
    try {
      const { posts } = await get("/posts", project);
      if (current !== request) return;
      list.replaceChildren(...(posts.length ? posts.map(card) : [empty("Под такой проект пока ничего нет.")]));
    } finally {
      if (current === request) list.classList.remove("feed--loading");
    }
  };

  const filter = (name, label, options) =>
    select(label, [["", "Не важно"], ...options], project[name] || "", (value) => {
      project[name] = value;
      localStorage.setItem(PROJECT_KEY, JSON.stringify(project));
      load().catch(() => list.replaceChildren(empty("Не получилось загрузить. Проверьте связь.")));
    });

  await load();

  return [
    h("h1", {}, "Под мой проект"),
    h(
      "div",
      { class: "filters" },
      filter("category", "Что делаете", categories.map((c) => [c.slug, c.name])),
      filter("stage", "На какой стадии", stages.map((s) => [s.key, s.name]))
    ),
    list,
  ];
}

const card = (p, i) =>
  h(
    "a",
    { class: "card post", href: `#/post/${p.slug}`, style: `--i: ${Math.min(i, 6)}` },
    cover(p.slug),
    p.rubric && h("span", { class: "pill" }, p.rubric.toLowerCase()),
    h("h2", {}, p.title),
    p.lead && h("p", { class: "why" }, p.lead),
    meta(p.category, date(p.published_at))
  );

export async function post(slug) {
  const data = await get(`/posts/${slug}`);
  // body_html собран сервером из Markdown с вырезанным HTML, поэтому вставляется как есть
  const body = h("div", { class: "body" });
  body.innerHTML = data.body_html;

  const comment = (c) =>
    h(
      "div",
      { class: "comment" },
      meta(c.author_name, date(c.created_at)),
      h("p", {}, c.body),
      c.replies?.length > 0 && h("div", { class: "replies" }, c.replies.map(comment))
    );

  return [
    back("#/project", "К подборке"),
    meta(data.rubric, data.category, date(data.published_at)),
    h("h1", {}, data.title),
    data.lead && h("p", { class: "sub" }, data.lead),
    cover(data.slug),
    body,
    data.tags.length > 0 && h("p", { class: "tags" }, data.tags.map((t) => h("span", {}, t))),
    data.next_posts.length > 0 &&
      h(
        "div",
        { class: "list" },
        h("h2", {}, "Дальше"),
        data.next_posts.map((n) =>
          h("a", { class: "card row", href: `#/post/${n.slug}` }, n.title, icon("arrow"))
        )
      ),
    data.comments.length > 0 && h("div", { class: "list" }, h("h2", {}, "Комментарии"), data.comments.map(comment)),
    h("a", { class: "button", href: data.url, target: "_blank", rel: "noopener" }, "Открыть на сайте"),
  ].filter(Boolean);
}
