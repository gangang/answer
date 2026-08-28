import { ColorTheme } from '../utils/ColorTheme';

/**
 * 首页 Tab - 段位地图
 */
import { STAGES, getStageById, StageConfig } from '../model/Stage';
import { UserProgress } from '../model/UserProgress';
import { SeasonInfo } from '../model/SeasonInfo';
import { SeasonStartDialog } from './SeasonStartDialog';
import { WindowUtil } from '../utils/WindowUtil';
import { router, AppStorageV2 } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

/** hero-bg 大致高度，用于滚动渐变插值阈值 */
const HERO_HEIGHT = 320;

@ComponentV2
export struct HomeTab {
  @Local progress: UserProgress = AppStorageV2.connect(UserProgress, 'progress', () => new UserProgress())!;
  @Local seasonInfo: SeasonInfo = AppStorageV2.connect(SeasonInfo, 'seasonInfo', () => new SeasonInfo())!;
  @Local statusBarHeight: number = AppStorage.get<number>('statusBarHeight') ?? 0;
  @Local isHeaderLight: boolean = false;
  @Local showSeasonDialog: boolean = false;

  aboutToAppear(): void {
    this.showSeasonDialog = this.seasonInfo.isNewSeason;
  }

  private getStageStatus(stage: StageConfig): string {
    const cleared = this.progress.clearedStages.includes(stage.id);
    const isCurrent = this.progress.currentStage === stage.id;
    if (cleared) return 'cleared';
    if (isCurrent) return 'current';
    return 'locked';
  }

  private onStageClick(stage: StageConfig): void {
    const status = this.getStageStatus(stage);
    if (status === 'current' || status === 'cleared') {
      try {
        router.pushUrl({ url: 'pages/AnswerPage' });
      } catch (e) {
        console.error(`router pushUrl failed: ${JSON.stringify(e)}`);
      }
    }
  }

  private getStatusText(stage: StageConfig): string {
    const status = this.getStageStatus(stage);
    if (status === 'cleared') return '✓ 已通关';
    if (status === 'current') return `进行中 · ${this.progress.stageCorrectCount}/${stage.count}`;
    return '未解锁';
  }

  private getStatusColor(stage: StageConfig): string {
    const status = this.getStageStatus(stage);
    if (status === 'cleared') return ColorTheme.SUCCESS;
    if (status === 'current') return ColorTheme.PRIMARY;
    return ColorTheme.TEXT_MUTED;
  }

  build() {
    Stack() {
      Column() {
        // ====== 滚动区（赛季条置顶）======
        Scroll() {
          Column() {
            // ====== hero-bg 渐变区 ======
            Column() {
              // 赛季条
              Row({ space: 10 }) {
                Text(`S${this.seasonInfo.seasonId} 赛季`)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(ColorTheme.TEXT)
                  .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                  .borderRadius(8)
                  .linearGradient({ angle: 135, colors: [['#ffeaa7', 0], [ColorTheme.WARNING, 1]] })

                Text('新赛季已开启')
                  .fontSize(13)
                  .fontColor('rgba(255,255,255,0.9)')
                  .layoutWeight(1)

                Text(`⏳ 还剩 ${this.seasonInfo.daysRemaining} 天`)
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('rgba(255,255,255,0.85)')
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 10, bottom: 10 })
              .borderRadius(14)
              .backgroundColor('rgba(255,255,255,0.16)')
              .margin({ bottom: 16 })

              // 主卡片
              Row({ space: 18 }) {
                Text(getStageById(this.progress.currentStage).icon)
                  .fontSize(28)
                  .width(58).height(58)
                  .textAlign(TextAlign.Center)
                  .borderRadius(29)
                  .linearGradient({ angle: 135, colors: getStageById(this.progress.currentStage).gradientColors })

                Column() {
                  Text(`${getStageById(this.progress.currentStage).name}段位`)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(ColorTheme.TEXT)
                    .margin({ bottom: 2 })

                  Text(`第 ${this.progress.stageCorrectCount + 1}/${getStageById(this.progress.currentStage).count} 题`)
                    .fontSize(13)
                    .fontColor(ColorTheme.TEXT_LIGHT)
                    .margin({ bottom: 6 })

                  Progress({ value: this.progress.stageCorrectCount, total: getStageById(this.progress.currentStage).count })
                    .style({ strokeWidth: 8 })
                    .color(ColorTheme.PRIMARY)
                    .backgroundColor('#f0eef7')
                    .width('100%')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Row({ space: 4 }) {
                  Text('💊')
                    .fontSize(13)
                    .fontColor('#e8336e')
                  Text(`${this.progress.reviveCards}`)
                    .fontSize(13)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#e8336e')
                }
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .borderRadius(10)
                .linearGradient({ angle: 135, colors: [['#fff0f4', 0], ['#ffd6e0', 1]] })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
              .padding({ left: 20, right: 20, top: 16, bottom: 16 })
              .borderRadius(20)
              .backgroundColor('#ffffff')
              .shadow({ radius: 30, color: 'rgba(124,92,240,0.1)', offsetX: 0, offsetY: 8 })
              .margin({ bottom: 16 })

              // 统计条
              Row({ space: 10 }) {
                Column({ space: 4 }) {
                  Text('✅').fontSize(20)
                  Text(`${this.progress.totalCorrect}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorTheme.TEXT)
                  Text('累计答对').fontSize(10).fontColor(ColorTheme.TEXT_MUTED)
                }
                .layoutWeight(1)
                .padding({ top: 14, bottom: 14 })
                .borderRadius(16)
                .backgroundColor('#ffffff')
                .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })

                Column({ space: 4 }) {
                  Text('🔥').fontSize(20)
                  Text(`${this.progress.bestCombo}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorTheme.TEXT)
                  Text('最高连击').fontSize(10).fontColor(ColorTheme.TEXT_MUTED)
                }
                .layoutWeight(1)
                .padding({ top: 14, bottom: 14 })
                .borderRadius(16)
                .backgroundColor('#ffffff')
                .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })

                Column({ space: 4 }) {
                  Text('🏆').fontSize(20)
                  Text(`${this.progress.clearedStages.length}/6`).fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorTheme.TEXT)
                  Text('已通关').fontSize(10).fontColor(ColorTheme.TEXT_MUTED)
                }
                .layoutWeight(1)
                .padding({ top: 14, bottom: 14 })
                .borderRadius(16)
                .backgroundColor('#ffffff')
                .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })
              }
              .margin({ bottom: 28 })
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: this.statusBarHeight + 20, bottom: 28 })
            .borderRadius({ bottomLeft: 28, bottomRight: 28 })
            .linearGradient({
              angle: 180,
              colors: [[ColorTheme.PRIMARY, 0], [ColorTheme.PRIMARY_LIGHT, 0.35], [ColorTheme.ACCENT, 0.6], ['#f5d5e8', 0.78], ['#f0eef9', 0.9], [ColorTheme.BG, 1]]
            })

            // ====== 段位地图列表 ======
            Column({ space: 10 }) {
              Text('🗺️ 题目地图')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor(ColorTheme.TEXT)
                .margin({ bottom: 4 })

              Text('通关每个阶段，冲击王者段位')
                .fontSize(13)
                .fontColor(ColorTheme.TEXT_MUTED)
                .margin({ bottom: 20 })

              ForEach(STAGES, (stage: StageConfig) => {
                this.StageItem(stage)
              }, (stage: StageConfig) => stage.id)
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 24, bottom: 40 })
          }
        }
        .onScroll((xOffset: number, yOffset: number) => {
          const p = Math.max(0, Math.min(1, yOffset / HERO_HEIGHT));
          const shouldBeLight = p > 0.5;
          if (shouldBeLight !== this.isHeaderLight) {
            this.isHeaderLight = shouldBeLight;
            WindowUtil.setStatusBarColor(getContext(this) as common.UIAbilityContext,
              shouldBeLight ? ColorTheme.TEXT : '#ffffff');
          }
        })
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .width('100%')
      }
      .width('100%')
      .height('100%')

      SeasonStartDialog({
        show: this.showSeasonDialog,
        seasonInfo: this.seasonInfo,
        onClose: () => { this.showSeasonDialog = false; },
        onStart: () => { this.showSeasonDialog = false; }
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ColorTheme.BG)
  }

  @Builder
  StatMini(icon: string, value: string, label: string) {
    Column({ space: 4 }) {
      Text(icon).fontSize(20)
      Text(value).fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorTheme.TEXT)
      Text(label).fontSize(10).fontColor(ColorTheme.TEXT_MUTED)
    }
    .layoutWeight(1)
    .padding({ top: 14, bottom: 14 })
    .borderRadius(16)
    .backgroundColor('#ffffff')
    .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })
  }

  @Builder
  StageItem(stage: StageConfig) {
    Row({ space: 16 }) {
      Text(stage.icon)
        .fontSize(24)
        .width(52).height(52)
        .textAlign(TextAlign.Center)
        .borderRadius(26)
        .borderWidth(3)
        .borderColor('#ffffff')
        .linearGradient(this.getStageStatus(stage) === 'locked'
          ? { angle: 0, colors: [[ColorTheme.BORDER, 0], [ColorTheme.BORDER, 1]] }
          : { angle: 135, colors: stage.gradientColors })

      Column({ space: 2 }) {
        Row({ space: 8 }) {
          Text(stage.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.getStageStatus(stage) === 'locked' ? ColorTheme.TEXT_MUTED : ColorTheme.TEXT)

          if (this.getStageStatus(stage) === 'current') {
            Text('当前')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .borderRadius(6)
              .linearGradient({ angle: 135, colors: [[ColorTheme.PRIMARY, 0], [ColorTheme.PRIMARY_LIGHT, 1]] })
          }

          if (this.getStageStatus(stage) === 'cleared') {
            Text('✓')
              .fontSize(12)
              .fontColor('#ffffff')
              .width(20).height(20)
              .textAlign(TextAlign.Center)
              .borderRadius(10)
              .backgroundColor(ColorTheme.SUCCESS)
          }
        }

        Text(`第 ${stage.start} - ${stage.end} 题`)
          .fontSize(13)
          .fontColor(ColorTheme.TEXT_LIGHT)

        Text(this.getStatusText(stage))
          .fontSize(12)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getStatusColor(stage))
          .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (this.getStageStatus(stage) === 'current') {
        Text('›')
          .fontSize(18)
          .fontColor(ColorTheme.TEXT_MUTED)
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .borderRadius(20)
    .backgroundColor('#ffffff')
    .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })
    .onClick(() => this.onStageClick(stage))
  }
}

export default HomeTab;
