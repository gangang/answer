import { ColorTheme } from '../utils/ColorTheme';

/**
 * 阶段通关弹窗 + 分享卡片
 */
import { StageConfig, getStageSlogan, getNextStage } from '../model/Stage';
import { UserProgress } from '../model/UserProgress';

@ComponentV2
export struct StageClearDialog {
  @Param show: boolean = false;
  @Param clearedStage: StageConfig | null = null;
  @Param progress: UserProgress | null = null;
  @Param stageTimeStr: string = '';
  @Event onClose: () => void = () => {};
  @Event onContinue: () => void = () => {};
  @Event onShare: () => void = () => {};
  @Event onSave: () => void = () => {};

  private getNextStageName(): string {
    if (!this.clearedStage) return '';
    const next = getNextStage(this.clearedStage.id);
    return next ? next.name : '';
  }

  private getNextStageIcon(): string {
    if (!this.clearedStage) return '';
    const next = getNextStage(this.clearedStage.id);
    return next ? next.icon : '🏆';
  }

  private getSlogan(): string {
    if (!this.clearedStage) return '';
    return getStageSlogan(this.clearedStage.id);
  }

  build() {
    if (this.show && this.clearedStage) {
      Stack() {
        // 遮罩
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor(ColorTheme.OVERLAY)
          .onClick(() => this.onClose())

        // 弹窗
        Column() {
          Scroll() {
            Column() {
              // 头部庆祝区（渐变）+ 关闭按钮浮在右上
              Stack({ alignContent: Alignment.TopEnd }) {
                Column() {
                  Text('🎉')
                    .fontSize(56)
                    .margin({ bottom: 8 })
                  Text('恭喜通关！')
                    .fontSize(24)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#ffffff')
                    .margin({ bottom: 4 })
                  Text(`${this.clearedStage.name}段位已完成`)
                    .fontSize(14)
                    .fontColor('rgba(255,255,255,0.85)')
                }
                .width('100%')
                .padding({ top: 36, bottom: 28 })
                .linearGradient({
                  angle: 155,
                  colors: [[ColorTheme.PRIMARY, 0], [ColorTheme.PRIMARY_LIGHT, 0.5], [ColorTheme.ACCENT, 1]]
                })

                Text('✕')
                  .fontSize(15)
                  .fontColor('#ffffff')
                  .textAlign(TextAlign.Center)
                  .width(32).height(32)
                  .borderRadius(16)
                  .backgroundColor('rgba(255,255,255,0.3)')
                  .margin({ top: 14, right: 14 })
                  .onClick(() => this.onClose())
              }

              // 段位升级
              Row({ space: 20 }) {
                Column({ space: 4 }) {
                  Text(this.clearedStage.icon)
                    .fontSize(36)
                    .opacity(0.35)
                  Text(this.clearedStage.name)
                    .fontSize(12)
                    .fontColor(ColorTheme.TEXT_MUTED)
                }
                Text('→')
                  .fontSize(24)
                  .fontColor(ColorTheme.TEXT_MUTED)
                Column({ space: 4 }) {
                  Text(this.getNextStageIcon())
                    .fontSize(48)
                  Text(this.getNextStageName())
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(ColorTheme.TEXT)
                }
              }
              .padding({ top: 24, bottom: 16 })

              // 统计
              Row({ space: 10 }) {
                this.StatCard('⏱', this.stageTimeStr, '通关用时')
                this.StatCard('✅', `${this.clearedStage.count}`, '答对题数')
              }
              .padding({ left: 24, right: 24, bottom: 10 })
              Row({ space: 10 }) {
                this.StatCard('💊', `${this.progress?.reviveUsedInStage ?? 0}`, '复活卡')
                this.StatCard('🔥', `${this.progress?.bestComboInStage ?? 0}`, '最高连击')
              }
              .padding({ left: 24, right: 24, bottom: 24 })

              // 分享卡片
              Column() {
                Text('🏆 开窍一刻 · 通关成就')
                  .fontSize(13)
                  .fontColor('rgba(255,255,255,0.8)')
                  .margin({ bottom: 16 })
                Text(this.clearedStage.icon)
                  .fontSize(52)
                  .margin({ bottom: 8 })
                Text(`${this.clearedStage.name}段位`)
                  .fontSize(22)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#ffffff')
                  .margin({ bottom: 16 })

                Row({ space: 24 }) {
                  Column({ space: 2 }) {
                    Text(this.stageTimeStr).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#ffffff')
                    Text('用时').fontSize(10).fontColor('rgba(255,255,255,0.7)')
                  }
                  Column({ space: 2 }) {
                    Text(`${this.clearedStage.count}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#ffffff')
                    Text('答对').fontSize(10).fontColor('rgba(255,255,255,0.7)')
                  }
                  Column({ space: 2 }) {
                    Text(`${this.progress?.bestComboInStage ?? 0}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#ffffff')
                    Text('最高连击').fontSize(10).fontColor('rgba(255,255,255,0.7)')
                  }
                }
                .margin({ bottom: 16 })

                Text(`"${this.getSlogan()}"`)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#ffffff')
                  .padding({ top: 10, bottom: 10 })
                  .borderWidth({ top: 1, bottom: 1 })
                  .borderColor('rgba(255,255,255,0.2)')
                  .width('100%')
                  .textAlign(TextAlign.Center)
                  .margin({ bottom: 16 })

                Row({ space: 8 }) {
                  Text('📱')
                    .fontSize(26)
                    .width(44).height(44)
                    .textAlign(TextAlign.Center)
                    .borderRadius(8)
                    .backgroundColor('#ffffff')
                  Text('扫码来挑战')
                    .fontSize(12)
                    .fontColor('rgba(255,255,255,0.7)')
                }
              }
              .width('100%')
              .padding({ left: 20, right: 20, top: 24, bottom: 24 })
              .borderRadius(20)
              .linearGradient({
                angle: 155,
                colors: [[ColorTheme.PRIMARY, 0], [ColorTheme.PRIMARY_LIGHT, 0.5], [ColorTheme.ACCENT, 1]]
              })
              .margin({ left: 24, right: 24, bottom: 20 })
              .shadow({ radius: 24, color: 'rgba(124,92,240,0.25)', offsetX: 0, offsetY: 8 })
              .id('shareCard')

              // 按钮区（统一左右 24 边距）
              Column({ space: 8 }) {
                Button('📤 分享炫耀')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#ffffff')
                  .backgroundColor(ColorTheme.SUCCESS)
                  .borderRadius(16)
                  .width('100%')
                  .onClick(() => this.onShare())

                Text('💡 每日首次分享可额外获得 1 张复活卡')
                  .fontSize(12)
                  .fontColor(ColorTheme.SUCCESS)

                Button('💾 保存到相册')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(ColorTheme.TEXT_LIGHT)
                  .backgroundColor(ColorTheme.BG_LIGHT)
                  .borderRadius(16)
                  .width('100%')
                  .borderWidth(2)
                  .borderColor(ColorTheme.BORDER)
                  .onClick(() => this.onSave())

                if (getNextStage(this.clearedStage.id)) {
                  Button(`继续挑战${this.getNextStageName()} →`)
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#ffffff')
                    .backgroundColor(ColorTheme.PRIMARY)
                    .borderRadius(16)
                    .width('100%')
                    .onClick(() => this.onContinue())
                }

                Button('休息一下')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(ColorTheme.TEXT_LIGHT)
                  .backgroundColor(ColorTheme.BG_LIGHT)
                  .borderRadius(16)
                  .width('100%')
                  .borderWidth(2)
                  .borderColor(ColorTheme.BORDER)
                  .onClick(() => this.onClose())
              }
              .width('100%')
              .padding({ left: 24, right: 24, bottom: 24 })
            }
          }
          .scrollBar(BarState.Off)
          .constraintSize({ maxHeight: '85%' })
        }
        .width('88%')
        .backgroundColor('#ffffff')
        .borderRadius(28)
        .clip(true)
      }
      .width('100%')
      .height('100%')
      .alignContent(Alignment.Center)
    }
  }

  @Builder
  StatCard(icon: string, value: string, label: string) {
    Column({ space: 4 }) {
      Text(icon).fontSize(20)
      Text(value).fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorTheme.TEXT)
      Text(label).fontSize(11).fontColor(ColorTheme.TEXT_MUTED)
    }
    .layoutWeight(1)
    .padding({ top: 14, bottom: 14 })
    .borderRadius(14)
    .backgroundColor(ColorTheme.BG_LIGHT)
  }
}
