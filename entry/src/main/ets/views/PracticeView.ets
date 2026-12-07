/**
 * 乘隙 TOEIC · 练习模块（M2：分题型练习 + 端侧智能组卷）
 */
import { Question, QuizSession, QUESTION_BANK } from '../model/QuizModel';
import { questionsByPart } from '../model/DiagnosisEngine';
import { aiEngine } from '../model/AiEngine';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from './GlowBg';

interface PartItem {
  part: number;
  name: string;
  desc: string;
  pct: number;
  weak: boolean;
}

@Component
export struct PracticeView {
  @StorageLink('learnQueue') queue: string[] = [];

  private parts(): PartItem[] {
    const items: PartItem[] = [];
    items.push({ part: 2, name: 'Part 2 应答问题', desc: '听力 · 25 题/场', pct: 88, weak: false });
    items.push({ part: 3, name: 'Part 3 简短对话', desc: '听力 · 39 题/场', pct: 71, weak: true });
    items.push({ part: 5, name: 'Part 5 句子填空', desc: '阅读 · 30 题/场', pct: 85, weak: false });
    items.push({ part: 7, name: 'Part 7 阅读理解', desc: '阅读 · 54 题/场', pct: 68, weak: true });
    return items;
  }

  private startQuiz(session: QuizSession): void {
    AppStorage.setOrCreate('quizSession', session);
    this.getUIContext().getRouter().pushUrl({ url: 'pages/Quiz' });
  }

  private startPart(part: number, name: string): void {
    const picked: Question[] = questionsByPart(part, QUESTION_BANK, 5);
    if (picked.length === 0) {
      this.getUIContext().getPromptAction().showToast({ message: '该题型暂未收录题目', duration: 1500 });
      return;
    }
    this.startQuiz({
      mode: 'practice',
      title: name,
      totalSeconds: picked.length * 45,
      questions: picked
    });
  }

  private startSmart(): void {
    let weakIds: string[] = this.queue.slice();
    if (weakIds.length === 0) {
      weakIds = ['passive', 'nonfinite', 'inference'];
    }
    const picked: Question[] = aiEngine.pickQuestions(weakIds, QUESTION_BANK, 8);
    this.startQuiz({
      mode: 'practice',
      title: '智能组卷 · ' + picked.length.toString() + ' 题',
      totalSeconds: picked.length * 45,
      questions: picked
    });
  }

  @Builder
  PartCell(item: PartItem) {
    Column({ space: 2 }) {
      Text(item.name)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(AppColors.ink)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(item.desc)
        .fontSize(12)
        .fontColor(AppColors.muted)
      Row({ space: 8 }) {
        Progress({ value: item.pct, total: 100, type: ProgressType.Linear })
          .color(item.weak ? AppColors.brand : AppColors.teal)
          .backgroundColor('#F0EBE1')
          .height(4)
          .width(52)
        Text(item.pct.toString() + '%' + (item.weak ? ' 薄弱' : ''))
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(item.weak ? AppColors.brandDeep : AppColors.ink)
      }
      .width('100%')
    }
    .alignItems(HorizontalAlign.Start)
    .padding(10)
    .width('47%')
    .backgroundColor(AppColors.card)
    .borderRadius(12)
    .border({ width: 1, color: AppColors.line })
    .onClick(() => {
      this.startPart(item.part, item.name);
    })
  }

  build() {
    GlowBg() {
    Column() {
    Scroll() {
      Column({ space: 12 }) {
        Row() {
          Column({ space: 2 }) {
            Text('练习')
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text('分题型 · 限时 · 智能组卷')
              .fontSize(14)
              .fontColor(AppColors.muted)
          }
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')

        // 端侧 AI 智能组卷入口
        Row({ space: 10 }) {
          Text('AI')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.White)
            .width(40)
            .height(40)
            .textAlign(TextAlign.Center)
            .borderRadius(9)
            .backgroundColor('#33FFFFFF')
          Column({ space: 2 }) {
            Text('端侧 AI 智能组卷')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.White)
            Text('针对 ' + this.queue.length.toString() + ' 个薄弱点生成 8 题 · 每题 45 秒')
              .fontSize(13)
              .fontColor('#CCFFFFFF')
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding(14)
        .borderRadius(16)
        .linearGradient({
          angle: 135,
          colors: [[0x4F46E5, 0.0], [0x6D5EF0, 1.0]]
        })
        .shadow({ radius: 20, color: '#334F46E5', offsetX: 0, offsetY: 8 })
        .onClick(() => {
          this.startSmart();
        })

        Text('按题型练习')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.parts(), (item: PartItem) => {
            this.PartCell(item)
          }, (item: PartItem) => item.part.toString())
        }
        .width('100%')

        Text('练习错题自动记录并关联知识点，可在「学习」页加入队列')
          .fontSize(13)
          .fontColor(AppColors.muted)
      }
      .padding({ left: 16, right: 16, top: 12, bottom: 24 })
    }
    .align(Alignment.TopStart)
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    }
  }
}
