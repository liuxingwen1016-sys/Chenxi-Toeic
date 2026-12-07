/**
 * 乘隙 TOEIC · 主容器
 * 自定义底部栏：图形图标 + 光晕选中态；内容区套沉浸光感背景
 */
import { HomeView } from '../views/HomeView';
import { LearnView } from '../views/LearnView';
import { PracticeView } from '../views/PracticeView';
import { MockView } from '../views/MockView';
import { ProfileView } from '../views/ProfileView';
import { GlowBg } from '../views/GlowBg';
import { AppColors } from '../common/AppTheme';

@Entry
@Component
struct Index {
  @State currentTab: number = 0;

  @Builder
  IconHome(active: boolean) {
    Path()
      .commands('M4.5 11.8 L12 4.8 L19.5 11.8 M7 10.8 L7 19 L17 19 L17 10.8')
      .fill(Color.Transparent)
      .stroke(active ? AppColors.brand : AppColors.muted)
      .strokeWidth(active ? 2.2 : 1.7)
      .strokeLineCap(LineCapStyle.Round)
      .strokeLineJoin(LineJoinStyle.Round)
      .width(23)
      .height(23)
  }

  @Builder
  IconLearn(active: boolean) {
    Path()
      .commands('M4.5 6 C7 4.8 9.5 5 12 6.3 C14.5 5 17 4.8 19.5 6 L19.5 18 C17 16.8 14.5 17 12 18.3 C9.5 17 7 16.8 4.5 18 Z M12 6.3 L12 18.3')
      .fill(Color.Transparent)
      .stroke(active ? AppColors.brand : AppColors.muted)
      .strokeWidth(active ? 2.2 : 1.7)
      .strokeLineCap(LineCapStyle.Round)
      .strokeLineJoin(LineJoinStyle.Round)
      .width(23)
      .height(23)
  }

  @Builder
  IconPractice(active: boolean) {
    Path()
      .commands('M4.5 19.5 L6 15.8 L16.8 5 A2 2 0 0 1 19.6 7.8 L8.8 18.6 Z M14.5 7.3 L17.3 10.1')
      .fill(Color.Transparent)
      .stroke(active ? AppColors.brand : AppColors.muted)
      .strokeWidth(active ? 2.2 : 1.7)
      .strokeLineCap(LineCapStyle.Round)
      .strokeLineJoin(LineJoinStyle.Round)
      .width(23)
      .height(23)
  }

  @Builder
  IconMock(active: boolean) {
    Stack() {
      Circle({ width: 19, height: 19 })
        .fill(Color.Transparent)
        .stroke(active ? AppColors.brand : AppColors.muted)
        .strokeWidth(active ? 2.2 : 1.7)
      Path()
        .commands('M12 7.6 L12 12 L14.8 13.8')
        .fill(Color.Transparent)
        .stroke(active ? AppColors.brand : AppColors.muted)
        .strokeWidth(active ? 2.2 : 1.7)
        .strokeLineCap(LineCapStyle.Round)
        .strokeLineJoin(LineJoinStyle.Round)
        .width(23)
        .height(23)
    }
    .width(23)
    .height(23)
  }

  @Builder
  IconProfile(active: boolean) {
    Stack() {
      Circle({ width: 10, height: 10 })
        .fill(Color.Transparent)
        .stroke(active ? AppColors.brand : AppColors.muted)
        .strokeWidth(active ? 2.2 : 1.7)
        .position({ x: 6.5, y: 1.5 })
      Path()
        .commands('M5 19.5 C6.8 16.5 9.2 15.2 12 15.2 C14.8 15.2 17.2 16.5 19 19.5')
        .fill(Color.Transparent)
        .stroke(active ? AppColors.brand : AppColors.muted)
        .strokeWidth(active ? 2.2 : 1.7)
        .strokeLineCap(LineCapStyle.Round)
        .width(23)
        .height(23)
    }
    .width(23)
    .height(23)
  }

  @Builder
  TabIcon(kind: string, active: boolean) {
    if (kind === 'home') {
      this.IconHome(active)
    } else if (kind === 'learn') {
      this.IconLearn(active)
    } else if (kind === 'practice') {
      this.IconPractice(active)
    } else if (kind === 'mock') {
      this.IconMock(active)
    } else {
      this.IconProfile(active)
    }
  }

  @Builder
  TabItem(kind: string, label: string, index: number) {
    Column({ space: 3 }) {
      Stack({ alignContent: Alignment.Center }) {
        if (index === this.currentTab) {
          // 选中态：柔和光晕底座（双层：柔光 + 亮芯）
          Circle({ width: 50, height: 50 })
            .fill('#14E85D2A')
            .shadow({ radius: 22, color: '#40E85D2A', offsetX: 0, offsetY: 8 })
          Circle({ width: 40, height: 40 })
            .fill('#1FE85D2A')
        }
        this.TabIcon(kind, index === this.currentTab)
      }
      .width(50)
      .height(50)

      Text(label)
        .fontSize(18)
        .fontWeight(index === this.currentTab ? FontWeight.Bold : FontWeight.Medium)
        .fontColor(index === this.currentTab ? AppColors.brandDeep : AppColors.muted)
    }
    .justifyContent(FlexAlign.Center)
    .layoutWeight(1)
    .height(74)
    .onClick(() => {
      this.currentTab = index;
    })
  }

  @Builder
  TabContent() {
    if (this.currentTab === 0) {
      HomeView()
    } else if (this.currentTab === 1) {
      LearnView()
    } else if (this.currentTab === 2) {
      PracticeView()
    } else if (this.currentTab === 3) {
      MockView()
    } else {
      ProfileView()
    }
  }

  build() {
    Column() {
      Column() {
        GlowBg() {
          this.TabContent()
        }
      }
      .width('100%')
      .layoutWeight(1)

      Stack({ alignContent: Alignment.TopStart }) {
        Row() {
          this.TabItem('home', '首页', 0)
          this.TabItem('learn', '学习', 1)
          this.TabItem('practice', '练习', 2)
          this.TabItem('mock', '模考', 3)
          this.TabItem('profile', '我的', 4)
        }
        .width('100%')
        .height(74)

        // 顶部高光细线（来自上方光源的柔光）
        Row()
          .width('100%')
          .height(1)
          .linearGradient({
            angle: 90,
            colors: [[0x00E85D2A, 0.0], [0x40E85D2A, 0.5], [0x00E85D2A, 1.0]]
          })
      }
      .width('100%')
      .height(74)
      .backgroundColor('#EFFFFFFF')
      .backdropBlur(18)
      .shadow({ radius: 28, color: '#16000000', offsetX: 0, offsetY: -8 })
    }
    .width('100%')
    .height('100%')
  }
}
