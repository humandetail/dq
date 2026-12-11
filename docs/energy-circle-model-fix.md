# 默认能量圈模型修复

日期：2026-12-11。

## 实现状态

已完成。默认能量圈此前仅在选择皮肤后绘制，且缺少 `w000` 模型绑定。
预加载和逐帧绘制现在默认使用 `w000`；选择皮肤时继续使用对应对象。
从已提取的魔兽客户端导入原版 `CircleOfPower` MDX 和三张 BLP 贴图，使用原对象 1.5 倍缩放，没有模型替代。
[资源来源记录](energy-circle-model-import.json)。

## 验收状态

已通过本次改动的验收：`node checks/m2-energy-circle.mjs` 在开发服务通过；
`M2_ORIGIN=http://127.0.0.1:4173 node checks/m2-energy-circle.mjs` 在本地生产预览通过。
覆盖新局默认模型、切换 S545/g201、恢复默认、刷新续局、资源与运行异常检查。
[生产页面截图](evidence/energy-circle/default.png) 已查看确认，底座与符文可见。

运行 `npm run check`：类型检查通过；第一阶段 732 项测试中 727 通过、4 跳过，唯一失败为本地服务监听端口被沙箱禁止。
该用例以允许本地服务的权限单独运行 `node --conditions=td3-legacy-battlefield --test test/app.test.mjs` 后通过。
另行运行第二阶段 `node --test test/m3-original-battlefield.test.mjs test/v17-modes.test.mjs`，14 项全部通过。
合计 742 项通过、4 项跳过。`npm run build` 和 `git diff --check` 通过。
