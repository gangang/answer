/**
 * 阶段配置模型
 */
import { StageId } from '../utils/Constants';

/** 阶段配置 */
export interface StageConfig {
  /** 阶段 ID */
  id: StageId;
  /** 阶段名称 */
  name: string;
  /** 段位图标 emoji */
  icon: string;
  /** 题目起始编号 */
  start: number;
  /** 题目结束编号 */
  end: number;
  /** 题数 */
  count: number;
  /** 答题时间限制（秒） */
  timeLimit: number;
  /** 多选题占比 0-1 */
  multiRatio: number;
  /** 判断题占比 0-1 */
  judgeRatio: number;
  /** 难度等级 1-6 */
  difficulty: number;
  /** 段位主色 */
  color: string;
  /** 段位渐变色 */
  gradientColors: [ResourceColor, number][];
}

/** 6 个阶段配置 */
export const STAGES: StageConfig[] = [
  {
    id: 'bronze',
    name: '青铜',
    icon: '🔶',
    start: 1, end: 30, count: 30,
    timeLimit: 30,
    multiRatio: 0, judgeRatio: 0.5,
    difficulty: 1,
    color: '#cd7f32',
    gradientColors: [['#cd7f32', 0], ['#b87333', 1]]
  },
  {
    id: 'silver',
    name: '白银',
    icon: '🔷',
    start: 31, end: 70, count: 40,
    timeLimit: 25,
    multiRatio: 0, judgeRatio: 0.4,
    difficulty: 2,
    color: '#b0b0b0',
    gradientColors: [['#e0e0e0', 0], ['#b0b0b0', 1]]
  },
  {
    id: 'gold',
    name: '黄金',
    icon: '🟡',
    start: 71, end: 130, count: 60,
    timeLimit: 20,
    multiRatio: 0.2, judgeRatio: 0.1,
    difficulty: 3,
    color: '#ffa500',
    gradientColors: [['#ffd700', 0], ['#ffa500', 1]]
  },
  {
    id: 'platinum',
    name: '白金',
    icon: '⚪',
    start: 131, end: 200, count: 70,
    timeLimit: 15,
    multiRatio: 0.3, judgeRatio: 0.05,
    difficulty: 4,
    color: '#a0c8ff',
    gradientColors: [['#e8f0ff', 0], ['#a0c8ff', 1]]
  },
  {
    id: 'diamond',
    name: '钻石',
    icon: '💎',
    start: 201, end: 260, count: 60,
    timeLimit: 12,
    multiRatio: 0.4, judgeRatio: 0,
    difficulty: 5,
    color: '#74b9ff',
    gradientColors: [['#81ecec', 0], ['#74b9ff', 1]]
  },
  {
    id: 'king',
    name: '王者',
    icon: '👑',
    start: 261, end: 300, count: 40,
    timeLimit: 10,
    multiRatio: 0.5, judgeRatio: 0,
    difficulty: 6,
    color: '#7c5cf0',
    gradientColors: [['#a78bfa', 0], ['#7c5cf0', 1]]
  }
];

/** 各段位通关专属文案 */
export const STAGE_SLOGANS: Record<StageId, string> = {
  bronze: '智慧之路，初露锋芒！',
  silver: '智慧之路，白银已成！',
  gold: '黄金段位，博古通今！',
  platinum: '白金实力，非同凡响！',
  diamond: '钻石之智，璀璨夺目！',
  king: '王者归来，天下无双！'
};

/** 赛季奖励：上赛季段位 → 复活卡数 */
export const SEASON_REWARDS: Record<StageId, number> = {
  bronze: 0,
  silver: 1,
  gold: 2,
  platinum: 3,
  diamond: 4,
  king: 5
};

/** 根据 ID 获取阶段配置 */
export function getStageById(id: StageId): StageConfig {
  return STAGES.find(s => s.id === id) ?? STAGES[0];
}

/** 获取阶段在数组中的索引 */
export function getStageIndex(id: StageId): number {
  return STAGES.findIndex(s => s.id === id);
}

/** 获取下一个阶段 */
export function getNextStage(id: StageId): StageConfig | null {
  const idx = getStageIndex(id);
  if (idx < 0 || idx >= STAGES.length - 1) {
    return null;
  }
  return STAGES[idx + 1];
}
