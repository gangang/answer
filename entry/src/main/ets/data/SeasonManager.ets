/**
 * 赛季管理 - 检测赛季切换，处理段位重置和奖励发放
 */
import { StageId, SEASON_START_DATE, SEASON_DURATION_DAYS } from '../utils/Constants';
import { SeasonInfo } from '../model/SeasonInfo';
import { getSeasonReward as getReward } from '../model/Stage';

/** 赛季日期范围接口 */
interface DateRange {
  start: string;
  end: string;
}

export class SeasonManager {
  private static readonly EPOCH_MS: number = new Date(SEASON_START_DATE + 'T00:00:00').getTime();
  private static readonly ONE_DAY_MS: number = 86400000;

  static getCurrentSeasonId(): number {
    const now = new Date().getTime();
    const diff = now - SeasonManager.EPOCH_MS;
    if (diff < 0) {
      return 1;
    }
    const days = Math.floor(diff / SeasonManager.ONE_DAY_MS);
    return Math.floor(days / SEASON_DURATION_DAYS) + 1;
  }

  static getSeasonDateRange(seasonId: number): DateRange {
    const startOffset = (seasonId - 1) * SEASON_DURATION_DAYS;
    const endOffset = seasonId * SEASON_DURATION_DAYS - 1;
    const start = new Date(SeasonManager.EPOCH_MS + startOffset * SeasonManager.ONE_DAY_MS);
    const end = new Date(SeasonManager.EPOCH_MS + endOffset * SeasonManager.ONE_DAY_MS);
    return {
      start: SeasonManager.formatDate(start),
      end: SeasonManager.formatDate(end)
    };
  }

  static getDaysRemaining(seasonId: number): number {
    const range = SeasonManager.getSeasonDateRange(seasonId);
    const now = new Date();
    now.setHours(0, 0, 0, 0);
    const end = new Date(range.end + 'T23:59:59');
    const diff = end.getTime() - now.getTime();
    return Math.max(0, Math.ceil(diff / SeasonManager.ONE_DAY_MS));
  }

  static checkSeason(storedSeasonId: number, lastSeasonStage: StageId = 'bronze'): SeasonInfo {
    const currentId = SeasonManager.getCurrentSeasonId();
    const isNew = currentId > storedSeasonId;
    const range = SeasonManager.getSeasonDateRange(currentId);
    const info = new SeasonInfo();
    info.seasonId = currentId;
    info.startDate = range.start;
    info.endDate = range.end;
    info.daysRemaining = SeasonManager.getDaysRemaining(currentId);
    info.lastSeasonStage = lastSeasonStage;
    info.lastSeasonReward = isNew ? getReward(lastSeasonStage) : 0;
    info.isNewSeason = isNew;
    return info;
  }

  static getSeasonReward(stage: StageId): number {
    return getReward(stage);
  }

  static formatDate(date: Date): string {
    const y = date.getFullYear();
    const m = String(date.getMonth() + 1).padStart(2, '0');
    const d = String(date.getDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
  }

  static getToday(): string {
    return SeasonManager.formatDate(new Date());
  }
}
