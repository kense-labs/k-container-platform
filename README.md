# k-container-platform

K0979 · 多平台清单选择 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 OS、架构、变体选择 OCI 索引或 v2 清单列表中首个匹配的镜像描述符，返回位置、SHA-256 文本和大小。arm64 缺省变体匹配 v8，amd64 匹配 v1。限 1 MiB、256 项。跳过未知媒体类型和无平台项，不递归嵌套索引，不计算 CPU 特征或系统版本兼容性，不拉取或启动容器。

## 架构与安装

根门面 [`container_platform.k`](container_platform.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import container_platform;`：

```sh
k add kense-labs/k-container-platform --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](container_platform.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：两项有序清单各取四种架构及变体，四种目标和四种输入状态，独立核对优先级、系统不符、负大小、截断与失败原子性。另测摘要字符损坏、缺省变体和交错重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
