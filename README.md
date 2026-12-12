# k-visual-scale

K1361 · 线性与对数尺度 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

连续线性与自然对数投影，视口 1–1000000，忽略非有限样本但拒绝其坐标。常数列映射到中点，对数域要求正数，拒绝不可表示的跨度。提供均匀或指数刻度、图例标签和最近点选择。不含坐标轴绘制，未证明任意浮点精度。

## 使用与验证

在消费项目运行 `k add kense-labs/k-visual-scale` 和 `k lock`，然后在源码中使用 `import visual_scale;`。

[实现](visual_scale.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

线性域下端 -2–2、跨度 0–4、待投影值 -3–6、视口 120。独立整数步长判定精确坐标，越界保留原值。NaN、空序列、对数、刻度与选择见端到端。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
