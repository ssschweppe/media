// h("p", { class: "meta" }, "текст") — создаёт элемент. Строки вставляются как текст,
// поэтому разметка из базы не выполнится
export function h(tag, attributes = {}, ...children) {
  const element = document.createElement(tag);

  for (const [name, value] of Object.entries(attributes)) {
    if (name.startsWith("on")) element.addEventListener(name.slice(2), value);
    else if (value !== null && value !== undefined && value !== false) element.setAttribute(name, value);
  }

  element.append(...children.flat().filter((child) => child !== null && child !== undefined && child !== false));
  return element;
}

export const meta = (...parts) => h("p", { class: "meta" }, parts.filter(Boolean).join(" · "));
export const empty = (text) => h("p", { class: "empty" }, text);
