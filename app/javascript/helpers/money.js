// Рубли → «0,62–1,24 млн ₽» или «640–980 тыс. ₽», как money_range в ExamplesHelper
export function million(value) {
  const step = value >= 1e7 ? 10 : 100
  return (Math.round(value / 1e6 * step) / step).toString().replace(".", ",")
}

export function moneyRange(low, high) {
  if (high >= 5e5) return `${million(low)}–${million(high)} млн ₽`
  return `${Math.round(low / 1000)}–${Math.round(high / 1000)} тыс. ₽`
}
