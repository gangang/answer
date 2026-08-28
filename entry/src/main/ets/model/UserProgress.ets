/**
 * 用户进度数据模型（V2: @ObservedV2 + @Trace）
 */
import { Category, StageId } from '../utils/Constants';
import { ProgressStore } from '../data/ProgressStore';

/** JSON 反序列化数据接口（绕过 arkts-no-any-unknown） */
interface UserProfileData {
  name?: string;
  avatar?: string;
}

/** 用户资料 */
@ObservedV2
export class UserProfile {
  /** 昵称 */
  @Trace name: string = '答题小能手';
  /** 头像 emoji */
  @Trace avatar: string = '🦊';

  /** 从 JSON 字符串反序列化为 @ObservedV2 实例 */
  static fromJson(json: string): UserProfile {
    const p = new UserProfile();
    if (json) {
      const obj = JSON.parse(json) as UserProfileData;
      if (obj) {
        p.name = obj.name ?? '答题小能手';
        p.avatar = obj.avatar ?? '🦊';
      }
    }
    return p;
  }

  /** 从另一个实例拷贝字段（用于 AppStorageV2 共享实例初始化） */
  loadFrom(other: UserProfile): void {
    this.name = other.name;
    this.avatar = other.avatar;
  }
}

/** JSON 反序列化数据接口 */
interface UserProgressData {
  currentStage?: StageId;
  currentQuestionIndex?: number;
  unlockedStage?: StageId;
  totalCorrect?: number;
  totalWrong?: number;
  bestCombo?: number;
  reviveCards?: number;
  lastReviveDate?: string;
  lastShareDate?: string;
  selectedCategories?: Category[];
  stageCorrectCount?: number;
  currentCombo?: number;
  stageStartTime?: number;
  reviveUsedInStage?: number;
  bestComboInStage?: number;
  clearedStages?: StageId[];
  seasonStartCorrect?: number;
}

/** 用户进度 */
@ObservedV2
export class UserProgress {
  /** 当前阶段 */
  @Trace currentStage: StageId = 'bronze';
  /** 当前阶段内题目索引（从 0 开始） */
  @Trace currentQuestionIndex: number = 0;
  /** 已解锁的最高阶段 */
  @Trace unlockedStage: StageId = 'bronze';
  /** 累计答对 */
  @Trace totalCorrect: number = 0;
  /** 累计答错 */
  @Trace totalWrong: number = 0;
  /** 历史最高连击 */
  @Trace bestCombo: number = 0;
  /** 当前复活卡数量 */
  @Trace reviveCards: number = 1;
  /** 上次领取每日复活卡日期 YYYY-MM-DD */
  @Trace lastReviveDate: string = '';
  /** 上次分享日期 YYYY-MM-DD */
  @Trace lastShareDate: string = '';
  /** 选择的分类（空数组=全选） */
  @Trace selectedCategories: Category[] = [];
  /** 当前阶段连续答对数 */
  @Trace stageCorrectCount: number = 0;
  /** 当前连击数 */
  @Trace currentCombo: number = 0;
  /** 当前阶段开始时间戳 */
  @Trace stageStartTime: number = 0;
  /** 本阶段使用复活卡数 */
  @Trace reviveUsedInStage: number = 0;
  /** 本阶段最高连击 */
  @Trace bestComboInStage: number = 0;
  /** 已通关阶段列表 */
  @Trace clearedStages: StageId[] = [];
  /** 当前赛季开始时的累计答对数（计算"本赛季答对"的基准，赛季切换时重置） */
  seasonStartCorrect: number = 0;

  /** 加载期间不触发自动落盘（避免 loadFrom 赋值引发写回循环） */
  private _loading: boolean = true;
  /** 防抖落盘定时器 */
  private _flushTimer: number = -1;

  /** 监听所有 @Trace 字段，变化后防抖落盘到 Preferences（@Monitor 对数组 push 同样生效） */
  @Monitor('currentStage', 'currentQuestionIndex', 'unlockedStage', 'totalCorrect', 'totalWrong',
    'bestCombo', 'reviveCards', 'lastReviveDate', 'lastShareDate', 'selectedCategories',
    'stageCorrectCount', 'currentCombo', 'stageStartTime', 'reviveUsedInStage',
    'bestComboInStage', 'clearedStages')
  private onDirty(): void {
    if (this._loading) return;
    if (this._flushTimer !== -1) clearTimeout(this._flushTimer);
    this._flushTimer = setTimeout(() => {
      ProgressStore.getInstance().saveProgress(this);
      this._flushTimer = -1;
    }, 500);
  }

  /** EntryAbility 加载完磁盘数据后调用，开启自动落盘 */
  finishLoading(): void {
    this._loading = false;
  }

  /** 从 JSON 字符串反序列化为 @ObservedV2 实例（含缺失字段兜底） */
  static fromJson(json: string): UserProgress {
    const p = new UserProgress();
    if (json) {
      const obj = JSON.parse(json) as UserProgressData;
      if (obj) {
        p.currentStage = obj.currentStage ?? 'bronze';
        p.currentQuestionIndex = obj.currentQuestionIndex ?? 0;
        p.unlockedStage = obj.unlockedStage ?? 'bronze';
        p.totalCorrect = obj.totalCorrect ?? 0;
        p.totalWrong = obj.totalWrong ?? 0;
        p.bestCombo = obj.bestCombo ?? 0;
        p.reviveCards = obj.reviveCards ?? 1;
        p.lastReviveDate = obj.lastReviveDate ?? '';
        p.lastShareDate = obj.lastShareDate ?? '';
        p.selectedCategories = obj.selectedCategories ? obj.selectedCategories.slice() : [];
        p.stageCorrectCount = obj.stageCorrectCount ?? 0;
        p.currentCombo = obj.currentCombo ?? 0;
        p.stageStartTime = obj.stageStartTime ?? 0;
        p.reviveUsedInStage = obj.reviveUsedInStage ?? 0;
        p.bestComboInStage = obj.bestComboInStage ?? 0;
        p.clearedStages = obj.clearedStages ? obj.clearedStages.slice() : [];
        p.seasonStartCorrect = obj.seasonStartCorrect ?? 0;
      }
    }
    return p;
  }

  /** 从另一个实例拷贝字段（用于 AppStorageV2 共享实例初始化） */
  loadFrom(other: UserProgress): void {
    this.currentStage = other.currentStage;
    this.currentQuestionIndex = other.currentQuestionIndex;
    this.unlockedStage = other.unlockedStage;
    this.totalCorrect = other.totalCorrect;
    this.totalWrong = other.totalWrong;
    this.bestCombo = other.bestCombo;
    this.reviveCards = other.reviveCards;
    this.lastReviveDate = other.lastReviveDate;
    this.lastShareDate = other.lastShareDate;
    this.selectedCategories = other.selectedCategories.slice();
    this.stageCorrectCount = other.stageCorrectCount;
    this.currentCombo = other.currentCombo;
    this.stageStartTime = other.stageStartTime;
    this.reviveUsedInStage = other.reviveUsedInStage;
    this.bestComboInStage = other.bestComboInStage;
    this.clearedStages = other.clearedStages.slice();
    this.seasonStartCorrect = other.seasonStartCorrect;
  }
}
