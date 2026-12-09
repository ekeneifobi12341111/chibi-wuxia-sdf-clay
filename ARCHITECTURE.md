# 苏东坡 Q 版 3D SDF 引擎软件工程架构设计（v2.0）

为支撑同一角色在 **12+ 姿态动作、4+ 参数化表情、多套服饰挂件与独立微缩场景底座** 下的持续扩展，同时维持纯 WebGL2 + GLSL Raymarching 的 60 FPS 高性能与可维护性，工程采用**数据驱动场景注册 + 动态 GLSL 拼装缓存 + 骨骼挂点（Socket）解耦**架构。

## 1. 核心架构原则

1. **按需编译 + Program 缓存（拒绝单文件巨型着色器）**
   - `shaders/core/clay_renderer.frag.glsl` 仅保留 Raymarching 内核与两个插槽（`// @INJECT_PROP_DEFS`、`// @INJECT_DIORAMA_DEF`）。
   - `src/engine/shaderComposer.js` 根据 `src/scenes/registry.js` 中当前场景声明的 `props` 与 `diorama`，动态拼装最小 GLSL 源码并编译缓存为独立 `WebGLProgram`。
   - **收益**：未启用的道具/场景代码不会进入当前片元着色器，零寄存器膨胀、零分支开销，切换场景毫秒级命中缓存。
2. **参数化表情混合（Uniform `vec4 uExpr`）**
   - `uExpr = (eyeOpen, mouthOpen, browAngry, mouthPout)` 在 `shaders/character/head_face_hair.glsl` 内驱动五官 SDF 形态，支持：
     - `content_smile`（悠然笑眼）
     - `laugh_closed`（眯眼大笑）
     - `excited_open`（亮眼欢呼）
     - `focused_grumpy`（皱眉赶稿）
3. **骨骼挂点契约（Bone-Space Sockets）**
   - 所有道具 SDF 直接定义在绑定骨骼的局部坐标系下（如斗笠挂 `Head`、折扇/毛笔挂 `L/R Forearm`、竹杖挂 `L Forearm`、酒葫芦与行囊挂 `Spine`），自动跟随骨骼动画、呼吸微动与手动关节滑块，无需额外矩阵 Uniform。
4. **材质分层预留（白模雕塑 -> 正式 PBR/赛璐璐）**
   - `mapScene` 返回 `vec2(dist, matId)`：`1.0` 角色本体、`2.0` 场景底座、`3.0` 随身道具。当前阶段全采用无上色雕塑白模（Subtool 灰阶微区分），待白模定型后只需替换 `shaders/core/clay_renderer.frag.glsl` 即可无痛升级正式渲染。

## 2. 12 主题场景资产规划矩阵

| 场景 ID | 主题名称 | 骨骼姿态 | 表情预设 | 随身道具（Sockets） | 微缩场景底座（Diorama） | 当前状态 |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `apose` | 标准建模 A-Pose | `apose` | `content_smile` | 无 | `plinth`（雕塑转盘） | 已实现 |
| `west_lake` | 西湖躺平中 | `lie_hands_behind` | `content_smile` | 无 | `lotus_leaf`（巨型荷叶碗+荷花） | 已实现 |
| `off_work` | 下班即东坡 | `joyful_leap` | `laugh_closed` | `bamboo_hat`, `folding_fan`, `backpack` | `plinth`（云纹底座） | 已实现 |
| `mount_lu` | 庐山来都来了 | `heroic_summit` | `excited_open` | `bamboo_staff`, `gourd` | `cliff_rock`（山巅巨石） | 已实现 |
| `red_cliff` | 赤壁吹吹风 | `boat_wave_fan` | `laugh_closed` | `folding_fan` | `wooden_boat`（木舟+浪花） | 已实现 |
| `mid_autumn` | 但愿你快乐 | `hug_two_hands` | `laugh_closed` | `mooncake` | `plinth`（祥云底座） | 已实现 |
| `writing` | 别催在写了 | `writing_desk` | `focused_grumpy` | `brush`（规划） | `desk_scroll`（书案长卷） | 姿态/表情已适配，道具扩展位就绪 |
| `rain_stroll` | 也无风雨也无晴 | `rain_stroll` | `content_smile` | `bamboo_hat`, `bamboo_staff`, `straw_cloak`（规划） | `stepping_stones` | 规划扩展位 |
| `slacking_fish` | 今日宜摸鱼 | `hug_two_hands` | `laugh_closed` | `big_fish`, `scroll_back` | `lotus_umbrella` | 规划扩展位 |
| `giant_fan` | 我想开了 | `lie_hands_behind` | `content_smile` | 无 | `giant_fan_bed` + `tea_set` | 规划扩展位 |
| `hammock` | 苏式松弛感 | `lie_hands_behind` | `content_smile` | `book_lap` | `bamboo_hammock` + `crane` | 规划扩展位 |
| `persimmon` | 苏苏顺利 | `boat_wave_fan` | `laugh_closed` | `folding_fan` | `persimmons` | 规划扩展位 |
| `tea_party` | 有朋就开席 | `tea_toast` | `laugh_closed` | `teacup` | `tea_table` + 好友角色槽 | 规划扩展位 |

## 3. 新增场景标准流程（3 步零侵入扩展）

1. 在 `shaders/props/` 或 `shaders/dioramas/` 新增独立 `.glsl` 文件（实现 `mapProp_<name>(vec3 pLocal, float curBest)` 或 `mapDiorama(vec3 p)`）。
2. 如需新姿势，在 `src/rig/poses.js` 追加姿态函数。
3. 在 `src/scenes/registry.js` 添加一条声明式场景记录，UI 场景列表与着色器管线自动生效。
