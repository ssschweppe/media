// Все запросы к бэкенду. Мини-приложение только читает
const API_URL = (import.meta.env.VITE_API_URL || "http://localhost:3000") + "/api/v1";

export async function get(path, params = {}) {
  const query = new URLSearchParams(Object.entries(params).filter(([, value]) => value)).toString();
  const response = await fetch(API_URL + path + (query && `?${query}`));

  if (!response.ok) throw new Error(response.status === 404 ? "not_found" : "server");

  return response.json();
}
