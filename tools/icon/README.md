# 图标生成

应用图标不是手改 PNG，而是由脚本生成。这样换机器、换尺寸、微调形状都能重跑。

## 用法

```bash
pip3 install pillow numpy

# 只出预览，不动项目资源
python3 tools/icon/generate_icon.py --preview

# 正式写入项目资源
python3 tools/icon/generate_icon.py
```

## 文件

| 文件 | 说明 |
|---|---|
| `generate_icon.py` | 生成脚本 |
| `source/icon-reference-1024.png` | 参考图（1024×1024），脚本从中拟合渐变 |

## 脚本做了什么

1. **拟合背景渐变**：在参考图的干净橙色区域（排除白色图形及外扩 10px）采样，用二次多项式（8 项基函数）做最小二乘拟合，重建一张完全平滑的渐变，避免抠图残留与色带。拟合残差会打印出来，正常应 < 1.0。
2. **矢量重绘前景**：按脚本头部的几何常量绘制白色 T、开口圆环、圆点，4× 超采样后降采样 → 边缘锐利无锯齿。
3. **合成 + 圆角裁切**：背景与前景合成后按 24.4% 圆角裁切，导出全部尺寸。

## 输出清单

| 路径 | 尺寸 | 类型 |
|---|---|---|
| `AppScope/resources/base/media/app_icon.png` | 41 | 完整图标 |
| `AppScope/resources/base/media/default_icon.png` | 114 | 完整图标 |
| `AppScope/resources/base/media/background.png` | 1024 | 分层背景 |
| `AppScope/resources/base/media/foreground.png` | 1024 | 分层前景（透明底） |
| `entry/src/main/resources/base/media/background.png` | 288 | 分层背景 |
| `entry/src/main/resources/base/media/foreground.png` | 288 | 分层前景 |
| `entry/src/main/resources/base/media/startIcon.png` | 144 | 启动图标 |

## 改图标

所有可调参数集中在脚本开头：

```python
T_BAR   = (306, 268, 718, 373)   # T 横杠
T_STEM  = (457, 268, 567, 786)   # T 竖杆
RING_C  = (512.0, 511.5)         # 圆环圆心
RING_R  = 392.5                  # 圆环中线半径
RING_W  = 23.5                   # 圆环线宽
RING_A0, RING_A1 = 38.2, 343.2   # 弧起止角（0°=右，顺时针）
DOT_C   = (858.5, 694.5)         # 圆点圆心
DOT_R   = 35.5                   # 圆点半径
FG_SCALE = 0.95                  # 前景整体缩放
CORNER_RATIO = 250 / 1024        # 圆角半径比
```

- **只想换配色**：直接替换 `source/icon-reference-1024.png` 为同尺寸的新参考图，脚本会自动重新拟合渐变。
- **想换形状**：改上面的几何常量，`--preview` 看效果满意后再正式生成。
- **想换留白**：调 `FG_SCALE`，越小图形越收敛。注意保持前景在半径 512 内，否则圆形遮罩下会被裁。

## 注意

- 前景层必须是**透明底 + 纯白图形**，背景层必须是**不透明满幅渐变**，系统才能正确合成。
- 不要在图形边缘手动加描边或投影，缩到 41px 时会糊成一圈。
