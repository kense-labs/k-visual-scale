# 有限域契约验证

- 实现提交 `8ab754147eb618752c4b3a1193b34d44f67801a3`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为连续线性与自然对数投影，视口 1–1000000，忽略非有限样本但拒绝其坐标。常数列映射到中点，对数域要求正数，拒绝不可表示的跨度。提供均匀或指数刻度、图例标签和最近点选择。不含坐标轴绘制，未证明任意浮点精度。
- [独立判据及枚举](model.k) 生成 250 个观察值，期望为真的有 75 个，为假的有 175 个。
- 输入边界为线性域下端 -2–2、跨度 0–4、待投影值 -3–6、视口 120。独立整数步长判定精确坐标，越界保留原值。NaN、空序列、对数、刻度与选择见端到端。
- 契约文件 SHA-256 为 `78075b9c7bf91780b24c8a50d1dd154fc96a564df25e744c4f281f33ffa181b1`。

## 结果

```text
states: 499 generated, 250 distinct, 0 left on queue, depth 2
actions (times enabled): Done=249 Evaluate=249
VERDICT: PASS
states: 501 generated, 251 distinct, 0 left on queue, depth 2
actions (times enabled): Done=250 Evaluate=250
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `v < a.low || v > a.high` 改为 `v <= a.low || v > a.high` 后，第 1 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
