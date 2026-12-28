================================================================================
 自定义启动画面  ·  Start screen
 Custom Start Screen — a mod for Phigros++

 中英对照版  /  Bilingual edition (中文 / English)
 对应 README.md，纯文本版本  /  The plain-text twin of README.md
================================================================================


--------------------------------------------------------------------------------
 一、简介  /  1. What it is
--------------------------------------------------------------------------------

一个给 Phigros++ 的 Lua mod：把游戏启动时的标题画面换成你自己的。它只在标题
场景 SplashScene3 上叠一层画面和一轨音乐：不改判定、不改谱面、不影响成绩与
回放；点一下屏幕照样进游戏，和原版一模一样。

A Lua mod for Phigros++. It replaces the title screen you see at launch with one of
your own. It only overlays a picture and one audio track on the title scene
(SplashScene3): no change to the judgement, the charts, the scores or the replays.
Tapping the screen still starts the game, exactly like the stock title screen.

  - 选一张谱面：启动画面直接用这首曲的曲绘，并列出曲名、曲师、曲绘、谱师、
    难度和定数。
    Pick a chart: the screen uses that song's illustration and lists its title,
    composer, illustrator, charter, difficulty and constant.

  - 自定义图片：换成你自己的 PNG / JPG，也可以直接在设置里从相册挑。
    Your own picture: any PNG / JPG, or picked from the gallery right in the
    settings.

  - 自定义音乐：换成你自己的 OGG / MP3 / WAV 等音频，音量和循环都能调。
    Your own music: OGG / MP3 / WAV and friends, with volume and looping.

  - 还有标题文字、渐入淡出、缓慢推近、闪烁的「点击屏幕开始」、音乐载入提示。
    Plus a custom title line, fade in and out, a slow push-in, a blinking
    "tap to start" and a hint while the music loads.

  - 内置使用教程：设置里点「How to use / 使用教程」，游戏里直接看中英对照用法。
    A guide inside the mod: press "How to use / 使用教程" in the settings to read
    the whole thing in game, Chinese and English side by side.

  - 内置示例音乐：自带 DesultorySignals.technoplanet.ogg（Desultory Signals /
    technoplanet，2 分 30 秒），什么都不准备也能听到音乐。
    A sample track ships with it (DesultorySignals.technoplanet.ogg, 2:30), so
    there is music even if you prepare nothing.

  - 土星 OS 开机动画：进标题前先过 2.6 秒——土星浮起、SATURN OS 淡入、进度条
    走满、状态行一行行换，再融进启动画面；点一下跳过，设置里可关。
    A Saturn OS boot animation: 2.6 seconds before the title — the planet rises,
    SATURN OS fades in, a bar fills and the status lines change, then it melts
    into the start screen. A tap skips it; it can be switched off.

  - 中英双语，默认英文：设置里第一行 Language / 语言 选「中文」即切成中文，
    切换后点重载一次生效。
    Bilingual, English by default: the first row of its tab, Language / 语言,
    switches to Chinese; the rows are rewritten at load, so reload to see it.


--------------------------------------------------------------------------------
 二、安装  /  2. Installing
--------------------------------------------------------------------------------

一、游戏内安装（推荐）  /  In game (recommended)

  游戏里打开 Mods -> Install from GitHub，填 dollyzxl/phigros-start-screen，确认后点重载。
  Open Mods -> Install from GitHub in the game, type dollyzxl/phigros-start-screen, confirm,
  then reload. The installer reads mod.zip from the release and puts the mod in
  phigros++/installed/dollyzxl/phigros-start-screen/; a newer release replaces it whole.

二、手动安装  /  By hand

把 start-screen 整个文件夹放进 Phigros++ 的 mods 目录：

Put the whole start-screen folder into Phigros++'s mods directory:

    phigros++/
      mods/
        start-screen/
          init.lua
          start.png     <- 自带的示例图片，可换成你自己的
                           the sample picture, replace it with your own
          saturn.png    <- 开机动画用的土星
                           the saturn of the boot animation
          DesultorySignals.technoplanet.ogg  <- 自带的示例音乐
                           the sample track that ships with it

或者直接把 phigros-start-screen.zip 解压到 phigros++/ 下（压缩包里已经是
mods/start-screen/ 的结构）。

Or just unzip phigros-start-screen.zip into phigros++/ — the archive already has
the mods/start-screen/ layout inside.

目录一般在 / The folder is usually:

  Android：/sdcard/Android/data/sh.molly.phigrosplusplus/files/phigros++/mods/
  PC 端调试、iOS：见 Phigros++ 的「Development」文档
  PC debugging and iOS: see Phigros++'s "Development" page

放好后重启游戏，进「设置 → Start screen」就能看到这个 mod 的选项。

Restart the game afterwards; the mod's rows are in Settings -> Start screen.


--------------------------------------------------------------------------------
 三、设置项  /  3. Settings
--------------------------------------------------------------------------------

  Language / 语言        English（默认）或 中文，切换后点重载。
 Language / 语言        English (default) or 中文. Reload after switching.

 自定义启动画面        总开关，关掉就和原版一样。
  Custom start screen   Master switch; off means the stock title screen.

  开机动画              Saturn OS（默认）或 Off；Off 就跳过土星动画直接进画面。
  Boot animation        Saturn OS (default) or Off: Off goes straight to the screen.

  画面                  自定义图片：用自己的图（默认先用 mod 自带的 start.png）。
                       谱面曲绘：用所选谱面的插画。
  Picture               Chart art (default): the picked chart's illustration.
                       Custom image: a picture of yours. Without a chart picked
                       your picture is used; with a chart picked and no picture
                       of your own chosen, the chart's art still shows (pick one
                       under "Pick the image" to pin your own).

  音乐                  自定义音乐：播自己的音频。
                       游戏原声：保留游戏标题画面的音乐。
  Music                 Custom music: your own file, or one named after the
                        picked chart (see section 5). Game's own music: keep the
                        title screen's music.

  循环播放音乐          音乐循环播放。
  Loop the music        Play the track on repeat.

  音乐音量              0 – 1。
  Volume                0 – 1.

  显示曲目信息          选了谱面时，是否在画面上显示曲名、曲师、难度、谱师。
  Show the chart info   With a chart picked, show its title, composer, difficulty
                       and charter on the screen.

  选择谱面              打开曲目列表（可按曲名 / 曲师搜索），点一首再选难度
                       EZ / HD / IN / AT。
  Pick a chart          Opens the song list (search by title or composer); tap a
                       song, then pick EZ / HD / IN / AT. Picking one also turns
                       Picture to Chart art.

  选择图片              从系统文件选择器挑一张图，自动存进
                       phigros++/start-screen/。
  Pick the image        Choose an image with the system file picker; it is stored
                       in phigros++/start-screen/.

  选择音乐              挑一段音频，同上。
  Pick the music        Choose an audio file, same as above.

  标题文字              没选谱面时，画面上那个大标题写什么。
  Title text            What the big title says when no chart is picked.

  使用教程              在游戏里打开一页中英对照的用法说明（叠在设置之上，点
                       「关闭 / Close」返回）。
  How to use            Opens the guide in game, Chinese and English together,
                       laid over the settings; "关闭 / Close" goes back.

  预览                  当场在当前界面预览一次（点屏幕任意处关闭，15 秒自动关）。
  Preview               Preview the screen right here (tap anywhere to close, it
                       closes by itself after 15 seconds).

所有选择都记在 phigros++/start-screen.json，重启后还在。设置行的文字在 mod
加载时写一次，切了语言之后点重载，行名才会跟着换。

Everything picked is saved in phigros++/start-screen.json and survives a restart.
The rows' texts are written once when the mod loads: after switching the language,
reload for the row names to change.


--------------------------------------------------------------------------------
 四、不放文件也能用  /  4. It works without picking anything
--------------------------------------------------------------------------------

除了在设置里挑，也可以直接把文件放到 mods/start-screen/ 里，名字固定：

Besides picking in the settings, you can drop files into mods/start-screen/ with
fixed names:

    mods/start-screen/
      start.png  或 start.jpg                                   <- 启动图片
      start.ogg / .mp3 / .wav / .opus / .flac / .m4a            <- 启动音乐

      即：start.png or start.jpg = the picture
          start.ogg / .mp3 / .wav / .opus / .flac / .m4a = the music

设置里挑过的文件优先于这里的同名文件（想回到文件夹里的文件，删掉
start-screen.json 里对应的 image / music 即可，或者重新挑一次）。

A file picked in the settings wins over a file in the folder. To go back to the
folder's file, delete the "image" / "music" entry in start-screen.json, or simply
pick again.


--------------------------------------------------------------------------------
 五、用谱面的音乐：按曲目 id 命名文件  /  5. The chart's music: name a file after it
--------------------------------------------------------------------------------

内置曲的音频在游戏的加密资源包里，Phigros++ 的 mod 读不到（它只给 mod 曲绘和
谱面数据，官方也没有暴露音频接口），所以 mod 不能自己去解那首歌。能做的是
「按谱面自动配乐」：

The built-in songs' audio lives in the game's encrypted asset bundles, and a
Phigros++ mod cannot read it (a mod is given the illustrations and the chart data
only, and no audio api exists). So the mod cannot decode that song itself. What it
does instead is pair a chart with a file named after it:

  1. 选一条谱面（Pick a chart）。
     Pick a chart.

  2. 选完会弹一句提示，里面有这首歌的曲目 id，形如 Glaciaxion.SunsetRay.0；日志里
     也会打印 start-screen: chart <id> [IN]。
     The toast right after it names the song's id, like Glaciaxion.SunsetRay.0;
     the log prints start-screen: chart <id> [IN] too.

  3. 把这首歌的音频存成 <id>.ogg（或 .mp3 / .opus / .wav / .flac / .m4a），放进
     phigros++/start-screen/<id>.ogg（推荐，和「选择音乐」存的地方一样），或
     mods/start-screen/<id>.ogg、installed/<owner>/<name>/<id>.ogg。
     Save the song's audio as <id>.ogg (or .mp3 / .opus / .wav / .flac / .m4a) in
     phigros++/start-screen/<id>.ogg (recommended, where "Pick the music" puts
     files), or in mods/start-screen/ or installed/<owner>/<name>/.

  文件名带不带结尾的 .0 都认：曲目 id 是 DesultorySignals.technoplanet.0，
  存成 DesultorySignals.technoplanet.ogg 一样对得上。
  The trailing .0 is optional: the id DesultorySignals.technoplanet.0 also
  matches a file named DesultorySignals.technoplanet.ogg.

  之后选这条谱面，启动画面就自动播它，换谱面跟着换。
  After that the start screen plays it for that chart, and follows the next pick.

  优先级：设置里挑过的音乐 > 按曲目 id 命名的文件 > start.ogg > 内置的
  DesultorySignals.technoplanet.ogg > 游戏原声。也就是说：没选谱面、也没放任何
  文件时，放的就是内置的 Desultory Signals；选了谱面而这首歌没有对应文件时，
  也回落到它。日志里的 start-screen: music <路径> 或 music none 说明这次播哪个。
  Order: the music picked in the settings, then the file named after the chart,
  then start.ogg, then the bundled DesultorySignals.technoplanet.ogg, then the
  game's own. With no chart picked and no file of your own, the bundled track is
  what plays; a chart with no file of its own falls back to it too. The log's
  "start-screen: music <path>" or "music none" says which one this time.


--------------------------------------------------------------------------------
 六、流畅度（1.1.0 起）  /  6. Smoothness (from 1.1.0)
--------------------------------------------------------------------------------

  - 启动画面分三帧搭：先背景图，再文字，最后音乐；一次搭完会在标题出现的那帧卡
    一下，拆开之后每帧只做一小步。
    The screen is built in three frames: picture, then words, then music. One
    frame of work instead of a long pause.

  - 动画只写变换和画布组：推近用 localScale、进度条用 scale.x，这类写入不重建
    画布；文字和颜色「变了才写」，闪烁与推近按 12 次/秒走，不进 60 帧循环。
    Animation only writes transforms and the canvas group: the creep is a
    localScale, the bar is a scale.x, and neither rebuilds the canvas. Text and
    colour are written when they change; the blink and the creep step twelve
    times a second instead of sixty.

  - 场景字体只扫一次并缓存；开机动画里进度走满、土星浮起、文字亮到位之后就不再
    写它们，静止的界面每帧零开销。
    The scene's font is scanned once and kept. Once the boot's bar is full, the
    planet is up and the words are lit, nothing is written any more: a settled
    screen costs nothing a frame.


--------------------------------------------------------------------------------
 七、音频格式与内存  /  7. Audio formats and memory
--------------------------------------------------------------------------------

音乐是用 phigrospp.decode 整段解码成 AudioClip 的，占用内存约为：

The music is decoded whole into an AudioClip with phigrospp.decode, and takes
about:

    时长(秒) × 采样率 × 声道数 × 4 字节
    seconds × sample rate × channels × 4 bytes

44.1 kHz 立体声大约每分钟 21 MB。建议：

That is roughly 21 MB per minute at 44.1 kHz stereo. Therefore:

  - 用 30 秒 – 1 分钟的片段（再开「循环播放音乐」），既省内存又像原版开机音乐；
    Use a 30-second to 1-minute clip (with "Loop the music" on): it saves memory
    and still feels like the game's own launch music.

  - 文件别超过 24 MB（超过会被跳过并提示）；
    Keep the file under 24 MB; anything bigger is skipped with a message.

  - OGG / OPUS 体积最小，MP3 兼容性最好，WAV 最稳但最大。
    OGG / OPUS are the smallest, MP3 the most compatible, WAV the safest but the
    biggest.


--------------------------------------------------------------------------------
 八、兼容性 / 排错  /  8. Compatibility and troubleshooting
--------------------------------------------------------------------------------

  - 不靠场景名认标题界面：只看它自己的 UI（左下角 Version ... 文本 + Phigros
    logo），出现就叠上画面。启动场景叫 SplashScene 还是 SplashScene3 都行，游戏
    改版一般不用动代码；也只在启动场景里找，不会误闯选曲、设置界面。
    The title screen is found by its own ui (the "Version ..." text and the
    Phigros logo), not by a scene name, so SplashScene and SplashScene3 both work
    and a rename needs no change; it only looks inside the opening scenes, never
    in the song list or the settings.

  - 叠上了但看着没变？看日志：设置里的 Open the log，搜 start-screen:，
    "scene ..." 是路过的场景，"built on ..." 是叠上的地方，"chart <id> [IN]"
    或 "chart none" 是这次用的谱面。把这几行发出来就能定位。
    Overlaid but looks unchanged? Read the log: Open the log in the settings and
    search for "start-screen:": "scene ..." is a scene met, "built on ..." where
    it was built, "chart <id> [IN]" or "chart none" which chart it drew. Send
    those lines and the cause shows.

  - 「谱面曲绘」依赖游戏的曲绘资源。刚进标题画面时资源可能还没加载完，会先显示
    深色底，加载完自动出现。
    Chart art relies on the game's illustration assets. Right after the title
    scene opens they may not be loaded yet: a dark screen shows first and the art
    fades in once it is ready.

  - 画面、字体取自当前场景；出现异常会打印到 Phigros++ 的日志（设置里的
    「Open the log」），不会中断游戏。
    The font comes from the current scene. Errors are printed to the Phigros++
    log ("Open the log" in the settings) and never interrupt the game.

  - 预览和实际启动用的是同一段代码。先在设置里按「预览」确认效果，再重启看最终
    效果。
    The preview runs the very same code as a real launch: check it with
    "Preview", then restart for the real thing.


--------------------------------------------------------------------------------
 九、文件  /  9. Files
--------------------------------------------------------------------------------

    init.lua        全部逻辑（约 826 行，纯 Lua，无外部依赖，中英双语）
                    all of the logic (~826 lines, plain Lua, no dependencies,
                    english and chinese)
    start.png       自带的示例启动图（1920×1080）
                    the sample start screen picture (1920x1080)
    saturn.png      开机动画用的土星（1200×872，透明底）
                    the saturn of the boot animation (1200x872, transparent)
    DesultorySignals.technoplanet.ogg
                    自带的示例音乐（2:30，48 kHz 立体声）
                    the sample track (2:30, 48 kHz stereo)
    README.txt      本文件，中英对照  /  this file, Chinese and English


--------------------------------------------------------------------------------
 十、相关  /  10. Links
--------------------------------------------------------------------------------

  - Phigros++ 本体 / the app itself
        https://github.com/ggmolly/PhigrosPlusPlus

  - 官方文档（wiki）  /  official documentation (wiki)
        https://github.com/ggmolly/PhigrosPlusPlus/wiki
    本 mod 用到的 setting、button、ui.screen、ui.view、ui.cover、phigrospp.decode、
    phigrospp.pick 都在「Mod API」一页。
    setting, button, ui.screen, ui.view, ui.cover, phigrospp.decode and
    phigrospp.pick are all on the "Mod API" page.

  - 中英对照说明  /  this bilingual readme
        README.txt

================================================================================
 完毕  /  End
================================================================================
