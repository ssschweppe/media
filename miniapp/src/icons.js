// Стрелки из макета: lucide/arrow-up-right и уголок «Rectangle 373»
const ICONS = {
  arrow: ["arrow", "0 0 24 24", "M17 17V7H7M17 7 7 17", 2],
  chevron: ["chevron", "0 0 8.5 8.5", "M8.5 8H.5V0", 1],
};

export function icon(name) {
  const [className, viewBox, d, width] = ICONS[name];
  const make = (tag, attributes) => {
    const element = document.createElementNS("http://www.w3.org/2000/svg", tag);
    for (const [key, value] of Object.entries(attributes)) element.setAttribute(key, value);
    return element;
  };
  const svg = make("svg", { class: className, viewBox, fill: "none", "aria-hidden": "true" });
  svg.append(make("path", { d, stroke: "currentColor", "stroke-width": width, "stroke-linecap": "square", "stroke-linejoin": "round" }));
  return svg;
}
