/**
 * 我的 Tab - 用户信息 + 错题本/设置/关于
 */
import { router, AppStorageV2 } from '@kit.ArkUI';
import { ColorTheme } from '../utils/ColorTheme';
import { UserProgress, UserProfile } from '../model/UserProgress';
import { ProgressStore } from '../data/ProgressStore';
import { SettingsDialog } from '../components/SettingsDialog';
import { EditProfileDialog } from '../components/EditProfileDialog';
import { AboutDialog } from '../components/AboutDialog';

@ComponentV2
export struct MyTab {
  @Local progress: UserProgress = AppStorageV2.connect(UserProgress, 'progress', () => new UserProgress())!;
  @Local profile: UserProfile = AppStorageV2.connect(UserProfile, 'profile', () => new UserProfile())!;
  @Local statusBarHeight: number = AppStorage.get<number>('statusBarHeight') ?? 0;
  @Local showEdit: boolean = false;
  @Local showSettings: boolean = false;
  @Local showAbout: boolean = false;

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column() {
        Scroll() {
          Column() {
            // ====== 用户卡 ======
            Row({ space: 16 }) {
              Text(this.profile.avatar)
                .fontSize(28)
                .width(64)
                .height(64)
                .textAlign(TextAlign.Center)
                .borderRadius(32)
                .borderWidth(2.5)
                .borderColor('#d4c5fa')
                .backgroundColor('#9f86ee')

              Column() {
                Text(this.profile.name)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(ColorTheme.TEXT)
                  .margin({ bottom: 2 })
                Text('点击修改资料 ›')
                  .fontSize(12)
                  .fontColor(ColorTheme.TEXT_MUTED)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
            .padding({ left: 20, right: 20, top: 20, bottom: 20 })
            .borderRadius(20)
            .backgroundColor(ColorTheme.CARD)
            .shadow({ radius: 20, color: 'rgba(124,92,240,0.08)', offsetX: 0, offsetY: 4 })
            .margin({ left: 20, right: 20, top: 60, bottom: 12 })
            .onClick(() => { this.showEdit = true; })

            // ====== 统计条 ======
            Row({ space: 10 }) {
              Column({ space: 4 }) {
                Text('✅').fontSize(20)
                Text(`${this.progress.totalCorrect}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorTheme.TEXT)
                Text('累计答对').fontSize(10).fontColor(ColorTheme.TEXT_MUTED)
              }
              .layoutWeight(1)
              .padding({ top: 14, bottom: 14 })
              .borderRadius(16)
              .backgroundColor(ColorTheme.CARD)
              .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })

              Column({ space: 4 }) {
                Text('🔥').fontSize(20)
                Text(`${this.progress.bestCombo}`).fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorTheme.TEXT)
                Text('最高连击').fontSize(10).fontColor(ColorTheme.TEXT_MUTED)
              }
              .layoutWeight(1)
              .padding({ top: 14, bottom: 14 })
              .borderRadius(16)
              .backgroundColor(ColorTheme.CARD)
              .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })

              Column({ space: 4 }) {
                Text('🏆').fontSize(20)
                Text(`${this.progress.clearedStages.length}/6`).fontSize(18).fontWeight(FontWeight.Bold).fontColor(ColorTheme.TEXT)
                Text('已通关').fontSize(10).fontColor(ColorTheme.TEXT_MUTED)
              }
              .layoutWeight(1)
              .padding({ top: 14, bottom: 14 })
              .borderRadius(16)
              .backgroundColor(ColorTheme.CARD)
              .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })
            }
            .width('100%')
            .margin({ left: 20, right: 20, bottom: 14 })

            // ====== 功能列表 ======
            Column({ space: 10 }) {
              this.ListItem('📕', '错题本', '整理错题，针对性重练', () => {
                try {
                  router.pushUrl({ url: 'pages/WrongBookPage' });
                } catch (e) {
                  console.error(`router pushUrl failed: ${JSON.stringify(e)}`);
                }
              })
              this.ListItem('🏆', '历史赛季', '各赛季成绩与学习报告', () => {
                try {
                  router.pushUrl({ url: 'pages/SeasonHistoryPage' });
                } catch (e) {
                  console.error(`router pushUrl failed: ${JSON.stringify(e)}`);
                }
              })
              this.ListItem('⚙️', '设置', '分类选择 / 权限说明', () => {
                this.showSettings = true;
              })
              this.ListItem('ℹ️', '关于', '了解开窍一刻', () => {
                this.showAbout = true;
              })
            }
            .width('100%')
            .margin({ left: 20, right: 20 })
          }
          .width('100%')
        }
        .scrollBar(BarState.Off)
        .align(Alignment.TopStart)
        .layoutWeight(1)
        .width('100%')
      }
      .width('100%')
      .height('100%')

      SettingsDialog({
        show: this.showSettings,
        onClose: () => { this.showSettings = false; },
        onAbout: () => { this.showSettings = false; setTimeout(() => { this.showAbout = true; }, 200); }
      })
      EditProfileDialog({
        show: this.showEdit,
        currentName: this.profile.name,
        currentAvatar: this.profile.avatar,
        onClose: () => { this.showEdit = false; },
        onSave: (name: string, avatar: string) => {
          this.profile.name = name;
          this.profile.avatar = avatar;
          ProgressStore.getInstance().saveProfile(this.profile);
          this.showEdit = false;
        }
      })
      AboutDialog({ show: this.showAbout, onClose: () => { this.showAbout = false; } })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ColorTheme.BG)
  }

  @Builder
  ListItem(icon: string, title: string, sub: string, action: () => void) {
    Row({ space: 14 }) {
      Text(icon)
        .fontSize(18)
        .width(38)
        .height(38)
        .textAlign(TextAlign.Center)
        .borderRadius(11)
        .backgroundColor(ColorTheme.BG_LIGHT)

      Column() {
        Text(title)
          .fontSize(15)
          .fontWeight(FontWeight.Medium)
          .fontColor(ColorTheme.TEXT)
        Text(sub)
          .fontSize(12)
          .fontColor(ColorTheme.TEXT_MUTED)
          .margin({ top: 2 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('›')
        .fontSize(18)
        .fontColor(ColorTheme.TEXT_MUTED)
    }
    .width('100%')
    .padding({ left: 18, right: 18, top: 14, bottom: 14 })
    .borderRadius(18)
    .backgroundColor(ColorTheme.CARD)
    .shadow({ radius: 20, color: 'rgba(124,92,240,0.06)', offsetX: 0, offsetY: 4 })
    .onClick(() => action())
  }
}

export default MyTab;
