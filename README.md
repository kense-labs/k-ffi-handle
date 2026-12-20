# k-ffi-handle

K1021 · 原生句柄生命周期 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

注册最多 64 个正整数资源，拒绝空值与重复持有。注册表内使用槽位和世代校验，回调前撤销所有权，释放失败也不重复调用。实测 K 标准库监听套接字的同步借用和关闭。句柄仅限所属注册表，无裸指针或外部 ABI，回调须遵守借用约定。

## 架构与安装

公开接口与实现位于 [`ffi_handle.k`](ffi_handle.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import ffi_handle;`：

```sh
k add kense-labs/k-ffi-handle --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](ffi_handle.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：16 种资源编号、三种世代和三个槽位组合，共 144 个输入。按奇偶模拟释放成功与失败，检查撤销后不可再次释放、失效请求保持所有权不变。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
