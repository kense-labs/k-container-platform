# k-container-platform

K0979 · 多平台清单选择 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 OS、架构、变体选择 OCI 索引或 v2 清单列表中首个匹配的镜像描述符，返回位置、SHA-256 文本和大小。arm64 缺省变体匹配 v8，amd64 匹配 v1。限 1 MiB、256 项。跳过未知媒体类型和无平台项，不递归嵌套索引，不计算 CPU 特征或系统版本兼容性，不拉取或启动容器。

## 使用与验证

在消费项目运行 `k add kense-labs/k-container-platform` 和 `k lock`，然后在源码中使用 `import container_platform;`。

[实现](container_platform.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

两项有序清单各取四种架构及变体，四种目标和四种输入状态，独立核对优先级、系统不符、负大小、截断与失败原子性。另测摘要字符损坏、缺省变体和交错重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
