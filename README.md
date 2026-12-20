# k-visual-scale

K1361 · 线性与对数尺度 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

连续线性与自然对数投影，视口 1–1000000，忽略非有限样本但拒绝其坐标。常数列映射到中点，对数域要求正数，拒绝不可表示的跨度。提供均匀或指数刻度、图例标签和最近点选择。不含坐标轴绘制，未证明任意浮点精度。

## 架构与安装

公开接口与实现位于 [`visual_scale.k`](visual_scale.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import visual_scale;`：

```sh
k add kense-labs/k-visual-scale --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](visual_scale.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：线性域下端 -2–2、跨度 0–4、待投影值 -3–6、视口 120。独立整数步长判定精确坐标，越界保留原值。NaN、空序列、对数、刻度与选择见端到端。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
