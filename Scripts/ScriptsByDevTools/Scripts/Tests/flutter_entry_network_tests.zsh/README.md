# Flutter入口隔离回归

## 🔥 <span id="前言">前言</span>

> 当前总行数：4（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

用zsh执行同名脚本。只提取入口的SDK薄适配函数到临时中文空格路径，网络层与SDK全部替换为假命令；不运行旧入口中的清理、安装、Shell配置或业务。验证资源定位、参数、SDK先准备、原业务只执行一次和失败码传播。

## 一、<span id="terminal">终端配色与恢复</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

**终端配色保护：** 独立运行时，在支持完整保存与恢复配色的交互终端中临时使用黑底白字及统一强调色；正常结束、失败或可捕获中断后恢复进入前的配色，不修改终端全局偏好或 Shell 启动配置。不支持完整保护、无交互终端、`NO_COLOR`、既有纯文本模式和 Sourcetree 场景不切换配色，并沿用纯文本输出约定。强制终止（如 `kill -9`）无法由脚本自身保证恢复，请使用运行时显示的独立恢复入口。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
