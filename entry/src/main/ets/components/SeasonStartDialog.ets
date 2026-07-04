/**
 * 赛季切换弹窗
 */
import { SeasonInfo } from '../model/SeasonInfo';

@Component
export struct SeasonStartDialog {
  @Prop show: boolean;
  @Prop seasonInfo: SeasonInfo | null;
  onClose: () => void = () => {};
  onStart: () => void = () => {};

  build() {
    if (this.show && this.seasonInfo) {
      Stack() {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(45,38,84,0.5)')
          .onClick(() => this.onClose())

        Column() {
          Row() {
            Text('✕')
              .fontSize(15)
              .fontColor('#ffffff')
              .textAlign(TextAlign.Center)
              .width(32)
              .height(32)
              .borderRadius(16)
              .backgroundColor('rgba(255,255,255,0.3)')
              .onClick(() => this.onClose())
          }
          .width('100%')
          .justifyContent(FlexAlign.End)
          .padding({ right: 14, top: 14 })

          // 庆祝区
          Column() {
            Text('🎉')
              .fontSize(56)
              .margin({ bottom: 8 })
            Text('新赛季开始！')
              .fontSize(24)
              .fontWeight(FontWeight.Black)
              .fontColor('#ffffff')
              .margin({ bottom: 4 })
            Text(`S${this.seasonInfo.seasonId} 已正式开启`)
              .fontSize(14)
              .fontColor('rgba(255,255,255,0.85)')
          }
          .width('100%')
          .padding({ top: 8, bottom: 28 })
          .linearGradient({
            angle: 155,
            colors: [['#7c5cf0', 0], ['#a78bfa', 0.5], ['#ff6b9d', 1]]
          })

          Column({ space: 12 }) {
            Row() {
              Text('上赛季成绩')
                .fontSize(14)
                .fontColor('#6b6585')
              Text(this.seasonInfo.lastSeasonStage)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2d2654')
                .margin({ left: 'auto' })
            }
            .width('100%')

            Row() {
              Text('本赛季奖励')
                .fontSize(14)
                .fontColor('#6b6585')
              Text(`+${this.seasonInfo.lastSeasonReward} 复活卡`)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#00d9a3')
                .margin({ left: 'auto' })
            }
            .width('100%')

            Text('段位已重置，重新冲刺吧！')
              .fontSize(14)
              .fontColor('#6b6585')
              .margin({ top: 8 })
          }
          .width('100%')
          .padding({ left: 24, right: 24, top: 20, bottom: 28 })

          Button('开始新赛季 →')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .backgroundColor('#7c5cf0')
            .borderRadius(16)
            .width('100%')
            .margin({ left: 24, right: 24, bottom: 24 })
            .onClick(() => this.onStart())
        }
        .width('85%')
        .backgroundColor('#ffffff')
        .borderRadius(28)
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
    }
  }
}
