// Keep production URL imports separate so Vite does not eagerly import them during development.
export const modelUrls = import.meta.glob<string>("./assets/m2/*/*.{mdx,blp}", {
  query: "?url&no-inline", import: "default", eager: true,
});
