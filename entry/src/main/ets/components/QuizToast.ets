import { ColorTheme } from '../utils/ColorTheme';

/**
 * 答对 Toast 组件
 */
@ComponentV2
export struct QuizToast {
  @Param show: boolean = false;
  @Param emoji: string = '🎉';
  @Param text: string = '答对了！';

  build() {
    if (this.show) {
      Stack() {
        Column({ space: 8 }) {
          Text(this.emoji)
            .fontSize(48)
          Text(this.text)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(ColorTheme.SUCCESS)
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
