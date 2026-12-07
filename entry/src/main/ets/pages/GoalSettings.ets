/**
 * 乘隙 TOEIC · 目标与资料编辑
 * 修改后：本地持久化 + 全局状态刷新 + 计划重排提示
 */
import { common } from '@kit.AbilityKit';
import { GoalInfo, DEFAULT_GOAL } from '../model/GoalModel';
import { parseDate, formatDate, daysUntil } from '../model/PlanEngine';
import { saveGoal } from '../data/AppStore';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from '../views/GlowBg';

@Entry
@Component
struct GoalSettings {
  @StorageLink('goalInfo') goal: GoalInfo = DEFAULT_GOAL;

  @State name: string = DEFAULT_GOAL.name;
  @State targetScore: number = DEFAULT_GOAL.targetScore;
  @State examDate: string = DEFAULT_GOAL.examDate;
  @State bufferOn: boolean = DEFAULT_GOAL.bufferOn;
  @State commuteMinutes: number = DEFAULT_GOAL.commuteMinutes;
  @State lunchMinutes: number = DEFAULT_GOAL.lunchMinutes;
  @State nightMinutes: number = DEFAULT_GOAL.nightMinutes;

  aboutToAppear(): void {
    this.name = this.goal.name;
    this.targetScore = this.goal.targetScore;
    this.examDate = this.goal.examDate;
    this.bufferOn = this.goal.bufferOn;
    this.commuteMinutes = this.goal.commuteMinutes;
    this.lunchMinutes = this.goal.lunchMinutes;
    this.nightMinutes = this.goal.nightMinutes;
  }

  private adjustScore(delta: number): void {
    let v: number = this.targetScore + delta;
    if (v < 450) {
      v = 450;
    }
    if (v > 990) {
      v = 990;
    }
    this.targetScore = v;
  }

  private pickDate(): void {
    this.getUIContext().showDatePickerDialog({
      start: new Date('2026-01-01'),
      end: new Date('2030-12-31'),
      selected: parseDate(this.examDate),
      onDateAccept: (value: Date) => {
        this.examDate = formatDate(value);
      }
    });
  }

  private onSave(): void {
    const updated: GoalInfo = {
      name: this.name,
      cetScore: this.goal.cetScore,
      workYears: this.goal.workYears,
      targetScore: this.targetScore,
      examDate: this.examDate,
      bufferOn: this.bufferOn,
      commuteMinutes: this.commuteMinutes,
      lunchMinutes: this.lunchMinutes,
      nightMinutes: this.nightMinutes
    };
    const hostContext = this.getUIContext().getHostContext() as common.UIAbilityContext;
    saveGoal(hostContext, updated);
    AppStorage.setOrCreate('goalInfo', updated);
    this.getUIContext().getPromptAction().showToast({
      message: '已保存：目标 ' + this.targetScore.toString() + ' 分 · 剩 ' +
        daysUntil(this.examDate).toString() + ' 天 · 计划已重排',
      duration: 2200
    });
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
  ValueRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.ink)
      Blank()
      Text(value)
        .fontSize(15)
        .fontColor(AppColors.muted)
    }
    .width('100%')
    .padding({ left: 14, right: 14, top: 11, bottom: 11 })
  }

  @Builder
  SectionLabel(label: string) {
    Text(label)
      .fontSize(14)
      .fontWeight(FontWeight.Bold)
      .fontColor(AppColors.muted)
  }

  build() {
    Stack() {
    GlowBg() {
    Column() {
      // 顶部栏
      Row({ space: 10 }) {
        this.BackBtn()
        Column({ space: 2 }) {
          Text('目标与资料')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.ink)
          Text('修改后将重排备考计划')
            .fontSize(14)
            .fontColor(AppColors.muted)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding(12)

      Scroll() {
        Column({ space: 10 }) {
          // 个人信息
          this.SectionLabel('个人信息')
          Column() {
            Row() {
              Text('姓名')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.ink)
              Blank()
              TextInput({ text: this.name, placeholder: '你的称呼' })
                .fontSize(15)
                .fontColor(AppColors.ink)
                .backgroundColor('#FAF6F0')
                .borderRadius(8)
                .border({ width: 1, color: AppColors.line })
                .width(150)
                .textAlign(TextAlign.End)
                .onChange((value: string) => {
                  this.name = value;
                })
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 11, bottom: 11 })

            Divider().color(AppColors.line)

            this.ValueRow('英语起点', 'CET-4 · 430 分')
            Divider().color(AppColors.line)
            this.ValueRow('工作年限', '13 年')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: AppColors.line })

          // 每日可用时间
          this.SectionLabel('每日可用时间')
          Column() {
            this.ValueRow('通勤', '2 × ' + this.commuteMinutes.toString() + ' 分钟')
            Divider().color(AppColors.line)
            this.ValueRow('午休', this.lunchMinutes.toString() + ' 分钟')
            Divider().color(AppColors.line)
            this.ValueRow('睡前', this.nightMinutes.toString() + ' 分钟')
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: AppColors.line })

          // 考试目标
          this.SectionLabel('考试目标')
          Column() {
            Row() {
              Text('目标分数')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.ink)
              Blank()
              Row({ space: 10 }) {
                Text('−')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.ink)
                  .width(38)
                  .height(38)
                  .textAlign(TextAlign.Center)
                  .borderRadius(8)
                  .backgroundColor(AppColors.card)
                  .border({ width: 1, color: AppColors.line })
                  .onClick(() => {
                    this.adjustScore(-10);
                  })
                Text(this.targetScore.toString())
                  .fontSize(20)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.ink)
                Text('+')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(AppColors.ink)
                  .width(38)
                  .height(38)
                  .textAlign(TextAlign.Center)
                  .borderRadius(8)
                  .backgroundColor(AppColors.card)
                  .border({ width: 1, color: AppColors.line })
                  .onClick(() => {
                    this.adjustScore(10);
                  })
              }
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 11, bottom: 11 })

            Divider().color(AppColors.line)

            Row() {
              Text('考试日期')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.ink)
              Blank()
              Text(this.examDate + ' ›')
                .fontSize(15)
                .fontColor(AppColors.ink)
                .onClick(() => {
                  this.pickDate();
                })
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 11, bottom: 11 })

            Divider().color(AppColors.line)

            Row() {
              Text('留 20 分缓冲')
                .fontSize(15)
                .fontWeight(FontWeight.Bold)
                .fontColor(AppColors.ink)
              Blank()
              Toggle({ type: ToggleType.Switch, isOn: this.bufferOn })
                .selectedColor(AppColors.brand)
                .onChange((isOn: boolean) => {
                  this.bufferOn = isOn;
                })
            }
            .width('100%')
            .padding({ left: 14, right: 14, top: 11, bottom: 11 })
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')
          .backgroundColor(AppColors.card)
          .borderRadius(14)
          .border({ width: 1, color: AppColors.line })

          Text('修改目标或日期后，计划引擎将按新目标重排 32 周计划，并推送新的周任务。')
            .fontSize(13)
            .fontColor(AppColors.muted)
            .padding(10)
            .width('100%')
            .backgroundColor('#FAF6F0')
            .borderRadius(10)
        }
        .padding({ left: 16, right: 16, top: 4, bottom: 12 })
      }
      .layoutWeight(1)
      .align(Alignment.TopStart)
      .scrollBar(BarState.Off)

      Row() {
        Button('保存并重排计划')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
          .backgroundColor(AppColors.brand)
          .width('100%')
          .height(48)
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
