/**
 * 用户进度存储 - 基于 Preferences 的持久化
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { UserProgress, UserProfile, createDefaultProgress, createDefaultProfile } from '../model/UserProgress';
import { SeasonInfo, createDefaultSeasonInfo } from '../model/SeasonInfo';
import { PREFS_NAME, KEY_USER_PROFILE, KEY_USER_PROGRESS, KEY_SEASON_INFO } from '../utils/Constants';

export class ProgressStore {
  private static instance: ProgressStore | null = null;
  private prefs: preferences.Preferences | null = null;
  private context: common.UIAbilityContext;

  private constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  static getInstance(context?: common.UIAbilityContext): ProgressStore {
    if (!ProgressStore.instance && context) {
      ProgressStore.instance = new ProgressStore(context);
    }
    return ProgressStore.instance!;
  }

  /** 初始化 Preferences */
  async init(): Promise<void> {
    if (this.prefs) {
      return;
    }
    try {
      this.prefs = await preferences.getPreferences(this.context, PREFS_NAME);
      console.info('[ProgressStore] Preferences initialized');
    } catch (e) {
      console.error(`[ProgressStore] Init failed: ${JSON.stringify(e)}`);
    }
  }

  // ====== 用户资料 ======

  async loadProfile(): Promise<UserProfile> {
    if (!this.prefs) return createDefaultProfile();
    try {
      const json = await this.prefs.get(KEY_USER_PROFILE, '');
      if (typeof json === 'string' && json.length > 0) {
        return JSON.parse(json) as UserProfile;
      }
    } catch (e) {
      console.error(`[ProgressStore] Load profile failed: ${JSON.stringify(e)}`);
    }
    return createDefaultProfile();
  }

  async saveProfile(profile: UserProfile): Promise<void> {
    if (!this.prefs) return;
    try {
      await this.prefs.put(KEY_USER_PROFILE, JSON.stringify(profile));
      await this.prefs.flush();
    } catch (e) {
      console.error(`[ProgressStore] Save profile failed: ${JSON.stringify(e)}`);
    }
  }

  // ====== 用户进度 ======

  async loadProgress(): Promise<UserProgress> {
    if (!this.prefs) return createDefaultProgress();
    try {
      const json = await this.prefs.get(KEY_USER_PROGRESS, '');
      if (typeof json === 'string' && json.length > 0) {
        const progress = JSON.parse(json) as UserProgress;
        return this.mergeDefaults(progress);
      }
    } catch (e) {
      console.error(`[ProgressStore] Load progress failed: ${JSON.stringify(e)}`);
    }
    return createDefaultProgress();
  }

  async saveProgress(progress: UserProgress): Promise<void> {
    if (!this.prefs) return;
    try {
      await this.prefs.put(KEY_USER_PROGRESS, JSON.stringify(progress));
      await this.prefs.flush();
    } catch (e) {
      console.error(`[ProgressStore] Save progress failed: ${JSON.stringify(e)}`);
    }
  }

  // ====== 赛季信息 ======

  async loadSeasonInfo(): Promise<SeasonInfo> {
    if (!this.prefs) return createDefaultSeasonInfo();
    try {
      const json = await this.prefs.get(KEY_SEASON_INFO, '');
      if (typeof json === 'string' && json.length > 0) {
        return JSON.parse(json) as SeasonInfo;
      }
    } catch (e) {
      console.error(`[ProgressStore] Load season failed: ${JSON.stringify(e)}`);
    }
    return createDefaultSeasonInfo();
  }

  async saveSeasonInfo(info: SeasonInfo): Promise<void> {
    if (!this.prefs) return;
    try {
      await this.prefs.put(KEY_SEASON_INFO, JSON.stringify(info));
      await this.prefs.flush();
    } catch (e) {
      console.error(`[ProgressStore] Save season failed: ${JSON.stringify(e)}`);
    }
  }

  // ====== 辅助 ======

  /** 重置进度（赛季切换时调用） */
  async resetProgress(keepStats: boolean): Promise<UserProgress> {
    const old = await this.loadProgress();
    const fresh = createDefaultProgress();
    if (keepStats) {
      // 累计统计保留，段位进度重置
      fresh.totalCorrect = old.totalCorrect;
      fresh.totalWrong = old.totalWrong;
      fresh.bestCombo = old.bestCombo;
      fresh.reviveCards = old.reviveCards; // 复活卡不重置
      fresh.lastReviveDate = old.lastReviveDate;
      fresh.lastShareDate = old.lastShareDate;
      fresh.selectedCategories = old.selectedCategories;
    }
    await this.saveProgress(fresh);
    return fresh;
  }

  /** 合并默认值，防止旧数据缺字段 */
  private mergeDefaults(progress: UserProgress): UserProgress {
    const def = createDefaultProgress();
    return { ...def, ...progress };
  }
}
