import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { QuestionRepository } from '../data/QuestionRepository';
import { ProgressStore } from '../data/ProgressStore';
import { SeasonManager } from '../data/SeasonManager';
import { createDefaultProgress, createDefaultProfile } from '../model/UserProgress';
import { StageId } from '../utils/Constants';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'AnswerApp', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }

    this.initData();
  }

  private async initData(): Promise<void> {
    const progressStore = ProgressStore.getInstance(this.context);
    await progressStore.init();

    let profile = await progressStore.loadProfile();
    if (!profile.name) {
      profile = createDefaultProfile();
      await progressStore.saveProfile(profile);
    }

    let progress = await progressStore.loadProgress();

    const today = SeasonManager.getToday();
    if (progress.lastReviveDate !== today) {
      progress.reviveCards += 1;
      progress.lastReviveDate = today;
    }

    let seasonInfo = await progressStore.loadSeasonInfo();
    const currentSeasonId = SeasonManager.getCurrentSeasonId();

    if (seasonInfo.seasonId < currentSeasonId) {
      const lastStage = progress.currentStage;
      const reward = SeasonManager.getSeasonReward(lastStage);
      seasonInfo = SeasonManager.checkSeason(seasonInfo.seasonId, lastStage);
      progress = await progressStore.resetProgress(true);
      progress.reviveCards += reward;
      progress.stageStartTime = Date.now();
      await progressStore.saveProgress(progress);
      await progressStore.saveSeasonInfo(seasonInfo);
    } else {
      seasonInfo.daysRemaining = SeasonManager.getDaysRemaining(currentSeasonId);
      seasonInfo.isNewSeason = false;
    }

    const questionRepo = QuestionRepository.getInstance(this.context);
    await questionRepo.load();

    AppStorage.setOrCreate('profile', profile);
    AppStorage.setOrCreate('progress', progress);
    AppStorage.setOrCreate('seasonInfo', seasonInfo);

    hilog.info(DOMAIN, 'AnswerApp', 'App initialized: %d questions, season S%d', questionRepo.getCount(), currentSeasonId);
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'AnswerApp', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/HomePage', async (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'AnswerApp', 'Failed to load content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'AnswerApp', 'Succeeded in loading content.');
      await this.setupWindow(windowStage);
    });
  }

  private async setupWindow(windowStage: window.WindowStage): Promise<void> {
    try {
      const mainWin = await windowStage.getMainWindow();
      await mainWin.setWindowLayoutFullScreen(true);
      await mainWin.setWindowSystemBarProperties({
        statusBarContentColor: '#ffffff',
        isStatusBarLightIcon: true
      });
      const sysAvoid = mainWin.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM);
      AppStorage.setOrCreate('statusBarHeight', px2vp(sysAvoid.topRect.height));
      const navAvoid = mainWin.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR);
      AppStorage.setOrCreate('navBarHeight', px2vp(navAvoid.bottomRect.height));
    } catch (err) {
      hilog.error(DOMAIN, 'AnswerApp', 'Failed to setup window. Cause: %{public}s', JSON.stringify(err));
    }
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
