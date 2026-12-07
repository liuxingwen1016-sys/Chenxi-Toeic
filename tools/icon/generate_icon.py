#!/usr/bin/env python3
"""
乘隙 TOEIC · 应用图标生成器

把「参考图」重新生成 HarmonyOS 分层图标资源：从参考图的干净背景区域拟合出
平滑渐变作为背景层，按固定几何参数矢量重绘白色前景（T + 开口圆环 + 圆点），
再合成导出全部尺寸。

用法：
    python3 tools/icon/generate_icon.py           # 写入项目资源目录
    python3 tools/icon/generate_icon.py --preview # 只输出预览图到 /tmp

依赖：pillow、numpy
    pip3 install pillow numpy
"""
import os
import sys
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

BASE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(BASE, '..', '..'))
SRC = os.path.join(BASE, 'source', 'icon-reference-1024.png')

W = H = 1024

# ---------------------------------------------------------------- 前景几何参数
# 全部按 1024×1024 画布测量，改图标形状只需调这些数值
T_BAR = (306, 268, 718, 373)        # T 横杠 x0,y0,x1,y1
T_STEM = (457, 268, 567, 786)       # T 竖杆
RING_C = (512.0, 511.5)             # 圆环圆心
RING_R = 392.5                      # 圆环中线半径
RING_W = 23.5                       # 圆环线宽
RING_A0, RING_A1 = 38.2, 343.2      # 圆环弧起止角（PIL 角度：0°=右，顺时针）
DOT_C = (858.5, 694.5)              # 圆点圆心
DOT_R = 35.5                        # 圆点半径
FG_SCALE = 0.95                     # 前景整体缩放（留呼吸空间）

# 圆角比例：圆角半径 / 边长
CORNER_RATIO = 250 / 1024


def fit_gradient(ref: np.ndarray, clean: np.ndarray):
    """对干净背景区域做二次多项式最小二乘拟合，返回系数 (8, 3) 与残差 RMS。"""
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float64)
    X = xx / (W - 1) * 2 - 1
    Y = yy / (H - 1) * 2 - 1
    basis = [np.ones_like(X), X, Y, X * X, X * Y, Y * Y, X * X * Y, X * Y * Y]

    step = 3
    sub = clean[::step, ::step]
    Bs = np.stack([b[::step, ::step][sub] for b in basis], axis=1)
    As = ref[::step, ::step][sub]

    coef = np.linalg.lstsq(Bs, As, rcond=None)[0]
    pred = np.stack([Bs @ coef[:, c] for c in range(3)], axis=1)
    rms = float(np.sqrt(((pred - As) ** 2).mean()))

    Bfull = np.stack(basis, axis=-1)
    full = np.stack([Bfull @ coef[:, c] for c in range(3)], axis=-1)
    return np.clip(full, 0, 255), rms


def build_background(ref: np.ndarray):
    mx, mn = ref.max(axis=2), ref.min(axis=2)
    sat = np.where(mx > 1, (mx - mn) / np.maximum(mx, 1), 0)
    bright = mx / 255.0

    # 排除白色图形及其过渡边：先认白色，再外扩 10px
    white_m = (bright > 0.80) & (sat < 0.45)
    wm = Image.fromarray((white_m * 255).astype(np.uint8), 'L').filter(ImageFilter.MaxFilter(21))
    white_dil = np.asarray(wm) > 127

    clean = (sat > 0.40) & (bright < 0.95) & ~white_dil
    grad, rms = fit_gradient(ref, clean)
    print(f'  渐变拟合：采样区 {clean.mean():.0%}，残差 RMS {rms:.2f}')
    return Image.fromarray(grad.astype(np.uint8), 'RGB').convert('RGBA')


def build_foreground(ss: int = 4):
    """矢量重绘白色前景（ss 倍超采样抗锯齿）。"""
    S = W * ss
    m = Image.new('L', (S, S), 0)
    d = ImageDraw.Draw(m)

    def box(x0, y0, x1, y1):
        return [x0 * ss, y0 * ss, x1 * ss, y1 * ss]

    d.rectangle(box(*T_BAR), fill=255)
    d.rectangle(box(*T_STEM), fill=255)

    cx, cy = RING_C
    d.arc(box(cx - RING_R, cy - RING_R, cx + RING_R, cy + RING_R),
          start=RING_A0, end=RING_A1, fill=255, width=int(RING_W * ss))
    for deg in (RING_A0, RING_A1):          # 两端圆头端帽
        r_ = math.radians(deg)
        px, py = cx + RING_R * math.cos(r_), cy + RING_R * math.sin(r_)
        d.ellipse(box(px - RING_W / 2, py - RING_W / 2, px + RING_W / 2, py + RING_W / 2), fill=255)

    d.ellipse(box(DOT_C[0] - DOT_R, DOT_C[1] - DOT_R, DOT_C[0] + DOT_R, DOT_C[1] + DOT_R), fill=255)

    fg = Image.new('RGBA', (W, H), (255, 255, 255, 0))
    fg.putalpha(m.resize((W, H), Image.LANCZOS))

    nw = int(W * FG_SCALE)
    canvas = Image.new('RGBA', (W, H), (255, 255, 255, 0))
    tmp = fg.resize((nw * ss, nw * ss), Image.LANCZOS).resize((nw, nw), Image.LANCZOS)
    canvas.paste(tmp, ((W - nw) // 2, (H - nw) // 2), tmp)
    return canvas


def rounded(img_rgba: Image.Image, size: int, ss: int = 4) -> Image.Image:
    base = img_rgba.resize((size * ss, size * ss), Image.LANCZOS)
    mask = Image.new('L', (size * ss, size * ss), 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, size * ss - 1, size * ss - 1], radius=int(CORNER_RATIO * size * ss), fill=255)
    out = base.resize((size, size), Image.LANCZOS)
    out.putalpha(mask.resize((size, size), Image.LANCZOS))
    return out


# 输出清单：路径 -> (尺寸, 类型)
TARGETS = [
    ('AppScope/resources/base/media/app_icon.png', 41, 'full'),
    ('AppScope/resources/base/media/default_icon.png', 114, 'full'),
    ('AppScope/resources/base/media/background.png', 1024, 'bg'),
    ('AppScope/resources/base/media/foreground.png', 1024, 'fg'),
    ('entry/src/main/resources/base/media/background.png', 288, 'bg'),
    ('entry/src/main/resources/base/media/foreground.png', 288, 'fg'),
    ('entry/src/main/resources/base/media/startIcon.png', 144, 'full'),
]


def main():
    if not os.path.exists(SRC):
        sys.exit(f'找不到参考图：{SRC}')

    ref = np.asarray(Image.open(SRC).convert('RGB')).astype(np.float64)
    print('生成背景层…')
    bg = build_background(ref)
    print('生成前景层…')
    fg = build_foreground()

    full = bg.copy()
    full.alpha_composite(fg)

    if '--preview' in sys.argv:
        out = '/tmp/toeic-icon-preview.png'
        rounded(full, 512).save(out)
        print('预览已保存：', out)
        return

    for rel, size, kind in TARGETS:
        dst = os.path.join(ROOT, rel)
        if kind == 'bg':
            out = bg.resize((size, size), Image.LANCZOS).convert('RGB')
        elif kind == 'fg':
            out = fg.resize((size, size), Image.LANCZOS)
        else:
            out = rounded(full, size)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        out.save(dst)
        print(f'  {rel}  {size}px  [{kind}]')

    print('全部完成。')


if __name__ == '__main__':
    main()
