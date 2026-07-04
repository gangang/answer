/**
 * 答题选项卡片组件
 */
@Component
export struct OptionCard {
  @Prop label: string;
  @Prop text: string;
  @Prop state: number; // 0=normal, 1=selected, 2=correct, 3=wrong
  @Prop disabled: boolean;
  onTap: (label: string) => void = () => {};

  private getBgColor(): ResourceColor {
    switch (this.state) {
      case 1: return '#f8f7ff';
      case 2: return '#e8f8f3';
      case 3: return '#fff0f4';
      default: return '#ffffff';
    }
  }

  private getBorderColor(): ResourceColor {
    switch (this.state) {
      case 1: return '#7c5cf0';
      case 2: return '#00d9a3';
      case 3: return '#ff5c7c';
      default: return '#eceaf5';
    }
  }

  private getLabelBg(): ResourceColor {
    switch (this.state) {
      case 1: return '#7c5cf0';
      case 2: return '#00d9a3';
      case 3: return '#ff5c7c';
      default: return '#f0eef7';
    }
  }

  private getLabelColor(): ResourceColor {
    return this.state > 0 ? '#ffffff' : '#6b6585';
  }

  private getIcon(): string {
    switch (this.state) {
      case 1: return '✓';
      case 2: return '✓';
      case 3: return '✗';
      default: return '';
    }
  }

  private getIconColor(): string {
    switch (this.state) {
      case 1: return '#7c5cf0';
      case 2: return '#00d9a3';
      case 3: return '#ff5c7c';
      default: return '#000000';
    }
  }

  build() {
    Row({ space: 14 }) {
      Text(this.label)
        .width(34)
        .height(34)
        .textAlign(TextAlign.Center)
        .borderRadius(17)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .backgroundColor(this.getLabelBg())
        .fontColor(this.getLabelColor())

      Text(this.text)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#2d2654')
        .layoutWeight(1)

      if (this.state > 0) {
        Text(this.getIcon())
          .fontSize(18)
          .fontColor(this.getIconColor())
      }
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 16, bottom: 16 })
    .borderRadius(16)
    .borderWidth(2.5)
    .borderColor(this.getBorderColor())
    .backgroundColor(this.getBgColor())
    .opacity(this.disabled && this.state === 0 ? 0.6 : 1)
    .onClick(() => {
      if (!this.disabled) {
        this.onTap(this.label);
      }
    })
    .animation({ duration: 200, curve: Curve.EaseOut })
  }
}
