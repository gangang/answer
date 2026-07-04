/**
 * 首页 - 段位地图
 */
import { STAGES, getStageById, StageConfig } from '../model/Stage';
import { UserProgress, UserProfile } from '../model/UserProgress';
import { SeasonInfo } from '../model/SeasonInfo';
import { SettingsDialog } from '../components/SettingsDialog';
import { EditProfileDialog } from '../components/EditProfileDialog';
import { AboutDialog } from '../components/AboutDialog';
import { SeasonStartDialog } from '../components/SeasonStartDialog';
import { router } from '@kit.ArkUI';

@Entry
@Component
struct HomePage {
  @State progress: UserProgress = (AppStorage.get('progress') as UserProgress) ?? createDefaultProgress();
  @State profile: UserProfile = (AppStorage.get('profile') as UserProfile) ?? createDefaultProfile();
  @State seasonInfo: SeasonInfo = (AppStorage.get('seasonInfo') as SeasonInfo) ?? createDefaultSeasonInfo();
  @State showSettings: boolean = false;
  @State showEdit: boolean = false;
  @State showAbout: boolean = false;
  @State showSeasonDialog: boolean = false;

  aboutToAppear(): void {
    const p = AppStorage.get('progress') as UserProgress;
    const pr = AppStorage.get('profile') as UserProfile;
    const si = AppStorage.get('seasonInfo') as SeasonInfo;
    if (p) this.progress = p;
    if (pr) this.profile = pr;
    if (si) {
      this.seasonInfo = si;
      this.showSeasonDialog = si.isNewSeason;
    }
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
    if (status === 'cleared') return '#00d9a3';
    if (status === 'current') return '#7c5cf0';
    return '#b8b3d0';
  }

  build() {
    Stack() {
      Scroll() {
        Column() {
          // ====== 吸顶标题栏 ======
          Row() {
            Row({ space: 10 }) {
              Text(this.profile.avatar)
                .fontSize(22)
                .width(42).height(42)
                .textAlign(TextAlign.Center)
                .borderRadius(21)
                .borderWidth(2.5)
                .borderColor('rgba(255,255,255,0.5)')
                .backgroundColor('rgba(255,255,255,0.15)')
              Column() {
                Text(this.profile.name)
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#ffffff')
                Text('点击修改 ›')
                  .fontSize(11)
                  .fontColor('rgba(255,255,255,0.65)')
              }
              .alignItems(HorizontalAlign.Start)
            }
            .onClick(() => { this.showEdit = true; })

            Text('⚙')
              .fontSize(20)
              .fontColor('#ffffff')
              .width(40).height(40)
              .textAlign(TextAlign.Center)
              .borderRadius(20)
              .backgroundColor('rgba(255,255,255,0.18)')
              .onClick(() => { this.showSettings = true; })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 14, bottom: 14 })
          .backgroundColor('#7c5cf0')
          .shadow({ radius: 8, color: 'rgba(108,78,224,0.15)', offsetX: 0, offsetY: 2 })

          // ====== hero-bg 渐变区 ======
          Column() {
            // 赛季条
            Row({ space: 10 }) {
              Text(`S${this.seasonInfo.seasonId} 赛季`)
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2d2654')
                .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                .borderRadius(8)
                .linearGradient({ angle: 135, colors: [['#ffeaa7', 0], ['#ffc857', 1]] })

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
                .fontSize(34)
                .width(68).height(68)
                .textAlign(TextAlign.Center)
                .borderRadius(34)
                .linearGradient({ angle: 135, colors: getStageById(this.progress.currentStage).gradientColors })

              Column() {
                Text(`${getStageById(this.progress.currentStage).name}段位`)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2d2654')
                  .margin({ bottom: 4 })

                Text(`第 ${this.progress.stageCorrectCount + 1}/${getStageById(this.progress.currentStage).count} 题`)
                  .fontSize(13)
                  .fontColor('#6b6585')
                  .margin({ bottom: 8 })

                Progress({ value: this.progress.stageCorrectCount, total: getStageById(this.progress.currentStage).count })
                  .style({ strokeWidth: 10 })
                  .color('#7c5cf0')
                  .backgroundColor('#f0eef7')
                  .borderRadius(5)
                  .layoutWeight(1)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Row({ space: 4 }) {
                Text('💊')
                  .fontSize(13)
                Text(`${this.progress.reviveCards}`)
                  .fontSize(13)
                  .fontWeight(FontWeight.Bold)
              }
              .fontColor('#e8336e')
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .borderRadius(10)
              .linearGradient({ angle: 135, colors: [['#fff0f4', 0], ['#ffd6e0', 1]] })
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 22, bottom: 22 })
            .borderRadius(20)
            .backgroundColor('#ffffff')
            .shadow({ radius: 30, color: 'rgba(124,92,240,0.1)', offsetX: 0, offsetY: 8 })
            .margin({ bottom: 16 })

            // 统计条
            Row({ space: 10 }) {
              this.StatMini('✅', `${this.progress.totalCorrect}`, '累计答对')
              this.StatMini('🔥', `${this.progress.bestCombo}`, '最高连击')
              this.StatMini('🏆', `${this.progress.clearedStages.length}/6`, '已通关')
            }
            .margin({ bottom: 4 })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 20, bottom: 28 })
          .linearGradient({
            angle: 180,
            colors: [['#7c5cf0', 0], ['#a78bfa', 0.35], ['#ff6b9d', 0.6], ['#f5d5e8', 0.78], ['#f0eef9', 0.9], ['#f5f3ff', 1]]
          })

          // ====== 段位地图列表 ======
          Column({ space: 10 }) {
            Text('🗺️ 闯关地图')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#2d2654')
              .margin({ bottom: 4 })

            Text('通关每个阶段，冲击王者段位')
              .fontSize(13)
              .fontColor('#b8b3d0')
              .margin({ bottom: 20 })

            ForEach(STAGES, (stage: StageConfig) => {
              this.StageItem(stage)
            }, (stage: StageConfig) => stage.id)
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 24, bottom: 40 })
        }
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .height('100%')

      SettingsDialog({
        show: this.showSettings,
        onClose: () => { this.showSettings = false; },
        onAbout: () => { this.showSettings = false; setTimeout(() => { this.showAbout = true; }, 200); }
      })
      EditProfileDialog({
        show: this.showEdit,
        currentName: this.profile.name,
        currentAvatar: this.profile.avatar,
        onClose: () => { this.showEdit = false; },
        onSave: (name: string, avatar: string) => {
          this.profile = { name, avatar };
          AppStorage.setOrCreate('profile', this.profile);
          this.showEdit = false;
        }
      })
      AboutDialog({ show: this.showAbout, onClose: () => { this.showAbout = false; } })
      SeasonStartDialog({
        show: this.showSeasonDialog,
        seasonInfo: this.seasonInfo,
        onClose: () => { this.showSeasonDialog = false; },
        onStart: () => { this.showSeasonDialog = false; }
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f3ff')
  }

  @Builder
  StatMini(icon: string, value: string, label: string) {
    Column({ space: 4 }) {
      Text(icon).fontSize(20)
      Text(value).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#2d2654')
      Text(label).fontSize(10).fontColor('#b8b3d0')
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
      Stack() {
        Text(stage.icon)
          .fontSize(24)
          .width(52).height(52)
          .textAlign(TextAlign.Center)
          .borderRadius(26)
          .borderWidth(3)
          .borderColor('#ffffff')
          .linearGradient(this.getStageStatus(stage) === 'locked'
            ? { angle: 0, colors: [['#eceaf5', 0], ['#eceaf5', 1]] }
            : { angle: 135, colors: stage.gradientColors })
      }
      .width(52).height(52)

      Column({ space: 2 }) {
        Row({ space: 8 }) {
          Text(stage.name)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.getStageStatus(stage) === 'locked' ? '#b8b3d0' : '#2d2654')

          if (this.getStageStatus(stage) === 'current') {
            Text('当前')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .borderRadius(6)
              .linearGradient({ angle: 135, colors: [['#7c5cf0', 0], ['#a78bfa', 1]] })
          }

          if (this.getStageStatus(stage) === 'cleared') {
            Text('✓')
              .fontSize(12)
              .fontColor('#ffffff')
              .width(20).height(20)
              .textAlign(TextAlign.Center)
              .borderRadius(10)
              .backgroundColor('#00d9a3')
          }
        }

        Text(`第 ${stage.start} - ${stage.end} 题`)
          .fontSize(13)
          .fontColor('#6b6585')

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
          .fontColor('#b8b3d0')
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .borderRadius(20)
    .backgroundColor('#ffffff')
    .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })
    .borderWidth(this.getStageStatus(stage) === 'current' ? 0 : 0)
    .borderColor('#7c5cf0')
    .onClick(() => this.onStageClick(stage))
  }
}

import { createDefaultProgress, createDefaultProfile } from '../model/UserProgress';
import { createDefaultSeasonInfo } from '../model/SeasonInfo';

export default HomePage;
