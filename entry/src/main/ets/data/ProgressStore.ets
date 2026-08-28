/**
 * 用户进度存储 - 基于 Preferences 的持久化
 */
import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { UserProgress, UserProfile } from '../model/UserProgress';
import { SeasonInfo, SeasonHistory } from '../model/SeasonInfo';
import { AnswerRecord, parseAnswerRecords, parseMasteredIds } from '../model/AnswerRecord';
import { PREFS_NAME, KEY_USER_PROFILE, KEY_USER_PROGRESS, KEY_SEASON_INFO, KEY_SEASON_HISTORIES, KEY_ANSWER_RECORDS, KEY_MASTERED_IDS } from '../utils/Constants';

/** 已掌握 ID 持久化结构 */
interface MasteredIdsPayload {
  ids: string[];
}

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

  async loadProfile(): Promise<UserProfile> {
    if (!this.prefs) return new UserProfile();
    try {
      const json = await this.prefs.get(KEY_USER_PROFILE, '');
      if (typeof json === 'string' && json.length > 0) {
        return UserProfile.fromJson(json);
      }
    } catch (e) {
      console.error(`[ProgressStore] Load profile failed: ${JSON.stringify(e)}`);
    }
    return new UserProfile();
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

  async loadProgress(): Promise<UserProgress> {
    if (!this.prefs) return new UserProgress();
    try {
      const json = await this.prefs.get(KEY_USER_PROGRESS, '');
      if (typeof json === 'string' && json.length > 0) {
        return UserProgress.fromJson(json);
      }
    } catch (e) {
      console.error(`[ProgressStore] Load progress failed: ${JSON.stringify(e)}`);
    }
    return new UserProgress();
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

  async loadSeasonInfo(): Promise<SeasonInfo> {
    if (!this.prefs) return new SeasonInfo();
    try {
      const json = await this.prefs.get(KEY_SEASON_INFO, '');
      if (typeof json === 'string' && json.length > 0) {
        return SeasonInfo.fromJson(json);
      }
    } catch (e) {
      console.error(`[ProgressStore] Load season failed: ${JSON.stringify(e)}`);
    }
    return new SeasonInfo();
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

  async loadSeasonHistories(): Promise<SeasonHistory[]> {
    if (!this.prefs) return [];
    try {
      const json = await this.prefs.get(KEY_SEASON_HISTORIES, '');
      if (typeof json === 'string' && json.length > 0) {
        return SeasonHistory.fromJsonArray(json);
      }
    } catch (e) {
      console.error(`[ProgressStore] Load season histories failed: ${JSON.stringify(e)}`);
    }
    return [];
  }

  async saveSeasonHistories(histories: SeasonHistory[]): Promise<void> {
    if (!this.prefs) return;
    try {
      await this.prefs.put(KEY_SEASON_HISTORIES, JSON.stringify(histories));
      await this.prefs.flush();
    } catch (e) {
      console.error(`[ProgressStore] Save season histories failed: ${JSON.stringify(e)}`);
    }
  }

  async loadAnswerRecords(): Promise<AnswerRecord[]> {
    if (!this.prefs) return [];
    try {
      const json = await this.prefs.get(KEY_ANSWER_RECORDS, '');
      if (typeof json === 'string' && json.length > 0) {
        return parseAnswerRecords(json);
      }
    } catch (e) {
      console.error(`[ProgressStore] Load answer records failed: ${JSON.stringify(e)}`);
    }
    return [];
  }

  async saveAnswerRecords(records: AnswerRecord[]): Promise<void> {
    if (!this.prefs) return;
    try {
      await this.prefs.put(KEY_ANSWER_RECORDS, JSON.stringify(records));
      await this.prefs.flush();
    } catch (e) {
      console.error(`[ProgressStore] Save answer records failed: ${JSON.stringify(e)}`);
    }
  }

  async loadMasteredIds(): Promise<string[]> {
    if (!this.prefs) return [];
    try {
      const json = await this.prefs.get(KEY_MASTERED_IDS, '');
      if (typeof json === 'string' && json.length > 0) {
        return parseMasteredIds(json);
      }
    } catch (e) {
      console.error(`[ProgressStore] Load mastered ids failed: ${JSON.stringify(e)}`);
    }
    return [];
  }

  async saveMasteredIds(ids: string[]): Promise<void> {
    if (!this.prefs) return;
    try {
      const data: MasteredIdsPayload = { ids: ids };
      await this.prefs.put(KEY_MASTERED_IDS, JSON.stringify(data));
      await this.prefs.flush();
    } catch (e) {
      console.error(`[ProgressStore] Save mastered ids failed: ${JSON.stringify(e)}`);
    }
  }

  async resetProgress(keepStats: boolean): Promise<UserProgress> {
    const old = await this.loadProgress();
    const fresh = new UserProgress();
    if (keepStats) {
      fresh.totalCorrect = old.totalCorrect;
      fresh.totalWrong = old.totalWrong;
      fresh.bestCombo = old.bestCombo;
      fresh.reviveCards = old.reviveCards;
      fresh.lastReviveDate = old.lastReviveDate;
      fresh.lastShareDate = old.lastShareDate;
      fresh.selectedCategories = old.selectedCategories;
    }
    await this.saveProgress(fresh);
    return fresh;
  }
}
