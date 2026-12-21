# 通用配置语言读取接口草案

建议导入名为 `config_ucl`。以下为讨论用伪签名，未承诺 K ABI。

```text
read_object(obj, src) -> i64
lookup_num(obj, key) -> (i64, bool)
has_key(obj, key) -> bool
lookup_num_or(obj, key, fallback) -> i64
set_num(obj, key, num) -> i64
ucl_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 配置层与字段声明，首个夹具使用「为通用配置语言读取构造最小有效配置层与字段声明，调用 read_object。对照组覆盖默认值、空文件和显式覆盖」 |
| 成功 | 返回配置结果及来源，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。同层冲突返回键路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
