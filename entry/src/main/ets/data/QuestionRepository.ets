/**
 * 题库仓库 - 从 rawfile 加载题目，按阶段/分类查询
 */
import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { Question } from '../model/Question';
import { StageId, Category, ALL_CATEGORIES, getQuestionsFile, FALLBACK_QUESTIONS_FILE, SEASON_COUNT } from '../utils/Constants';
import { getStageById } from '../model/Stage';

export class QuestionRepository {
  private static instance: QuestionRepository | null = null;
  private questions: Question[] = [];
  private loaded: boolean = false;
  /** 当前已加载的赛季号（题库按赛季文件切换） */
  private loadedSeasonId: number = 0;
  /** 全赛季合并题库（专项练习/错题重练题源） */
  private allQuestions: Question[] = [];
  private allLoaded: boolean = false;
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

  /**
   * 加载指定赛季题库（questions_sN.json），加载失败回退 s1
   * 无参调用：已加载则跳过（AnswerPage 运行期调用），未加载则默认 s1
   */
  async load(seasonId?: number): Promise<void> {
    const targetId = seasonId ?? (this.loaded ? this.loadedSeasonId : 1);
    if (this.loaded && targetId === this.loadedSeasonId) {
      return;
    }
    const ok = await this.loadFromFile(getQuestionsFile(targetId));
    if (!ok && targetId !== 1) {
      console.warn(`[QuestionRepository] questions_s${targetId}.json missing, fallback to s1`);
      await this.loadFromFile(FALLBACK_QUESTIONS_FILE);
    }
    this.loadedSeasonId = targetId;
    this.loaded = true;
  }

  private async loadFromFile(fileName: string): Promise<boolean> {
    const list = await this.readQuestions(fileName);
    if (list) {
      this.questions = list;
      console.info(`[QuestionRepository] Loaded ${this.questions.length} questions from ${fileName}`);
      return true;
    }
    return false;
  }

  private async readQuestions(fileName: string): Promise<Question[] | null> {
    try {
      const rawFile = await this.context.resourceManager.getRawFileContent(fileName);
      const decoder = util.TextDecoder.create('utf-8');
      const text = decoder.decodeToString(rawFile);
      return JSON.parse(text) as Question[];
    } catch (e) {
      console.error(`[QuestionRepository] Failed to load ${fileName}: ${JSON.stringify(e)}`);
      return null;
    }
  }

  /**
   * 懒加载全部赛季题库（questions_s1..sN 合并，专项练习/错题重练用；缺失文件跳过）
   */
  async loadAllSeasons(): Promise<void> {
    if (this.allLoaded) {
      return;
    }
    const all: Question[] = [];
    for (let s = 1; s <= SEASON_COUNT; s++) {
      const list = await this.readQuestions(getQuestionsFile(s));
      if (list) {
        for (const q of list) {
          all.push(q);
        }
      }
    }
    this.allQuestions = all;
    this.allLoaded = true;
    console.info(`[QuestionRepository] Loaded ${all.length} questions from all ${SEASON_COUNT} seasons`);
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

  /** 获取指定分类的题量（全部赛季题库） */
  getCategoryCount(category: Category): number {
    return this.allQuestions.filter((q: Question) => q.category === category).length;
  }

  /** 从指定分类随机抽取 count 道题（全部赛季题库） */
  getQuestionsByCategory(category: Category, count: number): Question[] {
    const filtered: Question[] = this.allQuestions.filter((q: Question) => q.category === category);
    const shuffled: Question[] = filtered.slice();
    for (let i = shuffled.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      const temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }
    return shuffled.slice(0, count);
  }

  /** 按题目 ID 列表查找题目（全部赛季题库，找不到的自动跳过） */
  getQuestionsByIds(ids: string[]): Question[] {
    const list: Question[] = [];
    for (const id of ids) {
      const found = this.allQuestions.find((q: Question) => q.id === id);
      if (found) {
        list.push(found);
      }
    }
    return list;
  }

  getRequiredCount(stage: StageId): number {
    return getStageById(stage).count;
  }

  isLoaded(): boolean {
    return this.loaded;
  }
}
