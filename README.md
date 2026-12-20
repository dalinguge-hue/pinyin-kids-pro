# 一年级闯关 · 原生 iPad App（v3）

面向**小学一年级**孩子的预习与复习工具，**纯原生 SwiftUI 编写**，不上架、不联网、不登录、无广告。覆盖**语文、数学**两科**一年级上册 + 下册**教材内容，每天一关，一关 5 分钟。

> v3 在 v2「只练拼音」的基础上升级为**全科教材同步**：语文（含拼音、识字、阅读）与数学（数与运算、图形、数量关系、人民币）按「学科 × 上册/下册」组织，共 42 关。仍是 100% 原生 iOS 实现，不是网页壳。

---

## 这一版有什么

| 维度 | 具体内容 |
|---|---|
| 课程 | **42 关 · 379 道题 · 340 个跟读卡片**，覆盖一年级上/下册语文 + 数学 |
| 维度 | 首页可切换 **语文 / 数学** 与 **上册 / 下册**，每科每册独立进度 |
| 语音 | **1149 段神经网络语音**（微软「晓晓」神经音色），全部预生成打包进 App，**完全离线**；读题、鼓励、讲解、跟读一应俱全 |
| 音效 | 5 个**原创合成音效**（轻触、答对钢片琴琶音、答错柔和马林巴、得星闪光、通关小乐章），带卷积混响，不刺耳、不惊吓，无版权风险 |
| 界面 | 暖色渐变背景、分级配色、大字号卡片、圆环/进度条、按钮按压缩放、答错抖动、得星弹出、通关彩带（Core Animation） |
| 反馈 | 原生触感（答对/答错/得星/点击）、进度自动保存、连续天数、错题本（答对一次自动移出） |
| 家长 | 家长看板：连续天数、星星总数、满星关卡、今日状态、错题回顾、语音/音效开关、清空记录 |
| 适配 | iPad 与 iPhone 通用，支持横竖屏与 iPad 分屏，最低 **iOS 15.0**（iPadOS 15.8.7 可直接用） |
| 隐私 | 仅使用本机 `UserDefaults`，无网络请求、无统计 SDK、无账号 |

### 内容覆盖（教材版本）

- **语文**：统编版一年级上册（2024 年秋季新教材）、一年级下册（2025 年春季新教材）
- **数学**：人教版一年级上册（2024 年秋季新教材）、一年级下册（2025 年春季新教材）

| 分组 | 关数 | 题目 | 内容 |
|---|---|---|---|
| 语文 · 一年级上册 | 17 关 | 119 题 | 我上学了；汉语拼音 10 关（单韵母、声母、平翘舌、复韵母、鼻韵母、整体认读、拼读）；第一单元识字《天地人》《金木水火土》《口耳目手足》《日月山川》；第五单元阅读《秋天》《江南》《雪地里的小画家》《四季》；第六单元识字《对韵歌》《日月明》《小书包》《升国旗》；第七单元阅读《小小的船》《影子》《两件宝》；第八单元阅读《比尾巴》《乌鸦喝水》《雨点儿》 |
| 数学 · 一年级上册 | 9 关 | 95 题 | 数学游戏（数一数、比一比、位置）；5 以内数的认识和加、减法；6~10 的认识和加、减法（含连加连减、加减混合、凑十法）；认识立体图形；11~20 的认识；20 以内的进位加法；总复习 |
| 语文 · 一年级下册 | 8 关 | 67 题 | 第一单元识字《春夏秋冬》《姓氏歌》《小青蛙》《猜字谜》；第二单元阅读《热爱中国共产党》《吃水不忘挖井人》《我多想去看看》；第三单元阅读《小公鸡和小鸭子》《树和喜鹊》《怎么都快乐》；第四单元阅读《静夜思》《夜色》《端午粽》；第五单元识字《动物儿歌》《古对今》《操场上》《人之初》；第六单元阅读《古诗二首》《浪花》《荷叶圆圆》《要下雨了》；第七单元阅读《文具的家》《一分钟》《动物王国开大会》《小猴子下山》；第八单元阅读《棉花姑娘》《咕咚》《小壁虎借尾巴》 |
| 数学 · 一年级下册 | 8 关 | 98 题 | 认识平面图形（含七巧板）；20 以内的退位减法（含多余条件）；100 以内数的认识；100 以内的口算加、减法；100 以内的笔算加、减法；数量间的加减关系；欢乐购物街（认识人民币）；总复习 |

每关包含「先看看」预习卡片（点一点听发音/听讲解、从头跟读）和闯关题目（3~4 个选项、答对鼓励、答错安慰 + 讲解、结果页错题回顾）。

---

## 工程结构

```
pinyin-kids/
├── project.yml                       XcodeGen 工程定义（生成的 .xcodeproj 不提交）
├── .github/workflows/build-ipa.yml   GitHub 免费云编译 → 未签名 ipa
├── Sources/
│   ├── PinyinKidsApp.swift           入口 + 路由 + 页面转场
│   ├── Models.swift                  数据模型（学科 Subject / 册次 GradeBook / 关卡 / 题目）
│   ├── CurriculumData.swift          课程数据（由脚本自动生成，勿手改）
│   ├── Theme.swift                   颜色 / 字体 / 配色 / 触感
│   ├── Components.swift              背景、按钮、星星、朗读键、抖动动效
│   ├── AudioEngine.swift             离线语音 + 音效播放引擎
│   ├── AppModel.swift                进度、连续天数、错题本、学科/册次选择
│   ├── QuizController.swift          闯关状态机（选项乱序、延时朗读、结算）
│   ├── HomeView.swift                首页（学科/册次切换 + 今日推荐 + 关卡网格）
│   ├── PreviewView.swift             「先看看」跟读预习（拼音/汉字卡、数学知识卡）
│   ├── QuizView.swift                闯关页（读题、选项、讲解）
│   ├── ResultView.swift              成绩页（星星、错题回顾、彩带）
│   ├── ParentView.swift              家长看板
│   └── ConfettiView.swift            原生彩带庆祝
├── Resources/
│   ├── Info.plist                    显示名「一年级闯关」
│   ├── Assets.xcassets/              App 图标（1024，无透明通道）+ 颜色资源
│   └── Audio/
│       ├── voice/*.mp3               1149 段旁白
│       └── sfx/*.m4a                 5 个音效
└── scripts/
    ├── content.json                  构建产物：合并后的完整课程数据（唯一内容源，供生成/校验/配音使用）
    ├── content_pinyin.json           v2 拼音 10 关原始内容（作为语文一上的一部分参与合并）
    ├── curriculum/
    │   ├── core.py                   出题辅助函数（数字读法、加减法、概念题、选择题）
    │   ├── zh_1a.py / zh_1b.py       语文一上（非拼音部分）/ 一下各关内容
    │   ├── ma_1a.py / ma_1b.py       数学一上 / 一下各关内容
    │   └── build.py                  合并以上内容 → scripts/content.json
    ├── common.py                     校验、音频 key 规则、全部语音清单
    ├── gen_content.py                生成 Sources/CurriculumData.swift
    ├── generate_audio.py             edge-tts 生成缺失语音
    ├── synthesize_sfx.py             合成音效
    ├── make_icon.py                  生成图标与颜色资源
    └── verify_project.py             一键自检（CI 构建前自动运行）
```

---

## 修改内容或重做素材（可选）

需要 Python 3.9+。朗读音频首次生成需要联网（edge-tts），生成后 App 完全离线。

```bash
pip install edge-tts numpy pillow pyyaml

# 1) 改课程 / 朗读文本：编辑 scripts/curriculum/ 下对应学科册次的 py 文件，然后
python scripts/curriculum/build.py         # 合并生成 scripts/content.json
python scripts/gen_content.py              # 生成 Sources/CurriculumData.swift
python scripts/generate_audio.py           # 只补缺失的语音（加 --force 全部重生成）

# 2) 改音效 / 图标
python scripts/synthesize_sfx.py
python scripts/make_icon.py

# 3) 每次提交前一键自检
python scripts/verify_project.py
```

内容约束（`common.py` 会自动校验）：

- 每关至少 6 题，每题 3 或 4 个选项，正确答案必须在选项内，选项不得重复
- 数学关至少 3 张知识卡；关卡 id 形如 `l11`/`m12`，题目 id 形如 `l11_1`/`m12_3`
- 所有「朗读文本」（`say`、`whySay`、`introSay`、`items[].say`）**不得出现拉丁字母或数字**，确保神经语音不会把字母读成英文，例如把 `b` 读成 "bi"
- 算式题的屏幕显示用全角 `＋ － ＝ ？`，不得用半角 `-`
- 跟读音频 key：拼音卡为 `s_关卡_拼音`（ü→v），汉字卡/数学知识卡为 `s_关卡_k序号`

---

## 云编译与安装

代码推送到 GitHub 仓库 `main` 分支后，`.github/workflows/build-ipa.yml` 会自动在免费 macOS 机器上执行：自检 → XcodeGen → 未签名编译 → 打包 `PinyinKids-unsigned.ipa` → 上传为 Artifact `PinyinKids-unsigned-ipa`。也可以在仓库 **Actions → Build unsigned IPA → Run workflow** 手动触发。

下载 Artifact 解压得到 `PinyinKids-unsigned.ipa` 后：

### 方式 A：Sideloadly 自签（通用，7 天续一次）

1. Windows 安装 [Sideloadly](https://sideloadly.io/)；同时需要苹果移动设备驱动（iTunes 组件）
2. 数据线连接 iPad，在 iPad 上点「信任此电脑」
3. 打开 Sideloadly，把 `PinyinKids-unsigned.ipa` 拖进去，Apple ID 填你的，点 **Start**
4. 首次安装后，在 iPad「设置 → 通用 → VPN 与设备管理」信任你的开发者证书
5. 桌面出现「一年级闯关」。免费 Apple ID **7 天后过期**，到期后用 Sideloadly 重新拖一次同一个 ipa 覆盖安装即可，**学习进度不会丢**

### 方式 B：TrollStore 巨魔（永久签名，适合 iPadOS 15.8.7）

1. 按 https://ios.cfw.guide/installing-trollstore/ 对应 15.8.7 的步骤安装 TrollStore
2. 把 `PinyinKids-unsigned.ipa` 通过隔空投送 / 文件 App 发到 iPad
3. 在分享面板里选 **Open in TrollStore → Install**
4. 如果装不上或不想折腾，直接用方式 A，功能完全一样

---

## 给孩子的使用建议

- 首页先选 **语文 / 数学** 和 **上册 / 下册**，再点「先看看」听一遍，然后闯关。
- **每天每科一关，大约 3–5 分钟**。做完就停，不追求刷多关。
- 闯关中点喇叭可以反复读题；答错不会扣分，先听安慰和讲解，再看正确答案。
- 错题会进入家长看板的「还需要巩固」；下次闯关答对，它会自动消失。

## 常见问题

- **Actions 红叉**：点进失败步骤，把红色报错整段复制或截图发我。常见两类：① `macos-15` 机器排不上或已下线，把 `.github/workflows/build-ipa.yml` 的 `runs-on: macos-15` 改成 `macos-latest` 再跑；② 编译报错，日志里搜 `error:` 那几行发我即可。
- **没有声音**：先在 App 里点右上角「家长看板」确认「语音讲解」「音效与提示音」是打开的，再检查 iPad 音量；本 App 使用播放通道，静音键不会切断声音。
- **占用空间**：语音 27.9 MB（1149 段，约 81 分钟）+ 音效 193 KB，安装后约 40 MB。
- **数据会不会上传**：不会。没有接任何后端与第三方 SDK；清空记录在家长看板底部。
- **版权**：题目、讲解、朗读文案均为本项目原创；语音由微软 Edge 神经网络语音合成，音效由 `synthesize_sfx.py` 纯数学合成，图标与界面为自制；未搬运教材原文、插图或教辅原题。

## 已知说明

- 本工程在 Windows 上编写，已通过内容校验、资源校验、plist/YAML 校验与 Swift 语法解析（tree-sitter），最终编译由 GitHub Actions 的 macOS 机器完成；若有个别编译报错，把 Actions 日志发我即可修正。
- 语音为预生成音频，不依赖 iPad 系统语音包，因此不会出现系统 TTS 机械音或读不准拼音字母的问题。
