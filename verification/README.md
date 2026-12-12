# 有限域契约验证

- 实现提交 `c485c26b0bbf6ae323a3b09004e601782fd8b29b`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 OS、架构、变体选择 OCI 索引或 v2 清单列表中首个匹配的镜像描述符，返回位置、SHA-256 文本和大小。arm64 缺省变体匹配 v8，amd64 匹配 v1。限 1 MiB、256 项。跳过未知媒体类型和无平台项，不递归嵌套索引，不计算 CPU 特征或系统版本兼容性，不拉取或启动容器。
- [独立判据及枚举](model.k) 生成 256 个观察值，期望为真的有 44 个，为假的有 212 个。
- 输入边界为两项有序清单各取四种架构及变体，四种目标和四种输入状态，独立核对优先级、系统不符、负大小、截断与失败原子性。另测摘要字符损坏、缺省变体和交错重放。
- 契约文件 SHA-256 为 `c091d3f59824ecc1d50a3a01ae5ca1a30a4d50e2652c02ad8e27ff8f2f4bb76a`。

## 结果

```text
states: 511 generated, 256 distinct, 0 left on queue, depth 2
actions (times enabled): Done=255 Evaluate=255
VERDICT: PASS
states: 513 generated, 257 distinct, 0 left on queue, depth 2
actions (times enabled): Done=256 Evaluate=256
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `result.index < 0 && system` 改为 `result.index <= 0 && system` 后，第 0 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
