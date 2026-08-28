/**
 * 专项练习页 - 按分类刷题（纯练习：不写段位进度、无复活，即时判分）
 */
import { router } from '@kit.ArkUI';
import { ColorTheme } from '../utils/ColorTheme';
import { Question, QuestionModel } from '../model/Question';
import { Category, getCategoryName } from '../utils/Constants';
import { QuestionRepository } from '../data/QuestionRepository';
import { ProgressManager } from '../data/ProgressManager';
import { checkAnswer, markOptionStates } from '../utils/QuizLogic';
import { OptionCard } from '../components/OptionCard';

const OPTION_LABELS: string[] = ['A', 'B', 'C', 'D', 'E', 'F'];
const PRACTICE_COUNT = 10;

/** 路由参数 */
interface PracticeParams {
  category?: Category;
  questionIds?: string[];
}

@Entry
@ComponentV2
struct PracticePage {
  @Local statusBarHeight: number = AppStorage.get<number>('statusBarHeight') ?? 0;
  @Local navBarHeight: number = AppStorage.get<number>('navBarHeight') ?? 0;
  @Local questionList: Question[] = [];
  @Local currentIndex: number = 0;
  @Local selectedOptions: number[] = [];
  @Local submitted: boolean = false;
  @Local optionStates: number[] = [];
  @Local showExplanation: boolean = false;
  @Local finished: boolean = false;
  @Local correctCount: number = 0;
  private category: Category = 'history';
  /** 错题重练模式的题目 ID 列表 */
  private wrongIds: string[] = [];
  private isWrongMode: boolean = false;
  private questionRepo: QuestionRepository = QuestionRepository.getInstance();

  aboutToAppear(): void {
    const params = router.getParams() as PracticeParams;
    if (params) {
      if (params.questionIds && params.questionIds.length > 0) {
        this.isWrongMode = true;
        this.wrongIds = params.questionIds;
      } else if (params.category) {
        this.category = params.category;
      }
    }
    this.startPractice();
  }

  /** 顶部/结果页标题 */
  private getTitle(): string {
    return this.isWrongMode ? '错题重练' : getCategoryName(this.category);
  }

  private async startPractice(): Promise<void> {
    await this.questionRepo.loadAllSeasons();
    if (this.isWrongMode) {
      this.questionList = this.questionRepo.getQuestionsByIds(this.wrongIds);
    } else {
      this.questionList = this.questionRepo.getQuestionsByCategory(this.category, PRACTICE_COUNT);
    }
    this.currentIndex = 0;
    this.correctCount = 0;
    this.finished = false;
    this.loadQuestion();
  }

  private loadQuestion(): void {
    const q = this.questionList[this.currentIndex];
    this.selectedOptions = [];
    this.submitted = false;
    this.showExplanation = false;
    this.optionStates = q ? new Array(q.options.length).fill(0) : [];
  }

  private toggleOption(index: number): void {
    const q = this.questionList[this.currentIndex];
    if (!q || this.submitted) return;
    if (QuestionModel.isSingleChoice(q)) {
      this.selectedOptions = [index];
    } else {
      if (this.selectedOptions.includes(index)) {
        this.selectedOptions = this.selectedOptions.filter((i: number) => i !== index);
      } else {
        this.selectedOptions.push(index);
      }
    }
    this.optionStates = this.markSelectionStates();
  }

  /** 未提交时仅标记选中态（0/1），提交后由 markOptionStates 给出对错态 */
  private markSelectionStates(): number[] {
    const q = this.questionList[this.currentIndex];
    if (!q) return [];
    const states: number[] = [];
    for (let i = 0; i < q.options.length; i++) {
      states.push(this.selectedOptions.includes(i) ? 1 : 0);
    }
    return states;
  }

  private submitAnswer(): void {
    const q = this.questionList[this.currentIndex];
    if (!q || this.submitted || this.selectedOptions.length === 0) return;
    this.submitted = true;
    this.optionStates = markOptionStates(q, this.selectedOptions);
    this.showExplanation = true;
    const isCorrect = checkAnswer(q, this.selectedOptions);
    if (isCorrect) {
      this.correctCount++;
      if (this.isWrongMode) {
        // 错题重练答对即视为已掌握，自动移出错题本
        ProgressManager.getInstance().markMastered(q.id);
      }
    }
    ProgressManager.getInstance().recordAnswer(q, isCorrect, 0);
  }

  private nextQuestion(): void {
    if (this.currentIndex + 1 >= this.questionList.length) {
      this.finished = true;
    } else {
      this.currentIndex++;
      this.loadQuestion();
    }
  }

  private getCorrectAnswerText(): string {
    const q = this.questionList[this.currentIndex];
    if (!q) return '';
    const parts: string[] = [];
    for (const i of q.answer) {
      if (QuestionModel.isJudge(q)) {
        parts.push(q.options[i]);
      } else {
        parts.push(`${OPTION_LABELS[i] ?? ''} ${q.options[i]}`);
      }
    }
    return parts.join('、');
  }

  private goBack(): void {
    try { router.back(); } catch (e) { console.error(`router back failed: ${JSON.stringify(e)}`); }
  }

  @Builder
  ResultView() {
    Column({ space: 14 }) {
      Text('🎯')
        .fontSize(56)
      Text('练习完成！')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(ColorTheme.TEXT)
      Text(`${this.getTitle()} · 共 ${this.questionList.length} 题`)
        .fontSize(13)
        .fontColor(ColorTheme.TEXT_MUTED)

      Row({ space: 28 }) {
        Column({ space: 2 }) {
          Text(`${this.correctCount}`).fontSize(26).fontWeight(FontWeight.Bold).fontColor(ColorTheme.SUCCESS)
          Text('答对').fontSize(11).fontColor(ColorTheme.TEXT_MUTED)
        }
        Column({ space: 2 }) {
          Text(`${this.questionList.length - this.correctCount}`).fontSize(26).fontWeight(FontWeight.Bold).fontColor(ColorTheme.DANGER)
          Text('答错').fontSize(11).fontColor(ColorTheme.TEXT_MUTED)
        }
        Column({ space: 2 }) {
          Text(`${Math.round((this.correctCount / Math.max(1, this.questionList.length)) * 100)}%`).fontSize(26).fontWeight(FontWeight.Bold).fontColor(ColorTheme.PRIMARY)
          Text('正确率').fontSize(11).fontColor(ColorTheme.TEXT_MUTED)
        }
      }
      .padding({ top: 10, bottom: 10 })

      Button('🔄 再来一组')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#ffffff')
        .backgroundColor(ColorTheme.PRIMARY)
        .borderRadius(16)
        .width('100%')
        .margin({ top: 10 })
        .onClick(() => { this.startPractice(); })

      Button('返回')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(ColorTheme.TEXT_LIGHT)
        .backgroundColor(ColorTheme.BG_LIGHT)
        .borderRadius(16)
        .width('100%')
        .borderWidth(2)
        .borderColor(ColorTheme.BORDER)
        .onClick(() => this.goBack())
    }
    .width('86%')
    .padding({ top: 36, bottom: 32, left: 24, right: 24 })
    .borderRadius(28)
    .backgroundColor(ColorTheme.CARD)
    .shadow({ radius: 30, color: 'rgba(124,92,240,0.12)', offsetX: 0, offsetY: 8 })
    .alignItems(HorizontalAlign.Center)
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

        Text(`${this.getTitle()} · ${this.currentIndex + 1}/${this.questionList.length}`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorTheme.PRIMARY)
          .padding({ left: 16, right: 16, top: 6, bottom: 6 })
          .borderRadius(14)
          .backgroundColor(ColorTheme.BG_LIGHT)

        Blank()
          .layoutWeight(1)

        Text(`${this.correctCount} ✓`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(ColorTheme.SUCCESS)
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: this.statusBarHeight + 14, bottom: 12 })
      .backgroundColor(ColorTheme.CARD)

      // ====== 内容区 ======
      if (this.finished) {
        Column() {
          this.ResultView()
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.questionList.length === 0) {
        Column({ space: 12 }) {
          Text('📭').fontSize(48)
          Text('该分类暂无题目')
            .fontSize(15)
            .fontColor(ColorTheme.TEXT_MUTED)
          Button('返回')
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
          Column() {
            // 题目卡片
            if (this.questionList[this.currentIndex]) {
              Column() {
                Text(QuestionModel.getTypeLabel(this.questionList[this.currentIndex]))
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(ColorTheme.PRIMARY)
                  .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                  .borderRadius(8)
                  .backgroundColor(ColorTheme.BG_LIGHT)
                  .margin({ bottom: 16 })

                Text(this.questionList[this.currentIndex].question)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(ColorTheme.TEXT)
                  .lineHeight(30)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({ left: 24, right: 24, top: 28, bottom: 28 })
              .borderRadius(20)
              .backgroundColor(ColorTheme.CARD)
              .shadow({ radius: 30, color: 'rgba(124,92,240,0.12)', offsetX: 0, offsetY: 8 })
              .margin({ left: 20, right: 20, bottom: 20 })

              // 选项
              Column({ space: 12 }) {
                ForEach(this.questionList[this.currentIndex].options, (opt: string, index: number) => {
                  OptionCard({
                    label: OPTION_LABELS[index] ?? '',
                    text: opt,
                    state: this.optionStates[index] ?? 0,
                    disabled: this.submitted,
                    onTap: (label: string) => {
                      this.toggleOption(index);
                    }
                  })
                }, (opt: string, index: number) => `${this.questionList[this.currentIndex]?.id ?? ''}_${index}`)
              }
              .padding({ left: 20, right: 20 })

              // 解析（提交后显示）
              if (this.showExplanation && this.questionList[this.currentIndex]) {
                Column({ space: 8 }) {
                  Text(`✓ 正确答案：${this.getCorrectAnswerText()}`)
                    .fontSize(14)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(ColorTheme.SUCCESS)
                  Text(`📖 ${this.questionList[this.currentIndex].explanation}`)
                    .fontSize(14)
                    .fontColor(ColorTheme.TEXT_LIGHT)
                    .lineHeight(22)
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .padding(18)
                .borderRadius(16)
                .backgroundColor('#e8f8f3')
                .borderWidth(2)
                .borderColor('#c7f0e3')
                .margin({ left: 20, right: 20, top: 20, bottom: 100 })
              } else {
                Blank().height(100)
              }
            }
          }
          .width('100%')
        }
        .scrollBar(BarState.Off)
        .align(Alignment.TopStart)
        .layoutWeight(1)

        // 吸底操作按钮
        Row() {
          if (!this.submitted) {
            Button('确认提交')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .backgroundColor(this.selectedOptions.length === 0 ? '#dcd6ee' : ColorTheme.PRIMARY)
              .borderRadius(18)
              .width('100%')
              .enabled(this.selectedOptions.length > 0)
              .onClick(() => this.submitAnswer())
          } else {
            Button(this.currentIndex + 1 >= this.questionList.length ? '查看结果' : '下一题')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .backgroundColor(ColorTheme.PRIMARY)
              .borderRadius(18)
              .width('100%')
              .onClick(() => this.nextQuestion())
          }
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

export default PracticePage;
