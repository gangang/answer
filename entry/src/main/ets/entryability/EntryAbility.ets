import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { QuestionRepository } from '../data/QuestionRepository';
import { ProgressStore } from '../data/ProgressStore';
import { SeasonManager } from '../data/SeasonManager';
import { createDefaultProgress, createDefaultProfile, UserProgress, UserProfile } from '../model/UserProgress';
import { createDefaultSeasonInfo, SeasonInfo } from '../model/SeasonInfo';
import { StageId } from '../utils/Constants';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'AnswerApp', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }

    // ====== 初始化数据层 ======
    const progressStore = ProgressStore.getInstance(this.context);
    await progressStore.init();

    // 加载用户资料
    let profile = await progressStore.loadProfile();
    if (!profile.name) {
      profile = createDefaultProfile();
      await progressStore.saveProfile(profile);
    }

    // 加载用户进度
    let progress = await progressStore.loadProgress();

    // 检查每日复活卡
    const today = SeasonManager.getToday();
    if (progress.lastReviveDate !== today) {
      progress.reviveCards += 1; // DAILY_REVIVE_CARDS
      progress.lastReviveDate = today;
    }

    // 检查赛季
    let seasonInfo = await progressStore.loadSeasonInfo();
    const currentSeasonId = SeasonManager.getCurrentSeasonId();

    if (seasonInfo.seasonId < currentSeasonId) {
      // 新赛季
      const lastStage = progress.currentStage;
      const reward = SeasonManager.getSeasonReward(lastStage);
      seasonInfo = SeasonManager.checkSeason(seasonInfo.seasonId, lastStage);
      // 重置进度
      progress = await progressStore.resetProgress(true);
      progress.reviveCards += reward;
      progress.stageStartTime = Date.now();
      await progressStore.saveProgress(progress);
      await progressStore.saveSeasonInfo(seasonInfo);
    } else {
      seasonInfo.daysRemaining = SeasonManager.getDaysRemaining(currentSeasonId);
      seasonInfo.isNewSeason = false;
    }

    // 预加载题库
    const questionRepo = QuestionRepository.getInstance(this.context);
    await questionRepo.load();

    // 写入 AppStorage
    AppStorage.setOrCreate('profile', profile);
    AppStorage.setOrCreate('progress', progress);
    AppStorage.setOrCreate('seasonInfo', seasonInfo);

    hilog.info(DOMAIN, 'AnswerApp', 'App initialized: %d questions, season S%d', questionRepo.getCount(), currentSeasonId);
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'AnswerApp', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/HomePage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'AnswerApp', 'Failed to load content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'AnswerApp', 'Succeeded in loading content.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'AnswerApp', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'AnswerApp', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'AnswerApp', 'Ability onBackground');
  }
}
