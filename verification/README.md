# 有限域契约验证

- 实现提交 `b4e66dc205f2d103a71008b021f5e48069e7cb20`，工具 `k v0.2.2-1-gad64ed9-dirty (runtime 2f7840622c2e)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为定长环形缓冲。写入整段成功或不改状态，读取按 FIFO 顺序，容量不超过 4096。
- [独立判据及枚举](model.k) 生成 440 个观察值，期望为真的有 164 个，为假的有 276 个。
- 输入边界为容量 1..8，已有 0..容量 字节，追加 0..9 字节；读回并核对全部内容。
- 契约文件 SHA-256 为 `726d86722c6429aa490414f5a789e4c043841e8d9d2faef19af5b01812961a8f`。

## 结果

```text
states: 879 generated, 440 distinct, 0 left on queue, depth 2
actions (times enabled): Done=439 Evaluate=439
VERDICT: PASS
states: 881 generated, 441 distinct, 0 left on queue, depth 2
actions (times enabled): Done=440 Evaluate=440
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if b.cap == 0 || src.len > b.cap - b.used { return false; }` 改为 `    if b.cap == 0 || src.len > b.cap - b.used || (b.used > 0 && src.len == b.cap - b.used) { return false; }` 后，第 10 号观察值出现反例。预期 1，实际 0，后置条件 1。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
