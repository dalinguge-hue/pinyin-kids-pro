# 拼音闯关 · 原生 iPad App（v2）

面向**一年级上册**孩子的拼音复习与预习工具，**纯原生 SwiftUI 编写**，不上架、不联网、不登录、无广告。老师在课堂上讲一遍，孩子回家每天 5 分钟练一关。

> 这是 v2 原生重写版：不再是网页壳（WebView），没有 HTML/CSS/JS。界面、语音、音效、动效、数据存储全部为 iOS 原生实现。

---

## 这一版有什么

| 维度 | 具体内容 |
|---|---|
| 课程 | 10 关 · **60 道题** · **61 个跟读卡片**，覆盖单韵母、声母、平翘舌、复韵母、前后鼻韵母、整体认读音节、拼读 |
| 语音 | **200 段神经网络语音**（微软「晓晓」神经音色，共约 11 分钟），全部预生成并打包进 App，**完全离线**；读题、鼓励、讲解、跟读一应俱全 |
| 音效 | 5 个**原创合成音效**（轻触、答对钢片琴琶音、答错柔和马林巴、得星闪光、通关小乐章），带卷积混响，不刺耳、不惊吓，无版权风险 |
| 界面 | 暖色渐变背景、分级配色、大字号卡片、圆环/进度条、按钮按压缩放、答错抖动、得星弹出、通关彩带（Core Animation） |
| 反馈 | 原生触感（答对/答错/得星/点击）、进度自动保存、连续天数、错题本（答对一次自动移出） |
| 家长 | 家长看板：连续天数、星星总数、满星关卡、今日状态、错题回顾、语音/音效开关、清空记录 |
| 适配 | iPad 与 iPhone 通用，支持横竖屏与 iPad 分屏，最低 **iOS 15.0**（你的 iPadOS 15.8.7 可直接用） |
| 隐私 | 仅使用本机 `UserDefaults`，无网络请求、无统计 SDK、无账号 |

---

## 工程结构

```
pinyin-kids/
├── project.yml                       XcodeGen 工程定义（生成的 .xcodeproj 不提交）
├── .github/workflows/build-ipa.yml   GitHub 免费云编译 → 未签名 ipa
├── Sources/
│   ├── PinyinKidsApp.swift           入口 + 路由 + 页面转场
│   ├── Models.swift                  数据模型
│   ├── CurriculumData.swift          课程数据（由脚本自动生成，勿手改）
│   ├── Theme.swift                   颜色 / 字体 / 配色 / 触感
│   ├── Components.swift              背景、按钮、星星、朗读键、抖动动效
│   ├── AudioEngine.swift             离线语音 + 音效播放引擎
│   ├── AppModel.swift                进度、连续天数、错题本
│   ├── QuizController.swift          闯关状态机（选项乱序、延时朗读、结算）
│   ├── HomeView.swift                首页（今日推荐 + 关卡网格）
│   ├── PreviewView.swift             「先看看」跟读预习
│   ├── QuizView.swift                闯关页（读题、选项、讲解）
│   ├── ResultView.swift              成绩页（星星、错题回顾、彩带）
│   ├── ParentView.swift              家长看板
│   └── ConfettiView.swift            原生彩带庆祝
├── Resources/
│   ├── Info.plist
│   ├── Assets.xcassets/              App 图标（1024，无透明通道）+ 颜色资源
│   └── Audio/
│       ├── voice/*.mp3               200 段旁白
│       └── sfx/*.m4a                 5 个音效
└── scripts/
    ├── content.json                  课程与朗读文本（唯一内容源）
    ├── common.py / gen_content.py    校验并生成 CurriculumData.swift
    ├── generate_audio.py             edge-tts 生成 200 段语音
    ├── synthesize_sfx.py             合成音效
    ├── make_icon.py                  生成图标与颜色资源
    └── verify_project.py             一键自检
```

整个工程约 **4.2 MB**（其中语音 3.8 MB）。

---

## 三步装进 iPad

iOS 应用只能在 macOS 上编译，这台电脑是 Windows，所以用 GitHub 的免费 macOS 机器编译（你只需申请一个免费账号，之后点一下就会出包）。

### 第 1 步：建一个**新的**公开仓库

打开 https://github.com/new ：

- Repository name 填 **`pinyin-kids-pro`**（用新名字，避免和上一版网页壳的文件混在一起）
- 选 **Public** → 点 **Create repository**

### 第 2 步：上传本工程

进入新仓库，点击 **uploading an existing file**，打开电脑上的 `D:\找项目\pinyin-kids`，把下面 **6 项**一起拖进网页：

```
.github/      ← 注意：这是隐藏文件夹，Windows 需先开启「查看 → 显示 → 隐藏的项目」
Sources/
Resources/
scripts/
project.yml
README.md
```

拖完点绿色的 **Commit changes**。

> 如果隐藏文件夹 `.github` 拖不进去，可在网页右上角 **Add file → Create new file**，文件名填 `.github/workflows/build-ipa.yml`，把本地 `D:\找项目\pinyin-kids\.github\workflows\build-ipa.yml` 的全部内容粘贴进去再提交。
> 也可以在项目目录里用 Git 命令行 `git init && git add . && git commit -m "v2"` 后推送。

### 第 3 步：云编译并下载 ipa

1. 仓库顶部点 **Actions** → 左侧 **Build unsigned IPA** → 右侧 **Run workflow** → 绿色 **Run workflow**
2. 等 3–5 分钟，进入这次运行记录，最下方 **Artifacts** 下载 `PinyinKids-unsigned-ipa.zip`
3. 解压得到 **`PinyinKids-unsigned.ipa`**

> 如果左侧没有出现工作流，说明 `.github/workflows/build-ipa.yml` 没上传成功，回到第 2 步的提示补上即可。

---

## 安装到 iPad（二选一）

### 方式 A：Sideloadly 自签（通用，7 天续一次）

1. Windows 安装 [Sideloadly](https://sideloadly.io/)；同时安装 **官网版** iTunes 和 iCloud（不要装微软商店版）
2. 数据线连接 iPad，在 iPad 上点「信任此电脑」
3. 打开 Sideloadly，把 `PinyinKids-unsigned.ipa` 拖进去，Apple ID 填你的，点 **Start**
4. 首次安装后，在 iPad「设置 → 通用 → VPN 与设备管理」信任你的开发者证书
5. 桌面出现「拼音闯关」。免费 Apple ID **7 天后过期**，到期后连电脑用 Sideloadly 重新拖一次同一个 ipa 覆盖安装即可，**学习进度不会丢**

### 方式 B：TrollStore 巨魔（永久签名，适合 iPadOS 15.8.7）

你的 iPadOS 15.8.7 在 TrollStore 支持范围内，可以做到装一次永久不过期：

1. 按 https://ios.cfw.guide/installing-trollstore/ 对应 15.8.7 的步骤安装 TrollStore
2. 把 `PinyinKids-unsigned.ipa` 通过隔空投送 / 文件 App 发到 iPad
3. 在分享面板里选 **Open in TrollStore → Install**
4. 如果装不上或不想折腾，直接用方式 A，功能完全一样

---

## 给孩子的使用建议

- **每天一关，6 道题**，大约 3–5 分钟。做完就停，不追求刷多关。
- 「先看看」先把本关发音听一遍，再开始闯关；闯关中点喇叭可以反复读题。
- 答错不会扣分，也不会有刺耳音效：会先听到一句安慰，再听讲解，最后显示正确答案。
- 错题会进入家长看板的「还需要巩固」；下次闯关答对，它会自动消失。

## 修改内容或重做素材（可选）

需要 Python 3.9+。朗读音频首次生成需要联网（edge-tts），生成后 App 完全离线。

```bash
pip install edge-tts numpy pillow pyyaml

# 1) 改课程 / 朗读文本：编辑 scripts/content.json 后
python scripts/gen_content.py          # 生成 Sources/CurriculumData.swift
python scripts/generate_audio.py --force   # 重新生成 200 段语音（约 2 分钟）

# 2) 改音效 / 图标
python scripts/synthesize_sfx.py
python scripts/make_icon.py

# 3) 每次提交前一键自检
python scripts/verify_project.py
```

内容约束（`gen_content.py` 会自动校验）：

- 每题 4 个选项，正确答案必须在选项内
- 所有「朗读文本」（`say`、`whySay`、`introSay`、`items[].say`）**不得出现拉丁字母或数字**，确保神经语音不会把字母读成英文，例如把 `b` 读成 "bi"
- 讲解里的拼音字母只用于屏幕显示，朗读文本改用「波」「坡」「啊」等呼读音表达

## 常见问题

- **Actions 红叉**：点进失败步骤，把红色报错整段复制或截图发我。常见两类：① `macos-15` 机器排不上或已下线，把 `.github/workflows/build-ipa.yml` 的 `runs-on: macos-15` 改成 `macos-latest` 再跑；② 编译报错，日志里搜 `error:` 那几行发我即可。
- **没有声音**：先在 App 里点右上角「家长看板」确认「语音讲解」「音效与提示音」是打开的，再检查 iPad 音量；本 App 使用播放通道，静音键不会切断声音。
- **占用空间**：语音 3.8 MB + 音效 193 KB，安装后约 6 MB。
- **数据会不会上传**：不会。没有接任何后端与第三方 SDK；清空记录在家长看板底部。
- **版权**：题目、讲解、朗读文案均为本项目原创；语音由微软 Edge 神经网络语音合成，音效由 `synthesize_sfx.py` 纯数学合成，图标与界面为自制；未搬运教材原文、插图或教辅原题。

## 已知说明

- 本工程在 Windows 上编写，已通过课程校验、资源校验、plist/YAML 校验与 Swift 语法解析（tree-sitter），但**没有在本机运行 Xcode 编译**；首次云编译若有个别编译报错，把 Actions 日志发我，我会立刻修正。
- 语音为预生成音频，不依赖 iPad 系统语音包，因此不会出现系统 TTS 机械音或读不准拼音字母的问题。
