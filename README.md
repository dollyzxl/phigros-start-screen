# 自定义启动画面 · Start screen

一个给 **Phigros++** 的 Lua mod：把游戏启动时的标题画面换成你自己的——

- **选一张谱面**：启动画面直接用这首曲的曲绘，并列出曲名、曲师、曲绘、谱师、难度和定数；
- **自定义图片**：换成你自己的 PNG / JPG（也可以直接在设置里从相册挑）；
- **自定义音乐**：换成你自己的 OGG / MP3 / WAV 等音频，音量、循环都能调；
- 还有标题文字、渐入淡出、缓慢推近、闪烁的「点击屏幕开始」、音乐载入提示；
- **内置使用教程**：点「How to use / 使用教程」，直接在游戏里看中英对照的完整用法；
- **内置示例音乐**：自带 `DesultorySignals.technoplanet.ogg`（Desultory Signals / technoplanet，2 分 30 秒），什么都不准备也能听到音乐；
- **土星 OS 开机动画**：进标题前先过一段 2.6 秒的开机动画——土星从暗处浮起、`SATURN OS` 淡入、进度条走满、状态行一行行换，然后融进启动画面；点一下就跳过，设置里可以关掉。

它只在标题场景 `SplashScene3` 上叠一层画面和一轨音乐：**不改判定、不改谱面、不影响成绩与回放**，点一下屏幕照样进游戏，和原版一模一样。

界面**默认英文**（英语是这个 mod 的默认语言）；设置里第一行 `Language / 语言` 选「中文」即切成中文，切换后点重载一次生效。

## 安装

### 一、游戏内安装（推荐）

游戏里打开 **Mods → Install from GitHub**，填 `dollyzxl/phigros-start-screen`，确认后点重载（reload）。
安装器读的是 release 里的 `mod.zip`，会装到 `phigros++/installed/dollyzxl/phigros-start-screen/`，以后出新版本整包替换，不用手动删。

### 二、手动安装

把 `start-screen` 整个文件夹放进 Phigros++ 的 mods 目录：

```
phigros++/
  mods/
    start-screen/
      init.lua
      start.png                                ← 自带的示例图片，可换成你自己的
      saturn.png                               ← 开机动画用的土星
      DesultorySignals.technoplanet.ogg        ← 自带的示例音乐
```

或者直接把 `phigros-start-screen.zip` 解压到 `phigros++/` 下（压缩包里已经是 `mods/start-screen/` 的结构）。

目录一般在：

- Android：`/sdcard/Android/data/sh.molly.phigrosplusplus/files/phigros++/mods/`
- PC 端调试、iOS：见 Phigros++ 的「Development」文档

放好后重启游戏，进 **设置 → Start screen** 就能看到这个 mod 的选项。

## 设置项

界面默认英文，括号里是切到中文后的名字。

| 选项 | 说明 |
|---|---|
| `Language / 语言` | `English`（默认）/ `中文` |
| `Custom start screen` 自定义启动画面 | 总开关，关掉就和原版一样 |
| `Boot animation` 开机动画 | `Saturn OS`（默认）：标题前先过一段土星开机动画；`Off` 关闭，直接进画面 |
| `Picture` 画面 | `Chart art` 谱面曲绘（默认）：用所选谱面的插画；`Custom image` 自定义图片：用自己的图。没选谱面时一律用自己的图；选过谱面又没自己挑过图时，即使这里还是 `Custom image` 也显示曲绘（想固定用自己的图，去「选择图片」挑一张） |
| `Music` 音乐 | `Custom music` 自定义音乐：播你选的音频，没选时自动找按谱面命名的文件（见下）；`Game's own music` 游戏原声：保留游戏标题画面的音乐 |
| `Loop the music` 循环播放音乐 | 音乐循环播放 |
| `Volume` 音乐音量 | 0 – 1 |
| `Show the chart info` 显示曲目信息 | 选了谱面时，是否在画面上显示曲名、曲师、难度、谱师 |
| `Pick a chart` 选择谱面 | 打开曲目列表（可按曲名 / 曲师搜索），点一首再选难度 EZ / HD / IN / AT；选完会自动把「画面」切到谱面曲绘 |
| `Pick the image` 选择图片 | 从系统文件选择器挑一张图，自动存进 `phigros++/start-screen/` |
| `Pick the music` 选择音乐 | 挑一段音频，同上 |
| `Title text` 标题文字 | 没选谱面时，画面上那个大标题写什么 |
| `How to use` 使用教程 | 在游戏里打开一页中英对照的用法说明（叠在设置界面之上，点「关闭 / Close」返回） |
| `Preview` 预览 | 当场在当前界面预览一次（点屏幕任意处关闭，15 秒自动关） |

所有选择都记在 `phigros++/start-screen.json`，重启后还在。

## 不放文件也能用

除了在设置里挑，也可以直接把文件放到 `mods/start-screen/` 里，名字固定：

```
mods/start-screen/
  start.png  或 start.jpg                      ← 启动图片
  start.ogg / start.mp3 / start.wav / start.opus / start.flac / start.m4a   ← 启动音乐
```

设置里挑过的文件优先于这里的同名文件（想回到文件夹里的文件，删掉 `start-screen.json` 里对应的 `image` / `music` 即可，或者重新挑一次）。

## 用谱面的音乐：把文件按曲目 id 命名

内置曲的音频在游戏的加密资源包里，Phigros++ 的 mod 读不到（它只给 mod 曲绘和谱面数据，官方也没有暴露音频的接口），所以 mod 没法自己去解那首歌。能做的是**按谱面自动配乐**：

1. 选一条谱面（`Pick a chart`）；
2. 选完会弹一句提示，里面有这首歌的 **曲目 id**，形如 `Glaciaxion.SunsetRay.0`；日志里也会打印 `start-screen: chart <id> [IN]`；
3. 把这首歌的音频存成 `<id>.ogg`（或 `.mp3` / `.opus` / `.wav` / `.flac` / `.m4a`），放进下面任一个位置：

```
phigros++/start-screen/<id>.ogg        ← 推荐，「选择音乐」存文件的地方
phigros++/installed/<owner>/<name>/<id>.ogg   或   mods/start-screen/<id>.ogg
```

之后每次选这条谱面，启动画面就自动播这首歌的音乐，不用再在设置里挑。换谱面就跟着换。

文件名带不带结尾的 `.0` 都能认：曲目 id 是 `DesultorySignals.technoplanet.0`，你存成 `DesultorySignals.technoplanet.ogg` 一样能对上。

优先级：设置里挑过的音乐（`选择音乐`）> 按曲目 id 命名的文件 > `start.ogg` > 内置的 `DesultorySignals.technoplanet.ogg` > 游戏原声。
也就是说：**没选谱面、也没放任何文件时，启动画面放的就是内置的那首 Desultory Signals**；选了谱面而这首歌没有对应文件时，也回落到它。日志里 `start-screen: music <路径>` 或 `music none` 会告诉你这次到底播哪个。

## 流畅度（1.1.0 起）

- 启动画面**分三帧搭**：先背景图，再文字，最后音乐。一次性搭完会在标题出现的那一帧卡一下，拆开以后每帧只做一小步。
- 动画只写**变换和画布组**：推近用 `localScale`、进度条用 `scale.x`，这类写入不重建画布；文字、颜色的写入改成「变了才写」，闪烁与推近按 12 次/秒走，不进 60 帧循环。
- 场景字体只扫一次并缓存，之后不再 `FindObjectsOfType`。
- 启动动画里进度条走满、土星浮起、文字亮到位之后就不再写它们，静止的界面每帧零开销。

## 音频格式与内存

音乐是用 `phigrospp.decode` 整段解码成 AudioClip 的，占用内存约为：

```
时长(秒) × 采样率 × 声道数 × 4 字节
```

44.1 kHz 立体声大约 **每分钟 21 MB**。建议：

- 用 **30 秒 – 1 分钟** 的片段（再开「循环播放音乐」），既省内存又像原版开机音乐；
- 文件别超过 **24 MB**（超过会被跳过并提示）；
- OGG / OPUS 体积最小，MP3 兼容性最好，WAV 最稳但最大。

## 兼容性 / 排错

- 不靠场景名认标题界面：只看标题界面自己的 UI（左下角的 `Version …` 文本 + `Phigros` logo），它一出现就叠上画面。所以游戏的启动场景叫 `SplashScene` 还是 `SplashScene3` 都能用，游戏改版一般也不用动代码；也只在启动场景里找，不会误闯选曲、设置界面。
- 「谱面曲绘」依赖游戏的曲绘资源，刚进标题画面时资源可能还没加载完，会先显示深色底，加载完自动出现。
- 画面、字体取自当前场景；出现异常会打印到 Phigros++ 的日志（设置里「Open the log」），不会中断游戏。
- 预览和实际启动用的是同一段代码，先在设置里按「预览」确认效果，再重启看最终效果。
- 设置行的文字在 mod 加载时写一次：切了语言之后点重载，行名和提示才会跟着换。

### 叠上了但看着没变？先看日志

Phigros++ 设置里的「Open the log」，搜 `start-screen:`：

- `start-screen: scene SplashScene3` —— 游戏路过了这个启动场景（`SplashScene` / `SplashScene3` 都算）；
- `start-screen: built on "..."` —— mod 在这个场景里叠上了画面；
- `start-screen: chart <歌曲 id> [IN]` 或 `start-screen: chart none` —— 这次用哪条谱面；`none` 表示没读到，去「选择谱面」重选一次。

有 `built on` 但画面还是原版，多半是我们的画布被游戏更晚绘制的 UI 盖住了，或者谱面曲绘还没加载出来（日志里会有 `no picture`），把这几行发我就能定位。

## 文件

```
init.lua                            全部逻辑（约 799 行，纯 Lua，无外部依赖，中英双语）
start.png                          自带的示例启动图（1920×1080）
saturn.png                         开机动画用的土星（1200×872，透明底）
DesultorySignals.technoplanet.ogg   自带的示例音乐（2:30，48 kHz 立体声）
```

## 相关 / Links

- Phigros++ 本体：<https://github.com/ggmolly/PhigrosPlusPlus>
- 官方文档（wiki）：<https://github.com/ggmolly/PhigrosPlusPlus/wiki> —— 本 mod 用到的 `setting`、`button`、`ui.screen`、`ui.view`、`ui.cover`、`phigrospp.decode`、`phigrospp.pick` 都在「Mod API」一页
- 中英对照说明：见 `README.txt`
