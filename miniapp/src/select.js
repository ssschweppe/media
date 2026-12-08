// Выпадающий список в стиле приложения: родной <select> не даёт оформить пункты
import { h } from "./dom.js";
import { icon } from "./icons.js";

let count = 0;

export function select(label, options, value, onChange) {
  const id = `select-${++count}`;
  let current = options.some(([v]) => v === value) ? value : options[0][0];

  const text = h("span", {});
  const button = h(
    "button",
    { class: "select__button", type: "button", "aria-expanded": "false", "aria-controls": id, "aria-labelledby": `${id}-label ${id}-value` },
    text,
    icon("chevron")
  );
  text.id = `${id}-value`;

  const items = options.map(([v, name]) =>
    h("button", { class: "select__option", type: "button", onclick: () => choose(v) }, name)
  );
  const list = h("div", { class: "select__list", id }, h("div", {}, items));
  const root = h("div", { class: "select" }, h("span", { class: "select__label", id: `${id}-label` }, label), button, list);

  function render() {
    text.textContent = options.find(([v]) => v === current)[1];
    items.forEach((item, i) => item.setAttribute("aria-pressed", options[i][0] === current));
  }

  function toggle(open) {
    root.classList.toggle("select--open", open);
    button.setAttribute("aria-expanded", open);
    list.inert = !open;
  }

  function choose(next) {
    toggle(false);
    button.focus();
    if (next === current) return;
    current = next;
    render();
    onChange(next);
  }

  button.addEventListener("click", () => toggle(!root.classList.contains("select--open")));
  root.addEventListener("keydown", (event) => {
    if (event.key !== "Escape") return;
    toggle(false);
    button.focus();
  });
  // фокус ушёл из списка — закрываем
  root.addEventListener("focusout", (event) => {
    if (event.relatedTarget && !root.contains(event.relatedTarget)) toggle(false);
  });
  document.addEventListener("click", (event) => {
    if (!root.contains(event.target)) toggle(false);
  });

  render();
  toggle(false);
  return root;
}
