# k-net-query

K0418 · 查询参数构造 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

URL 查询字符串解析（支持 ? 前缀、+ 与百分号解码、重复键保留及最大对数上限保护）。

## 架构与安装

根门面 [`net_query.k`](net_query.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import net_query;`：

```sh
k add kense-labs/k-net-query --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](net_query.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：空串、单/多键值、重复键、非法转义序列与最大对数上限 1..4 组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
