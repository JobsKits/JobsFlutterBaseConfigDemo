# <span id="前言">Runner · Pod Install</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、核对目标并安装](#jobs-toc-heading-2)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：12（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

从 [**Xcode**](https://developer.apple.com/xcode/) 的 `Behaviors → 🫘当前工程 · Pod Install` 启动[同名脚本](<./【MacOS@Xcode】🫘当前工程Pod Install.command>)，执行 `pod install`。安装优先复用锁定版本。操作可能下载依赖、修改 `Pods/`、`Podfile.lock` 及工作区。先按[登记说明](../README.md)准备环境。

## <span id="jobs-toc-heading-2" data-jobs-toc="v2">一、核对目标并安装 <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a></span><!-- jobs-toc:heading-end -->

在本目录执行以下命令，仅检查工作区及 Podfile 的定位，不调用 pod、不写日志。

```shell
/bin/zsh './【MacOS@Xcode】🫘当前工程Pod Install.command' \
  --check --xcode-path "$(cd ../../.. && pwd)/Runner.xcworkspace"
```

`--help` 显示参数。去掉 `--check` 后，终端先列出目标和两种模式的区别，只在末尾提示一次按键。**直接回车执行基础安装，输入全大写 `YES` 后回车执行完整流程**。其它输入、EOF 或 Ctrl+C 取消。基础模式跳过附加测速和 Skills 同步。完整模式在集成后调用 Skills 同步，设置 `JOBS_SKIP_AI_SKILLS=1` 可跳过。

确认后脚本将输出写入系统临时目录的独立日志 `jobs-xcode-pod-install.log.*`，并在终端显示具体位置。命令失败保留其退出码，日志写入失败也会报错。已执行的变更不会自动回滚。

彩色终端用红色加粗显示确认提示。带 `✔`、`✓`、`✅` 的成功行（含时间戳）以及 `Got dependencies!`、`Pod installation complete!` 等完成提示整行绿色加粗。最终结论按失败、跳过、成功的顺序判定，分别显示红色 `[ERROR]`、黄色 `[SKIP]`、绿色 `[OK]`，保留命令退出码。下载时行尾显示旋转指示，克隆时另起一行循环显示一至三个点。日志保留纯文本。迁移时保留 [终端输出说明](../jobs_pod_output.rb/README.md) 中的同名脚本包。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
