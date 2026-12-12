# 有限域契约验证

- 实现提交 `a4e1db49791a4ff74be675cd6d96a5b3be661873`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为注册最多 64 个正整数资源，拒绝空值与重复持有。注册表内使用槽位和世代校验，回调前撤销所有权，释放失败也不重复调用。实测 K 标准库监听套接字的同步借用和关闭。句柄仅限所属注册表，无裸指针或外部 ABI，回调须遵守借用约定。
- [独立判据及枚举](model.k) 生成 144 个观察值，期望为真的有 8 个，为假的有 136 个。
- 输入边界为16 种资源编号、三种世代和三个槽位组合，共 144 个输入。按奇偶模拟释放成功与失败，检查撤销后不可再次释放、失效请求保持所有权不变。
- 契约文件 SHA-256 为 `61eda69ef0451f30caa55d556c5364809f2b27ad3e8edabd59b878f303fd98c8`。

## 结果

```text
states: 287 generated, 144 distinct, 0 left on queue, depth 2
actions (times enabled): Done=143 Evaluate=143
VERDICT: PASS
states: 289 generated, 145 distinct, 0 left on queue, depth 2
actions (times enabled): Done=144 Evaluate=144
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `h.generation == t.epochs[h.slot]` 改为 `h.generation <= t.epochs[h.slot]` 后，第 1 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
