# Warcraft III 客户端素材

2026-12-02，从 `~/Downloads/Warcraft III` 的四个经典版 MPQ 提取。资源库位于 `reference/warcraft-client/`；游戏使用的文件位于 `src/assets/`。全量资源库不参与生产打包。

## 提取结果

- 当前路径共 17,492 个文件，1,167,269,567 字节；包含 3,264 个 MDX、6,380 个 BLP、383 个 TGA、3,877 个 WAV、2,480 个 MP3，以及地形、装饰、界面和数据文件。
- `files/` 使用小写原始路径。依次叠加 war3、War3x、War3xLocal、War3Patch；非中立语言保存到 `files/locales/`。被覆盖的旧版本保留在 `overrides/<档案名>/`。
- 23 个嵌套 MPQ 也已分别展开到 `nested/`，额外提取 1,366 个文件，无解码失败。含变体共验证 18,858 个文件。
- `index.json` 记录源 MPQ 哈希、文件哈希、大小、语言及覆盖链。已逐项重新读取并验证所有 17,492 个文件，大小和 SHA-256 无差异，见 [提取验收](evidence/warcraft-client/extraction.json)。四个档案没有未识别路径的有效块。
- `war3.mpq` 的 `Units\Undead\Ghoul\GhoulWarcry1.wav` 无法由 StormLib 解码；原压缩块保存在 `failed-blocks/war3.mpq/10326.bin`，未伪造解码结果。

## 游戏接入

- [模型绑定](m3-original-assets-bindings.json)现有 974 条记录，其中 907 条已接入，使用 366 份独立模型资产。接入前为 75 条。地图导入资源优先，客户端用于补足基础依赖；仅无歧义的短文件名允许按文件名补全路径。
- 336 个地面物品、塔卡及礼盒按自己的原始模型路径选择 8 种模型，取代统一的替代宝箱。仍使用原来的地面坐标、拾取逻辑和存档数据。
- 原生 `Spell Attack` 映射到攻击入口；德鲁伊和炼金变身选用 alternate 序列。原模型无攻击或死亡序列时明确登记 noAttack/noDeath，继续使用现有姿态表现；不声称存在原生动作。只有粒子的特效使用原模型范围。
- [图标清单](warcraft-client-icons.json)依据原地图对象的 Art、ResearchArt 和二进制对象覆盖字段生成，转换 1,192 个不同图片，接入 4,431 个对象字段。289 个源字段仍缺路径；保留已有图标索引。这些数字包含原图所有对象，并非仅当前可玩的对象。
- 地形继续使用原图 Ngrs、Lrok、Ywmb 三张地表图集、W3E 材质及变体、原寻路和装饰坐标。客户端已提供全套 TerrainArt、TerrainDoodad、Doodads 与相关依赖；未改变地图布局。

## 尚未接入

逐对象状态以模型绑定记录为准，也可直接查看[待接入清单](evidence/warcraft-client/pending-models.json)。67 条沿用此前可用素材：49 条含独立附件或旧式粒子模型依赖，12 条原路径未找到，3 条源模型或纹理解码失败，3 条动作或网格待适配。找到文件不等于已完整渲染这些依赖。

## 验收

- 实现：907 条绑定、图标字段、逐物品地面模型已生成，提取和导入脚本可重复执行。
- 自动检查：`npm run check` 通过类型检查、521 项测试（518 通过、3 跳过）、原地图单独 3 项测试及生产构建。
- 模型 GPU：逐资产调用站立、行走、攻击、死亡、施法入口，检查 WebGL 错误；[结果](evidence/warcraft-client/gpu-models.json)与[画面](evidence/warcraft-client/client-models.png)。
- 游戏场景：`checks/m2-ground-items.mjs` 通过装备、箱子、塔卡显示、持有时隐藏、丢弃、刷新续局和拾取；暂停通过明确点击按钮控制，避免空格受按钮焦点影响。[场景截图](evidence/warcraft-client/ground-items.png)。

## 重建

在仓库根目录运行，替换本机路径：

```sh
python3 tools/extract-warcraft-client.py '/path/to/Warcraft III' --stormlib '/path/to/storm'
node tools/build-ground-item-models.mjs
node tools/import-original-assets.mjs '/path/to/刀圈TD 6.25 原图素材' reference/warcraft-client
node tools/build-ground-item-models.mjs
node tools/import-client-icons.mjs '/path/to/刀圈TD 6.25 原图素材' reference/warcraft-client
python3 tools/build-original-asset-coverage.py '/path/to/刀圈TD 6.25 原图素材'
npm run check
node checks/warcraft-client-assets.mjs
node checks/m2-ground-items.mjs
```

完整 MPQ 解码使用 [StormLib](https://github.com/ladislav-zezula/StormLib) 9.41，构建时设置 `BUILD_SHARED_LIBS=ON`、`STORM_USE_BUNDLED_LIBRARIES=ON`。本次在临时目录编译；macOS 的 CMake 链接选项 `"-framework Carbon"` 改为 `"SHELL:-framework Carbon"`。提取工具不传 `--stormlib` 时仅支持仓库已有的基础 MPQ 解码，不能完整提取旧压缩音频或加密项。
