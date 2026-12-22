# <span id="前言">JobsMobileDB 内部桥接</span>

![Jobs出品，必属精品](https://picsum.photos/1500/400)

## 🔥 前言

> 当前总行数：4（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

[原生桥](./bridge_native.dart)在后台处理阻塞调用，读完结果后释放原生缓冲区。[网页桥](./bridge_web.dart)按页面基准地址加载[浏览器模块](../../assets/web/Flutter.js)。两端都由[公开入口](../jobs_mobile_db.dart)检查结果。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
