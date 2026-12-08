// Обложки публикаций — иллюстрации из фигмы (illustration/cover/*)
import { h } from "./dom.js";

const BY_SLUG = {
  "magazin-mebeli": "grid",
  "gde-najti-tehzadanie": "doc",
  "crm-servisnogo-centra": "nodes",
  "prilozhenie-dostavki": "formula",
  "sajt-muzeya": "matrix",
  "stroitelnaya-kompaniya": "shield",
};
const NAMES = Object.values(BY_SLUG);
const GRAY = ["nodes", "matrix"];

export function cover(slug) {
  // новым публикациям картинка достаётся по адресу и потом не меняется
  const name = BY_SLUG[slug] || NAMES[[...slug].reduce((sum, c) => sum + c.charCodeAt(0), 0) % NAMES.length];

  return h(
    "span",
    { class: GRAY.includes(name) ? "cover cover--gray" : "cover" },
    h("img", { src: `./art/${name}.svg`, alt: "", width: 220, height: 203 })
  );
}
