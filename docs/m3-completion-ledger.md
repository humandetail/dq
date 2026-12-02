# M3 执行台账

## 2026-12-02 地面物品与经验书交接

已修复模型本体的拾取命中，并补齐经验书／能量书右键拿起、交塔、放地、拾回及主动使用的区分。实现与验收分列于[物品交互记录](m3-item-interaction-2026-12-02.md)；桌面实际鼠标操作、交塔后读档及全量检查通过，随本次修复提交。

## 2026-12-01 手机弱网加载

已完成当前战场按需预载、首屏进度、缓存复用、超时重试及战斗程序就绪门禁。实现与验收分列于[资源加载记录](m3-resource-loading-2026-12-01.md)；手机弱网、失败恢复、实际选择英雄及读档回归通过，未公开发布。

## 2026-12-01 魔兽操作与团队单人

五项已批准范围的实现与独立验收见[操作与手机界面记录](m3-warcraft-ui-2026-12-01.md)。新局团队 1 人规则覆盖此前个人模式设定，历史正常整局证据不自动代表新经济版本。

M2 的行为和 ID 证据仍见 [M2 历史台账](m2-completion-ledger.md)和 [M2 历史运行覆盖](m2-runtime-coverage.json)。以下状态面向 M3 工作树。每个最终候选的受控、正常局、浏览器和公开证据分别登记。

[逐 ID 运行台账](m3-object-status.json)记录每一张卡、塔线与绑定技能、每一件图鉴物品及配方、兑换、礼盒与辅助模型的实际配置入口。规则、字段、来源和初始接收状态见 [逐 ID 依赖](m3-target-dependencies.json)。通过 `node tools/check-m3-runtime-coverage.mjs --complete --object-ledger docs/m3-object-status.json` 更新运行台账。行为、正常获取、读档和上线证据分别在本页及[正常验证记录](m3-normal-verification.md)登记。

## 验收状态索引

### 2026-12-01 物品操作时隐藏说明浮层

- **实现状态：已完成。** 右键拿起物品、进入技能／物品选目标时立即隐藏说明并将焦点移回战场；拿取、选目标、触屏操作及放置期间禁止悬停、残留焦点或指令栏刷新重新唤起浮层。取消后恢复普通悬停说明。
- **验收状态：已通过。** `node checks/m2-item-tooltip.mjs` 在修复前复现右键拿取后浮层未隐藏，修复后覆盖鬼切拿取、残留焦点、周期刷新、选目标、取消恢复、键盘说明及桌面／手机视口。已检查截图，拿取期间战场无物品说明遮挡。技能浮层既有回归也通过；其快捷键断言同步为已接入的原图 W／E 和学习键 O。`npm run check` 通过（499 项通过、3 项原图测试按条件跳过，随后原图专测 3/3 通过）。[浏览器回归](evidence/item-operation-tooltip-2026-12-01/browser.log) · [全量检查](evidence/item-operation-tooltip-2026-12-01/check.log) · [拿取画面](evidence/item-operation-tooltip-2026-12-01/right-click-clear.png)。
- **交付状态：随本次提交交付，未公开发布。**

### 2026-12-01 自动开启开局礼包与必选英雄

- **实现状态：已完成。** 按用户本次要求，新局及重开在首次保存前通过既有 `use-item` 命令开启特制橙色卡片 i004，保留原箱子、两把一级钥匙、权益钥匙与随机调用，不自动使用新手礼包 i006。英雄四选一立即弹出，选定前隐藏窗口导航和关闭按钮；关闭函数及面板切换入口统一拦截 Esc、遮罩点击、关闭和其他管理页跳转。选择实际提交后自动关闭，恢复一般窗口操作。
- **验收状态：已通过。** `node checks/m2-opening-choice.mjs` 修复前未出现自动选择窗口，修复后覆盖真实新档首次开包、奖励数量、禁止关闭／切页、刷新保持候选和物品不重复发放、手机视口选择、选择后正常关闭及重开再次自动开包。`npm run check` 通过（499 项通过、3 项原图测试按条件跳过，随后原图专测 3/3 通过）；`M3_VERIFY=1 node checks/m2-command-ui.mjs` 既有指挥界面回归通过。
- **交付状态：随本次提交交付，未公开发布。** 存量对局按已保存的礼包和选择状态恢复，不重跑新局初始化。

### 2026-12-01 地面物品与塔卡模型

- **实现状态：已完成。** `src/m2-scene.ts` 按真实地面实例绘制 MDX 模型；仅渲染 `slot=null` 的物品和塔卡，背包内不绘制，拾取／删除后下一帧退出，刷新按恢复的位置重新显示。复用已登记、贴图完整的 `dragonsoulchest`；336 个内容 ID 的原路径和显示尺寸记录在 `src/assets/m2/ground-items.json`，由 `node tools/build-ground-item-models.mjs` 生成。名称标签移至模型上方，保留原图标和拾取入口。
- **验收状态：已通过。** 模型遗漏的浏览器断言修复前失败；修复后 `node checks/m2-ground-items.mjs` 验证装备、箱子和塔卡实际模型提交、背包隐藏、丢弃、刷新与两类拾取消失。已检查截图，确认模型本体可见、标签没有盖住箱子。`npm run check` 通过（499 项通过、3 项原图测试按条件跳过，随后原图专测 3/3 通过）。[浏览器日志](evidence/ground-item-models-2026-12-01/browser.log) · [全量检查](evidence/ground-item-models-2026-12-01/check.log) · [实际画面](evidence/ground-item-models-2026-12-01/ground-items.png)。
- **交付状态：本地修改，未公开发布。** 地面物品仍使用完整宝箱替代外观，专属箱／钥匙／神符的原版网格与纹理未补齐；不将替代外观记作原模型已接入。物品 ID、坐标、充能、拾取、合成及战斗规则未改变。

### 2026-12-01 操作流程还原

- **实现状态：已完成。** 使用原图三份能力文本提取 334 项技能使用／学习快捷键，生成器为 `tools/build-original-hotkeys.py`；指令界面按技能 ID 分派按键。空地丢物提交实际点击坐标，沿原 `DropItemRange=1000` 检查；工人超距先接近，固定塔超距拒绝，无坐标的脚下丢弃入口保留。普通／挑战／神秘商店将物品交给当前所选单位，复用其六槽、装备准入及原拾取／合成生命周期。英雄回收恢复连续两次、500ms 真实时间确认，取消或切换选择后清除半次确认；不使用浏览器确认弹窗。攻击和停止作用于选组，切换当前单位保留选组；技能、学习、升级和回收仍以当前单位为对象。
- **验收状态：已通过。** `npm run check` 通过（旧地图条件 498 项通过、3 项原图测试跳过，随后原图专测 3/3 通过）；`test/m2-command.test.mjs` 在原图与旧地图各 5/5 通过，包含指定坐标、1000 距离、工人接近途中读档、工人满包时由所选英雄购买、神秘库存及目标失效不扣费。`node checks/m2-original-controls.mjs` 使用隔离无头 Chrome 验证原技能键、选目标、多选攻击／停止实际落地、选组保留、落点非脚下、所选买者和回收时限；`M3_VERIFY=1 node checks/m2-command-ui.mjs` 原指挥界面回归通过。首次专测使用不存在的商品搜索词、后一次在下一次界面刷新前断言提示，均修正测试输入／等待后复验通过。
- **交付状态：本地修改，未公开发布。** 原有技能数值、刷怪、经济参数和 C01 未因本轮操作修正而改变；上节福利与自动技能顺序修正仍保留。

### 2026-12-01 原图节奏差异修正

- **实现状态：已完成福利双领及两处自动技能顺序修复。** Q18 开放的 `SHOPITEM08 && SHOPITEM01` 分支只授予 J006 自动福利；移除 Web 的 J001 手动领取按钮，命令入口拒绝领取且不消耗随机数，旧档中的手动冷却字段不恢复领取资格。J006 的 5 秒首次、120 秒周期及原金额保持。源权益分支见 `reference/map-6.25/main.disasm:199540–199615`。流浪剑客及技能别名按 A063/A118 先于 A061/A119/A128，炼金术士按 A108 先于 A110；来源见 `docs/rules/autocast.md` 第 29/30、61/62 分支。四个正常流程验证脚本同步移除手动领取调用。
- **验收状态：代码回归通过。** 三项定向测试修复前均失败、修复后均通过；`npm run check` 通过（496 项通过、3 项原图测试在旧地图条件下跳过，随后原图专测 3/3 通过），原图条件下流浪剑客和炼金术士完整专项 8/8 通过，40 条具备多个自动技能的基础塔顺序与原图分支比对通过。四个修改后的检查脚本语法校验通过。
- **验收边界：** 依赖手动额外福利的历史正常局和经济成长证据不能作为本次修复后的验证结果；尚未重跑正常整局或公开发布。此前核出的自动施法命令被拒后继续扫描问题，本次未改动；C01 及刷怪参数沿已确认规则。

本轮 M3 性能暂时放行。原帧率、帧间隔、输入、积压和 8 毫秒补算阈值仍有效，原始未达标样本保留。后续在同一完整候选上复验 PF01 终态前积压、PF03 最高排队事件及实体峰值、满 300 秒冻结，以及同构建六次持续性能和公开版本性能。性能放行只涵盖性能验收，不覆盖场景行为、存档正确性、内容完整或公开交付。

| 验收 | 当前证据与待关闭项 |
| --- | --- |
| A01–A05 | R4 正常界面控制、旋转放置、存档、重开和完整波次自动回归通过。R12 独立无头验证指挥界面、右键自动施法与刷新、学习、商城、90 条配方、图鉴和热键。PF01 工程夹具从同波首批 100 点运行到正式容量失败，性能依本轮放行登记。 [R12 无头界面](evidence/m3-preflight-83/r12/headless-command-ui-repeat.log) · [R4 界面](evidence/m3-preflight-83/r4/browser-ui.log) |
| A06–A09 | 13 条资格正常达 Max 与 21 级，失败经济、并发和恢复另有定向。A07 真实玩家英雄原生死亡与复活没有可运行的正常入口，已记录源规则和受限边界。技能和实物按逐 ID 继续核。 [资格](evidence/m3-preflight-83/qualifications/) |
| A10–A11 | R12 精确重放 A10 五个登记种子，保留一局阵容击杀、三局超时、一局超限。三种正常终态均通过无头 Chrome 刷新、重开和账户防重。20261124 全局未取得 SSR，肉山战 345.075219 秒，阵容致死者 734，2192 次个人击杀、+54。73003 由工人使用第 45 波奖励的护符，2272 次个人击杀及金币均未变化，无杀手、+56。A11 的 14 自然零肉山击杀超时，2209 次兵线击杀、+55。 [五种子及三终态](evidence/m3-preflight-83/r12/endgame-index.json) · [原完整输入](evidence/m3-foundation/endgame-full/) |
| A12–A14 | R12 复杂档、写入失败恢复均通过。严格冻结 300001.029 毫秒，8.829 秒到正确终态，输入确认 3.8 毫秒，最长片 25.7 毫秒，超过 8 毫秒。R12 硬件解码 108 个模型、638 条绑定，351 项动作逐次送入 WebGL，无 GL 错误。公开材质／动作待部署验证。 [R12 模型动作](evidence/m3-preflight-83/r12/model-library-physical-input/) · [复杂档](evidence/m3-preflight-83/r12/complex-source-latest.log) · [严格冻结](evidence/m3-preflight-83/r12/performance/freeze-300-1/summary.log) |
| A15–A16 | R12 预览已发布，公开清单、795 个公开文件摘要、HTTPS 四选一及刷新复验通过。A15 公开正常整局与同址回退仍待验。真实旧生产 M2 包与 R12 本机同址更新、回退和再次升级通过。M3 独立档案、最新修订导入、双标签接管、事务中止及重开已有本机证据。两季全门槛有受控 300/300；R12 真实护符终态重开后，正常开箱使夏季第 3 项从 2 到 3，刷新无重复获分。 [发布](evidence/m3-preflight-83/r12/pages-release-verification.json) · [本机同址](evidence/m3-preflight-83/r12/rollback-latest.log) · [迁移](evidence/m3-preflight-83/r12/headless-migration.log) · [季节续计](evidence/m3-preflight-83/r12/terminal-recovery/seed-73003-season-headless.log) |
| A17–A18 | A17 真 24 模板受控；种子 47 在 R12 逐笔重放，实际 W54 关店清理和 i265 实例 1971 在软件和 Metal 无头浏览器观察出怪并通过刷新。三刀炼魂 1399→1400 与村正、竹光、鬼切真实直开共六项均已在 R12 逐笔重放和无头刷新。全 52 局、115 次开箱留档，73043 两次竹光箱钥照常消耗，炼魂计数维持 1。 [R12 验收索引](evidence/m3-preflight-83/r12/challenge-and-blades/acceptance-index.json) · [A17 原输入](evidence/m3-preflight-83/a17/) · [A18 历史批次](evidence/m3-preflight-83/a18/r6/acceptance-index.json) |
| R01–R05 | R01 41 条取得路线各五种子，逐装备行为分组保存。R02 全池实抽 i506、i508、i510 并核登记效果，H042 五次经 i547 正常入手并触发吞噬、焦土和末日，i509 本批五次未直接开到。R9 及 R12 新增正常技能逐对象记录。R03 正常第 41 波二次、三次拒绝和积分余额已验。R04 两季 300/300 受控通过，R12 复验正常跨局增量，春节第 2 项 1680 仍缺正常证据。R05 全池五种子四次从零买开三盒，R12 已重放并核无头刷新、重开，原生 AIfs 仍缺匹配版本观测。 [R01](evidence/m3-foundation/r01-equipment/) · [R02 正常效果](evidence/m3-preflight-83/r12/normal-target-types/object-acceptance-index.json) · [R03](evidence/m3-foundation/r03-full-freeze/) · [R04](evidence/m3-foundation/season-chain/) · [R05 样本](evidence/m3-preflight-83/r05/) |
| PF01–PF03、持续性能 | R9 存档开／关各三次足十分钟，六次 59.52 FPS，帧 P99 27.2–28.9 毫秒，每次复放 228 条且零丢失，存档输入 P95 增量均达标。PF02、真实 90 人口与真实肉山峰值在 R9 通过。R12 最新最大字节六份通过，PF01 仍有终态前积压，PF03 最高排队事件仍低于帧率线，严格冻结仍超单片墙钟线。无头对照采集实机 GPU，和原有窗口实测分列。 [R9 持续](evidence/m3-preflight-83/r9/performance/) · [R12 峰值](evidence/m3-preflight-83/r12/performance/threshold-summary.json) · [无头对照](evidence/m3-preflight-83/r15/headless-threshold-summary.json) |

| 任务 | 实现 | 验收 |
| --- | --- | --- |
| M3-01 | 权威连续路段驱动扫掠，随经过路标、阻挡和中断重算；保留入队及存档顺序 | A019 静止目标在 440002 µs 命中，i279 两条运动反例分别在 14600 µs 和 19049 µs 命中。正常压力达第 55 波超时和第 53 波超容；最终验收待验。[证据](evidence/m3-wave-contact/) |
| M3-02 | 承接原逐 ID 技能、敌方技能、装备、13 资格链；资格前置和持有者需在存活状态生效 | [83 卡／45 候选 13 条资格](evidence/m3-preflight-83/qualifications/verified-chains.json)均正常取得 Max 并突破 21 级；补验前置死亡态、存档、争用、资源失败。[受控](evidence/m3-preflight-83/qualifications/controlled-final.log) · [真实玩家英雄死亡与复活验收边界](evidence/m3-preflight-83/qualifications/hero-death-boundary.md) |
| M3-03 | 正常 83 卡／45 候选全部启用，普通阵容取得和技能已接 | 固定五种子两批均留档，20261124 在不取得 SSR 的真实整局 345.075219 秒击杀，已精确重放及 Chrome 恢复。最终公开构建待验 |
| M3-04 | 肉山护符和超时终态接入账户结算 | 正常护符、正常超时及各自同源输入重放和浏览器恢复已预验，最终候选待验 |
| M3-05 | 现有挑战、24 模板及三把妖刀两路已接 | R12 逐条匹配正常 A17 第 54 波实际关店和 A18 六条取得轨迹，并通过对应无头刷新。 [R12 证据](evidence/m3-preflight-83/r12/challenge-and-blades/acceptance-index.json) |
| M3-06 | 档案基础、权益、活动积分和五项季节任务已接 | R04 受控满链及真实档案跨局已验，春季 A112 正常 1680 待证；R05 原版 AIfs 副作用仍待观测 |
| M3-07 | 镜头脚本、可旋转地形与指挥界面检查已接 | R12 无头四选一与指挥界面通过，108 个模型、638 条绑定和 351 项真实动作已送入本机 WebGL。公开构建待验。 [R12 模型动作](evidence/m3-preflight-83/r12/model-library-physical-input/) · [地形](evidence/m3-preflight-83/terrain-ab/) |
| M3-08 | M3 独立 IDB、原子事务和写锁已接 | R12 无头复杂档和迁移通过，包含真实 IDB 写入失败、双标签接管、在途、召唤、施工、待发奖及倒计时。 [R12 复杂档](evidence/m3-preflight-83/r12/headless-complex.log) · [R12 迁移](evidence/m3-preflight-83/r12/headless-migration.log) |
| M3-09 | 同址回退包已重建，517 项摘要匹配 | R12 已部署至现有 HTTPS，线上开局及产物完整性验证通过。原公开 M2 与 R12 本机同地址替换、回退和再升级通过。公开正常整局及回退仍待验。 [R12 发布](evidence/m3-preflight-83/r12/pages-release-verification.json) · [本地往返](evidence/m3-preflight-83/r12/rollback-latest.log) |
| M3-10 | 战斗 Worker、路线与交接寻路分片、实际绘制探针、伤害飘字去重、场景预载和骨骼矩阵批量提交已合入 R12 | 持续性能有 R9 六次达标。R12 最大字节通过，最高排队事件帧率和积压、PF01 积压、严格冻结单片未过。 [R12 证据](evidence/m3-preflight-83/r12/) |
| M3-11 | 工作树、已上线源码与构建、模型库接收完成；目标配置、依赖、检查工具在完善 | 接收 `npm run check`、配置、覆盖、图鉴 ZIP 通过 |
| M3-12 | 计划新增的 13 张 N 卡均进入正式抽卡池，具体链见下表 | 已有真实抽卡和建升预演；全对象 GPU 动作、恢复和最终内容复跑待验 |
| M3-13 | 83 张常规卡与 45 名开局候选均进入运行配置，末两张 i595／i597 已有受控和素材证据 | [R6 冻结结构与 490 项自动检查](evidence/m3-preflight-83/r6/check.log)通过。逐英雄学技、正常取得和最终恢复分别见各行 |
| M3-14 | 232 件物品与 90 条配方已进入运行配置 | R12 结构覆盖通过。新增 30 件覆盖 23 条正常直购和 18 条正常合成，共 205 次取得。技能效果、资格配装和复杂存档分别留证。 [取得索引](evidence/m3-foundation/r01-equipment/acquisition-index.json) · [结构](evidence/m3-preflight-83/r12/integrated-runtime-coverage.json) |
| M3-15 | 蛟龙活动积分、六兑换、确定的礼盒开奖和完整卡池入口已接 | R01 实际 41 条取得，R03 六项继承兑换与五份正常 W41 路径，R05 独立三盒从零取得已有样本；完整季节、AIfs 原生召唤及最终复跑待验 |
| M3-16 | 独立迁移、从 45 名中选出四个不重复候选与选择持久化已接 | R12 无头真实四选一、复杂档、最新修订导入、双标签与事务失败本地通过。两套真实构建本地同址往返通过；公开往返待候选。 [无头回归](evidence/m3-preflight-83/r12/headless-verification-status.txt) |

## 本地已变更对象

| 对象 | 实现 | 验收 |
| --- | --- | --- |
| A019、A152、A170、i279、N033–N037、N111–N115 等扫掠 | 按权威路径段同时计算两者轨迹，段内接触精确入队，运行时中断按原时刻截段并重排 | [22 项受控](evidence/m3-wave-contact/phase-2-causal.log)覆盖 JSON 恢复、真实 N006 眩晕中断、路标抽样和障碍。[纵向](evidence/m3-wave-contact/moving-target-longitudinal-phase-2.json)和[横向](evidence/m3-wave-contact/moving-target-lateral-phase-2.json)原反例均按解析值命中。正常压力 [55 波超时](evidence/m3-wave-contact/normal-phase-2/summary.json)及[53 波超容](evidence/m3-wave-contact/normal-optimized/summary.json)，A10 和候选性能待验 |
| i704／n209–n213、i714–i717／n228–n239、N016／N103／N104 | 常规卡池、逐级对象及无重复光环百分比已接。三种来源各有绑定，共用表现的受体只绘制一次 | [41 次正常预演](evidence/m3-preflight-83/troops/normal-index.json)留存，五链均实际取得并升满、普通武器实伤，共八次成功。[伤害与素材](evidence/m3-preflight-83/troops/assets-and-controlled.log) · [浏览器恢复](evidence/m3-preflight-83/troops/browser.log) · [画面](evidence/m3-preflight-83/troops/troop-aura-before-reload.png) |
| i702／n195–n198、N073–N075／N133 | 常规卡池、独立感染状态和物理增益光环已接 | 受控通过。种子 20261124 正常抽卡后升满并观察三个伤害档；其余四个样本失败。[受控](evidence/m3-ordinary-towers/i702-i708-controlled.log) · [正常预演](evidence/m3-ordinary-towers/i702-normal.json) |
| i703／n199–n208、N076–N087 | 常规卡池、两套自动入口、减速、单体和群体追踪投石、N086 最大生命范围包、N087 雷霆及五格背包已接 | [受控](evidence/m3-ordinary-towers/i703-controlled.log)通过；1709、20261124 正常十档完整命中，其余三次未抽到。N086 用 0.8 秒场景反馈绘制足迹。[正常预演](evidence/m3-ordinary-towers/i703-normal.json) |
| i705／n214–n217、H018、N089–N092／A058–A060 | 常规卡池、嗜血目标及自动、攻速和模型比例、主火焰弹、独立多重和随机无放回友军已接 | [受控](evidence/m3-ordinary-towers/i705-controlled.log)通过；14、47、20261124 建满并观察四档嗜血及 H018 火焰弹，另两次停在抽卡阶段与 n217。[正常预演](evidence/m3-ordinary-towers/i705-normal.json) |
| i708／n218–n220、N093/N095/N135 | 已入常规池，独立毒伤、非叠加 R 减益及神圣增益已接 | [受控](evidence/m3-ordinary-towers/i702-i708-controlled.log)通过。原主线敌人无启用的普攻。14、1709、20261124 正常建满并观察两档毒伤，47、811 未抽到。[来源核对](m3-work-state.md#敌方武器准入复核) · [正常预演](evidence/m3-ordinary-towers/i708-normal.json) |
| i709／n221–n227、H010／G046、N096–N102／A034–A036 | 常规卡池、暴击、追踪 B009、A036 独立子事件和 S112 形态已接 | [受控](evidence/m3-ordinary-towers/i709-controlled.log)通过；47、811、20261124 正常建满并触发 H010 子事件，另两次未升满。[正常预演](evidence/m3-ordinary-towers/i709-normal.json) |
| i711／n240–n242、N105–N107 | 常规卡池及独立 BIcb 命中前减甲已接 | [受控](evidence/m3-ordinary-towers/i711-controlled.log)通过；20261124 正常满链与三档减甲，另四次未抽到。[正常预演](evidence/m3-ordinary-towers/i711-normal.json) |
| i712／n243–n245、N108–N110／I230 | 常规卡池、手动点选、定时范围包与回蓝光环已接 | [受控](evidence/m3-ordinary-towers/i712-controlled.log)通过；14、47、1709、20261124 正常三档命中，811 未抽到。[正常预演](evidence/m3-ordinary-towers/i712-normal.json) |
| i713／n246–n248、N117–N119／N134 | 常规卡池、逐跳追踪和法术增益光环已接 | [受控](evidence/m3-ordinary-towers/i713-controlled.log)通过；47、1709、20261124 正常建满并观察三档弹射，其余两次未抽到。[正常预演](evidence/m3-ordinary-towers/i713-normal.json) |
| i553／H004、G039、A016–A018 | 抽卡与开局已接；7 波领域和独立光环、A017 法术承伤、A018 双倍自身、神杖 T063、S082 与逐形态素材已接 | [受控](evidence/m3-crystal/controlled.log)通过；811、1709、20261124 正常开局、学习、换皮并以两形态释放，14／47 未出现 i553。[正常预演](evidence/m3-crystal/normal.json) |
| i554／H006、G037、A022–A024 | 已入 SR 与四选一，B003 与幻象入口、A023 整栈续期、B005 与神杖 N015、S062 及形态素材已接 | [六项受控](evidence/m3-ursa/controlled.log)通过；[正常预演](evidence/m3-ursa/normal.json)中 14、47 于第 4 波观测两形态各三技能，另外三次候选未出现；正式候选复核待验 |
| i504／H007、G052、A025–A027 | 已入 SSR；T008 攻速、独立破甲、精确暴击与 q025 次级包、幻象和 S152 已接 | [八项受控](evidence/m3-phantom-assassin/controlled.log)通过；[五种子正常预演](evidence/m3-phantom-assassin/normal/summary.json)中 14、20261124 取得 i504、学习三技能并以两形态普攻。47、811 抽到其他 SSR，1709 未抽到 SSR。正式候选复核待验 |
| i501／H001、G053、A001–A003 | A001 固定 20 道 q014、独立预算和逐击魂数，A002 击杀归属、实际神杖和 T136、A003 最大物理承伤及 S162 素材已接。常规 SSR 入池，i404 对应组恢复四张源卡 | [受控](evidence/m3-wave-contact/phase-2-hero-moving.log)覆盖移动受体及读档。[五种子正常预演](evidence/m3-shadow-fiend/normal/summary.json)中 14、47 抽到 i501，分别在第 35、29 波观察正式成长、两形态收魂与波接触；后三个未取得 i501，811 包含另行调查的 H052 金额异常。普通出卡已预演，正式四级箱待验 |
| i578／H040、G068、A158–A160 | 已开放 SR 和四选一；A158 真实扣蓝、A159 独立敏捷期限及幻象、A160 回蓝和范围包先于追踪控制，S282 与逐形态素材已接 | [六项受控](evidence/m3-antimage/controlled.log)及[手动正常预演](evidence/m3-antimage/normal-manual.json)通过。811 第 2 波观察两形态各三项，四种子未出现；首次[纯自动预演](evidence/m3-antimage/normal.json)的第 9 波超容保留。正式候选复核待验 |
| i577／H039、G064、A155–A157 | 已开放常规 SR，沿配置排除四选一。A155 每受体独立共层，A156 物理／福利增幅及法术减免与控制分开，A157 逐拍净化、活体／死体结算和 S252 已接 | [七项受控](evidence/m3-oracle/controlled.log)通过。[五种子正常预演](evidence/m3-oracle/normal/summary.json)中 811 在第 30 波抽到 SR、第 31 波建成、第 32 波完成双形态，另外四种子到第 38 波未取得。正式候选复核待验 |
| i579／H041、G072、A161–A163 | 已开放 SR 和四选一；A161 原始角差、友军中继和两条盾检查，A162 权威连续波接触及实时武器字段，A163 分离攻速、攻击间隔与伤害条件，S332 和逐形态素材已接 | [九项受控](evidence/m3-windranger/controlled.log)通过。[正常预演](evidence/m3-windranger/normal.json)中 47、811 第 2 波见两形态分别施放及实际伤害。另三个种子未出现，首次[继承集中火力观察](evidence/m3-windranger/normal-carried-focus.json)单独保留。正式候选复核待验 |
| i585／H048、A186–A188 | 已开放 SR 和四选一；AOsh 连续波、分步击退、独立友军力量与近战真伤、两极反转实时锚点和无归属 T199 已接 | [七项受控](evidence/m3-magnus/controlled.log)通过。[五种子正常预演](evidence/m3-magnus/normal.json)中 47 第 2 波观察三个技能，四种子未出现。正式候选复核待验 |
| i588／H051、G080、A195–A197 | 已开放 SR 和四选一；30 拍追踪弹幕、原生高射预扣及实时装备分派、两枚固定点导弹与独立护盾及减速、S402 和逐形态素材已接 | [九项受控](evidence/m3-gyrocopter/controlled.log)通过。[正常预演](evidence/m3-gyrocopter/normal.json)中 811 第 2 波观察普通建造、学习、换皮和两形态各三项真实伤害；四个种子未出现。正式候选复核待验 |
| i590／H053、A201–A203 | 已开放 SR 和四选一；25 拍独立真空及定时终伤、逐受体外壳、透支生命拆分与独立复制体计时、50% 透明已接 | [六项受控](evidence/m3-dark-seer/controlled.log)通过，含实际复制怪受己方击杀与无奖自然死亡。[正常预演](evidence/m3-dark-seer/normal.json)中 811 第 2 波观察三项效果，另四种子未出现。正式候选复核待验 |
| i592／H055、A207–A209 | 已开放 SR 和四选一；q052 实际伤害桥接、逐跳独立追踪及实时神杖上限，两次生命差额采样，b156–b161 独立守卫、N731 出生快照和回收已接 | [七项受控](evidence/m3-witch-doctor/controlled.log)通过。[正常预演](evidence/m3-witch-doctor/normal.json)中 47、811 分别在第 4、8 波观测全部技能，A208 两次正额来自同一施法。其余三种子未出现。正式候选复核待验 |
| i556／H009、G044、A031–A033 | 鱼人碎击双阶段、重击后暴击固定加伤、护甲 B008／B150、S202 及逐形态素材已接 | [受控](evidence/m3-slardar/controlled.log)通过，含真实神杖转移两条边界和换皮读档；[正常预演](evidence/m3-slardar/normal.json)在 811、1709、20261124 观测本体三技能、S202 和换皮碎击，14、47 候选未出现；正式候选复核待验 |
| i238/i239、i232/i233、i282/i283 | 普通取得和三条配方已接；装备持有效果、主动／来源按对应行为实现 | [定向装备用例](../test/m3-items.test.mjs)通过；R01 正常整局和浏览器待验 |
| y005–y010、m501–m503 | 普通挑战活动币和礼盒脚本货币、充能与按组冷却已接；原生 AIfs 欠匹配版本运行时事实 | R05 当前 R12 逐笔重放真实从零取得、开出三盒；无头刷新、重开后活动 150、碎片 4、已入账普通分 16，原开盒累计与三件已消耗实例保持。待核原生 AIfs 出现的两类单位、各自数量和寿命。 [R12 账本与回执](evidence/m3-preflight-83/r12/r05-recovery/) · [原生依赖](m3-activity-sources.md#aifs-额外核证) |
| 档案格式 3 | 独立 IDB／锁、原子导入、开局候选与选择保存 | R12 无头复杂档、双标签实际事务失败与迁移通过，真实 M2 包同址回退再升级在本机通过；公开 HTTPS 待完整候选。 [复杂档](evidence/m3-preflight-83/r12/headless-complex.log) · [同址回退](evidence/m3-preflight-83/r12/rollback-latest.log) |
| i557／H011、G051、G063、A037–A039 | 即时开启 11 道原时序脉冲并逐拍先伤害后清除负面；普攻实际事件分别叠三围层并在同事件采样暗影之舞，换皮沿实体保留期限 | 两项受控通过。种子 73003 从实际开局建塔、学习到第 1 波记录本体三技能，皮肤和幻象另验。 [受控](evidence/m3-foundation/h011-controlled.log) · [实际输入和效果](evidence/m3-preflight-83/r11/normal-objects/i557-73003.json) |
| i555／H008、G047、A028–A030 | 正式 SR、开局选项、点控、连锁和持续光环已接。A028 按原生地面类别命中有机敌人 | 受控验证实际飞行移动的地面单位、真空中负例、法盾、神杖范围及读档。种子 73002 正常第 1 波 A028 两个 q001 包、A029 三次命中，第 3 波 A030 七个周期包。 [正常](evidence/m3-preflight-83/r12/normal-target-types/i555-73002.json) |
| i565／H022、G066、G073、A070–A072 | 冷箭、精准攻辅与被动三围、皮肤变体以及夏季第 1 项已接 | 受控耗蓝、投射物、范围、换皮和重载通过。种子 20261124 有真实冷箭、光环和 A072 32→82 敏捷，神杖派生次目标伤害另计。 [受控](../test/m3-dark-ranger.test.mjs) · [正常](evidence/m3-preflight-83/r11/normal-objects/i565-20261124-attributes.json) |
| i571／H033、G057、G058、A111–A113 | 正式 SR、链接／过载／迁移、皮肤与春季第 1–3 项已接 | 持续扣蓝、链接及迁移状态受控；待真实整局与最终存档。[受控](evidence/m3-foundation/h008-h033-controlled.log) |
| i549、i548、i545、i550、i546 | 已实现开局交换、普通积分共用次数、达到波次后商城共用次数和同局防重 | [受控交换](../test/m3-hero-exchange.test.mjs)通过；各来源正式取得和 i547 待验 |
| i574／H036、E016、n255–n260、i243–i254 | 重召的同档与替换、六槽原实例、属性继承及神杖实时撤回、Q70、独立缠绕和咆哮、双形态共享蓝耗／技能已接 | 正常种子取得、升档、回归和两形态已有证据。73027 核 28 条真实前缀后召三级熊灵，并由第 6 波 N140 实际锁普通 m006 1.5 秒，受体无眩晕。 [旧正常预演](evidence/m3-foundation/spirit-bear-normal.json) · [正常咆哮](evidence/m3-preflight-83/r12/normal-target-types/i574-73027-roar-mainline.json) |
| i558／H013、G040、G041、A043–A045 | 剑刃风暴、原生暴击和无敌斩独立代理及神杖分支已接。A043 使用原生地面／建筑目标类别 | 受控检查五拍、源主离场、真空中排除及等比分档。种子 73002 第 1 波实际 q008 暴风及 q002 无敌斩，第 2 波普通武器 144，高于非暴击上界 90.97144。 [正常](evidence/m3-preflight-83/r12/normal-target-types/i558-73002.json) |
| i562／H019、G012、G049、G054 | 已开 SR 和开局，锤的延迟提交及 B144，分裂 520 范围和神之力量，S012/S013/S014、变体槽及冷却 | [受控](evidence/m3-foundation/h019-controlled.log)3/3。种子 73013 同一实际塔实例第 1 波记录 A061–A063。 [正常](evidence/m3-preflight-83/r11/normal-objects/i562-73013.json) |
| i561／H016、G074 | 已开 SR 和开局，A052 发射等级及三跳、A053 固定绿字和 A054 九脉冲、T120 与 S342 | [英雄回归](evidence/m3-foundation/hero-regression-r8.log)含三项受控通过。种子 73018 实际到第 1 波记录三技能，含 500 范围内 n001 真实增伤。 [正常](evidence/m3-preflight-83/r11/normal-objects/i561-73018.json) |
| i560／H015、G055、十二树人模板 | 树人替换、传送、自然之怒和神杖辅助、S172 与模型 | [受控](evidence/m3-foundation/h015-controlled.log)4/4。种子 73031 第 1 波记录 A049–A051 真实目标。 [正常](evidence/m3-preflight-83/r11/normal-objects/i560-73031.json) |
| i552／H002、G035、G043、i509／H042、G061、i547 | 美杜莎及末日实际借用、重定名、状态协同及正式普通、商城入口已接。A098／A100 随实际模板给固定攻击 +2，幻象只计一份；两形态是固定塔 | [工程升级受控](evidence/m3-medusa-engineering/controlled.log)核两皮肤、百分比光环、模板替换及幻象读档。逐技能受控及五种子 i547 正常开局建造通过。[兑换证据](evidence/m3-foundation/hero-exchanges-normal-with-doom.json) · [工程升级规则](rules/hero-attack-extensions.md) |
| i559／H014、G038、G050、A046–A048 | 入 SR 和开局，死亡脉冲追踪、实时智力及神杖独立锤、光环逐拍和永久半点成长 | [受控 4/4](evidence/m3-foundation/h014-controlled.log)检验到点、护盾、读档与两形态、100 上限和真实神杖迁移。种子 73044 第 2 波记录真实三技能。 [正常](evidence/m3-preflight-83/r11/normal-objects/i559-73044.json) |
| i589／H052、G076、A198–A200 | 入 SR 和开局，献祭、五拍霜盾和实际十跳链式减速 | [正常预演](evidence/m3-foundation/r02-i589-normal.json)保留五种子，47 和 811 双形态各三技能命中。最终候选待验 |
| i563／H020、G022、A064–A066、q011–q013 | 入 SR 和开局，扩张波、五拍诅咒及独立恶灵飞行、普攻和回收 | 受控 5/5。种子 73047 的波、q013 诅咒和 q011 恶灵自身武器命中分别按来源实例取证，独立实伤均已观察。 [正常](evidence/m3-preflight-83/r11/normal-objects/i563-73047-provenance.json) |
| i575／H037、G062、A132–A134 | 入 SR 和开局，压倒性优势、强攻的净化和独立七秒攻速、决斗移动锁及击杀成长、S242 和模型已接 | [受控 4/4](evidence/m3-foundation/h037-controlled.log)检查范围物理包、盾挡控制、真神杖迁移和重载。种子 73001 实际获得并建成，由第 5 波完成三技能实效。 [正常](evidence/m3-preflight-83/r11/normal-objects/i575-73001.json) |
| i551／H003、G077、E001–E006、E023–E028、A008–A015/A239 | SR 与开局，双形态及同实体冷却、火焰印记、血统永久生命、逐档毒和溅射寒冷 | [受控 5/5](evidence/m3-foundation/h003-controlled.log)含十二模板及真实弹体。B05 12/12，逐素材静态解码通过。种子 37 在 83／45 正常续验第 2 波观察两形态的吐息、击杀成长和变身。[续验](evidence/m3-preflight-83/r02-late-opening/i551.json) |
| i566／H025、G042、A080–A082 | SR 与开局，洪流 80 拍、潮汐普攻与实际 i209/i115 优先级、独立幽灵船与团队效果 | 受控 4/4 及素材解码通过。种子 1709／73008 正常两形态洪流实伤、潮汐普通武器命中和 q022 幽灵船。 [受控](../test/m3-kunkka.test.mjs) · [正常](evidence/m3-preflight-83/r9/r02-early-heroes/) |
| i567／H026、G069、A083–A085 | SR 与开局，法球费用及快照、实扣毒效、范围伤害和分次神杖加智 | 受控 4/4。种子 14 正常切换法球，真实扣蓝、A084 回蓝及 A085 实伤，两形态第 7 波达成。 [受控](../test/m3-outworld.test.mjs) · [正常](evidence/m3-preflight-83/r9/r02-early-heroes/) |
| i572／H034、A115–A117 | 沸血之矛独立燃烧、未学自耗及活血术、狂战士之血定时档、牺牲和独立减速 | [受控 4/4](evidence/m3-foundation/h034-controlled.log)，含真神杖和读档。种子 73006 正常选择、建塔，第 5 波看到燃烧、被动换档和主动自耗及实际伤害。 [正常](evidence/m3-preflight-83/r9/r02-early-heroes/) |
| i505／H023、A073–A075、T064、T067 | 实际激光马甲、固定路径且隔段独立盾、144 只沿 B05 的机器人、自然再装填及装备冷却 | [受控 4/4](evidence/m3-foundation/h023-controlled.log)含 24 轨、圆边、飞行与中断。[正常预演](evidence/m3-foundation/r02-i505/)首轮五个未取得，第二轮 47／811 在第 30／31 波观察三个技能，另三次保留；最终候选待验 |
| i507／H032、A108–A110、E010–E015 | 已入 SSR。固定酸雾及护甲、所有者实际金币分摊、真实击杀连段、化学狂暴六模板和双武器 | [受控 8/8](evidence/m3-foundation/h032-controlled.log)含共享龙形态。种子 811 实际取得 i507，第 23 波建成，24 波观察酸雾、E010 和六连击，实际贪婪奖励 3766 金。其余四条预登记未达标并保留。[正常种子](evidence/m3-foundation/r02-i507/results/) |
| i580／H043、A167–A169、E017–E022、b150–b155 | 六档实体变狼、原模型武器加值、召狼组单独替换、实际召唤者 A168 自增益与独立出生快照 | [受控](evidence/m3-foundation/h043-controlled.log)含期限、读档、旧武器和灰狼暴击。[素材解码](evidence/m3-foundation/h043-assets.log)通过。种子 73017 在 83／45 续验第 2 波观察狼实际命中、野性驱使与变身。[续验](evidence/m3-preflight-83/r02-late-opening/i580.json) |
| i584／H047、A181–A183、T197、T203–T204／B149 | 鼻液逐施法者计层、共享减甲原档优先、独立追踪减速和多塔共享清理。刺针先结算物理再登记，保留 5／7／10／12 层独立效果 | [受控 6/6](evidence/m3-bristle-goo/controlled.log)。[正常种子 73020](evidence/m3-bristle-goo/normal-73020.json)实际命中鼻液和刺针。[完整经济补验](evidence/m3-bristle-goo/normal-73020-full-economy-observed.json)至第 33 波，实测最高 3 层。[R4 玲珑心定时补验](evidence/m3-bristle-goo/normal-73020-r4-i327.json)实际购买 i327、建 n010 并手动刺针，第 40 波同一正常目标 m040 最高六层。[事件级重放](evidence/m3-bristle-goo/replay-73020-r4-i327.json)核实三次第五层均为力量 315、智力 350，未过战意门槛。[合法卸装](evidence/m3-bristle-goo/normal-73020-r4-i327-fifth-layer.json)复核 394 条起手至该目标四层，力量门槛恢复，补足魔法前目标离开 800 范围。保蓝续验逐条核同一 394 笔，实卖 i217 返 3400、实付 3400 买 i147，真实四到五层，在原 m040 实例 2340 产生 T197、q001 正额 1.2744 及一秒眩晕。 [正常第五层](evidence/m3-bristle-goo/normal-73020-r9-strength-axe-pawn-armor.json) |
| i583／H046、G065、A178–A180、q036／q043 | 已入 SR 与开局。固定列表锁链、跟随塔的 15 波火焰、真正武器指令和逐目标迁移、S262 与半透明模型 | [受控 3/3](evidence/m3-foundation/h046-controlled-final.log)及[素材解码](evidence/m3-foundation/h046-assets-final.log)通过。种子 6 在 83／45 正常续验第 2 波观察两形态的三技能实伤。[续验](evidence/m3-preflight-83/r02-late-opening/i583.json) |
| i593／H056、A214–A216、q053、b162–b173 | 已入 SR 与开局。两斧独立 64 拍、真实回收神杖；战鹰闪电和探测、豪猪分裂和主动主击毒、出生快照与友方真光环 | [受控 3/3](evidence/m3-foundation/h056-controlled-final.log)及材质动作解码通过。种子 2 的 11 条真实开场前缀一致，第 3 波见双斧及实伤、实战鹰猪攻击及实际继承武器。 [正常](evidence/m3-preflight-83/r9/r02-early-heroes/) |
| i596／H060、G078、A233–A235、T403–T404 | 已入 SR 与开局。火雨当时武器字段、延迟区域和共享灼烧，八拍深渊与独立网，未取得击杀也可获得的定时／永久成长、S382 | [受控 3/3](evidence/m3-foundation/h060-controlled-final.log)，[素材解码](evidence/m3-foundation/h060-assets.log)通过。种子 811／73045 第 4 波换皮并记录两形态全部三技，保留旧漏报及逐条同输入证据。 [正常](evidence/m3-preflight-83/r9/r02-early-heroes/i596-followup/verified-followup.json) |
| i597／H061、A236–A238、T405–T406、q059／q061 | 已入 SR 与开局。穿刺六圈、每目标一次伤害及独立 80 拍暂停，妖术各受体原生外观和独立延迟物理伤害，死亡一指原母伤改写、实际击杀累计与五秒层数显示。q061 原件缺本地完整文件，用世界坐标数字显示 | [受控 6/6](evidence/m3-lion/controlled.log)通过。[五次正常预演](evidence/m3-lion/normal.json)中 47／811 实际出现、建塔并观察三项效果及 q059 真实击杀累计；其他三个种子候选缺席。正式候选复核待验 |
| L05／普通商店典当 | 真实实例按提交时充能返金币，经通用移出生命周期撤装备效果。可在普通商店报价并出售 | [受控](evidence/m3-foundation/l05-controlled.log)通过重复拒绝、当刻充能和恢复；[正常浏览器](evidence/m3-foundation/l05-browser.log)实际买卖 i101 后刷新；[五种子一般典当](evidence/m3-foundation/r01-equipment/sale-i208.json)及[充能价格](evidence/m3-foundation/r01-equipment/sale-i207.json)通过 |
