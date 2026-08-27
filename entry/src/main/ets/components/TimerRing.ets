import { ColorTheme } from '../utils/ColorTheme';

/**
 * 环形倒计时组件
 */
@ComponentV2
export struct TimerRing {
  @Param timeLeft: number = 30;
  @Param totalTime: number = 30;
  @Param isWarning: boolean = false;

  build() {
    Stack() {
      Progress({ value: this.timeLeft, total: this.totalTime, type: ProgressType.Ring })
        .style({ strokeWidth: 6 })
        .color(this.isWarning ? ColorTheme.DANGER : ColorTheme.SUCCESS)
        .backgroundColor(ColorTheme.BORDER)
        .width(72)
        .height(72)

      Text(`${this.timeLeft}`)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.isWarning ? ColorTheme.DANGER : ColorTheme.TEXT)
    }
    .width(72)
    .height(72)
  }
}
