/**
 * 赛季数据模型
 */
import { StageId } from '../utils/Constants';

/** 当前赛季信息 */
export interface SeasonInfo {
  /** 赛季编号 S1=1, S2=2... */
  seasonId: number;
  /** 赛季开始日期 YYYY-MM-DD */
  startDate: string;
  /** 赛季结束日期 YYYY-MM-DD */
  endDate: string;
  /** 剩余天数 */
  daysRemaining: number;
  /** 上赛季最终段位 */
  lastSeasonStage: StageId;
  /** 上赛季奖励复活卡数 */
  lastSeasonReward: number;
  /** 是否是新赛季首次打开（需要弹窗） */
  isNewSeason: boolean;
}

/** 赛季历史记录 */
export interface SeasonHistory {
  /** 赛季编号 */
  seasonId: number;
  /** 最终段位 */
  finalStage: StageId;
  /** 该赛季答对总数 */
  totalCorrect: number;
  /** 该赛季最高连击 */
  bestCombo: number;
  /** 是否通关王者 */
  completed: boolean;
}

/** 创建默认赛季信息 */
export function createDefaultSeasonInfo(): SeasonInfo {
  return {
    seasonId: 1,
    startDate: '',
    endDate: '',
    daysRemaining: 7,
    lastSeasonStage: 'bronze',
    lastSeasonReward: 0,
    isNewSeason: false
  };
}
