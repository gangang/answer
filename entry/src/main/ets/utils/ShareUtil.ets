/**
 * 分享工具 - 组件截图、系统分享、保存相册
 *
 * 依赖 API（HarmonyOS NEXT API 12+，签名依据本机 SDK .d.ts）：
 * - componentSnapshot.get        @kit.ArkUI
 * - systemShare.SharedData/ShareController.show   @kit.ShareKit
 * - photoAccessHelper.showAssetsCreationDialog    @ohos.file.photoAccessHelper
 * - image.createImagePacker      @kit.ImageKit
 * - fileIo / fileUri             @kit.CoreFileKit
 *
 * 关键点：
 * - 图片文件走 SharedData 的 uri 字段（file:// uri），不是 content
 * - controller.show()，不是 share()
 * - 保存相册用 showAssetsCreationDialog(srcFileUris, configs)，图片数据通过 srcFileUris 传
 */
import { componentSnapshot, promptAction } from '@kit.ArkUI';
import { image } from '@kit.ImageKit';
import { fileIo as fs, fileUri } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import photoAccessHelper from '@ohos.file.photoAccessHelper';
import { systemShare } from '@kit.ShareKit';

export class ShareUtil {
  /** 截图指定 id 的组件，返回 PixelMap */
  static async capture(componentId: string): Promise<image.PixelMap | null> {
    try {
      return await componentSnapshot.get(componentId);
    } catch (e) {
      console.error(`[ShareUtil] capture failed: ${JSON.stringify(e)}`);
      return null;
    }
  }

  /** PixelMap 写成临时 PNG 文件并返回 file:// uri */
  static async pixelMapToUri(pixelMap: image.PixelMap, context: common.UIAbilityContext): Promise<string | null> {
    try {
      const filePath: string = `${context.cacheDir}/share_${Date.now()}.png`;
      const packer: image.ImagePacker = image.createImagePacker();
      try {
        const options: image.PackingOption = { format: 'image/png', quality: 100 };
        const buffer: ArrayBuffer = await packer.packing(pixelMap, options);
        const file: fs.File = await fs.open(filePath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        try {
          await fs.write(file.fd, buffer);
        } finally {
          await fs.close(file);
        }
      } finally {
        await packer.release();
      }
      return fileUri.getUriFromPath(filePath);
    } catch (e) {
      console.error(`[ShareUtil] pixelMapToUri failed: ${JSON.stringify(e)}`);
      return null;
    }
  }

  /** 调起系统分享面板分享图片 */
  static async shareImage(context: common.UIAbilityContext, pixelMap: image.PixelMap): Promise<boolean> {
    try {
      const uri = await ShareUtil.pixelMapToUri(pixelMap, context);
      if (!uri) return false;
      const sharedData = new systemShare.SharedData({
        utd: 'general.png',
        uri: uri,
        title: '开窍一刻通关成就',
        description: '来自开窍一刻'
      });
      const controller = new systemShare.ShareController(sharedData);
      await controller.show(context, {
        previewMode: systemShare.SharePreviewMode.DETAIL,
        selectionMode: systemShare.SelectionMode.SINGLE
      });
      return true;
    } catch (e) {
      console.error(`[ShareUtil] shareImage failed: ${JSON.stringify(e)}`);
      return false;
    }
  }

  /** 保存图片到系统相册（弹系统保存确认框，无需权限声明） */
  static async saveToGallery(context: common.UIAbilityContext, pixelMap: image.PixelMap): Promise<boolean> {
    try {
      const uri = await ShareUtil.pixelMapToUri(pixelMap, context);
      if (!uri) return false;
      const helper = photoAccessHelper.getPhotoAccessHelper(context);
      const configs: photoAccessHelper.PhotoCreationConfig[] = [{
        title: `开窍一刻_${Date.now()}`,
        fileNameExtension: 'png',
        photoType: photoAccessHelper.PhotoType.IMAGE,
        subtype: photoAccessHelper.PhotoSubtype.DEFAULT
      }];
      await helper.showAssetsCreationDialog([uri], configs);
      return true;
    } catch (e) {
      console.error(`[ShareUtil] saveToGallery failed: ${JSON.stringify(e)}`);
      return false;
    }
  }

  /** 截图并保存到相册，自带 toast 反馈 */
  static async captureAndSave(context: common.UIAbilityContext, componentId: string): Promise<boolean> {
    const pixelMap = await ShareUtil.capture(componentId);
    if (!pixelMap) {
      promptAction.showToast({ message: '截图失败', duration: 2000 });
      return false;
    }
    try {
      const ok: boolean = await ShareUtil.saveToGallery(context, pixelMap);
      promptAction.showToast({ message: ok ? '已保存到相册' : '保存失败', duration: 2000 });
      return ok;
    } finally {
      await pixelMap.release();
    }
  }

  /** 截图并调起系统分享面板；分享不可用时降级保存到相册 */
  static async captureAndShare(context: common.UIAbilityContext, componentId: string): Promise<boolean> {
    const pixelMap = await ShareUtil.capture(componentId);
    if (!pixelMap) {
      promptAction.showToast({ message: '截图失败', duration: 2000 });
      return false;
    }
    try {
      const ok: boolean = await ShareUtil.shareImage(context, pixelMap);
      if (!ok) {
        const saved: boolean = await ShareUtil.saveToGallery(context, pixelMap);
        promptAction.showToast({
          message: saved ? '系统分享不可用，已保存到相册' : '分享失败',
          duration: 2000
        });
      }
      return ok;
    } finally {
      await pixelMap.release();
    }
  }
}
