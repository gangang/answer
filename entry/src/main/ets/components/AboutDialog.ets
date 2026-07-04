/**
 * 关于弹窗
 */
@Component
export struct AboutDialog {
  @Prop show: boolean;
  onClose: () => void = () => {};

  build() {
    if (this.show) {
      Stack() {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(45,38,84,0.4)')
          .onClick(() => this.onClose())

        Column() {
          Row() {
            Text('✕')
              .fontSize(15)
              .fontColor('#6b6585')
              .textAlign(TextAlign.Center)
              .width(32)
              .height(32)
              .borderRadius(16)
              .backgroundColor('#f0eef7')
              .onClick(() => this.onClose())
          }
          .width('100%')
          .justifyContent(FlexAlign.End)
          .padding({ right: 14, top: 14 })

          Text('🧠')
            .fontSize(48)
            .margin({ top: 12, bottom: 12 })

          Text('智慧闯关')
            .fontSize(22)
            .fontWeight(FontWeight.Black)
            .fontColor('#2d2654')
            .margin({ bottom: 4 })

          Text('v1.0.0 · MVP')
            .fontSize(13)
            .fontColor('#b8b3d0')
            .margin({ bottom: 24 })

          Text('一款卡通风格的益智答题闯关 App。\n300 道趣味题目，6 大段位挑战。\n每周更新赛季，知识永不停歇！\n\n© 2026 智慧闯关团队')
            .fontSize(14)
            .fontColor('#6b6585')
            .textAlign(TextAlign.Center)
            .lineHeight(24)
            .margin({ bottom: 28 })

          Button('知道了')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .backgroundColor('#7c5cf0')
            .borderRadius(14)
            .width('100%')
            .margin({ bottom: 28 })
            .onClick(() => this.onClose())
        }
        .width('80%')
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
