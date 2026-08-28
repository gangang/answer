import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window, AppStorageV2 } from '@kit.ArkUI';
import { QuestionRepository } from '../data/QuestionRepository';
import { ProgressStore } from '../data/ProgressStore';
import { ProgressManager } from '../data/ProgressManager';
import { SeasonManager } from '../data/SeasonManager';
import { UserProgress, UserProfile } from '../model/UserProgress';
import { SeasonInfo, SeasonHistory } from '../model/SeasonInfo';
import { StageId } from '../utils/Constants';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT);
    } catch (err) {
      hilog.error(DOMAIN, 'AnswerApp', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }

    // 尽早同步创建数据层单例（仅持有 context，不做 IO）：
    // Index 的 Tabs preloadItems 会在启动时预创建练习/我的 Tab，
    // 其组件初始化会调用无参 getInstance()，若单例未建会拿到 null 导致题量统计失败
    QuestionRepository.getInstance(this.context);
    ProgressStore.getInstance(this.context);

    this.initData();
  }

  private async initData(): Promise<void> {
    const progressStore = ProgressStore.getInstance(this.context);
    await progressStore.init();

    let profile = await progressStore.loadProfile();
    if (!profile.name) {
      profile = new UserProfile();
      await progressStore.saveProfile(profile);
    }

    let progress = await progressStore.loadProgress();

    ProgressManager.getInstance().grantDailyReviveIfNeeded(progress);

    let seasonInfo = await progressStore.loadSeasonInfo();
    const currentSeasonId = SeasonManager.getCurrentSeasonId();

    // 不等即赛季切换：正常推进（旧 < 新）或历法回拨/存量迁移（旧 > 新，如 7 天历法升级 30 天历法）
    if (seasonInfo.seasonId !== currentSeasonId) {
      const lastStage = progress.currentStage;
      const reward = SeasonManager.getSeasonReward(lastStage);
      // 正常推进时记录上赛季成绩到历史；回拨迁移不记，避免把被多次重置的旧数据写成脏历史
      if (seasonInfo.seasonId < currentSeasonId) {
        const histories = await progressStore.loadSeasonHistories();
        const history = new SeasonHistory();
        history.seasonId = seasonInfo.seasonId;
        history.finalStage = lastStage;
        history.totalCorrect = progress.totalCorrect - progress.seasonStartCorrect;
        history.bestCombo = progress.bestCombo;
        history.completed = progress.clearedStages.includes('king');
        histories.push(history);
        await progressStore.saveSeasonHistories(histories);
      }
      seasonInfo = SeasonManager.checkSeason(seasonInfo.seasonId, lastStage);
      progress = await progressStore.resetProgress(true);
      progress.reviveCards += reward;
      progress.stageStartTime = Date.now();
      progress.seasonStartCorrect = progress.totalCorrect; // 重置"本赛季答对"基准
      await progressStore.saveProgress(progress);
      await progressStore.saveSeasonInfo(seasonInfo);
    } else {
      seasonInfo.daysRemaining = SeasonManager.getDaysRemaining(currentSeasonId);
      seasonInfo.isNewSeason = false;
    }

    const questionRepo = QuestionRepository.getInstance(this.context);
    await questionRepo.load(currentSeasonId);

    // 注入 AppStorageV2 共享实例（Page 通过 AppStorageV2.connect 拿同一实例，@Trace 字段变化自动跨页同步）
    const sharedProfile = AppStorageV2.connect(UserProfile, 'profile', () => new UserProfile())!;
    sharedProfile.loadFrom(profile);

    const sharedProgress = AppStorageV2.connect(UserProgress, 'progress', () => new UserProgress())!;
    sharedProgress.loadFrom(progress);
    sharedProgress.finishLoading();

    const sharedSeason = AppStorageV2.connect(SeasonInfo, 'seasonInfo', () => new SeasonInfo())!;
    sharedSeason.loadFrom(seasonInfo);

    hilog.info(DOMAIN, 'AnswerApp', 'App initialized: %d questions, season S%d', questionRepo.getCount(), currentSeasonId);
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'AnswerApp', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', async (err) => {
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
