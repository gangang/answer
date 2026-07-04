/**
 * 题库仓库 - 从 rawfile 加载题目，按阶段/分类查询
 */
import { common } from '@kit.AbilityKit';
import { Question } from '../model/Question';
import { StageId, Category, ALL_CATEGORIES, QUESTIONS_FILE } from '../utils/Constants';
import { STAGES, getStageById } from '../model/Stage';

export class QuestionRepository {
  private static instance: QuestionRepository | null = null;
  private questions: Question[] = [];
  private loaded: boolean = false;
  private context: common.UIAbilityContext;

  private constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  /** 获取单例 */
  static getInstance(context?: common.UIAbilityContext): QuestionRepository {
    if (!QuestionRepository.instance && context) {
      QuestionRepository.instance = new QuestionRepository(context);
    }
    return QuestionRepository.instance!;
  }

  /** 从 rawfile 加载题库 JSON */
  async load(): Promise<void> {
    if (this.loaded) {
      return;
    }
    try {
      const rawFile = await this.context.resourceManager.getRawFileContent(QUESTIONS_FILE);
      const jsonStr = new TextDecoder('utf-8').decode(rawFile.buffer);
      this.questions = JSON.parse(jsonStr) as Question[];
      this.loaded = true;
      console.info(`[QuestionRepository] Loaded ${this.questions.length} questions`);
    } catch (e) {
      console.error(`[QuestionRepository] Failed to load questions: ${JSON.stringify(e)}`);
      this.questions = [];
      this.loaded = true;
    }
  }

  /** 获取题库总量 */
  getCount(): number {
    return this.questions.length;
  }

  /** 获取指定阶段的题目，按分类过滤 + 随机打乱 */
  getQuestions(stage: StageId, categories: Category[] = []): Question[] {
    const cats = categories.length > 0 ? categories : ALL_CATEGORIES;
    const filtered = this.questions.filter(q => q.stage === stage && cats.includes(q.category));
    // Fisher-Yates 洗牌
    const shuffled = [...filtered];
    for (let i = shuffled.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]];
    }
    return shuffled;
  }

  /** 获取指定阶段的题目数量 */
  getQuestionCount(stage: StageId): number {
    return this.questions.filter(q => q.stage === stage).length;
  }

  /** 获取指定阶段需要的题数（实际闯关题数） */
  getRequiredCount(stage: StageId): number {
    return getStageById(stage).count;
  }

  /** 按阶段和题型获取题目 */
  getQuestionsByType(stage: StageId, type: string, categories: Category[] = []): Question[] {
    const cats = categories.length > 0 ? categories : ALL_CATEGORIES;
    return this.questions.filter(q => q.stage === stage && q.type === type && cats.includes(q.category));
  }

  /** 题库是否已加载 */
  isLoaded(): boolean {
    return this.loaded;
  }
}
