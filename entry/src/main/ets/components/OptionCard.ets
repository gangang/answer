import { ColorTheme } from '../utils/ColorTheme';

/**
 * 答题选项卡片组件
 */
@ComponentV2
export struct OptionCard {
  @Param label: string = '';
  @Param text: string = '';
  @Param state: number = 0; // 0=normal, 1=selected, 2=correct, 3=wrong
  @Param disabled: boolean = false;
  @Event onTap: (label: string) => void = () => {};

  build() {
    Row({ space: 14 }) {
      Text(this.label)
        .width(34)
        .height(34)
        .textAlign(TextAlign.Center)
        .borderRadius(17)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .backgroundColor(this.state === 1 ? ColorTheme.PRIMARY : (this.state === 2 ? ColorTheme.SUCCESS : (this.state === 3 ? ColorTheme.DANGER : '#f0eef7')))
        .fontColor(this.state > 0 ? '#ffffff' : ColorTheme.TEXT_LIGHT)

      Text(this.text)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(ColorTheme.TEXT)
        .layoutWeight(1)

      if (this.state > 0) {
        Text(this.state === 3 ? '✗' : '✓')
          .fontSize(18)
          .fontColor(this.state === 3 ? ColorTheme.DANGER : (this.state === 2 ? ColorTheme.SUCCESS : ColorTheme.PRIMARY))
      }
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 16, bottom: 16 })
    .borderRadius(16)
    .borderWidth(2.5)
    .borderColor(this.state === 1 ? ColorTheme.PRIMARY : (this.state === 2 ? ColorTheme.SUCCESS : (this.state === 3 ? ColorTheme.DANGER : ColorTheme.BORDER)))
    .backgroundColor(this.state === 1 ? '#f8f7ff' : (this.state === 2 ? '#e8f8f3' : (this.state === 3 ? '#fff0f4' : '#ffffff')))
    .opacity(this.disabled && this.state === 0 ? 0.6 : 1)
    .onClick(() => {
      if (!this.disabled) {
        this.onTap(this.label);
      }
    })
  }
}
