# 应用公共层

![Jobs出品，必属精品](https://picsum.photos/1500/400)

<!-- jobs-toc:start -->
<!-- jobs-toc:source {"v":2,"token":"[toc]"} -->
<details>
<summary>📚 目录（点击展开 / 收起）</summary>

- [🔥 前言](#%E5%89%8D%E8%A8%80)
- [一、文件与目录](#contents)

</details>
<!-- jobs-toc:end -->

---

## 🔥 <span id="前言">前言</span>

> 当前总行数：12（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

跨页面重复使用的设置、样式、翻译、服务与资源统一维护在这里。主应用从 `index.dart` 导入共用 API，独立 Demo 常用 `demo.dart` 获取页面组件、样式及资源。

## 一、<span id="contents">文件与目录</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

- [bindings](./bindings/README.md) 集中管理全局依赖，导出 [**GetX**](https://pub.dev/packages/get) 异步懒加载扩展。
- [core](./core/README.md) 管理生命周期、导航观察和旧代码兼容入口。
- [i18n](./i18n/README.md) 提供应用公共词条和日期本地化。
- [services](./services/README.md) 实现存储、偏好恢复与全局设置服务。
- [style](./style/README.md) 定义两套主题、语义色、字体、尺寸、圆角和共享装饰。
- [values](./values/README.md) 定义 App 配置以及可直接调用的图片、JSON、声音、视频和表情资源。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
