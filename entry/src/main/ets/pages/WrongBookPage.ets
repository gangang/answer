/**
 * 错题本 - 错题列表 / 已掌握 / 重练
 */
import { router, promptAction } from '@kit.ArkUI';
import { ColorTheme } from '../utils/ColorTheme';
import { WrongItem } from '../model/AnswerRecord';
import { Question } from '../model/Question';
import { QuestionRepository } from '../data/QuestionRepository';
import { ProgressManager } from '../data/ProgressManager';
import { getCategoryName, getCategoryIcon } from '../utils/Constants';

@Entry
@ComponentV2
struct WrongBookPage {
  @Local statusBarHeight: number = AppStorage.get<number>('statusBarHeight') ?? 0;
  @Local navBarHeight: number = AppStorage.get<number>('navBarHeight') ?? 0;
  @Local items: WrongItem[] = [];
  @Local loading: boolean = true;
  private questionMap: Map<string, Question> = new Map<string, Question>();
  private questionRepo: QuestionRepository = QuestionRepository.getInstance();

  async aboutToAppear(): Promise<void> {
    await this.questionRepo.loadAllSeasons();
    const items = await ProgressManager.getInstance().getWrongBook();
    const ids: string[] = [];
    for (const item of items) {
      ids.push(item.questionId);
    }
    const questions = this.questionRepo.getQuestionsByIds(ids);
    this.questionMap = new Map<string, Question>();
    for (const q of questions) {
      this.questionMap.set(q.id, q);
    }
    // 全赛季题库匹配，历史赛季错题也可重练；仅过滤极端情况下找不到的记录
    this.items = items.filter((it: WrongItem) => this.questionMap.has(it.questionId));
    this.loading = false;
  }

  private async markMastered(id: string): Promise<void> {
    await ProgressManager.getInstance().markMastered(id);
    this.items = this.items.filter((it: WrongItem) => it.questionId !== id);
    promptAction.showToast({ message: '已标记掌握', duration: 1500 });
  }

  private startPractice(): void {
    const ids: string[] = [];
    for (const it of this.items) {
      ids.push(it.questionId);
    }
    try {
      router.pushUrl({ url: 'pages/PracticePage', params: { questionIds: ids } });
    } catch (e) {
      console.error(`router pushUrl failed: ${JSON.stringify(e)}`);
    }
  }

  private goBack(): void {
    try { router.back(); } catch (e) { console.error(`router back failed: ${JSON.stringify(e)}`); }
  }

  @Builder
  WrongCard(item: WrongItem) {
    Row({ space: 12 }) {
      Column({ space: 8 }) {
        Row({ space: 8 }) {
          Text(`${getCategoryIcon(item.category)} ${getCategoryName(item.category)}`)
            .fontSize(11)
            .fontColor(ColorTheme.PRIMARY)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(6)
            .backgroundColor(ColorTheme.BG_LIGHT)
          Text(`错 ${item.wrongCount} 次`)
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor(ColorTheme.DANGER)
          Text(item.lastWrongDate)
            .fontSize(11)
            .fontColor(ColorTheme.TEXT_MUTED)
        }

        Text(this.questionMap.get(item.questionId)?.question ?? '')
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(ColorTheme.TEXT)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .lineHeight(22)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('✓')
        .fontSize(14)
        .fontColor(ColorTheme.SUCCESS)
        .width(34)
        .height(34)
        .textAlign(TextAlign.Center)
        .borderRadius(17)
        .borderWidth(2)
        .borderColor(ColorTheme.SUCCESS)
        .onClick(() => { this.markMastered(item.questionId); })
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
    .padding({ left: 18, right: 18, top: 16, bottom: 16 })
    .borderRadius(18)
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

        Text(`📕 错题本 · ${this.items.length} 题`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorTheme.PRIMARY)
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(ColorTheme.BG_LIGHT)

        Blank()
          .layoutWeight(1)

        Text('✓')
          .fontSize(14)
          .fontColor(ColorTheme.SUCCESS)
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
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
      } else if (this.items.length === 0) {
        Column({ space: 12 }) {
          Text('🎉').fontSize(48)
          Text('没有错题')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(ColorTheme.TEXT)
          Text('继续保持，或在闯关中检验自己')
            .fontSize(13)
            .fontColor(ColorTheme.TEXT_MUTED)
          Button('去闯关')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .backgroundColor(ColorTheme.PRIMARY)
            .borderRadius(14)
            .margin({ top: 8 })
            .onClick(() => this.goBack())
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 12 }) {
            ForEach(this.items, (item: WrongItem) => {
              this.WrongCard(item)
            }, (item: WrongItem) => item.questionId)
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 120 })
        }
        .scrollBar(BarState.Off)
        .align(Alignment.TopStart)
        .layoutWeight(1)
        .width('100%')

        // 吸底重练按钮
        Row() {
          Button(`📝 开始重练(${this.items.length} 题)`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#ffffff')
            .backgroundColor(ColorTheme.PRIMARY)
            .borderRadius(18)
            .width('100%')
            .onClick(() => this.startPractice())
        }
        .width('100%')
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
        .padding({ left: 20, right: 20, top: 12, bottom: this.navBarHeight + 24 })
        .backgroundColor(ColorTheme.BG)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ColorTheme.BG)
  }
}

export default WrongBookPage;
