/**
 * 赛季管理 - 检测赛季切换，处理段位重置和奖励发放
 *
 * 赛季规则：
 * - 每周一个赛季，周一 00:00 重置
 * - 赛季 ID = 从起始日期起算的周数
 * - 赛季切换时：记录上赛季段位 → 计算奖励 → 重置段位进度 → 发放复活卡
 */
import { StageId, SEASON_START_DATE, SEASON_DURATION_DAYS } from '../utils/Constants';
import { SeasonInfo } from '../model/SeasonInfo';
import { SEASON_REWARDS } from '../model/Stage';

export class SeasonManager {
  /** 赛季起始日期 */
  private static readonly EPOCH = new Date(SEASON_START_DATE + 'T00:00:00');

  /**
   * 计算当前赛季 ID
   * 从起始日期（第一个周一）开始，每 7 天一个赛季
   */
  static getCurrentSeasonId(): number {
    const now = new Date();
    const diff = now.getTime() - this.EPOCH.getTime();
    if (diff < 0) {
      return 1; // 起始日期之前算第 1 赛季
    }
    const days = Math.floor(diff / (1000 * 60 * 60 * 24));
    return Math.floor(days / SEASON_DURATION_DAYS) + 1;
  }

  /**
   * 获取当前赛季的起止日期
   */
  static getSeasonDateRange(seasonId: number): { start: string; end: string } {
    const startOffset = (seasonId - 1) * SEASON_DURATION_DAYS;
    const endOffset = seasonId * SEASON_DURATION_DAYS - 1;
    const start = new Date(this.EPOCH.getTime() + startOffset * 24 * 60 * 60 * 1000);
    const end = new Date(this.EPOCH.getTime() + endOffset * 24 * 60 * 60 * 1000);
    return {
      start: this.formatDate(start),
      end: this.formatDate(end)
    };
  }

  /**
   * 距离当前赛季结束还有几天
   */
  static getDaysRemaining(seasonId: number): number {
    const range = this.getSeasonDateRange(seasonId);
    const now = new Date();
    now.setHours(0, 0, 0, 0);
    const end = new Date(range.end + 'T23:59:59');
    const diff = end.getTime() - now.getTime();
    return Math.max(0, Math.ceil(diff / (1000 * 60 * 60 * 24)));
  }

  /**
   * 检查是否进入新赛季
   * @param storedSeasonId 存储的上次赛季 ID
   * @returns 赛季信息（含 isNewSeason 标记）
   */
  static checkSeason(storedSeasonId: number, lastSeasonStage: StageId = 'bronze'): SeasonInfo {
    const currentId = this.getCurrentSeasonId();
    const isNew = currentId > storedSeasonId;
    const range = this.getSeasonDateRange(currentId);

    return {
      seasonId: currentId,
      startDate: range.start,
      endDate: range.end,
      daysRemaining: this.getDaysRemaining(currentId),
      lastSeasonStage: lastSeasonStage,
      lastSeasonReward: isNew ? SEASON_REWARDS[lastSeasonStage] : 0,
      isNewSeason: isNew
    };
  }

  /**
   * 获取赛季奖励（复活卡数）
   */
  static getSeasonReward(stage: StageId): number {
    return SEASON_REWARDS[stage] ?? 0;
  }

  /** 格式化日期 YYYY-MM-DD */
  static formatDate(date: Date): string {
    const y = date.getFullYear();
    const m = String(date.getMonth() + 1).padStart(2, '0');
    const d = String(date.getDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
  }

  /** 获取今天的日期字符串 */
  static getToday(): string {
    return this.formatDate(new Date());
  }
}
