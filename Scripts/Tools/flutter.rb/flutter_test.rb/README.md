# <span id="前言">[**Flutter**](https://flutter.dev/) 双 SDK 选版回归</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#jobs-toc-heading-1)
- [一、运行测试](#run)
- [二、检查范围](#coverage)

</details>
<!-- jobs-toc:end -->

---

## <span id="jobs-toc-heading-1" data-jobs-toc="v2">🔥 前言</span><!-- jobs-toc:heading-end -->

> 当前总行数：16（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

## 一、<span id="run">运行测试</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

在本目录用装有 [**Minitest**](https://github.com/minitest/minitest) 的 [**Ruby**](https://www.ruby-lang.org) 执行[回归脚本](./flutter_test.rb)。

```sh
ruby ./flutter_test.rb
```

测试将[选版入口](../flutter.rb)和项目的 [`.fvmrc`](../../../../.fvmrc) 复制到带中文及空格的临时目录，从工程外发起命令。临时 `PATH` 中的替身提供发布清单、鸿蒙标签、[**fvm**](https://fvm.app) 缓存和 SDK 响应。测试不下载工具链，不连接设备。结果写到终端，断言失败时返回非零退出码，结束后清理本次夹具。

## 二、<span id="coverage">检查范围</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- 用 `current_release.stable` 确定官方版本，按数字比较 `+ohos` 和 `-ohos` 标签，排除预发布版与超过官方上限的版本。
- 核对 `sdk-path` 的标准输出，独立验收宿主按自身目录和依赖约束运行。主工程或本地包的 [**Dart**](https://dart.dev) 约束不符、缺少鸿蒙宿主或 SDK 不支持 `hap` 时，拦截运行请求。
- 模拟境外或地区未知且官方源不可用的请求，检查脚本只查询两个官方端点。模拟中国大陆出口时，检查脚本优先查询大陆镜像。
- 检查首次安装、项目外升级与缓存复用。旧版主线 SDK 有改动时保留原样，鸿蒙缓存只接收正式标签指向的提交，平台不匹配的构建会被拦截。
- 省略平台时，核对 `build` 的产物类型和 `run -d` 与 `hdc list targets` 返回的完整设备编号。显式指定平台时，命令可直接选择 SDK。
- 核对两套 SDK 实际收到的参数、进程退出码、命令执行次数，以及项目配置、依赖锁和主线 SDK 链接是否保留。
- 检查普通版与鸿蒙版的 `launcher` 输出、设备 JSON、独立宿主、源码刷新、包路径和专版清单覆盖范围。缺少专版清单、越界选包或替换包名时应停止。
- 验证两个原生插件的类名、ArkTS 入口、带特殊字符的刷新示例、适配 SDK 追上普通版后的依赖选择，以及按包计算直接与间接插件的替换范围。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
