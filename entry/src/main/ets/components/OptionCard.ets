/**
 * 答题选项卡片组件
 */
@Component
export struct OptionCard {
  @Prop label: string = '';
  @Prop text: string = '';
  @Prop state: number = 0; // 0=normal, 1=selected, 2=correct, 3=wrong
  @Prop disabled: boolean = false;
  onTap: (label: string) => void = () => {};

  build() {
    Row({ space: 14 }) {
      Text(this.label)
        .width(34)
        .height(34)
        .textAlign(TextAlign.Center)
        .borderRadius(17)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .backgroundColor(this.state === 1 ? '#7c5cf0' : (this.state === 2 ? '#00d9a3' : (this.state === 3 ? '#ff5c7c' : '#f0eef7')))
        .fontColor(this.state > 0 ? '#ffffff' : '#6b6585')

      Text(this.text)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#2d2654')
        .layoutWeight(1)

      if (this.state > 0) {
        Text(this.state === 3 ? '✗' : '✓')
          .fontSize(18)
          .fontColor(this.state === 3 ? '#ff5c7c' : (this.state === 2 ? '#00d9a3' : '#7c5cf0'))
      }
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 16, bottom: 16 })
    .borderRadius(16)
    .borderWidth(2.5)
    .borderColor(this.state === 1 ? '#7c5cf0' : (this.state === 2 ? '#00d9a3' : (this.state === 3 ? '#ff5c7c' : '#eceaf5')))
    .backgroundColor(this.state === 1 ? '#f8f7ff' : (this.state === 2 ? '#e8f8f3' : (this.state === 3 ? '#fff0f4' : '#ffffff')))
    .opacity(this.disabled && this.state === 0 ? 0.6 : 1)
    .onClick(() => {
      if (!this.disabled) {
        this.onTap(this.label);
      }
    })
  }
}
