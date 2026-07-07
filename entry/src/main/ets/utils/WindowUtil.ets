/**
 * 窗口工具 - 状态栏字色切换
 */
import { window } from '@kit.ArkUI';
import { common } from '@kit.AbilityKit';

export class WindowUtil {
  static async setStatusBarColor(context: common.UIAbilityContext, color: string): Promise<void> {
    try {
      const win = await window.getLastWindow(context);
      await win.setWindowSystemBarProperties({ statusBarContentColor: color });
    } catch (e) {
      console.error(`[WindowUtil] setStatusBarColor failed: ${JSON.stringify(e)}`);
    }
  }
}
