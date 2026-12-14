// 作用：保存响应式网页容器演示使用的 HTML 内容。

String htmlContent() => '''
  <div style="background:#f60; color:#fff; padding:16px; font-size:18px;">
    🎉 活动详情：新用户注册即送礼！
  </div>

  <p style="padding:12px; font-size:14px;">
    欢迎您参加我们的平台优惠活动，以下是奖励规则说明：
  </p>

  <table>
    <thead>
      <tr>
        <th>级别</th>
        <th>首次充值</th>
        <th>奖励金额</th>
        <th>提现要求</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td rowspan="2">V1</td>
        <td>≥100元</td>
        <td>18元</td>
        <td>2倍流水</td>
      </tr>
      <tr>
        <td>≥500元</td>
        <td>58元</td>
        <td>1倍流水</td>
      </tr>
      <tr>
        <td>V2</td>
        <td>≥1000元</td>
        <td>128元</td>
        <td>免流水</td>
      </tr>
    </tbody>
  </table>

  <p style="padding:12px; font-size:14px;">
    以下是活动示意图：
  </p>
  <div style="text-align:center; padding:12px;">
    <img src="https://upload.wikimedia.org/wikipedia/commons/thumb/a/a5/Chinese_President_Hu_Jintao_in_2011.jpg/500px-Chinese_President_Hu_Jintao_in_2011.jpg" />
  </div>

  <p style="padding:12px; font-size:14px;">
    详情请查看我们的 <a href="/rule">活动规则</a> 或联系客服。
  </p>

  <p style="padding:12px; font-size:14px;">
    本次活动最终解释权归平台所有。更多福利请关注后续通知～
  </p>

  <div style="padding:12px; font-size:12px; color:#888;">
    更新时间：2025-07-29
  </div>
''';
