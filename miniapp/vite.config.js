import { defineConfig } from "vite";

// base "./" — чтобы собранное приложение открывалось и из подпапки (например, на GitHub Pages)
export default defineConfig({
  base: "./",
  server: { host: "127.0.0.1", port: 5173, strictPort: true },
});
