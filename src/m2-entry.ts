// Keep this entry small so the HTML loading screen appears before the game bundle.
const slowDownload = window.setTimeout(() => {
  document.getElementById("loading-detail")!.textContent = "网络较慢，仍在下载游戏程序。也可以重新加载，已缓存的资源会继续复用。";
  document.getElementById("loading-retry")!.hidden = false;
}, 15_000);

void import("./m2.ts").catch(() => {
  document.getElementById("loading-title")!.textContent = "游戏程序加载失败";
  document.getElementById("loading-detail")!.textContent = "请检查网络连接后重新加载。";
  document.getElementById("loading-retry")!.hidden = false;
}).finally(() => window.clearTimeout(slowDownload));
