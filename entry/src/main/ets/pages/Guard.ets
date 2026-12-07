/**
 * 乘隙 TOEIC · 自律守护
 * 任务未达成时限制指定应用（勾选清单）+ 拦截方式说明 + 今日状态
 * 平台边界：第三方应用无法硬禁其他应用，V1 采用「系统限额引导 + 检测提醒」
 */
import { common } from '@kit.AbilityKit';
import { notificationManager } from '@kit.NotificationKit';
import { GuardConfig, GUARD_CANDIDATES, DEFAULT_GUARD } from '../model/GoalModel';
import { saveGuard, TodayProgress } from '../data/AppStore';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from '../views/GlowBg';

interface GuardAppItem {
  name: string;
  checked: boolean;
}

@Entry
@Component
struct Guard {
  @StorageLink('guardInfo') guard: GuardConfig = DEFAULT_GUARD;
  @StorageLink('todayProgress') progress: TodayProgress = { date: '', doneMinutes: 0 };

  @State guardEnabled: boolean = DEFAULT_GUARD.enabled;
  @State thresholdPercent: number = DEFAULT_GUARD.thresholdPercent;
  @State appList: GuardAppItem[] = [];
  @State todayDone: number = DEFAULT_GUARD.todayDoneMinutes;
  @State todayTotal: number = DEFAULT_GUARD.todayTotalMinutes;
  @State blockedCount: number = DEFAULT_GUARD.blockedCount;

  aboutToAppear(): void {
    this.guardEnabled = this.guard.enabled;
    this.thresholdPercent = this.guard.thresholdPercent;
    this.todayDone = this.guard.todayDoneMinutes;
    this.todayTotal = this.guard.todayTotalMinutes;
    this.blockedCount = this.guard.blockedCount;
    const items: GuardAppItem[] = [];
    for (const name of GUARD_CANDIDATES) {
      items.push({ name: name, checked: this.guard.blockedApps.indexOf(name) >= 0 });
    }
    this.appList = items;
  }

  private toggleApp(name: string): void {
    const items: GuardAppItem[] = [];
    for (const item of this.appList) {
      if (item.name === name) {
        items.push({ name: item.name, checked: !item.checked });
      } else {
        items.push(item);
      }
    }
    this.appList = items;
  }

  private checkedCount(): number {
    let count: number = 0;
    for (const item of this.appList) {
      if (item.checked) {
        count++;
      }
    }
    return count;
  }

  /** M5：发送守护提醒通知（达标解锁前的强提醒） */
  private async sendReminder(): Promise<void> {
    const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
    try {
      await notificationManager.requestEnableNotification(ctx);
      await notificationManager.publish({
        id: 1001,
        content: {
          notificationContentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: '乘隙 TOEIC · 自律守护',
            text: '今日任务尚未完成（底线 60 分钟），请先完成学习任务再使用受限应用。'
          }
        }
      });
      this.getUIContext().getPromptAction().showToast({ message: '守护提醒已发送到通知中心', duration: 1800 });
    } catch (e) {
      this.getUIContext().getPromptAction().showToast({
        message: '通知权限未开启，请在系统设置中允许通知', duration: 2200
      });
    }
  }

  /** M5：引导跳转系统「健康使用手机」开启应用限额 */
  private openSystemSettings(): void {
    const ctx = this.getUIContext().getHostContext() as common.UIAbilityContext;
    ctx.startAbility({
      bundleName: 'com.huawei.hmos.settings',
      abilityName: 'com.huawei.hmos.settings.MainAbility'
    }).then(() => {
      // 已跳转系统设置
    }).catch(() => {
      this.getUIContext().getPromptAction().showToast({
        message: '请手动打开 设置 → 健康使用手机，为勾选应用开启限额', duration: 2600
      });
    });
  }

  private onSave(): void {
    const apps: string[] = [];
    for (const item of this.appList) {
      if (item.checked) {
        apps.push(item.name);
      }
    }
    const updated: GuardConfig = {
      enabled: this.guardEnabled,
      thresholdPercent: this.thresholdPercent,
      blockedApps: apps,
      todayDoneMinutes: this.todayDone,
      todayTotalMinutes: this.todayTotal,
      blockedCount: this.blockedCount
    };
    const hostContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
    saveGuard(hostContext, updated);
    AppStorage.setOrCreate('guardInfo', updated);
    this.getUIContext().getPromptAction().showToast({ message: '自律守护已保存', duration: 1500 });
    this.getUIContext().getRouter().back();
  }

  @Builder
  BackBtn() {
    Text('‹')
      .fontSize(24)
      .fontColor(AppColors.ink)
      .width(38)
      .height(38)
      .textAlign(TextAlign.Center)
      .borderRadius(15)
      .backgroundColor(AppColors.card)
      .border({ width: 1, color: AppColors.line })
      .onClick(() => {
        this.getUIContext().getRouter().back();
      })
  }

  @Builder
  AppRow(item: GuardAppItem) {
    Row({ space: 10 }) {
      Text(item.name.substring(0, 1))
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.White)
        .width(34)
        .height(34)
        .textAlign(TextAlign.Center)
        .borderRadius(8)
        .backgroundColor(AppColors.ai)
      Text(item.name)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.ink)
        .layoutWeight(1)
      Text(item.checked ? '✓' : '')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(item.checked ? Color.White : AppColors.muted)
        .width(18)
        .height(18)
        .textAlign(TextAlign.Center)
        .borderRadius(6)
        .backgroundColor(item.checked ? AppColors.brand : AppColors.card)
        .border({ width: 1.5, color: item.checked ? AppColors.brand : AppColors.line })
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 9, bottom: 9 })
    .onClick(() => {
      this.toggleApp(item.name);
    })
  }

  @Builder
  GuardStep(index: number, text: string) {
    Row({ space: 8 }) {
      Text(index.toString())
        .fontSize(13)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.brandDeep)
        .width(16)
        .height(16)
        .textAlign(TextAlign.Center)
        .borderRadius(8)
        .backgroundColor(AppColors.brandSoft)
      Text(text)
        .fontSize(14)
        .fontColor(AppColors.ink)
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 7, bottom: 7 })
  }

  build() {
    Stack() {
    GlowBg() {
    Column() {
      // 顶部栏
      Row({ space: 10 }) {
        this.BackBtn()
        Column({ space: 2 }) {
          Text('自律守护')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.ink)
          Text(this.guardEnabled ? '任务未达成 · 应用受限中' : '守护已关闭')
            .fontSize(14)
            .fontColor(AppColors.muted)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        Toggle({ type: ToggleType.Switch, isOn: this.guardEnabled })
          .selectedColor(AppColors.brand)
          .onChange((isOn: boolean) => {
            this.guardEnabled = isOn;
          })
      }
      .width('100%')
      .padding(12)

      Scroll() {
        Column({ space: 10 }) {
          // 触发规则
          Column({ space: 4 }) {
            Text('触发规则')
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('每日任务完成 ' + this.thresholdPercent.toString() + '% 前，禁止使用下列应用；达标后自动解除。')
              .fontSize(14)
              .fontColor('#E8FFFFFF')
          }
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .width('100%')
          .borderRadius(14)
          .linearGradient({
            angle: 135,
            colors: [[0xB45309, 0.0], [0xD97706, 1.0]]
          })
          .shadow({ radius: 18, color: '#33B45309', offsetX: 0, offsetY: 6 })

          // 达标线
          Text('达标线（完成度低于该值即受限）')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.muted)

          Row({ space: 10 }) {
            Button('80%（宽松）')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.thresholdPercent === 80 ? Color.White : AppColors.ink)
              .backgroundColor(this.thresholdPercent === 80 ? AppColors.brand : AppColors.card)
              .border({ width: 1, color: this.thresholdPercent === 80 ? AppColors.brand : AppColors.line })
              .height(38)
              .layoutWeight(1)
              .onClick(() => {
                this.thresholdPercent = 80;
              })
            Button('100%（严格）')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.thresholdPercent === 100 ? Color.White : AppColors.ink)
              .backgroundColor(this.thresholdPercent === 100 ? AppColors.brand : AppColors.card)
              .border({ width: 1, color: this.thresholdPercent === 100 ? AppColors.brand : AppColors.line })
              .height(38)
              .layoutWeight(1)
              .onClick(() => {
                this.thresholdPercent = 100;
              })
          }
          .width('100%')

          // 受限应用清单
          Text('受限应用（可勾选，已选 ' + this.checkedCount().toString() + ' 个）')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.muted)

          Column() {
            ForEach(this.appList, (item: GuardAppItem) => {
              this.AppRow(item)
              Divider().color(AppColors.line)
            }, (item: GuardAppItem) => item.name)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: AppColors.line })

          // 拦截方式
          Text('拦截方式')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.muted)

          Column() {
            this.GuardStep(1, '系统限额：跳转「健康使用手机」一键开启限额（最硬核）')
            this.GuardStep(2, '使用检测：检测到受限应用被打开 → 强提醒 + 锁屏通知')
            this.GuardStep(3, '达标解锁：任务完成 → 自动解除提醒，提示关闭限额')
          }
          .alignItems(HorizontalAlign.Start)
          .padding({ left: 14, right: 14, top: 4, bottom: 4 })
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: AppColors.line })

          // 今日状态
          Text('今日状态')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.muted)

          Column({ space: 8 }) {
            Row() {
              Column({ space: 2 }) {
                Text(this.progress.doneMinutes.toString() + ' / 60 分钟')
                  .fontSize(19)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.ink)
                Text('今日任务未达成 · 受限应用拦截 ' + this.blockedCount.toString() + ' 次')
                  .fontSize(13)
                  .fontColor(AppColors.muted)
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Text('受限中')
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor('#8A5A10')
                .padding({ left: 9, right: 9, top: 4, bottom: 4 })
                .backgroundColor('#FDF3E3')
                .borderRadius(99)
            }
            .width('100%')

            Progress({
              value: Math.round(this.progress.doneMinutes * 100 / 60),
              total: 100,
              type: ProgressType.Linear
            })
              .color(AppColors.warning)
              .backgroundColor('#F0EBE1')
              .height(6)
              .width('100%')
          }
          .alignItems(HorizontalAlign.Start)
          .padding(14)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: AppColors.line })

        }
        .padding({ left: 16, right: 16, top: 4, bottom: 12 })
      }
      .layoutWeight(1)
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)

      Column({ space: 10 }) {
        Button('去系统设置开启应用限额 →')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.brandDeep)
          .backgroundColor(AppColors.brandSoft)
          .border({ width: 1, color: AppColors.brand })
          .width('100%')
          .height(44)
          .borderRadius(12)
          .onClick(() => {
            this.openSystemSettings();
          })

        Button('发送守护提醒（测试）')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.ai)
          .backgroundColor(AppColors.aiSoft)
          .border({ width: 1, color: '#C9C4F2' })
          .width('100%')
          .height(44)
          .borderRadius(12)
          .onClick(() => {
            this.sendReminder();
          })

        Button('保存')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .backgroundColor(AppColors.brand)
          .width('100%')
          .height(46)
          .borderRadius(12)
          .onClick(() => {
            this.onSave();
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 16 })
    }
    .width('100%')
    .height('100%')
    }
    }
    .width('100%')
    .height('100%')
  }
}
