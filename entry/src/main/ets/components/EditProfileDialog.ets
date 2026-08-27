import { ColorTheme } from '../utils/ColorTheme';

/**
 * 编辑资料弹窗
 */
@ComponentV2
export struct EditProfileDialog {
  @Param show: boolean = false;
  @Param currentName: string = '';
  @Param currentAvatar: string = '';
  @Event onClose: () => void = () => {};
  @Event onSave: (name: string, avatar: string) => void = () => {};

  @Local selectedAvatar: string = '🦊';
  @Local inputName: string = '';
  private avatars: string[] = ['🦊', '🐱', '🐼', '🦉', '🐙'];

  aboutToAppear() {
    this.selectedAvatar = this.currentAvatar;
    this.inputName = this.currentName;
  }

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
              .width(32)
              .height(32)
              .borderRadius(16)
              .backgroundColor('#f0eef7')
              .onClick(() => this.onClose())
          }
          .width('100%')
          .justifyContent(FlexAlign.End)
          .padding({ right: 14, top: 14 })

          Text('编辑资料')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(ColorTheme.TEXT)
            .margin({ top: 8, bottom: 24 })

          Text('选择头像')
            .fontSize(13)
            .fontColor(ColorTheme.TEXT_MUTED)
            .alignSelf(ItemAlign.Start)
            .padding({ left: 24 })
            .margin({ bottom: 10 })

          Row({ space: 12 }) {
            ForEach(this.avatars, (avatar: string) => {
              Text(avatar)
                .fontSize(26)
                .width(52)
                .height(52)
                .textAlign(TextAlign.Center)
                .borderRadius(26)
                .borderWidth(3)
                .borderColor(this.selectedAvatar === avatar ? ColorTheme.PRIMARY : 'transparent')
                .backgroundColor(this.selectedAvatar === avatar ? '#ffffff' : '#f0eef7')
                .onClick(() => { this.selectedAvatar = avatar; })
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ bottom: 24 })

          Text('输入昵称')
            .fontSize(13)
            .fontColor(ColorTheme.TEXT_MUTED)
            .alignSelf(ItemAlign.Start)
            .padding({ left: 24 })
            .margin({ bottom: 10 })

          TextInput({ text: this.inputName, placeholder: '请输入昵称' })
            .fontSize(16)
            .maxLength(12)
            .borderRadius(14)
            .borderWidth(2)
            .borderColor('#e8e5f5')
            .backgroundColor('#ffffff')
            .width('88%')
            .margin({ bottom: 20 })
            .onChange((val: string) => { this.inputName = val; })

          Row({ space: 12 }) {
            Button('取消')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(ColorTheme.TEXT_LIGHT)
              .backgroundColor('#f0eef7')
              .borderRadius(14)
              .layoutWeight(1)
              .onClick(() => this.onClose())

            Button('保存')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .backgroundColor(ColorTheme.PRIMARY)
              .borderRadius(14)
              .layoutWeight(1)
              .onClick(() => {
                const name = this.inputName.trim() || '答题小能手';
                this.onSave(name, this.selectedAvatar);
              })
          }
          .width('88%')
          .margin({ bottom: 24 })
        }
        .width('88%')
        .backgroundColor('#ffffff')
        .borderRadius(28)
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
    }
  }
}
