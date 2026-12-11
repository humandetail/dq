# 17.2.6 原地图快照与提取资源

玩法与资源核实结果见 [对比报告](../../docs/map-17.2.6-comparison.md)。

- `files/`：4,972个具名原文件；原路径大小写和逐文件SHA-256见`index.json`。
- `unlisted/`：一个72字节无名块，原样保留。
- `audit/`：静态对象、玩法差异、模型依赖/动作与Web运行配置快照。
- `audit.py`：从上述证据重建静态对账；不运行地图Lua，不修改Web玩法。

提取命令：

```sh
python3 tools/extract-warcraft-client.py "$HOME/Downloads" --archive '刀圈TD 17.2.6.w3x' --output reference/map-17.2.6
```

Web 绑定及迁移验收状态见 [实施与验收记录](../../docs/map-17.2.6-implementation-status.md)；静态解码结果与实际渲染验收分别记录。
