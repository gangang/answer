/**
 * 进度业务管理器 - 收口所有 UserProgress 写操作 + 复活卡逻辑
 * 页面/Ability 通过本类操作进度，@Monitor 负责自动落盘，flush 用于页面隐藏时兜底
 */
import { UserProgress, UserProfile } from '../model/UserProgress';
import { SeasonInfo } from '../model/SeasonInfo';
import { Question } from '../model/Question';
import { WrongItem, SeasonReport, CategoryStat } from '../model/AnswerRecord';
import { StageConfig, getStageById, getNextStage } from '../model/Stage';
import { SeasonManager } from '../data/SeasonManager';
import { ProgressStore } from '../data/ProgressStore';
import { DAILY_REVIVE_CARDS, SHARE_REVIVE_CARDS, MAX_ANSWER_RECORDS, ALL_CATEGORIES, Category } from '../utils/Constants';

/** applyCorrect 返回值 */
interface ApplyCorrectResult {
  /** 是否触发本阶段通关 */
  stageCleared: boolean;
  /** 是否显示连击徽章 */
  showComboBadge: boolean;
}

/** applyStageClear 返回值 */
interface ApplyStageClearResult {
  /** 刚通关的段位 */
  clearedStage: StageConfig;
  /** 是否还有下一阶段 */
  hasNext: boolean;
}

export class ProgressManager {
  private static instance: ProgressManager | null = null;

  static getInstance(): ProgressManager {
    if (!ProgressManager.instance) {
      ProgressManager.instance = new ProgressManager();
    }
    return ProgressManager.instance;
  }

  /**
   * 答对一题：连击 + 计数 + 总对数，返回通关判定与连击徽章
   */
  applyCorrect(p: UserProgress): ApplyCorrectResult {
    p.stageCorrectCount++;
    p.currentCombo++;
    p.totalCorrect++;
    if (p.currentCombo > p.bestCombo) {
      p.bestCombo = p.currentCombo;
    }
    if (p.currentCombo > p.bestComboInStage) {
      p.bestComboInStage = p.currentCombo;
    }
    const showComboBadge = p.currentCombo >= 3 && p.currentCombo % 3 === 0;
    const stage = getStageById(p.currentStage);
    const stageCleared = p.stageCorrectCount >= stage.count;
    return { stageCleared, showComboBadge };
  }

  /**
   * 通关：记录已通关段位，推进到下一阶段并重置阶段内计数
   */
  applyStageClear(p: UserProgress): ApplyStageClearResult {
    const stage = getStageById(p.currentStage);
    if (!p.clearedStages.includes(stage.id)) {
      p.clearedStages.push(stage.id); // V2 @Trace 感知 push，@Monitor 自动落盘
    }
    const next = getNextStage(stage.id);
    if (next) {
      p.currentStage = next.id;
      p.currentQuestionIndex = 0;
      p.stageCorrectCount = 0;
      p.currentCombo = 0;
      p.stageStartTime = Date.now();
      p.reviveUsedInStage = 0;
      p.bestComboInStage = 0;
    }
    return { clearedStage: stage, hasNext: next !== null };
  }

  /**
   * 使用复活卡：扣减并记录，返回是否成功
   */
  useRevive(p: UserProgress): boolean {
    if (p.reviveCards <= 0) return false;
    p.reviveCards--;
    p.reviveUsedInStage++;
    return true;
  }

  /**
   * 重开当前阶段：重置阶段内计数与计时
   */
  restartStage(p: UserProgress): void {
    p.stageCorrectCount = 0;
    p.currentCombo = 0;
    p.currentQuestionIndex = 0;
    p.stageStartTime = Date.now();
    p.reviveUsedInStage = 0;
    p.bestComboInStage = 0;
  }

  /**
   * 每日登录发卡：每天首次打开补发复活卡（修掉原 EntryAbility 硬编码 +1）
   */
  grantDailyReviveIfNeeded(p: UserProgress): void {
    const today = SeasonManager.getToday();
    if (p.lastReviveDate !== today) {
      p.reviveCards += DAILY_REVIVE_CARDS;
      p.lastReviveDate = today;
    }
  }

  /**
   * 分享发卡：每日首次分享补发复活卡，返回是否发放
   */
  grantShareReviveIfNeeded(p: UserProgress): boolean {
    const today = SeasonManager.getToday();
    if (p.lastShareDate !== today) {
      p.lastShareDate = today;
      p.reviveCards += SHARE_REVIVE_CARDS;
      return true;
    }
    return false;
  }

  /** 立即落盘进度（页面隐藏/退出兜底，防 @Monitor debounce 未执行） */
  flush(p: UserProgress): void {
    ProgressStore.getInstance().saveProgress(p);
  }

  /** 立即落盘用户资料 */
  flushProfile(p: UserProfile): void {
    ProgressStore.getInstance().saveProfile(p);
  }

  /** 立即落盘赛季信息 */
  flushSeason(s: SeasonInfo): void {
    ProgressStore.getInstance().saveSeasonInfo(s);
  }

  /**
   * 记录一条答题明细（错题本/学习报告数据源）
   * 追加到 answer_records，超出容量截断最旧记录
   */
  async recordAnswer(question: Question, correct: boolean, timeSpent: number): Promise<void> {
    const store = ProgressStore.getInstance();
    const records = await store.loadAnswerRecords();
    records.push({
      questionId: question.id,
      correct: correct,
      category: question.category,
      date: SeasonManager.getToday(),
      timeSpent: timeSpent
    });
    const overflow = records.length - MAX_ANSWER_RECORDS;
    const trimmed = overflow > 0 ? records.slice(overflow) : records;
    await store.saveAnswerRecords(trimmed);
  }

  /**
   * 错题本：从答题明细聚合错题（过滤已掌握），按错误次数降序
   */
  async getWrongBook(): Promise<WrongItem[]> {
    const store = ProgressStore.getInstance();
    const records = await store.loadAnswerRecords();
    const mastered = await store.loadMasteredIds();
    const map: Map<string, WrongItem> = new Map<string, WrongItem>();
    for (const r of records) {
      if (r.correct || mastered.includes(r.questionId)) {
        continue;
      }
      const existing = map.get(r.questionId);
      if (existing) {
        existing.wrongCount++;
        if (r.date > existing.lastWrongDate) {
          existing.lastWrongDate = r.date;
        }
      } else {
        const item: WrongItem = {
          questionId: r.questionId,
          wrongCount: 1,
          lastWrongDate: r.date,
          category: r.category
        };
        map.set(r.questionId, item);
      }
    }
    const list: WrongItem[] = Array.from(map.values());
    list.sort((a: WrongItem, b: WrongItem) => b.wrongCount - a.wrongCount);
    return list;
  }

  /**
   * 标记题目已掌握（移出错题本）
   */
  async markMastered(questionId: string): Promise<void> {
    const store = ProgressStore.getInstance();
    const mastered = await store.loadMasteredIds();
    if (!mastered.includes(questionId)) {
      mastered.push(questionId);
      await store.saveMasteredIds(mastered);
    }
  }

  /**
   * 赛季学习报告：按日期范围（含边界）聚合答题明细，统计总量与各分类正确率
   */
  async getSeasonStats(startDate: string, endDate: string): Promise<SeasonReport> {
    const records = await ProgressStore.getInstance().loadAnswerRecords();
    const statMap: Map<Category, CategoryStat> = new Map<Category, CategoryStat>();
    let total = 0;
    let correct = 0;
    for (const r of records) {
      if (r.date < startDate || r.date > endDate) {
        continue;
      }
      total++;
      if (r.correct) {
        correct++;
      }
      let stat = statMap.get(r.category);
      if (!stat) {
        const s: CategoryStat = { category: r.category, total: 0, correct: 0 };
        stat = s;
        statMap.set(r.category, s);
      }
      stat.total++;
      if (r.correct) {
        stat.correct++;
      }
    }
    const categoryStats: CategoryStat[] = [];
    for (const cat of ALL_CATEGORIES) {
      const s = statMap.get(cat);
      if (s && s.total > 0) {
        categoryStats.push(s);
      }
    }
    const report: SeasonReport = { total, correct, categoryStats };
    return report;
  }
}
