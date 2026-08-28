/**
 * 赛季学习报告 - 段位成绩汇总 + 按日期范围聚合的答题明细统计
 */
import { router, AppStorageV2 } from '@kit.ArkUI';
import { ColorTheme } from '../utils/ColorTheme';
import { UserProgress } from '../model/UserProgress';
import { SeasonHistory } from '../model/SeasonInfo';
import { SeasonReport, CategoryStat } from '../model/AnswerRecord';
import { StageId, getCategoryName, getCategoryIcon } from '../utils/Constants';
import { getStageById } from '../model/Stage';
import { ProgressStore } from '../data/ProgressStore';
import { ProgressManager } from '../data/ProgressManager';
import { SeasonManager } from '../data/SeasonManager';

/** 路由参数 */
interface ReportParams {
  seasonId?: number;
  isCurrent?: boolean;
}

@Entry
@ComponentV2
struct SeasonReportPage {
  @Local statusBarHeight: number = AppStorage.get<number>('statusBarHeight') ?? 0;
  @Local navBarHeight: number = AppStorage.get<number>('navBarHeight') ?? 0;
  @Local progress: UserProgress = AppStorageV2.connect(UserProgress, 'progress', () => new UserProgress())!;
  @Local seasonId: number = 1;
  @Local isCurrent: boolean = false;
  @Local finalStage: StageId = 'bronze';
  @Local totalCorrect: number = 0;
  @Local bestCombo: number = 0;
  @Local completed: boolean = false;
  @Local dateRange: string = '';
  @Local report: SeasonReport | null = null;
  @Local loading: boolean = true;

  async aboutToAppear(): Promise<void> {
    const params = router.getParams() as ReportParams;
    const seasonId = params?.seasonId ?? 1;
    const isCurrent = params?.isCurrent ?? false;
    this.seasonId = seasonId;
    this.isCurrent = isCurrent;

    const range = SeasonManager.getSeasonDateRange(seasonId);
    const endDate = isCurrent ? SeasonManager.getToday() : range.end;
    this.dateRange = `${range.start} ~ ${endDate}`;

    if (isCurrent) {
      // 当前赛季:从进行中的进度构造
      this.finalStage = this.progress.currentStage;
      this.totalCorrect = this.progress.totalCorrect - this.progress.seasonStartCorrect;
      this.bestCombo = this.progress.bestCombo;
      this.completed = this.progress.clearedStages.includes('king');
    } else {
      // 历史赛季:从赛季历史记录读取
      const histories = await ProgressStore.getInstance().loadSeasonHistories();
      const found: SeasonHistory | undefined = histories.find((h: SeasonHistory) => h.seasonId === seasonId);
      this.finalStage = found ? found.finalStage : 'bronze';
      this.totalCorrect = found ? found.totalCorrect : 0;
      this.bestCombo = found ? found.bestCombo : 0;
      this.completed = found ? found.completed : false;
    }

    this.report = await ProgressManager.getInstance().getSeasonStats(range.start, endDate);
    this.loading = false;
  }

  private goBack(): void {
    try { router.back(); } catch (e) { console.error(`router back failed: ${JSON.stringify(e)}`); }
  }

  private getAccuracy(): number {
    if (!this.report || this.report.total === 0) {
      return 0;
    }
    return Math.round((this.report.correct / this.report.total) * 100);
  }

  @Builder
  SummaryCell(icon: string, value: string, label: string) {
    Column({ space: 4 }) {
      Text(icon).fontSize(20)
      Text(value).fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorTheme.TEXT)
      Text(label).fontSize(10).fontColor(ColorTheme.TEXT_MUTED)
    }
    .layoutWeight(1)
    .padding({ top: 14, bottom: 14 })
    .borderRadius(16)
    .backgroundColor(ColorTheme.BG_LIGHT)
  }

  @Builder
  CategoryRow(stat: CategoryStat) {
    Column({ space: 6 }) {
      Row() {
        Text(`${getCategoryIcon(stat.category)} ${getCategoryName(stat.category)}`)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(ColorTheme.TEXT)

        Blank()
          .layoutWeight(1)

        Text(`${stat.correct}/${stat.total}`)
          .fontSize(12)
          .fontColor(ColorTheme.TEXT_MUTED)

        Text(`${Math.round((stat.correct / stat.total) * 100)}%`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(stat.correct / stat.total >= 0.8 ? ColorTheme.SUCCESS : (stat.correct / stat.total >= 0.5 ? ColorTheme.WARNING : ColorTheme.DANGER))
          .margin({ left: 8 })
      }
      .width('100%')

      Progress({ value: stat.correct, total: stat.total })
        .style({ strokeWidth: 8 })
        .color(stat.correct / stat.total >= 0.8 ? ColorTheme.SUCCESS : (stat.correct / stat.total >= 0.5 ? ColorTheme.WARNING : ColorTheme.DANGER))
        .backgroundColor(ColorTheme.BORDER)
        .width('100%')
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 14, bottom: 14 })
    .borderRadius(16)
    .backgroundColor(ColorTheme.CARD)
    .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })
  }

  build() {
    Column() {
      // ====== 顶部栏 ======
      Row() {
        Text('‹')
          .fontSize(20)
          .fontColor(ColorTheme.PRIMARY)
          .width(36).height(36)
          .textAlign(TextAlign.Center)
          .borderRadius(18)
          .backgroundColor(ColorTheme.BG_LIGHT)
          .onClick(() => this.goBack())

        Blank()
          .layoutWeight(1)

        Text(`📊 S${this.seasonId} 赛季报告`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorTheme.PRIMARY)
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(ColorTheme.BG_LIGHT)

        Blank()
          .layoutWeight(1)

        Text(' ')
          .width(36)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: this.statusBarHeight + 14, bottom: 12 })
      .backgroundColor(ColorTheme.CARD)

      // ====== 内容区 ======
      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color(ColorTheme.PRIMARY)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 14 }) {
            // ====== 段位成绩卡 ======
            Column() {
              Text(getStageById(this.finalStage).icon)
                .fontSize(48)
                .width(84)
                .height(84)
                .textAlign(TextAlign.Center)
                .borderRadius(42)
                .linearGradient({ angle: 135, colors: getStageById(this.finalStage).gradientColors })
                .margin({ bottom: 8 })

              Text(`${getStageById(this.finalStage).name}段位`)
                .fontSize(20)
                .fontWeight(FontWeight.Bold)
                .fontColor(ColorTheme.TEXT)

              Text(this.dateRange)
                .fontSize(12)
                .fontColor(ColorTheme.TEXT_MUTED)
                .margin({ top: 2 })

              Text(this.isCurrent ? '赛季进行中' : (this.completed ? '👑 已通关王者' : '赛季已结束'))
                .fontSize(12)
                .fontColor(this.isCurrent ? ColorTheme.PRIMARY : (this.completed ? ColorTheme.WARNING : ColorTheme.TEXT_MUTED))
                .margin({ top: 6 })
            }
            .width('100%')
            .padding({ top: 24, bottom: 24 })
            .borderRadius(20)
            .backgroundColor(ColorTheme.CARD)
            .shadow({ radius: 20, color: 'rgba(124,92,240,0.08)', offsetX: 0, offsetY: 4 })

            // ====== 汇总 ======
            Row({ space: 10 }) {
              this.SummaryCell('✅', `${this.totalCorrect}`, '答对题数')
              this.SummaryCell('🔥', `${this.bestCombo}`, '最高连击')
              this.SummaryCell('🎯', this.report && this.report.total > 0 ? `${this.getAccuracy()}%` : '-', '正确率')
            }
            .width('100%')

            // ====== 分类统计 ======
            if (this.report && this.report.categoryStats.length > 0) {
              Column({ space: 10 }) {
                Text('📚 分类正确率')
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(ColorTheme.TEXT)

                ForEach(this.report.categoryStats, (stat: CategoryStat) => {
                  this.CategoryRow(stat)
                }, (stat: CategoryStat) => `${stat.category}_${stat.total}`)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
            } else {
              Column({ space: 8 }) {
                Text('📚 分类统计')
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(ColorTheme.TEXT)
                Text('该赛季暂无答题明细记录\n(明细自专项练习版本上线后开始积累)')
                  .fontSize(12)
                  .fontColor(ColorTheme.TEXT_MUTED)
                  .textAlign(TextAlign.Center)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding(18)
              .borderRadius(16)
              .backgroundColor(ColorTheme.BG_LIGHT)
            }
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 40 })
        }
        .scrollBar(BarState.Off)
        .align(Alignment.TopStart)
        .layoutWeight(1)
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ColorTheme.BG)
  }
}

export default SeasonReportPage;
