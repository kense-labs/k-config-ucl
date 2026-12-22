# 有限域契约验证

- 实现提交 `9160d6277fb7668f4fe364cffef895c8691e60b8`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为UCL 通用配置语言解析，支持 =/: 分隔、容量单位后缀 (k/m/g) 与时长后缀 (s/m/h)，拒绝非法单位与溢出。
- [独立判据及枚举](model.k) 生成 25 个观察值，期望为真的有 9 个，为假的有 16 个。
- 输入边界为覆盖不同分隔符、k/m/g 单位换算、未知单位、缺失键与重复键冲突共 32 组样本。
- 契约文件 SHA-256 为 `19581ac2c461b09c164016b22531a9cd7bb8fee5ed5e612c5c68a3bfa91a473b`。

## 结果

```text
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if mult <= 0 {` 改为 `if mult < -1 {` 后，第 16 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
