/**
 * 用户进度数据模型
 */
import { Category, StageId } from '../utils/Constants';

/** 用户资料 */
export interface UserProfile {
  /** 昵称 */
  name: string;
  /** 头像 emoji */
  avatar: string;
}

/** 用户进度 */
export interface UserProgress {
  /** 当前阶段 */
  currentStage: StageId;
  /** 当前阶段内题目索引（从 0 开始） */
  currentQuestionIndex: number;
  /** 已解锁的最高阶段 */
  unlockedStage: StageId;
  /** 累计答对 */
  totalCorrect: number;
  /** 累计答错 */
  totalWrong: number;
  /** 历史最高连击 */
  bestCombo: number;
  /** 当前复活卡数量 */
  reviveCards: number;
  /** 上次领取每日复活卡日期 YYYY-MM-DD */
  lastReviveDate: string;
  /** 上次分享日期 YYYY-MM-DD */
  lastShareDate: string;
  /** 选择的分类（空数组=全选） */
  selectedCategories: Category[];
  /** 当前阶段连续答对数 */
  stageCorrectCount: number;
  /** 当前连击数 */
  currentCombo: number;
  /** 当前阶段开始时间戳 */
  stageStartTime: number;
  /** 本阶段使用复活卡数 */
  reviveUsedInStage: number;
  /** 本阶段最高连击 */
  bestComboInStage: number;
  /** 已通关阶段列表 */
  clearedStages: StageId[];
}

/** 创建默认用户资料 */
export function createDefaultProfile(): UserProfile {
  return {
    name: '答题小能手',
    avatar: '🦊'
  };
}

/** 创建默认用户进度 */
export function createDefaultProgress(): UserProgress {
  return {
    currentStage: 'bronze',
    currentQuestionIndex: 0,
    unlockedStage: 'bronze',
    totalCorrect: 0,
    totalWrong: 0,
    bestCombo: 0,
    reviveCards: 1,
    lastReviveDate: '',
    lastShareDate: '',
    selectedCategories: [],
    stageCorrectCount: 0,
    currentCombo: 0,
    stageStartTime: 0,
    reviveUsedInStage: 0,
    bestComboInStage: 0,
    clearedStages: []
  };
}
