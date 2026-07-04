/**
 * 题库仓库 - 从 rawfile 加载题目，按阶段/分类查询
 */
import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { Question } from '../model/Question';
import { StageId, Category, ALL_CATEGORIES, QUESTIONS_FILE } from '../utils/Constants';
import { getStageById } from '../model/Stage';

export class QuestionRepository {
  private static instance: QuestionRepository | null = null;
  private questions: Question[] = [];
  private loaded: boolean = false;
  private context: common.UIAbilityContext;

  private constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  static getInstance(context?: common.UIAbilityContext): QuestionRepository {
    if (!QuestionRepository.instance && context) {
      QuestionRepository.instance = new QuestionRepository(context);
    }
    return QuestionRepository.instance!;
  }

  async load(): Promise<void> {
    if (this.loaded) {
      return;
    }
    try {
      const rawFile = await this.context.resourceManager.getRawFileContent(QUESTIONS_FILE);
      const decoder = util.TextDecoder.create('utf-8');
      const text = decoder.decodeToString(rawFile);
      this.questions = JSON.parse(text) as Question[];
      this.loaded = true;
      console.info(`[QuestionRepository] Loaded ${this.questions.length} questions`);
    } catch (e) {
      console.error(`[QuestionRepository] Failed to load questions: ${JSON.stringify(e)}`);
      this.questions = [];
      this.loaded = true;
    }
  }

  getCount(): number {
    return this.questions.length;
  }

  getQuestions(stage: StageId, categories: Category[] = []): Question[] {
    const cats: Category[] = categories.length > 0 ? categories : ALL_CATEGORIES;
    const filtered: Question[] = this.questions.filter((q: Question) => q.stage === stage && cats.includes(q.category));
    const shuffled: Question[] = filtered.slice();
    for (let i = shuffled.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }
    return shuffled;
  }

  getQuestionCount(stage: StageId): number {
    return this.questions.filter((q: Question) => q.stage === stage).length;
  }

  getRequiredCount(stage: StageId): number {
    return getStageById(stage).count;
  }

  isLoaded(): boolean {
    return this.loaded;
  }
}
