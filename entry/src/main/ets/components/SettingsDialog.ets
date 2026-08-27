/**
 * 设置弹窗
 */
import { ColorTheme } from '../utils/ColorTheme';
import { promptAction } from '@kit.ArkUI';

@ComponentV2
export struct SettingsDialog {
  @Param show: boolean = false;
  @Event onClose: () => void = () => {};
  @Event onAbout: () => void = () => {};

  build() {
    if (this.show) {
      Stack() {
        // 遮罩
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(ColorTheme.OVERLAY)
          .onClick(() => this.onClose())

        // 弹窗
        Column() {
          // 关闭按钮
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

          Text('设置')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(ColorTheme.TEXT)
            .padding({ top: 8, bottom: 16, left: 24 })

          this.SettingsItem('ℹ️', '关于', '了解开窍一刻', '#e8f5e9', () => { this.onAbout() })
          this.SettingsItem('📋', '版本号', 'v1.0.0 (MVP)', '#e3f2fd', () => {})
          this.SettingsItem('🔒', '权限说明', '存储、网络等权限用途', '#fff3e0', () => {
            promptAction.showDialog({
              title: '权限说明',
              message: '存储权限：保存答题进度和用户设置\n网络权限：后续版本获取题库更新\n\n本应用不收集任何个人信息。',
              buttons: [{ text: '知道了', color: ColorTheme.PRIMARY }]
            });
          })
          this.SettingsItem('📤', '分享设置', '分享得复活卡', '#fce4ec', () => {
            promptAction.showDialog({
              title: '分享设置',
              message: '通关阶段后可分享成就卡片到微信、QQ 等平台。\n每日首次分享可获得 1 张复活卡。',
              buttons: [{ text: '知道了', color: ColorTheme.PRIMARY }]
            });
          })
          this.SettingsItem('💬', '意见反馈', '帮助我们改进', '#f3e5f5', () => {
            promptAction.showDialog({
              title: '意见反馈',
              message: '反馈邮箱：support@zhimei-chuangguan.com',
              buttons: [{ text: '知道了', color: ColorTheme.PRIMARY }]
            });
          })
        }
        .width('88%')
        .backgroundColor('#ffffff')
        .borderRadius(28)
        .padding({ bottom: 24 })
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
    }
  }

  @Builder
  SettingsItem(icon: string, label: string, sub: string, iconBg: string, action: () => void) {
    Row({ space: 14 }) {
      Text(icon)
        .fontSize(18)
        .width(38)
        .height(38)
        .textAlign(TextAlign.Center)
        .borderRadius(11)
        .backgroundColor(iconBg)

      Column() {
        Text(label)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(ColorTheme.TEXT)
        Text(sub)
          .fontSize(12)
          .fontColor(ColorTheme.TEXT_MUTED)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (label === '版本号') {
        Text('已是最新')
          .fontSize(12)
          .fontColor(ColorTheme.TEXT_MUTED)
      } else {
        Text('›')
          .fontSize(18)
          .fontColor(ColorTheme.TEXT_MUTED)
      }
    }
    .width('100%')
    .padding({ left: 24, right: 24, top: 14, bottom: 14 })
    .onClick(() => action())
  }
}
