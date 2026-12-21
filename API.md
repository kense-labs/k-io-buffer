# 有界字节缓冲接口草案

建议导入名为 `io_buffer`。以下为讨论用伪签名，未承诺 K ABI。

```text
create(capacity)
write(b, src)
read(b, dst)
peek(b, dst)
skip(b, n)
clear(b)
len(b)
available(b)
is_empty(b)
is_full(b)
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 流分片，首个夹具使用「容量 4，写入 abcd 后尝试写入 e」 |
| 成功 | 返回已消费长度与剩余字节，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。容量不足时不覆盖未消费字节 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
