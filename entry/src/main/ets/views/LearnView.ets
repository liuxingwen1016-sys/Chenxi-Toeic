/**
 * 乘隙 TOEIC · 学习模块（M2：知识胶囊 + 薄弱队列联动）
 */
import { KNOWLEDGE_BASE, KnowledgePoint } from '../model/QuizModel';
import { AppColors } from '../common/AppTheme';
import { GlowBg } from './GlowBg';

interface CapsuleView {
  id: string;
  tag: string;
  tagColor: string;
  tagBg: string;
  title: string;
  source: string;
  progress: number;
  done: boolean;
}

@Component
export struct LearnView {
  @StorageLink('learnQueue') queue: string[] = [];

  private capsules(): CapsuleView[] {
    const items: CapsuleView[] = [];
    // 队列中的薄弱点置顶
    for (const kid of this.queue) {
      const kp = this.findKp(kid);
      items.push({
        id: kid,
        tag: '薄弱', tagColor: AppColors.brandDeep, tagBg: AppColors.brandSoft,
        title: kp ? kp.name : kid,
        source: '来自模考诊断 · 已排入本周',
        progress: 0, done: false
      });
    }
    // 其余知识点按基础顺序
    for (const kp of KNOWLEDGE_BASE) {
      if (this.queue.indexOf(kp.id) >= 0) {
        continue;
      }
      const known: boolean = kp.id === 'agreement' || kp.id === 'tense';
      items.push({
        id: kp.id,
        tag: known ? '已掌握' : '巩固', tagColor: known ? AppColors.teal : AppColors.amber,
        tagBg: known ? AppColors.tealSoft : AppColors.amberSoft,
        title: kp.name,
        source: known ? '最近 20 题正确率 ≥ 90%' : '按阶段计划安排',
        progress: known ? 100 : 30, done: known
      });
    }
    return items;
  }

  private findKp(id: string): KnowledgePoint | null {
    for (const kp of KNOWLEDGE_BASE) {
      if (kp.id === id) {
        return kp;
      }
    }
    return null;
  }

  private openDetail(id: string): void {
    AppStorage.setOrCreate('learnDetailId', id);
    this.getUIContext().getRouter().pushUrl({ url: 'pages/LearnDetail' });
  }

  @Builder
  CapsuleCard(item: CapsuleView) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(item.tag)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor(item.tagColor)
          .padding({ left: 7, right: 7, top: 2, bottom: 2 })
          .backgroundColor(item.tagBg)
          .borderRadius(99)
        Text(item.title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.ink)
          .layoutWeight(1)
      }
      .width('100%')

      Text(item.source)
        .fontSize(13)
        .fontColor(AppColors.muted)

      Progress({ value: item.progress, total: 100, type: ProgressType.Linear })
        .color(item.done ? AppColors.teal : AppColors.brand)
        .backgroundColor('#F0EBE1')
        .height(4)
        .width('100%')

      Button(item.done ? '复习' : '开始学习')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(item.done ? AppColors.ink : Color.White)
        .backgroundColor(item.done ? '#F0EBE1' : AppColors.brand)
        .width('100%')
        .height(38)
        .borderRadius(9)
        .onClick(() => {
          this.openDetail(item.id);
        })
    }
    .alignItems(HorizontalAlign.Start)
    .padding(12)
    .width('100%')
    .backgroundColor(AppColors.card)
    .borderRadius(12)
    .border({ width: 1, color: AppColors.line })
    .onClick(() => {
      this.openDetail(item.id);
    })
  }

  build() {
    GlowBg() {
    Column() {
    Scroll() {
      Column({ space: 12 }) {
        Row() {
          Column({ space: 2 }) {
            Text('学习')
              .fontSize(21)
              .fontWeight(FontWeight.Bold)
              .fontColor(AppColors.ink)
            Text('本周计划 · 薄弱优先')
              .fontSize(14)
              .fontColor(AppColors.muted)
          }
          .alignItems(HorizontalAlign.Start)
          Blank()
          Text('队列 ' + this.queue.length.toString() + ' 个')
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppColors.brandDeep)
            .padding({ left: 9, right: 9, top: 4, bottom: 4 })
            .backgroundColor(AppColors.brandSoft)
            .borderRadius(99)
        }
        .width('100%')

        // 队列横幅
        Column({ space: 4 }) {
          Text(this.queue.length > 0 ? '诊断引擎已把薄弱点排入本周队列' : '暂无薄弱点 · 等待首次模考诊断')
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.queue.length > 0 ? AppColors.ai : AppColors.muted)
          Text(this.queue.length > 0 ? '完成知识胶囊 → 5 题验证 → 正确率回升自动移出队列' : '完成一次模考即可生成个人知识点画像')
            .fontSize(13)
            .fontColor('#6D66C9')
        }
        .alignItems(HorizontalAlign.Start)
        .padding(12)
        .width('100%')
        .borderRadius(14)
        .backgroundColor('#F6F5FF')
        .border({ width: 1, color: '#DCD9F8' })
        .shadow({ radius: 14, color: '#1E4F46E5', offsetX: 0, offsetY: 4 })

        Text('知识胶囊 · 按薄弱度排序')
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(AppColors.muted)

        ForEach(this.capsules(), (item: CapsuleView) => {
          this.CapsuleCard(item)
        }, (item: CapsuleView) => item.id)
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
