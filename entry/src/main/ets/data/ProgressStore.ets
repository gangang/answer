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

  async resetProgress(keepStats: boolean): Promise<UserProgress> {
    const old = await this.loadProgress();
    const fresh = createDefaultProgress();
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

  private mergeDefaults(progress: UserProgress): UserProgress {
    const def = createDefaultProgress();
    const result: UserProgress = {
      currentStage: progress.currentStage ?? def.currentStage,
      currentQuestionIndex: progress.currentQuestionIndex ?? def.currentQuestionIndex,
      unlockedStage: progress.unlockedStage ?? def.unlockedStage,
      totalCorrect: progress.totalCorrect ?? def.totalCorrect,
      totalWrong: progress.totalWrong ?? def.totalWrong,
      bestCombo: progress.bestCombo ?? def.bestCombo,
      reviveCards: progress.reviveCards ?? def.reviveCards,
      lastReviveDate: progress.lastReviveDate ?? def.lastReviveDate,
      lastShareDate: progress.lastShareDate ?? def.lastShareDate,
      selectedCategories: progress.selectedCategories ?? def.selectedCategories,
      stageCorrectCount: progress.stageCorrectCount ?? def.stageCorrectCount,
      currentCombo: progress.currentCombo ?? def.currentCombo,
      stageStartTime: progress.stageStartTime ?? def.stageStartTime,
      reviveUsedInStage: progress.reviveUsedInStage ?? def.reviveUsedInStage,
      bestComboInStage: progress.bestComboInStage ?? def.bestComboInStage,
      clearedStages: progress.clearedStages ?? def.clearedStages
    };
    return result;
  }
}
