# JobsMediaGridByPub

## 🔥 <span id="前言">前言</span>

> 当前总行数：6（有效行，不计空行、以 # 开头的行和代码围栏行，代码正文计入）

三列媒体九宫格，容纳最多九项，支持 JPEG／PNG、GIF 和视频。界面接入 `JobsMediaGrid(items: media)` 即可只读查看。传入 `editing: true` 及 `onChanged` 绑定编辑结果。

## 一、<span id="usage">媒体编辑与宿主示例</span> <a href="#前言" style="font-size:17px; color:green;"><b>🔼</b></a> <a href="#🔚" style="font-size:17px; color:green;"><b>🔽</b></a>

编辑时末尾加号调用公共相册／照相面板。按住资源格可换位或拖入底部删除区，后续资源带动画补位。两种模式在长按资源格时都发出触感反馈。只读预览横滑分页、双指缩放图片，视频默认静音，上下拖动退出。宿主保存清单及用户选择资源的持久化策略。

示例由宿主提供预置图片、GIF 和开屏视频。移动端若开放拍照或视频录制，须使用宿主已有相机／麦克风权限用途声明。

目录说明见 [lib/](./lib/README.md)。

<a id="🔚" href="#前言" style="font-size:17px; color:green; font-weight:bold;">我是有底线的➤点我回到首页</a>
