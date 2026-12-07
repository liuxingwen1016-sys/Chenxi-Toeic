/**
 * 乘隙 TOEIC · 沉浸光感背景（升级版）
 * 四色柔和光晕（品牌橙 / 琥珀 / 青 / AI 紫）以不同周期缓慢漂浮，营造呼吸般的沉浸光感；
 * 叠加顶部柔光渐变，让内容稳稳浮于暖纸底色之上。
 */
import { AppColors } from '../common/AppTheme';

@Component
export struct GlowBg {
  @BuilderParam content: () => void;

  // 呼吸动画开关：进入后置 true，配合 .animation 的无限往返实现光晕漂浮
  @State breathe: boolean = false;

  build() {
    Stack() {
      // 光晕层 1：左上品牌橙（大）
      Circle({ width: 360, height: 360 })
        .fill('#12E85D2A')
        .blur(72)
        .position({ x: -140, y: -160 })
        .translate({ x: this.breathe ? 28 : 0, y: this.breathe ? 16 : 0 })
        .animation({ duration: 7000, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })

      // 光晕层 2：右上琥珀
      Circle({ width: 300, height: 300 })
        .fill('#10F2A93B')
        .blur(62)
        .position({ x: 278, y: -78 })
        .translate({ x: this.breathe ? -22 : 0, y: this.breathe ? 11 : 0 })
        .animation({ duration: 9000, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })

      // 光晕层 3：左下青
      Circle({ width: 280, height: 280 })
        .fill('#0C0F766E')
        .blur(54)
        .position({ x: -120, y: 610 })
        .translate({ x: this.breathe ? 24 : 0, y: this.breathe ? -10 : 0 })
        .animation({ duration: 8000, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })

      // 光晕层 4：右下 AI 紫（新增，丰富层次）
      Circle({ width: 260, height: 260 })
        .fill('#0A4F46E5')
        .blur(52)
        .position({ x: 292, y: 664 })
        .translate({ x: this.breathe ? -18 : 0, y: this.breathe ? -9 : 0 })
        .animation({ duration: 6500, curve: Curve.EaseInOut, iterations: -1, playMode: PlayMode.Alternate })

      // 顶部柔光渐变，压一下光晕亮度
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [[0x00FFFFFF, 0.0], [0x0DFFFFFF, 0.55]]
        })

      this.content()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(AppColors.bg)
    .onAppear(() => {
      this.breathe = true;
    })
  }
}
