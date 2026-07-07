/**
 * 颜色工具 - 两个 hex 颜色之间线性插值
 * 用于首页顶部栏滚动渐变
 */

export class ColorUtil {
  static lerpColor(c1: string, c2: string, t: number): string {
    if (t <= 0) return c1;
    if (t >= 1) return c2;
    const r1 = ColorUtil.channel(c1, 0);
    const g1 = ColorUtil.channel(c1, 2);
    const b1 = ColorUtil.channel(c1, 4);
    const r2 = ColorUtil.channel(c2, 0);
    const g2 = ColorUtil.channel(c2, 2);
    const b2 = ColorUtil.channel(c2, 4);
    const r = Math.round(r1 + (r2 - r1) * t);
    const g = Math.round(g1 + (g2 - g1) * t);
    const b = Math.round(b1 + (b2 - b1) * t);
    return '#' + ColorUtil.toHex(r) + ColorUtil.toHex(g) + ColorUtil.toHex(b);
  }

  private static channel(hex: string, start: number): number {
    return parseInt(hex.substring(start + 1, start + 3), 16);
  }

  private static toHex(n: number): string {
    const s = n.toString(16);
    return s.length === 1 ? '0' + s : s;
  }
}
