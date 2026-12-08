# 开窍一刻 · HarmonyOS 答题应用

一款 HarmonyOS 原生答题应用，已上架华为应用市场。

**下载：** [应用市场 - 开窍一刻](https://appgallery.huawei.com/app/detail?id=com.zhiminchuangguan.app)

## 功能

- **多赛季题库** — 8 个赛季主题题库（S1~S8），每赛季独立进度
- **答题模式** — 常规答题、专项练习、错题本
- **错题体系** — 答错自动收录错题本，可按赛季/题型针对性重练
- **历史赛季** — 历史赛季回顾 + 赛季学习报告
- **答题明细** — 每题作答记录可回溯
- **统计卡片** — 答题进度、正确率等数据一目了然

## 技术栈

| 层 | 技术 |
|---|---|
| 语言 | ArkTS（TypeScript 超集）|
| UI | ArkUI 声明式范式、组件化开发 |
| 数据 | 本地持久化（用户偏好、错题、进度）|
| 题库 | rawfile JSON 题库（S1~S8，300+ 题/赛季）|
| IDE | DevEco Studio |
| AI 辅助 | 题目由 DeepSeek API 辅助生成后人工校对入库 |

## 项目结构

```
entry/src/main/ets/
├── components/     # 通用组件（SettingsDialog 等）
├── models/        # 数据模型
├── pages/         # 页面
├── services/      # 业务逻辑（题库加载、进度管理）
└── utils/         # 工具函数
entry/src/main/resources/rawfile/
└── questions_s1~s8.json   # 赛季题库
```

## 构建

1. 安装 [DevEco Studio](https://developer.huawei.com/consumer/cn/deveco-studio/)（需要 HarmonyOS SDK）
2. 打开项目根目录，等待 hvigor 同步
3. 连接真机或启动模拟器，Run

题库数据在 `rawfile/` 下，可自行替换扩展（JSON 结构见 `models/` 中的类型定义）。

## 已上架

通过华为应用市场审核并上架，签名与上架流程见 `docs/signing.md`。

## License

MIT
