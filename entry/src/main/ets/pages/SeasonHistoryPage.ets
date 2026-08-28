/**
 * 历史赛季 - 赛季成绩列表(当前赛季 + 已结束赛季),点击进入学习报告
 */
import { router, AppStorageV2 } from '@kit.ArkUI';
import { ColorTheme } from '../utils/ColorTheme';
import { UserProgress } from '../model/UserProgress';
import { SeasonHistory } from '../model/SeasonInfo';
import { StageId } from '../utils/Constants';
import { getStageById } from '../model/Stage';
import { ProgressStore } from '../data/ProgressStore';
import { SeasonManager } from '../data/SeasonManager';

/** 列表条目(当前赛季动态构造 + 历史记录) */
interface HistoryEntry {
  seasonId: number;
  isCurrent: boolean;
  finalStage: StageId;
  totalCorrect: number;
  bestCombo: number;
  completed: boolean;
  startDate: string;
  endDate: string;
}

@Entry
@ComponentV2
struct SeasonHistoryPage {
  @Local statusBarHeight: number = AppStorage.get<number>('statusBarHeight') ?? 0;
  @Local navBarHeight: number = AppStorage.get<number>('navBarHeight') ?? 0;
  @Local entries: HistoryEntry[] = [];
  @Local loading: boolean = true;
  @Local progress: UserProgress = AppStorageV2.connect(UserProgress, 'progress', () => new UserProgress())!;

  async aboutToAppear(): Promise<void> {
    const store = ProgressStore.getInstance();
    const histories = await store.loadSeasonHistories();
    const list: HistoryEntry[] = [];

    // 当前赛季(进行中)
    const currentId = SeasonManager.getCurrentSeasonId();
    const curRange = SeasonManager.getSeasonDateRange(currentId);
    const current: HistoryEntry = {
      seasonId: currentId,
      isCurrent: true,
      finalStage: this.progress.currentStage,
      totalCorrect: this.progress.totalCorrect - this.progress.seasonStartCorrect,
      bestCombo: this.progress.bestCombo,
      completed: this.progress.clearedStages.includes('king'),
      startDate: curRange.start,
      endDate: SeasonManager.getToday()
    };
    list.push(current);

    // 历史赛季倒序
    const sorted: SeasonHistory[] = histories.slice().sort((a: SeasonHistory, b: SeasonHistory) => b.seasonId - a.seasonId);
    for (const h of sorted) {
      if (h.seasonId === currentId) {
        continue;
      }
      const r = SeasonManager.getSeasonDateRange(h.seasonId);
      const entry: HistoryEntry = {
        seasonId: h.seasonId,
        isCurrent: false,
        finalStage: h.finalStage,
        totalCorrect: h.totalCorrect,
        bestCombo: h.bestCombo,
        completed: h.completed,
        startDate: r.start,
        endDate: r.end
      };
      list.push(entry);
    }
    this.entries = list;
    this.loading = false;
  }

  private goBack(): void {
    try { router.back(); } catch (e) { console.error(`router back failed: ${JSON.stringify(e)}`); }
  }

  private openReport(entry: HistoryEntry): void {
    try {
      router.pushUrl({
        url: 'pages/SeasonReportPage',
        params: { seasonId: entry.seasonId, isCurrent: entry.isCurrent }
      });
    } catch (e) {
      console.error(`router pushUrl failed: ${JSON.stringify(e)}`);
    }
  }

  @Builder
  SeasonCard(entry: HistoryEntry) {
    Row({ space: 16 }) {
      Text(getStageById(entry.finalStage).icon)
        .fontSize(26)
        .width(54)
        .height(54)
        .textAlign(TextAlign.Center)
        .borderRadius(27)
        .linearGradient({ angle: 135, colors: getStageById(entry.finalStage).gradientColors })

      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(`S${entry.seasonId} 赛季`)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(ColorTheme.TEXT)
          if (entry.isCurrent) {
            Text('进行中')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .borderRadius(6)
              .linearGradient({ angle: 135, colors: [[ColorTheme.PRIMARY, 0], [ColorTheme.PRIMARY_LIGHT, 1]] })
          }
          if (entry.completed) {
            Text('👑')
              .fontSize(12)
          }
        }

        Text(`${entry.startDate} ~ ${entry.endDate}`)
          .fontSize(12)
          .fontColor(ColorTheme.TEXT_MUTED)

        Text(`${getStageById(entry.finalStage).name}段位 · ✅ ${entry.totalCorrect} 题 · 🔥 ${entry.bestCombo} 连击`)
          .fontSize(12)
          .fontColor(ColorTheme.TEXT_LIGHT)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('›')
        .fontSize(18)
        .fontColor(ColorTheme.TEXT_MUTED)
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .borderRadius(20)
    .backgroundColor(ColorTheme.CARD)
    .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })
    .onClick(() => this.openReport(entry))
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

        Text('🏆 历史赛季')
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
      } else if (this.entries.length === 0) {
        Column({ space: 12 }) {
          Text('📭').fontSize(48)
          Text('暂无赛季记录')
            .fontSize(15)
            .fontColor(ColorTheme.TEXT_MUTED)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 12 }) {
            Text('点击赛季卡片查看学习报告')
              .fontSize(12)
              .fontColor(ColorTheme.TEXT_MUTED)
            ForEach(this.entries, (entry: HistoryEntry) => {
              this.SeasonCard(entry)
            }, (entry: HistoryEntry) => `${entry.seasonId}_${entry.isCurrent}`)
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

export default SeasonHistoryPage;
