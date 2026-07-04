/**
 * 颜色主题常量
 * 与 HTML 原型保持一致的配色方案
 */

export class ColorTheme {
  /** 主色 - 紫 */
  static readonly PRIMARY: string = '#7c5cf0';

  /** 主色浅 - 浅紫 */
  static readonly PRIMARY_LIGHT: string = '#a78bfa';

  /** 强调色 - 粉 */
  static readonly ACCENT: string = '#ff6b9d';

  /** 成功色 - 青绿 */
  static readonly SUCCESS: string = '#00d9a3';

  /** 警告色 - 暖黄 */
  static readonly WARNING: string = '#ffc857';

  /** 危险色 - 粉红 */
  static readonly DANGER: string = '#ff5c7c';

  /** 页面背景 */
  static readonly BG: string = '#f5f3ff';

  /** 卡片背景 */
  static readonly CARD: string = '#ffffff';

  /** 主文字 */
  static readonly TEXT: string = '#2d2654';

  /** 次要文字 */
  static readonly TEXT_LIGHT: string = '#6b6585';

  /** 弱化文字 */
  static readonly TEXT_MUTED: string = '#b8b3d0';

  /** 分割线/边框 */
  static readonly BORDER: string = '#eceaf5';

  /** 浅紫背景 */
  static readonly BG_LIGHT: string = '#f8f7fc';

  /** 渐变 - 主按钮 */
  static readonly GRADIENT_PRIMARY: LinearGradient = {
    angle: 135,
    colors: [['#7c5cf0', 0], ['#a78bfa', 1]]
  };

  /** 渐变 - hero 背景 */
  static readonly GRADIENT_HERO: LinearGradient = {
    angle: 155,
    colors: [['#7c5cf0', 0], ['#a78bfa', 0.5], ['#ff6b9d', 1]]
  };

  /** 渐变 - 成功按钮 */
  static readonly GRADIENT_SUCCESS: LinearGradient = {
    angle: 135,
    colors: [['#00d9a3', 0], ['#00b88a', 1]]
  };

  /** 渐变 - 危险按钮 */
  static readonly GRADIENT_DANGER: LinearGradient = {
    angle: 135,
    colors: [['#ff6b9d', 0], ['#ff5c7c', 1]]
  };

  /** 渐变 - 庆祝区 */
  static readonly GRADIENT_CELEBRATE: LinearGradient = {
    angle: 155,
    colors: [['#7c5cf0', 0], ['#a78bfa', 0.5], ['#ff6b9d', 1]]
  };

  /** 阴影 - 卡片 */
  static readonly SHADOW_CARD: ShadowOptions = {
    radius: 20,
    color: 'rgba(124,92,240,0.06)',
    offsetX: 0,
    offsetY: 4
  };

  /** 阴影 - 大卡片 */
  static readonly SHADOW_CARD_LG: ShadowOptions = {
    radius: 30,
    color: 'rgba(124,92,240,0.1)',
    offsetX: 0,
    offsetY: 8
  };

  /** 阴影 - 按钮 */
  static readonly SHADOW_BTN: ShadowOptions = {
    radius: 24,
    color: 'rgba(124,92,240,0.35)',
    offsetX: 0,
    offsetY: 8
  };
}

/** 线性渐变接口 */
interface LinearGradient {
  angle: number;
  colors: [ResourceColor, number][];
}
