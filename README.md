# k-io-buffer

K 语言的有界字节缓冲库。**实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

定长环形缓冲。写入整段成功或不改状态，读取按 FIFO 顺序，容量不超过 4096。

## 使用

```k
import io_buffer from "kense-labs/k-io-buffer@main";
```

[实际接口](io_buffer.k) · [端到端调用示例](tests/e2e.k) · [有限域验证与反例](verification/README.md)

```sh
k run tests/e2e.k
k run verification/model.k
```

验证域为容量 1..8，已有 0..容量 字节，追加 0..9 字节；读回并核对全部内容。 [原始设计](DESIGN.md)、[接口提案](API.md)与[验收规划](ACCEPTANCE.md)用于追踪后续工作，未覆盖的能力不计为已实现。
