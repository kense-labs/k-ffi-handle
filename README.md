# k-ffi-handle

K1021 · 原生句柄生命周期 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

注册最多 64 个正整数资源，拒绝空值与重复持有。注册表内使用槽位和世代校验，回调前撤销所有权，释放失败也不重复调用。实测 K 标准库监听套接字的同步借用和关闭。句柄仅限所属注册表，无裸指针或外部 ABI，回调须遵守借用约定。

## 使用与验证

在消费项目运行 `k add kense-labs/k-ffi-handle` 和 `k lock`，然后在源码中使用 `import ffi_handle;`。

[实现](ffi_handle.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

16 种资源编号、三种世代和三个槽位组合，共 144 个输入。按奇偶模拟释放成功与失败，检查撤销后不可再次释放、失效请求保持所有权不变。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
