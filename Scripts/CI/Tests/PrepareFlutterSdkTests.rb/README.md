# CI SDK获取隔离回归

## 🔥 <span id="前言">前言</span>

> 当前总行数：6（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

运行 `ruby ./PrepareFlutterSdkTests.rb`。真实网络由假curl完全替代，归档、SDK和GitHub环境文件均在私有临时目录。

## 一、<span id="test-coverage">回归范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

地区探测由本地替身单独响应，验证出口未知且下载中断时只尝试官方主备地址。覆盖续传、坏摘要保留与重取、可信发布复用、machine JSON成功发布、iOS预取重试与业务只执行一次；同时核对工作流从 `.fvmrc` 读取 SDK 声明，保留架构与90分钟预算。`stable` 夹具通过发布清单的 `current_release` 选择当前版本，再按具体版本／架构／SHA发布；实际频道不符或与本job解析版本不一致时必须失败，精确数字声明仍严格匹配。不会安装真实SDK或执行应用构建。

## 二、<span id="terminal">终端显示</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

<!-- jobs-language-terminal-style-v1 -->

**终端配色保护：** `PrepareFlutterSdkTests.rb` 直接运行时，在可可靠保存与恢复配色的交互终端中临时使用黑底白字和统一强调色；正常退出、失败及可捕获中断后恢复进入前的配色，保留原业务清理和退出状态。导入本文件不接管终端；无法可靠保护、纯文本模式或无交互终端时按纯文本约定降级。运行中另行修改的颜色会保留并报告冲突，强制终止后可按运行提示使用独立恢复入口。 此实现保留原解释器选项和预载状态；无可用 fork、Windows 或预载多线程时不重启脚本，以纯文本继续。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
