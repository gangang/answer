/**
 * 首页 - 段位地图
 */
import { STAGES, getStageById, StageConfig } from '../model/Stage';
import { UserProgress, UserProfile, createDefaultProgress, createDefaultProfile } from '../model/UserProgress';
import { SeasonInfo, createDefaultSeasonInfo } from '../model/SeasonInfo';
import { SettingsDialog } from '../components/SettingsDialog';
import { EditProfileDialog } from '../components/EditProfileDialog';
import { AboutDialog } from '../components/AboutDialog';
import { SeasonStartDialog } from '../components/SeasonStartDialog';
import { ColorUtil } from '../utils/ColorUtil';
import { WindowUtil } from '../utils/WindowUtil';
import { ProgressStore } from '../data/ProgressStore';
import { router } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

/** hero-bg 大致高度，用于滚动渐变插值阈值 */
const HERO_HEIGHT = 320;

@Entry
@Component
struct HomePage {
  @State progress: UserProgress = (AppStorage.get("progress") as UserProgress) ?? createDefaultProgress();
  @State profile: UserProfile = (AppStorage.get("profile") as UserProfile) ?? createDefaultProfile();
  @State seasonInfo: SeasonInfo = (AppStorage.get('seasonInfo') as SeasonInfo) ?? createDefaultSeasonInfo();
  @State statusBarHeight: number = (AppStorage.get('statusBarHeight') as number) ?? 0;
  @State headerProgress: number = 0;
  @State isHeaderLight: boolean = false;
  @State showSettings: boolean = false;
  @State showEdit: boolean = false;
  @State showAbout: boolean = false;
  @State showSeasonDialog: boolean = false;

  aboutToAppear(): void {
    const p = AppStorage.get('progress') as UserProgress;
    if (p) this.progress = p;
    const pr = AppStorage.get('profile') as UserProfile;
    if (pr) this.profile = pr;
    const si = AppStorage.get('seasonInfo') as SeasonInfo;
    if (si) {
      this.seasonInfo = si;
      this.showSeasonDialog = si.isNewSeason;
    }
  }

  onPageShow(): void {
    const dbgP = AppStorage.get('progress') as UserProgress;
    console.info('[HomePage] onPageShow, AppStorage totalCorrect=' + (dbgP?.totalCorrect ?? -1));
    // 返回首页时强制刷新引用：UserProgress 是 interface（非 @Observed），
    // @State 顶层赋值必定触发重绘，确保返回首页时刷新
    const p = AppStorage.get('progress') as UserProgress;
    if (p) {
      this.progress = JSON.parse(JSON.stringify(p)) as UserProgress;
    }
    const pr = AppStorage.get('profile') as UserProfile;
    if (pr) {
      this.profile = JSON.parse(JSON.stringify(pr)) as UserProfile;
    }
    WindowUtil.setStatusBarColor(getContext(this) as common.UIAbilityContext,
      this.headerProgress > 0.5 ? '#2d2654' : '#ffffff');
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
      Column() {
        // ====== 顶部固定栏（背景/文字随滚动渐变）======
        Row() {
          Row({ space: 10 }) {
            Text(this.profile.avatar)
              .fontSize(22)
              .width(42).height(42)
              .textAlign(TextAlign.Center)
              .borderRadius(21)
              .borderWidth(2.5)
              .borderColor(ColorUtil.lerpColor('#d4c5fa', '#d9d4f0', this.headerProgress))
              .backgroundColor(ColorUtil.lerpColor('#9f86ee', '#f0eef7', this.headerProgress))
            Column() {
              Text(this.profile.name)
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(ColorUtil.lerpColor('#ffffff', '#2d2654', this.headerProgress))
              Text('点击修改 ›')
                .fontSize(11)
                .fontColor(ColorUtil.lerpColor('#d4c5fa', '#b8b3d0', this.headerProgress))
            }
            .alignItems(HorizontalAlign.Start)
          }
          .onClick(() => { this.showEdit = true; })

          Text('⚙')
            .fontSize(20)
            .fontColor(ColorUtil.lerpColor('#ffffff', '#7c5cf0', this.headerProgress))
            .width(40).height(40)
            .textAlign(TextAlign.Center)
            .borderRadius(20)
            .backgroundColor(ColorUtil.lerpColor('#9f86ee', '#f0eef7', this.headerProgress))
            .onClick(() => { this.showSettings = true; })
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP])
        .padding({ left: 20, right: 20, top: this.statusBarHeight + 14, bottom: 14 })
        .backgroundColor(ColorUtil.lerpColor('#7c5cf0', '#f5f3ff', this.headerProgress))
        .shadow(this.headerProgress > 0.5
          ? { radius: 8, color: 'rgba(108,78,224,0.15)', offsetX: 0, offsetY: 2 }
          : { radius: 0, color: 'rgba(0,0,0,0)', offsetX: 0, offsetY: 0 })

        // ====== 滚动区 ======
        Scroll() {
          Column() {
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
                  .fontSize(28)
                  .width(58).height(58)
                  .textAlign(TextAlign.Center)
                  .borderRadius(29)
                  .linearGradient({ angle: 135, colors: getStageById(this.progress.currentStage).gradientColors })

                Column() {
                  Text(`${getStageById(this.progress.currentStage).name}段位`)
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#2d2654')
                    .margin({ bottom: 2 })

                  Text(`第 ${this.progress.stageCorrectCount + 1}/${getStageById(this.progress.currentStage).count} 题`)
                    .fontSize(13)
                    .fontColor('#6b6585')
                    .margin({ bottom: 6 })

                  Progress({ value: this.progress.stageCorrectCount, total: getStageById(this.progress.currentStage).count })
                    .style({ strokeWidth: 8 })
                    .color('#7c5cf0')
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
                  Text(`${this.progress.totalCorrect}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#2d2654')
                  Text('累计答对').fontSize(10).fontColor('#b8b3d0')
                }
                .layoutWeight(1)
                .padding({ top: 14, bottom: 14 })
                .borderRadius(16)
                .backgroundColor('#ffffff')
                .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })

                Column({ space: 4 }) {
                  Text('🔥').fontSize(20)
                  Text(`${this.progress.bestCombo}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#2d2654')
                  Text('最高连击').fontSize(10).fontColor('#b8b3d0')
                }
                .layoutWeight(1)
                .padding({ top: 14, bottom: 14 })
                .borderRadius(16)
                .backgroundColor('#ffffff')
                .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })

                Column({ space: 4 }) {
                  Text('🏆').fontSize(20)
                  Text(`${this.progress.clearedStages.length}/6`).fontSize(18).fontWeight(FontWeight.Bold).fontColor('#2d2654')
                  Text('已通关').fontSize(10).fontColor('#b8b3d0')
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
            .padding({ left: 20, right: 20, top: 20, bottom: 28 })
            .borderRadius({ bottomLeft: 28, bottomRight: 28 })
            .linearGradient({
              angle: 180,
              colors: [['#7c5cf0', 0], ['#a78bfa', 0.35], ['#ff6b9d', 0.6], ['#f5d5e8', 0.78], ['#f0eef9', 0.9], ['#f5f3ff', 1]]
            })

            // ====== 段位地图列表 ======
            Column({ space: 10 }) {
              Text('🗺️ 题目地图')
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
        .onScroll((xOffset: number, yOffset: number) => {
          const p = Math.max(0, Math.min(1, yOffset / HERO_HEIGHT));
          this.headerProgress = p;
          const shouldBeLight = p > 0.5;
          if (shouldBeLight !== this.isHeaderLight) {
            this.isHeaderLight = shouldBeLight;
            WindowUtil.setStatusBarColor(getContext(this) as common.UIAbilityContext,
              shouldBeLight ? '#2d2654' : '#ffffff');
          }
        })
        .scrollBar(BarState.Off)
        .layoutWeight(1)
        .width('100%')
      }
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
          ProgressStore.getInstance().saveProfile(this.profile);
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
    .onClick(() => this.onStageClick(stage))
  }
}

export default HomePage;
