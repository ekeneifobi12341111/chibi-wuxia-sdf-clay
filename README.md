# Chibi Wuxia Boy · Pure WebGL2 + GLSL SDF Clay Sculpture & 12-Bone FK Rig

纯 WebGL2 + GLSL ES 3.00 片元着色器（有向距离场 SDF + Raymarching）Q 版古风少年白模雕塑与 12 节层级骨骼绑定工作台（零构建原生 ESM 架构，无 Three.js 依赖）。

## 项目架构

```text
├── index.html                          # 精简语义化入口骨架（~6 KB）
├── styles/
│   └── studio.css                      # 工作台样式与响应式布局
├── assets/
│   ├── character_cutout.png            # 角色抠图原稿
│   └── character_turnaround_3view.jpg  # 2.3 头身正侧背三视图参考
├── shaders/                            # 模块化 GLSL 着色器（支持运行时 #include 拼装）
│   ├── fullscreen.vert.glsl            # 全屏三角形顶点着色器
│   ├── sdf_primitives.glsl             # SDF 图元与多项式 smin/smax 融合库
│   ├── character_head.glsl             # 头部、五官、分层刘海与低马尾 SDF
│   ├── character_body.glsl             # 交领内衫、比甲、束腰香囊、阔袖小手与布靴 SDF
│   └── main_clay.frag.glsl             # 场景聚合、包围球剔除、Raymarching 与白模三点光
└── src/
    ├── main.js                         # 入口编排与渲染主循环
    ├── state.js                        # 状态树、镜头预设与默认关节参数
    ├── math/
    │   └── mat3.js                     # 纯函数 3D 向量与列主序 3x3 矩阵库
    ├── rig/
    │   ├── skeleton.js                 # 12 节层级骨骼定义与 FK 正向运动学求解器
    │   ├── poses.js                    # 姿势预设库（A-Pose / 待机 / 荷叶躺 / 挥手）
    │   └── overlay2d.js                # 2D 骨骼透视线框投影层
    ├── engine/
    │   ├── shaderLoader.js             # GLSL 异步加载与 #include 预处理器
    │   ├── renderer.js                 # WebGL2 渲染管线与动态降采样管理
    │   └── camera.js                   # 轨道相机控制器（旋转/平移/缩放/阻尼）
    └── ui/
        └── controls.js                 # 面板交互与双向数据绑定
```

## 本地运行

由于使用了原生 ES Modules 和 `fetch` 加载 `.glsl` 模块，请通过任意静态 HTTP 服务启动（直接双击 `file://` 会触发浏览器同源限制）：

```bash
python3 -m http.server 8080
```

然后访问 `http://localhost:8080`。
