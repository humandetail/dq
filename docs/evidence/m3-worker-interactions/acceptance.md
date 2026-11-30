# 工人右键与选择回归

## 已实现

- 工人右键点到敌人仍发送移动命令；塔和独立召唤的攻击指令保持原分支。
- 工人及英雄头像只在本局或英雄名单/形态变化时重建，不再每秒替换 DOM 节点，避免按下与松开之间刷新导致点击丢失。双击聚焦读取实时单位位置。
- 打金统计文字和面板底色透传战场点击；排行展开按钮和列表仍接收交互。

## 已验收

`reproduce.cjs` 使用本机 Chrome，在真实 `/m2.html` 页面注入测试用的指令捕获器和固定敌人，执行实际鼠标操作，不在生产代码中增加测试入口。

旧代码三项信号：右键敌人未发送移动指令；统计文字命中面板而非画布；按下头像后刷新再松开，未选中工人。见 `before.log`。

修复后三次连续通过：工人右键敌人发送 `move-worker`；统计文字下命中 `field`；头像点击跨越界面刷新后依然选中工人并能发出移动命令。见 `after-1.log` 至 `after-3.log`。

`npm run check` 通过（类型检查、完整测试、构建），日志见 `check.log`。构建仍提示既有的大包尺寸。

运行方式：启动 `npm run dev`，安装或指定已有 Playwright Core，再运行：

```sh
PLAYWRIGHT_MODULE=/absolute/path/to/playwright-core node docs/evidence/m3-worker-interactions/reproduce.cjs
```

可用 `TD3_URL` 指定测试页面。测试创建独立的无头浏览器，不读取用户存档。

本轮未提交、推送或部署。
