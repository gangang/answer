/**
 * 练习 Tab - 分类专项练习宫格
 */
import { router } from '@kit.ArkUI';
import { ColorTheme } from '../utils/ColorTheme';
import { Category, ALL_CATEGORIES, getCategoryName, getCategoryIcon } from '../utils/Constants';
import { QuestionRepository } from '../data/QuestionRepository';

/** 专项练习每组题数 */
export const PRACTICE_COUNT = 10;

@ComponentV2
export struct PracticeTab {
  @Local statusBarHeight: number = AppStorage.get<number>('statusBarHeight') ?? 0;
  @Local categoryCounts: number[] = [];
  private questionRepo: QuestionRepository = QuestionRepository.getInstance();

  async aboutToAppear(): Promise<void> {
    await this.questionRepo.loadAllSeasons();
    const counts: number[] = [];
    for (const cat of ALL_CATEGORIES) {
      counts.push(this.questionRepo.getCategoryCount(cat));
    }
    this.categoryCounts = counts;
  }

  private onCategoryClick(cat: Category): void {
    try {
      router.pushUrl({ url: 'pages/PracticePage', params: { category: cat } });
    } catch (e) {
      console.error(`router pushUrl failed: ${JSON.stringify(e)}`);
    }
  }

  build() {
    Scroll() {
      Column() {
        // 分类宫格（2 列）
        Grid() {
          ForEach(ALL_CATEGORIES, (cat: Category, index: number) => {
            GridItem() {
              Column({ space: 8 }) {
                Text(getCategoryIcon(cat))
                  .fontSize(34)
                  .width(56)
                  .height(56)
                  .textAlign(TextAlign.Center)
                  .borderRadius(18)
                  .backgroundColor(ColorTheme.BG_LIGHT)

                Text(getCategoryName(cat))
                  .fontSize(15)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(ColorTheme.TEXT)

                Text(`${this.categoryCounts[index] ?? 0} 题`)
                  .fontSize(12)
                  .fontColor(ColorTheme.TEXT_MUTED)
              }
              .width('100%')
              .padding({ top: 18, bottom: 18 })
              .borderRadius(20)
              .backgroundColor(ColorTheme.CARD)
              .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })
              .onClick(() => this.onCategoryClick(cat))
            }
          }, (cat: Category) => cat)
        }
        .columnsTemplate('1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .padding({ left: 20, right: 20, top: this.statusBarHeight + 16, bottom: 40 })
      }
      .width('100%')
    }
    .scrollBar(BarState.Off)
    .width('100%')
    .height('100%')
    .backgroundColor(ColorTheme.BG)
  }
}

export default PracticeTab;
