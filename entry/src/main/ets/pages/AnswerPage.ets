/**
 * 答题页 - 核心交互页面
 */
import { router, promptAction } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';
import { ShareUtil } from '../utils/ShareUtil';
import { WindowUtil } from '../utils/WindowUtil';
import { Question } from '../model/Question';
import { UserProgress, createDefaultProgress } from '../model/UserProgress';
import { getStageById, getNextStage, StageConfig } from '../model/Stage';
import { StageId, Category, SHARE_REVIVE_CARDS } from '../utils/Constants';
import { QuestionRepository } from '../data/QuestionRepository';
import { ProgressStore } from '../data/ProgressStore';
import { SeasonManager } from '../data/SeasonManager';
import { TimerRing } from '../components/TimerRing';
import { OptionCard } from '../components/OptionCard';
import { QuizToast } from '../components/QuizToast';
import { StageClearDialog } from '../components/StageClearDialog';

const OPTION_LABELS: string[] = ['A', 'B', 'C', 'D', 'E', 'F'];

@Entry
@Component
struct AnswerPage {
  @State progress: UserProgress = (AppStorage.get("progress") as UserProgress) ?? createDefaultProgress();
  @State statusBarHeight: number = (AppStorage.get('statusBarHeight') as number) ?? 0;
  @State navBarHeight: number = (AppStorage.get('navBarHeight') as number) ?? 0;
  @State currentQuestion: Question | null = null;
  @State questionList: Question[] = [];
  @State selectedOptions: number[] = [];
  @State submitted: boolean = false;
  @State optionStates: number[] = [];
  @State showExplanation: boolean = false;
  @State showFailDialog: boolean = false;
  @State showClearDialog: boolean = false;
  @State showComboBadge: boolean = false;
  @State toastShow: boolean = false;
  @State toastEmoji: string = '🎉';
  @State toastText: string = '答对了！';
  @State timeLeft: number = 30;
  @State isWarning: boolean = false;
  @State stageTimeStr: string = '0分0秒';
  @State clearedStage: StageConfig | null = null;
  private timerId: number = -1;
  private totalTime: number = 30;
  private stageStartTime: number = 0;
  private questionRepo: QuestionRepository = QuestionRepository.getInstance();

  aboutToAppear(): void {
    const p = AppStorage.get('progress') as UserProgress;
    if (p) {
      this.progress = p;
    }
    this.initStage();
  }

  aboutToDisappear(): void {
    this.stopTimer();
    this.saveProgress();
  }

  onBackPress(): boolean {
    this.saveProgress();
    return false;
  }

  onPageShow(): void {
    WindowUtil.setStatusBarColor(getContext(this) as common.UIAbilityContext, '#2d2654');
  }

  onPageHide(): void {
    this.saveProgress();
    console.info('[AnswerPage] onPageHide saved, totalCorrect=' + this.progress.totalCorrect);
    WindowUtil.setStatusBarColor(getContext(this) as common.UIAbilityContext, '#ffffff');
  }

  private async initStage(): Promise<void> {
    await this.questionRepo.load();
    const stage = getStageById(this.progress.currentStage);
    this.totalTime = stage.timeLimit;
    this.stageStartTime = this.progress.stageStartTime > 0 ? this.progress.stageStartTime : Date.now();

    this.questionList = this.questionRepo.getQuestions(this.progress.currentStage, this.progress.selectedCategories as Category[]);
    if (this.questionList.length === 0) {
      this.questionList = this.questionRepo.getQuestions(this.progress.currentStage);
    }
    this.loadQuestion();
  }

  private loadQuestion(): void {
    const idx = this.progress.currentQuestionIndex;
    if (idx >= this.questionList.length) {
      this.questionList = this.questionRepo.getQuestions(this.progress.currentStage, this.progress.selectedCategories as Category[]);
      this.progress.currentQuestionIndex = 0;
    }
    this.currentQuestion = this.questionList[this.progress.currentQuestionIndex] ?? null;
    this.selectedOptions = [];
    this.submitted = false;
    this.showExplanation = false;
    this.optionStates = this.currentQuestion ? new Array(this.currentQuestion.options.length).fill(0) : [];
    this.timeLeft = this.totalTime;
    this.isWarning = false;
    this.startTimer();
  }

  private startTimer(): void {
    this.stopTimer();
    this.timerId = setInterval(() => {
      this.timeLeft--;
      if (this.timeLeft <= 5) {
        this.isWarning = true;
      }
      if (this.timeLeft <= 0) {
        this.stopTimer();
        if (!this.submitted) {
          this.onTimeout();
        }
      }
    }, 1000);
  }

  private stopTimer(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId);
      this.timerId = -1;
    }
  }

  private onTimeout(): void {
    this.submitted = true;
    this.markAnswers();
    setTimeout(() => {
      this.showFailDialog = true;
    }, 1000);
  }

  private toggleOption(index: number): void {
    if (this.submitted || !this.currentQuestion) return;
    if (this.currentQuestion.type === 'single' || this.currentQuestion.type === 'judge') {
      this.selectedOptions = [index];
    } else {
      if (this.selectedOptions.includes(index)) {
        this.selectedOptions = this.selectedOptions.filter((i: number) => i !== index);
      } else {
        this.selectedOptions.push(index);
      }
    }
    this.updateOptionStates();
  }

  private updateOptionStates(): void {
    if (!this.currentQuestion) return;
    const states: number[] = [];
    for (let i = 0; i < this.currentQuestion.options.length; i++) {
      states.push(this.selectedOptions.includes(i) ? 1 : 0);
    }
    this.optionStates = states;
  }

  private submitAnswer(): void {
    if (this.submitted || this.selectedOptions.length === 0 || !this.currentQuestion) return;
    this.submitted = true;
    this.stopTimer();
    this.markAnswers();

    const correctSet = new Set<number>(this.currentQuestion.answer);
    const selectedSet = new Set<number>(this.selectedOptions);
    let isCorrect = correctSet.size === selectedSet.size;
    if (isCorrect) {
      correctSet.forEach((v: number) => {
        if (!selectedSet.has(v)) isCorrect = false;
      });
    }

    if (isCorrect) {
      this.onCorrect();
    } else {
      setTimeout(() => {
        this.showFailDialog = true;
      }, 1500);
    }
  }

  private markAnswers(): void {
    if (!this.currentQuestion) return;
    const states: number[] = [];
    for (let i = 0; i < this.currentQuestion.options.length; i++) {
      const isCorrect = this.currentQuestion.answer.includes(i);
      const isSelected = this.selectedOptions.includes(i);
      if (isCorrect) states.push(2);
      else if (isSelected) states.push(3);
      else states.push(0);
    }
    this.optionStates = states;
    this.showExplanation = true;
  }

  private onCorrect(): void {
    this.progress.stageCorrectCount++;
    this.progress.currentCombo++;
    this.progress.totalCorrect++;

    if (this.progress.currentCombo > this.progress.bestCombo) {
      this.progress.bestCombo = this.progress.currentCombo;
    }
    if (this.progress.currentCombo > this.progress.bestComboInStage) {
      this.progress.bestComboInStage = this.progress.currentCombo;
    }

    if (this.progress.currentCombo >= 3 && this.progress.currentCombo % 3 === 0) {
      this.showComboBadge = true;
      setTimeout(() => { this.showComboBadge = false; }, 1500);
    }

    const stage = getStageById(this.progress.currentStage);
    if (this.progress.stageCorrectCount >= stage.count) {
      this.onStageClear();
      return;
    }

    this.toastShow = true;
    setTimeout(() => {
      this.toastShow = false;
      this.progress.currentQuestionIndex++;
      this.saveProgress();
      this.loadQuestion();
    }, 1200);
  }

  private onStageClear(): void {
    const stage = getStageById(this.progress.currentStage);
    this.clearedStage = stage;

    if (!this.progress.clearedStages.includes(stage.id)) {
      this.progress.clearedStages.push(stage.id);
    }

    const elapsed = Date.now() - this.stageStartTime;
    const minutes = Math.floor(elapsed / 60000);
    const seconds = Math.floor((elapsed % 60000) / 1000);
    this.stageTimeStr = `${minutes}分${seconds}秒`;

    // 通关即解锁下一阶段：把 currentStage 推进到下一阶段（重置该阶段进度）
    // 这样无论"继续挑战"还是"休息一下"返回首页，下一阶段都是可进入的 current 状态
    const next = getNextStage(stage.id);
    if (next) {
      this.progress.currentStage = next.id;
      this.progress.currentQuestionIndex = 0;
      this.progress.stageCorrectCount = 0;
      this.progress.currentCombo = 0;
      this.progress.stageStartTime = Date.now();
      this.progress.reviveUsedInStage = 0;
      this.progress.bestComboInStage = 0;
    }

    this.saveProgress();
    this.showClearDialog = true;
  }

  private useRevive(): void {
    if (this.progress.reviveCards <= 0) return;
    this.progress.reviveCards--;
    this.progress.reviveUsedInStage++;
    this.showFailDialog = false;
    this.submitted = false;
    this.showExplanation = false;
    this.selectedOptions = [];
    this.optionStates = this.currentQuestion ? new Array(this.currentQuestion.options.length).fill(0) : [];
    this.timeLeft = this.totalTime;
    this.isWarning = false;
    this.saveProgress();
    this.startTimer();
  }

  private restartStage(): void {
    this.showFailDialog = false;
    this.progress.stageCorrectCount = 0;
    this.progress.currentCombo = 0;
    this.progress.currentQuestionIndex = 0;
    this.progress.stageStartTime = Date.now();
    this.stageStartTime = Date.now();
    this.progress.reviveUsedInStage = 0;
    this.progress.bestComboInStage = 0;
    this.questionList = this.questionRepo.getQuestions(this.progress.currentStage, this.progress.selectedCategories as Category[]);
    this.saveProgress();
    this.loadQuestion();
  }

  private continueNextStage(): void {
    this.showClearDialog = false;
    const next = getNextStage(this.clearedStage?.id ?? this.progress.currentStage);
    if (next) {
      // currentStage 已在 onStageClear 推进到 next，直接开始下一阶段答题
      this.stageStartTime = this.progress.stageStartTime > 0 ? this.progress.stageStartTime : Date.now();
      this.initStage();
    } else {
      this.goBack();
    }
  }

  private saveProgress(): void {
    // 同步最新进度到 AppStorage，供首页 onPageShow 读取
    console.info('[AnswerPage] saveProgress totalCorrect=' + this.progress.totalCorrect);
    AppStorage.setOrCreate('progress', JSON.parse(JSON.stringify(this.progress)) as UserProgress);
    const store = ProgressStore.getInstance();
    store.saveProgress(this.progress);
  }

  private getCorrectAnswerText(): string {
    if (!this.currentQuestion) return '';
    const isJudge = this.currentQuestion.type === 'judge';
    const parts: string[] = [];
    for (const i of this.currentQuestion.answer) {
      if (isJudge) {
        parts.push(this.currentQuestion.options[i]);
      } else {
        parts.push(`${OPTION_LABELS[i] ?? ''} ${this.currentQuestion.options[i]}`);
      }
    }
    return parts.join('、');
  }

  private getSelectedText(): string {
    if (!this.currentQuestion) return '';
    const isJudge = this.currentQuestion.type === 'judge';
    const parts: string[] = [];
    for (const i of this.selectedOptions) {
      if (isJudge) {
        parts.push(this.currentQuestion.options[i]);
      } else {
        parts.push(`${OPTION_LABELS[i] ?? ''} ${this.currentQuestion.options[i]}`);
      }
    }
    return parts.join('、');
  }

  private getTypeLabel(type: string): string {
    switch (type) {
      case 'single': return '📝 单选题';
      case 'multi': return '📝 多选题';
      case 'judge': return '✓✗ 判断题';
      default: return '📝';
    }
  }

  private async handleShare(): Promise<void> {
    const ctx = getContext(this) as common.UIAbilityContext;
    const ok = await ShareUtil.captureAndShare(ctx, 'shareCard');
    const today = SeasonManager.getToday();
    if (ok && this.progress.lastShareDate !== today) {
      this.progress.lastShareDate = today;
      this.progress.reviveCards += SHARE_REVIVE_CARDS;
      this.saveProgress();
    }
  }

  private async handleSave(): Promise<void> {
    const ctx = getContext(this) as common.UIAbilityContext;
    await ShareUtil.captureAndSave(ctx, 'shareCard');
  }

  private goBack(): void {
    this.saveProgress();
    try { router.back(); } catch (e) { console.error(`router back failed: ${JSON.stringify(e)}`); }
  }

  build() {
    Stack() {
      Column() {
        // 顶部栏
        Row() {
          Text('‹')
            .fontSize(20)
            .fontColor('#7c5cf0')
            .width(36).height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(18)
            .backgroundColor('#f5f3ff')
            .onClick(() => this.goBack())

          Blank()
            .layoutWeight(1)

          Text(`${getStageById(this.progress.currentStage).icon} ${getStageById(this.progress.currentStage).name}段位`)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#7c5cf0')
            .padding({ left: 16, right: 16, top: 6, bottom: 6 })
            .borderRadius(14)
            .linearGradient({ angle: 135, colors: [['#f5f3ff', 0], ['#ede8ff', 1]] })

          Blank()
            .layoutWeight(1)

          Row({ space: 4 }) {
            Text('💊').fontSize(14).fontColor('#e8336e')
            Text(`${this.progress.reviveCards}`).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#e8336e')
          }
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .borderRadius(12)
          .linearGradient({ angle: 135, colors: [['#fff0f4', 0], ['#ffd6e0', 1]] })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: this.statusBarHeight + 14, bottom: 12 })
        .backgroundColor('#ffffff')
        .shadow({ radius: 12, color: 'rgba(124,92,240,0.04)', offsetX: 0, offsetY: 2 })

        // 内容区
        Scroll() {
          Column() {
            // 进度条
            Row({ space: 12 }) {
              Text(`${this.progress.currentQuestionIndex + 1}/${getStageById(this.progress.currentStage).count}`)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#2d2654')

              Progress({
                value: this.progress.stageCorrectCount,
                total: getStageById(this.progress.currentStage).count
              })
                .style({ strokeWidth: 10 })
                .color('#7c5cf0')
                .backgroundColor('#eceaf5')
                .borderRadius(5)
                .layoutWeight(1)
            }
            .width('100%')
            .padding({ left: 20, right: 20, top: 20, bottom: 8 })

            // 倒计时
            Row() {
              TimerRing({ timeLeft: this.timeLeft, totalTime: this.totalTime, isWarning: this.isWarning })
            }
            .width('100%')
            .justifyContent(FlexAlign.Center)
            .padding({ top: 12, bottom: 20 })

            // 题目卡片
            if (this.currentQuestion) {
              Column() {
                Text(this.getTypeLabel(this.currentQuestion.type))
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.currentQuestion.type === 'multi' ? '#ff6b9d' : (this.currentQuestion.type === 'judge' ? '#00d9a3' : '#7c5cf0'))
                  .padding({ left: 12, right: 12, top: 4, bottom: 4 })
                  .borderRadius(8)
                  .backgroundColor(this.currentQuestion.type === 'multi' ? '#fff0f4' : (this.currentQuestion.type === 'judge' ? '#e8f8f3' : '#f0eef7'))
                  .margin({ bottom: 16 })

                Text(this.currentQuestion.question)
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#2d2654')
                  .lineHeight(30)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Start)
              .padding({ left: 24, right: 24, top: 28, bottom: 28 })
              .borderRadius(20)
              .backgroundColor('#ffffff')
              .shadow({ radius: 30, color: 'rgba(124,92,240,0.12)', offsetX: 0, offsetY: 8 })
              .margin({ left: 20, right: 20, bottom: 20 })
            }

            // 多选提示
            if (this.currentQuestion && this.currentQuestion.type === 'multi') {
              Text('选择所有正确答案，选错不得分')
                .fontSize(12)
                .fontColor('#b8b3d0')
                .margin({ bottom: 12 })
            }

            // 选项
            if (this.currentQuestion) {
              Column({ space: 12 }) {
                ForEach(this.currentQuestion.options, (opt: string, index: number) => {
                  OptionCard({
                    label: OPTION_LABELS[index] ?? '',
                    text: opt,
                    state: this.optionStates[index] ?? 0,
                    disabled: this.submitted,
                    onTap: (label: string) => {
                      this.toggleOption(index);
                    }
                  })
                }, (opt: string, index: number) => `${this.currentQuestion?.id ?? ''}_${index}`)
              }
              .padding({ left: 20, right: 20 })
            }

            // 解析
            if (this.showExplanation && this.currentQuestion) {
              Column({ space: 8 }) {
                Text('📖 答案解析')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#00d9a3')
                Text(this.currentQuestion.explanation)
                  .fontSize(14)
                  .fontColor('#6b6585')
                  .lineHeight(22)
              }
              .width('100%')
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
        .scrollBar(BarState.Off)
        .layoutWeight(1)

        // 吸底提交按钮（所有题型统一确认提交）
        if (this.currentQuestion && !this.submitted) {
          Row() {
            Button('确认提交')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ffffff')
              .backgroundColor(this.selectedOptions.length === 0 ? '#dcd6ee' : '#7c5cf0')
              .borderRadius(18)
              .width('100%')
              .enabled(this.selectedOptions.length > 0)
              .onClick(() => this.submitAnswer())
          }
          .width('100%')
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.BOTTOM])
          .padding({ left: 20, right: 20, top: 12, bottom: this.navBarHeight + 24 })
          .backgroundColor('#f5f3ff')
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f5f3ff')

      // 连击徽章
      if (this.showComboBadge) {
        Text(`🔥 ${this.progress.currentCombo} 连击！`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#ffffff')
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .borderRadius(16)
          .linearGradient({ angle: 135, colors: [['#ff6b9d', 0], ['#ff5c7c', 1]] })
          .shadow({ radius: 16, color: 'rgba(255,92,124,0.35)', offsetX: 0, offsetY: 4 })
          .position({ x: '55%', y: 140 })
      }

      // Toast
      QuizToast({ show: this.toastShow, emoji: '🎉', text: '答对了！' })

      // 失败弹窗
      if (this.showFailDialog) {
        Stack() {
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('rgba(45,38,84,0.4)')

          Column() {
            Row() {
              Text('↻')
                .fontSize(18)
                .fontColor('#6b6585')
                .textAlign(TextAlign.Center)
                .width(32).height(32)
                .borderRadius(16)
                .backgroundColor('#f0eef7')
                .onClick(() => { this.restartStage(); })
            }
            .width('100%')
            .justifyContent(FlexAlign.End)
            .padding({ right: 14, top: 14 })

            Text('😵').fontSize(56).margin({ top: 4, bottom: 12 })
            Text('答错了！').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#2d2654').margin({ bottom: 4 })
            Text('差一点就过了，要不要复活？').fontSize(14).fontColor('#b8b3d0').margin({ bottom: 24 })

            Row({ space: 28 }) {
              Column({ space: 2 }) {
                Text(`${this.progress.stageCorrectCount}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#ff5c7c')
                Text('已答对').fontSize(11).fontColor('#b8b3d0')
              }
              Column({ space: 2 }) {
                Text(`${getStageById(this.progress.currentStage).count}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#ff5c7c')
                Text('目标题数').fontSize(11).fontColor('#b8b3d0')
              }
              Column({ space: 2 }) {
                Text(`${this.progress.bestComboInStage}`).fontSize(20).fontWeight(FontWeight.Bold).fontColor('#ff5c7c')
                Text('最高连击').fontSize(11).fontColor('#b8b3d0')
              }
            }
            .margin({ bottom: 20 })

            Column({ space: 10 }) {
              Text('✓ 正确答案').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#00d9a3')
              Text(this.getCorrectAnswerText()).fontSize(14).fontColor('#6b6585')
              Divider().color('#eceaf5').margin({ top: 6, bottom: 6 })
              Text('✗ 你选了').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#ff5c7c')
              Text(this.getSelectedText() || '未选择').fontSize(14).fontColor('#6b6585')
              Divider().color('#eceaf5').margin({ top: 6, bottom: 6 })
              Text('📖 解析').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#6b6585')
              Text(this.currentQuestion?.explanation ?? '').fontSize(14).fontColor('#6b6585').lineHeight(22)
            }
            .width('100%')
            .padding(16)
            .borderRadius(16)
            .backgroundColor('#f8f7fc')
            .margin({ left: 24, right: 24, bottom: 24 })

            Column({ space: 10 }) {
              Button(`💊 使用复活卡 (剩余${this.progress.reviveCards}张)`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#ffffff')
                .backgroundColor('#ff6b9d')
                .borderRadius(16)
                .width('100%')
                .enabled(this.progress.reviveCards > 0)
                .onClick(() => this.useRevive())

              // 广告功能未接入，暂时隐藏；恢复时删除下方 .visibility(Visibility.None)
              Button('📺 看广告复活')
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#6b6585')
                .backgroundColor('#f8f7fc')
                .borderRadius(16)
                .width('100%')
                .borderWidth(2)
                .borderColor('#eceaf5')
                .visibility(Visibility.None)
                .onClick(() => {
                  promptAction.showToast({ message: '广告功能开发中，MVP 暂未接入', duration: 2000 });
                })

              Button(`🔄 从${getStageById(this.progress.currentStage).name}第1题重新开始`)
                .fontSize(16)
                .fontWeight(FontWeight.Bold)
                .fontColor('#6b6585')
                .backgroundColor('#f8f7fc')
                .borderRadius(16)
                .width('100%')
                .borderWidth(2)
                .borderColor('#eceaf5')
                .onClick(() => this.restartStage())
            }
            .width('100%')
            .padding({ left: 20, right: 20, bottom: 24 })
          }
          .width('88%')
          .backgroundColor('#ffffff')
          .borderRadius(28)
        }
        .width('100%')
        .height('100%')
        .alignContent(Alignment.Center)
      }

      // 通关弹窗
      StageClearDialog({
        show: this.showClearDialog,
        clearedStage: this.clearedStage,
        progress: this.progress,
        stageTimeStr: this.stageTimeStr,
        onClose: () => { this.showClearDialog = false; this.goBack(); },
        onContinue: () => { this.continueNextStage(); },
        onShare: () => { this.handleShare(); },
        onSave: () => { this.handleSave(); }
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f3ff')
  }
}

export default AnswerPage;
