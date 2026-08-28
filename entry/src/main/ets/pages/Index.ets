/**
 * 主页 - 底部 Tab 容器（闯关 / 练习 / 我的）
 */
import { WindowUtil } from '../utils/WindowUtil';
import { ColorTheme } from '../utils/ColorTheme';
import { common } from '@kit.AbilityKit';
import { HomeTab } from '../components/HomeTab';
import { PracticeTab } from '../components/PracticeTab';
import { MyTab } from '../components/MyTab';

@Entry
@ComponentV2
struct Index {
  @Local currentTab: number = 0;
  @Local navBarHeight: number = AppStorage.get<number>('navBarHeight') ?? 0;
  private tabsController: TabsController = new TabsController();

  /** Tabs 挂载后预创建"练习/我的" TabContent，避免懒加载时序问题
   *（切换时才创建会拿不到 Tabs 尺寸约束，导致内容块塌陷被 Stack 居中） */
  private preloadTabs(): void {
    try {
      const p: Promise<void> | undefined = this.tabsController.preloadItems([1, 2]);
      if (p) {
        p.catch((err: Object) => {
          console.error(`[Index] preloadItems failed: ${JSON.stringify(err)}`);
        });
      }
    } catch (e) {
      console.error(`[Index] preloadItems threw: ${JSON.stringify(e)}`);
    }
  }

  onPageShow(): void {
    this.updateStatusBar();
  }

  /** 首页 Tab 顶部为渐变紫底用白色状态栏字；练习/我的浅底用深色字 */
  private updateStatusBar(): void {
    WindowUtil.setStatusBarColor(getContext(this) as common.UIAbilityContext,
      this.currentTab === 0 ? '#ffffff' : ColorTheme.TEXT);
  }

  @Builder
  TabBarBuilder(title: string, icon: string, index: number) {
    Column({ space: 2 }) {
      Text(icon)
        .fontSize(22)
        .opacity(this.currentTab === index ? 1 : 0.55)
      Text(title)
        .fontSize(11)
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.currentTab === index ? ColorTheme.PRIMARY : ColorTheme.TEXT_MUTED)
    }
    .padding({ top: 6, bottom: 6 })
  }

  build() {
    Tabs({ barPosition: BarPosition.End, index: this.currentTab, controller: this.tabsController }) {
      TabContent() {
        HomeTab()
      }
      .tabBar(this.TabBarBuilder('闯关', '🗺️', 0))

      TabContent() {
        PracticeTab()
      }
      .tabBar(this.TabBarBuilder('练习', '✏️', 1))

      TabContent() {
        MyTab()
      }
      .tabBar(this.TabBarBuilder('我的', '👤', 2))
    }
    .scrollable(true)
    .onAttach(() => { this.preloadTabs(); })
    .barMode(BarMode.Fixed)
    .barWidth('100%')
    .barHeight(56 + this.navBarHeight)
    .onChange((index: number) => {
      this.currentTab = index;
      this.updateStatusBar();
    })
    .width('100%')
    .height('100%')
    .backgroundColor(ColorTheme.BG)
  }
}

export default Index;
