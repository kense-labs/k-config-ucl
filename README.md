# k-config-ucl

K0216 · 通用配置语言读取 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

UCL 通用配置语言解析，支持 =/: 分隔、容量单位后缀 (k/m/g) 与时长后缀 (s/m/h)，拒绝非法单位与溢出。

## 架构与安装

根门面 [`config_ucl.k`](config_ucl.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import config_ucl;`：

```sh
k add kense-labs/k-config-ucl --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](config_ucl.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖不同分隔符、k/m/g 单位换算、未知单位、缺失键与重复键冲突共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
