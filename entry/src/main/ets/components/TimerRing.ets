/**
 * 环形倒计时组件
 */
@Component
export struct TimerRing {
  @Prop timeLeft: number = 30;
  @Prop totalTime: number = 30;
  @Prop isWarning: boolean = false;

  build() {
    Stack() {
      Progress({ value: this.timeLeft, total: this.totalTime, type: ProgressType.Ring })
        .style({ strokeWidth: 6 })
        .color(this.isWarning ? '#ff5c7c' : '#00d9a3')
        .backgroundColor('#eceaf5')
        .width(72)
        .height(72)

      Text(`${this.timeLeft}`)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.isWarning ? '#ff5c7c' : '#2d2654')
    }
    .width(72)
    .height(72)
  }
}
