/**
 * 答对 Toast 组件
 */
@Component
export struct QuizToast {
  @Prop show: boolean = false;
  @Prop emoji: string = '🎉';
  @Prop text: string = '答对了！';

  build() {
    if (this.show) {
      Stack() {
        Column({ space: 8 }) {
          Text(this.emoji)
            .fontSize(48)
          Text(this.text)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#00d9a3')
        }
        .padding({ left: 40, right: 40, top: 28, bottom: 28 })
        .backgroundColor('#ffffff')
        .borderRadius(24)
        .shadow({ radius: 48, color: 'rgba(0,0,0,0.15)', offsetX: 0, offsetY: 16 })
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
    }
  }
}
