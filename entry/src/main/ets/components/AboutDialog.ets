import { ColorTheme } from '../utils/ColorTheme';

/**
 * 关于弹窗（含隐私政策入口）
 */
@ComponentV2
export struct AboutDialog {
  @Param show: boolean = false;
  @Local showPrivacy: boolean = false;
  @Event onClose: () => void = () => {};

  private readonly privacyText: string =
    '开窍一刻 隐私政策\n\n更新日期：2026年7月5日\n\n' +
    '我们尊重并保护您的隐私。本应用不收集、不上传、不分享您的任何个人信息。\n\n' +
    '1. 信息存储\n您的答题进度、昵称、头像、设置等仅保存在设备本地，不会上传至服务器。卸载应用后数据将被清除。\n\n' +
    '2. 权限使用\n· 存储：保存答题进度与应用设置（应用沙箱内，无需额外授权）\n' +
    '· 相册：您主动点击"保存到相册"时，将通关成就卡片保存到相册，需您确认\n' +
    '· 系统分享：您主动点击"分享炫耀"时，调起系统分享面板，将图片分享给您选择的应用，我们不获取分享目标信息\n\n' +
    '3. 第三方 SDK\n本应用未集成任何第三方 SDK，不包含广告、统计、推送等组件。\n\n' +
    '4. 未成年人保护\n本应用为益智答题类，适合全年龄段用户使用，不含不适内容。\n\n' +
    '5. 联系方式\n如有疑问，请联系：support@zhimei-chuangguan.com';

  build() {
    if (this.show) {
      Stack() {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(ColorTheme.OVERLAY)
          .onClick(() => this.onClose())

        Column() {
          Row() {
            Text('✕')
              .fontSize(15)
              .fontColor(ColorTheme.TEXT_LIGHT)
              .textAlign(TextAlign.Center)
              .width(32).height(32)
              .borderRadius(16)
              .backgroundColor('#f0eef7')
              .onClick(() => this.onClose())
          }
          .width('100%')
          .justifyContent(FlexAlign.End)
          .padding({ right: 14, top: 14 })

          if (this.showPrivacy) {
            Text('隐私政策')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(ColorTheme.TEXT)
              .margin({ top: 8, bottom: 16 })

            Scroll() {
              Text(this.privacyText)
                .fontSize(13)
                .fontColor(ColorTheme.TEXT_LIGHT)
                .lineHeight(22)
                .textAlign(TextAlign.Start)
            }
            .layoutWeight(1)
            .scrollBar(BarState.Off)
            .margin({ bottom: 20 })

            Button('返回')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .backgroundColor(ColorTheme.PRIMARY)
              .borderRadius(14)
              .width('100%')
              .margin({ bottom: 24 })
              .onClick(() => { this.showPrivacy = false; })
          } else {
            Text('🧠')
              .fontSize(48)
              .margin({ top: 12, bottom: 12 })

            Text('开窍一刻')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor(ColorTheme.TEXT)
              .margin({ bottom: 4 })

            Text('v1.0.0 · MVP')
              .fontSize(13)
              .fontColor(ColorTheme.TEXT_MUTED)
              .margin({ bottom: 24 })

            Text('一款卡通风格的益智答题 App。\n300 道趣味题目，6 大段位挑战。\n每周更新赛季，知识永不停歇！\n\n© 2026 开窍一刻团队')
              .fontSize(14)
              .fontColor(ColorTheme.TEXT_LIGHT)
              .textAlign(TextAlign.Center)
              .lineHeight(24)
              .margin({ bottom: 20 })

            Button('隐私政策')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(ColorTheme.PRIMARY)
              .backgroundColor(ColorTheme.BG)
              .borderRadius(14)
              .width('100%')
              .margin({ bottom: 10 })
              .onClick(() => { this.showPrivacy = true; })

            Button('知道了')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .backgroundColor(ColorTheme.PRIMARY)
              .borderRadius(14)
              .width('100%')
              .margin({ bottom: 24 })
              .onClick(() => this.onClose())
          }
        }
        .width('80%')
        .height('70%')
        .backgroundColor('#ffffff')
        .borderRadius(28)
        .padding({ left: 28, right: 28 })
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
    }
  }
}
