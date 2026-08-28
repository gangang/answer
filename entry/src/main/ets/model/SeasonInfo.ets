/**
 * 赛季数据模型（V2: @ObservedV2 + @Trace）
 */
import { StageId } from '../utils/Constants';

/** JSON 反序列化数据接口 */
interface SeasonInfoData {
  seasonId?: number;
  startDate?: string;
  endDate?: string;
  daysRemaining?: number;
  lastSeasonStage?: StageId;
  lastSeasonReward?: number;
  isNewSeason?: boolean;
}

/** 当前赛季信息 */
@ObservedV2
export class SeasonInfo {
  /** 赛季编号 S1=1, S2=2... */
  @Trace seasonId: number = 1;
  /** 赛季开始日期 YYYY-MM-DD */
  @Trace startDate: string = '';
  /** 赛季结束日期 YYYY-MM-DD */
  @Trace endDate: string = '';
  /** 剩余天数 */
  @Trace daysRemaining: number = 7;
  /** 上赛季最终段位 */
  @Trace lastSeasonStage: StageId = 'bronze';
  /** 上赛季奖励复活卡数 */
  @Trace lastSeasonReward: number = 0;
  /** 是否是新赛季首次打开（需要弹窗） */
  @Trace isNewSeason: boolean = false;

  /** 从 JSON 字符串反序列化为 @ObservedV2 实例 */
  static fromJson(json: string): SeasonInfo {
    const s = new SeasonInfo();
    if (json) {
      const obj = JSON.parse(json) as SeasonInfoData;
      if (obj) {
        s.seasonId = obj.seasonId ?? 1;
        s.startDate = obj.startDate ?? '';
        s.endDate = obj.endDate ?? '';
        s.daysRemaining = obj.daysRemaining ?? 7;
        s.lastSeasonStage = obj.lastSeasonStage ?? 'bronze';
        s.lastSeasonReward = obj.lastSeasonReward ?? 0;
        s.isNewSeason = obj.isNewSeason ?? false;
      }
    }
    return s;
  }

  /** 从另一个实例拷贝字段（用于 AppStorageV2 共享实例初始化） */
  loadFrom(other: SeasonInfo): void {
    this.seasonId = other.seasonId;
    this.startDate = other.startDate;
    this.endDate = other.endDate;
    this.daysRemaining = other.daysRemaining;
    this.lastSeasonStage = other.lastSeasonStage;
    this.lastSeasonReward = other.lastSeasonReward;
    this.isNewSeason = other.isNewSeason;
  }
}

/** 赛季历史记录 */
@ObservedV2
export class SeasonHistory {
  /** 赛季编号 */
  @Trace seasonId: number = 0;
  /** 最终段位 */
  @Trace finalStage: StageId = 'bronze';
  /** 该赛季答对总数 */
  @Trace totalCorrect: number = 0;
  /** 该赛季最高连击 */
  @Trace bestCombo: number = 0;
  /** 是否通关王者 */
  @Trace completed: boolean = false;

  /** 从 JSON 数组反序列化为 SeasonHistory 实例列表 */
  static fromJsonArray(json: string): SeasonHistory[] {
    const arr = JSON.parse(json) as SeasonHistoryData[];
    const list: SeasonHistory[] = [];
    if (arr) {
      for (const item of arr) {
        const h = new SeasonHistory();
        h.seasonId = item?.seasonId ?? 0;
        h.finalStage = item?.finalStage ?? 'bronze';
        h.totalCorrect = item?.totalCorrect ?? 0;
        h.bestCombo = item?.bestCombo ?? 0;
        h.completed = item?.completed ?? false;
        list.push(h);
      }
    }
    return list;
  }
}

/** 赛季历史 JSON 反序列化数据接口 */
interface SeasonHistoryData {
  seasonId?: number;
  finalStage?: StageId;
  totalCorrect?: number;
  bestCombo?: number;
  completed?: boolean;
}
