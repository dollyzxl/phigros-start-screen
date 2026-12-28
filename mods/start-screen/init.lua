-- [[start-screen]] a start screen of your own: a picture (yours, or the illustration of a chart you picked), music, and
-- that chart's name and level over it. it only draws over the game's title screen: the game's own tap still starts the
-- game, exactly as it always did.
--
-- files next to this one (both optional):
--   start.png / start.jpg                          the picture, unless one is picked in the settings
--   start.ogg / .opus / .mp3 / .wav / .flac / .m4a  the music, unless one is picked in the settings
--
-- what the player picks is kept in phigros++/start-screen.json and phigros++/start-screen/.
--
-- english is this mod's own language; the first row of its tab, "Language / 语言", switches to chinese. the
-- rows are written once at load, so a change shows after phigrospp's reload.
--
-- the game's audio is only ever muted while ours plays, and the title screen's own music comes back the moment ours
-- stops: this mod draws and plays, it never touches the chart.

local UE = CS.UnityEngine
local ui = phigrospp.ui
local C = ui.colours

local TAB, MUSIC = "Start screen", "Start screen music"
local SPLASH = "^SplashScene" -- the scenes the game opens with, whatever number its title has
local LEVELS = { "EZ", "HD", "IN", "AT" }
local IMAGES, SOUNDS = { "png", "jpg", "jpeg" }, { "ogg", "opus", "mp3", "wav", "flac", "m4a" }
local BIG = 24 * 1000 * 1000 -- a sound bigger than this decodes to more memory than a phone has

local DIR = phigrospp.dir()
if DIR:sub(-1) ~= "/" then DIR = DIR .. "/" end
local STORE, FOLDER = phigrospp.root .. "/start-screen.json", phigrospp.root .. "/start-screen"

-- english is the mod's own language, picked in the settings; the rows are written once at load, so a change shows
-- after a reload
local TEXT = {
  english = {
    enabled = "Custom start screen", picture = "Picture", custom = "Custom image", art = "Chart art",
    music = "Music", own = "Custom music", game = "Game's own music", loop = "Loop the music",
    volume = "Volume", chrome = "Show the chart info",
    tagline = "Custom start screen", charter = "Charter ",
    tap = "Tap to start", loading = "♪  Loading the music…",
    pickChart = "Pick a chart", chart = "Chart  ·  %s [%s]",
    viewTitle = "Pick the chart for the start screen", viewNote = "Tap a song, then a difficulty",
    search = "Search a title or a composer", empty = "No song matches",
    chooseImage = "Pick the image", chooseMusic = "Pick the music", title = "Title text", preview = "Preview",
    noImage = "No image was picked", imageUnread = "Couldn't save the image",
    imageSaved = "Image saved, tap Preview to see it",
    noMusic = "No music was picked", musicUnread = "Couldn't save the music",
    musicSaved = "Music saved, tap Preview to hear it",
    tooBig = "The music is too big, pick a clip of about a minute",
    unreadable = "Couldn't read the music, try another file",
    titleAsk = "The title on the start screen", titleCleared = "Title cleared", titleSet = "Title: %s",
    chartSet = "Start screen: %s  [%s]",
    noPreview = "The preview couldn't be drawn, see the log", closePreview = "Tap anywhere to close the preview",
    help = "How to use",
    needMusic = "For its music, save the song as %s.ogg in phigros++/start-screen/",
  },
  chinese = {
    enabled = "自定义启动画面", picture = "画面", custom = "自定义图片", art = "谱面曲绘",
    music = "音乐", own = "自定义音乐", game = "游戏原声", loop = "循环播放音乐",
    volume = "音乐音量", chrome = "显示曲目信息",
    tagline = "自定义启动画面", charter = "谱师 ",
    tap = "点击屏幕开始", loading = "♪ 正在加载音乐…",
    pickChart = "选择谱面", chart = "谱面  ·  %s [%s]",
    viewTitle = "选择启动画面的谱面", viewNote = "点一下曲目，再选难度",
    search = "搜索曲名或曲师", empty = "没有这样的曲子",
    chooseImage = "选择图片", chooseMusic = "选择音乐", title = "标题文字", preview = "预览",
    noImage = "没有选图片", imageUnread = "图片存不下来",
    imageSaved = "图片已保存，点「预览」看看",
    noMusic = "没有选音乐", musicUnread = "音乐存不下来",
    musicSaved = "音乐已保存，点「预览」听听",
    tooBig = "启动音乐太大，请换成 1 分钟左右的片段",
    unreadable = "启动音乐读不出来，请换一个文件",
    titleAsk = "启动画面上的标题", titleCleared = "标题已清空", titleSet = "标题：%s",
    chartSet = "启动画面：%s  [%s]",
    noPreview = "预览画不出来，看日志", closePreview = "点屏幕任意处关闭预览",
    help = "使用教程",
    needMusic = "想听这首：把它的音频存成 %s.ogg 放进 phigros++/start-screen/",
  },
}

-- settings --------------------------------------------------------------------------------------------------------

local tongue = setting("Language / 语言", "English", { "English", "中文", hint = "English by default" }, TAB)
local T = TEXT[tongue() == "中文" and "chinese" or "english"]
local CUSTOM, ART = T.custom, T.art

local enabled = setting(T.enabled, true, TAB)
local pictureBy = setting(T.picture, ART, { CUSTOM, ART }, TAB)
local musicBy = setting(T.music, T.own, { T.own, T.game }, TAB)
local looped = setting(T.loop, true, TAB)
local volume = setting(T.volume, 0.7, { 0, 1, step = 0.05 }, TAB)
local chrome = setting(T.chrome, true, TAB)

-- what the player picked, kept as json so a restart keeps it ---------------------------------------------------------

local state = { chart = {}, title = "" }

local function save()
  pcall(function() phigrospp.write(STORE, phigrospp.json.encode(state)) end)
end

do
  local ok, data = pcall(phigrospp.read, STORE)
  if ok and data then
    local read, decoded = pcall(phigrospp.json.decode, data)
    if read and type(decoded) == "table" then
      state.chart, state.title = decoded.chart or {}, decoded.title or ""
      state.image, state.music = decoded.image, decoded.music
    end
  end
end

-- files ------------------------------------------------------------------------------------------------------------

local function size(path)
  local handle = path and io.open(path, "rb")
  if not handle then return nil end
  local bytes = handle:seek("end")
  handle:close()
  return bytes
end

local function first(name, extensions)
  for _, extension in ipairs(extensions) do
    local path = DIR .. name .. "." .. extension
    if size(path) then return path end
  end
end

local function picture()
  if size(state.image) then return state.image end
  return first("start", IMAGES)
end

-- a song's audio is in the game's encrypted assets, so a file named after the chart is how a chart brings its own
-- music: phigros++/start-screen/<id>.<ext>, or <id>.<ext> next to this file
local BUNDLED = "DesultorySignals.technoplanet" -- shipped beside this file, and the screen's own when no chart is picked

local function named(name)
  for _, extension in ipairs(SOUNDS) do
    local path = ("%s/%s.%s"):format(FOLDER, name, extension)
    if size(path) then return path end
    path = ("%s%s.%s"):format(DIR, name, extension)
    if size(path) then return path end
  end
end

-- the music to play: the one picked in the settings, else the picked chart's own, else start.<ext> beside this file,
-- else the bundled song
local function sound(id)
  if size(state.music) then return state.music end
  local path
  if id and id ~= "" then
    path = named(id) or named(id:sub(-2) == ".0" and id:sub(1, -3) or id .. ".0") -- the ids end with ".0", the file may not
  end
  return path or first("start", SOUNDS) or named(BUNDLED) -- a chart without a file of its own still gets music
end

-- the chart the player picked and the level shown for it: theirs, else the one the song's art is of, else the last it
-- has. what was saved when it was picked stands in when the game's song list isn't readable yet, as on the title screen
local function chart()
  local c = state.chart
  if not (c.id and c.id ~= "") then return end
  local level = c.level or "IN"
  local s = song(c.id)
  if s and not c.name then
    c.name, c.composer, c.illustrator = s.name, s.composer, s.illustrator
    save()
  end
  if not s then
    if not c.name then return end
    s = { id = c.id, name = c.name, composer = c.composer, illustrator = c.illustrator,
      charts = { [level] = { constant = c.constant, charter = c.charter } } }
  end
  if not (level and s.charts[level]) then
    level = s.cover or "IN"
    for _, one in ipairs(LEVELS) do if s.charts[one] then level = one end end
  end
  return s, level
end

-- music ------------------------------------------------------------------------------------------------------------

local audio -- { job = the decoder yet to finish, or clip, go, source = the sound playing, fading = when it began to go }

local function dropAudio()
  if not audio then return end
  if audio.job then pcall(function() audio.job:cancel() end) end
  if audio.source and il2cpp.alive(audio.source) then pcall(function() audio.source:Stop() end) end
  if audio.go and il2cpp.alive(audio.go) then UE.Object.Destroy(audio.go) end
  if audio.clip and il2cpp.alive(audio.clip) then UE.Object.Destroy(audio.clip) end
  audio = nil
end

local function play(path)
  dropAudio()
  local bytes = size(path)
  if not bytes or bytes == 0 then return end
  if bytes > BIG then return toast(T.tooBig) end
  local ok, job = pcall(phigrospp.decode, path)
  if ok and job then audio = { job = job } else toast(T.unreadable) end
end

-- the game's own title music, muted while ours plays and put back as it was once ours is gone
local mutes = {}

local function muteGame()
  local sources = UE.Object.FindObjectsOfType(UE.AudioSource)
  -- a unity array keeps its size in Length; a plain one would only have #
  local count = sources and (sources.Length or #sources) or 0
  for i = 0, count - 1 do
    local source = sources[i]
    if source and il2cpp.alive(source) and source.isPlaying and source.gameObject.name ~= MUSIC and not source.mute then
      pcall(function()
        source.mute = true
        mutes[#mutes + 1] = source
      end)
    end
  end
end

local function unmuteGame()
  for _, source in ipairs(mutes) do
    if il2cpp.alive(source) then pcall(function() source.mute = false end) end
  end
  mutes = {}
end

-- the screen -------------------------------------------------------------------------------------------------------

local live -- { canvas =, group =, start =, picture =, hint =, loading = }

local function dropScreen()
  if live and il2cpp.alive(live.canvas) then UE.Object.Destroy(live.canvas.gameObject) end
  live = nil
  unmuteGame()
end

local function sceneFont()
  local ok, font = pcall(function()
    local texts = UE.Object.FindObjectsOfType(UE.UI.Text)
    for i = 0, #texts - 1 do
      if il2cpp.alive(texts[i]) and texts[i].font then return texts[i].font end
    end
  end)
  if ok and font then return font end
  local looked, menu = pcall(ui.menuFont)
  if looked then return menu end
end

-- a picture covering the screen, cut around its middle rather than stretched
local function cover(canvas, width, sprite)
  local scaled, w, h = pcall(function() return sprite.rect.width, sprite.rect.height end)
  local aspect = scaled and h > 0 and w / h or 16 / 9
  local wide = aspect > width / 1080
  local image = ui.rect(canvas, "start-picture", { width / 2, 540 },
    wide and { 1080 * aspect, 1080 } or { width, width / aspect }, { 1, 1, 1, 1 }, { 0.5, 0.5 })
  image.sprite = sprite
  return image
end

local function build(preview)
  dropScreen()
  if not preview and not enabled() then return end

  local canvas, width = ui.screen("Start screen", 90)
  live = { canvas = canvas, start = now() }
  live.group = canvas.gameObject:AddComponent(UE.CanvasGroup)
  live.group.alpha = preview and 1 or 0

  -- the picture: the player's own, or the picked chart's illustration
  local s, level = chart()
  print(("start-screen: chart %s"):format(s and (s.id .. " [" .. tostring(level) .. "]") or "none"))
  local placed = false
  -- a chart picked with no picture of the player's own stands for itself, whatever "Picture" was saved as
  if s and (pictureBy() == ART or not state.image) then
    -- one of the game's own bars, the illustration cut to fill it: drawn past the edges since its bottom leans
    placed = pcall(ui.cover, canvas, "start-cover", { -400, 1380 }, { width + 800, 1380 }, s.id, level, true)
  end
  if not placed then -- no chart picked, or the player asked for their own picture: it stands in for one
    local path = picture()
    if path then
      local ok, sprite = pcall(image, path)
      if ok and sprite then
        live.picture = cover(canvas, width, sprite).transform
        placed = true
      else
        print("start-screen: couldn't read the picture " .. path)
      end
    end
  end
  if not placed and s then -- the player's own picture is missing or unreadable: the chart's art still can show
    placed = pcall(ui.cover, canvas, "start-cover", { -400, 1380 }, { width + 800, 1380 }, s.id, level, true)
  end
  if not placed then
    print("start-screen: no picture, a dark background stands in")
    ui.rect(canvas, "start-dark", { width / 2, 540 }, { width, 1080 }, C.dark, { 0.5, 0.5 })
  end

  -- a shade that keeps the texts readable, deeper under the bottom
  ui.rect(canvas, "start-dim", { width / 2, 540 }, { width, 1080 }, { 0, 0, 0, 0.18 }, { 0.5, 0.5 })
  ui.rect(canvas, "start-shade", { 0, 0 }, { width, 460 }, { 0, 0, 0, 0.55 }, { 0, 0 })
  ui.rect(canvas, "start-shade-2", { 0, 460 }, { width, 200 }, { 0, 0, 0, 0.22 }, { 0, 0 })

  local font = sceneFont()
  if font then
    local function text(pos, size, value, colour, alignment, pivot, bold)
      local label = ui.text(canvas, "start-text", font, pos, { 0, 0 }, size, alignment or 3, pivot)
      label.text, label.color, label.raycastTarget = value, colour or C.white, false
      label.horizontalOverflow, label.verticalOverflow = 1, 1
      if bold then label.fontStyle = 1 end
      return label
    end

    text({ 60, 1022 }, 26, "PHIGROS++", { 1, 1, 1, 0.6 })

    if s and chrome() then
      text({ 60, 252 }, 64, s.name, C.white, 3, nil, true)
      local by = s.composer or ""
      if s.illustrator and s.illustrator ~= "" then by = by .. "  ·  " .. s.illustrator end
      text({ 60, 198 }, 30, by, C.dim)
      local one = s.charts[level] or {}
      local plate = ui.rect(canvas, "start-plate", { 60, 134 }, { 200, 56 }, C[level] or C.SP)
      plate.raycastTarget = false
      text({ 160, 134 }, 32, ("%s  %.1f"):format(level or "", one.constant or 0), C.white, 4, { 0.5, 0.5 })
      if one.charter and one.charter ~= "" then text({ 60, 86 }, 24, T.charter .. one.charter, C.dim) end
    else
      text({ 60, 252 }, 64, state.title ~= "" and state.title or "Phigros++", C.white, 3, nil, true)
      text({ 60, 198 }, 30, T.tagline, C.dim)
    end

    live.hint = text({ width - 60, 150 }, 30, T.tap, C.white, 5, { 1, 0.5 })
    live.loading = text({ width - 60, 106 }, 24, "", C.dim, 5, { 1, 0.5 })
  end

  -- a preview closes on a tap: the game's title screen goes on to the game as it always does
  if preview then
    ui.tappable(ui.rect(canvas, "start-close", { width / 2, 540 }, { width, 1080 }, { 0, 0, 0, 0 }, { 0.5, 0.5 }),
      dropScreen)
  end

  local path = sound(s and s.id)
  print("start-screen: music " .. (path or "none"))
  if path and (preview or musicBy() == T.own) then
    muteGame()
    play(path)
    -- the title's music may start a moment after the scene does
    local watching = every(0.4, muteGame)
    after(4, function() watching() end)
  end
end

-- the title screen is told by its own ui, not by the name of its scene: the game has had a few of those
local function titleShown()
  local ok, found = pcall(function()
    local texts, version = UE.Object.FindObjectsOfType(UE.UI.Text)
    for i = 0, #texts - 1 do
      if il2cpp.alive(texts[i]) and (texts[i].text or ""):find("^Version") then version = true break end
    end
    if not version then return false end
    local images = UE.Object.FindObjectsOfType(UE.UI.Image)
    for i = 0, #images - 1 do
      local sprite = images[i].sprite
      if sprite and sprite.name == "Phigros" then return true end
    end
    return false
  end)
  return ok and found or false
end

-- a splash scene's ui takes a moment to come up, and its name differs across the game's versions: look for the ui,
-- and for a splash scene after a second and a half, then stop looking
local showingSince

local function probe()
  if live or not enabled() then return end
  local here = scene and scene() or nil -- only a scene the game opens with holds the title
  if here and not here:find(SPLASH) then return end
  if not (titleShown() or (showingSince and now() - showingSince > 1.5)) then return end
  local ok, why = pcall(build)
  if not ok then return print("start-screen: " .. tostring(why)) end
  print(("start-screen: built on %q"):format(here))
end

-- frame by frame ---------------------------------------------------------------------------------------------------

on("update", function()
  if live then
    local life = now() - live.start
    if live.group and il2cpp.alive(live.group) then live.group.alpha = math.min(1, life / 0.6) end

    -- the picture creeps closer for as long as the screen is up
    if live.picture and il2cpp.alive(live.picture) then
      local zoom = 1 + 0.05 * math.min(1, life / 14)
      live.picture.localScale = { zoom, zoom, 1 }
    end

    if live.hint and il2cpp.alive(live.hint) then
      live.hint.color = { 1, 1, 1, 0.55 + 0.45 * math.abs(math.sin(life * 1.7)) }
    end

    if live.loading and il2cpp.alive(live.loading) then
      if audio and audio.job then
        live.loading.text, live.loading.color = T.loading, { 1, 1, 1, 0.5 }
      elseif audio then
        live.loading.text, live.loading.color = "♪", { 1, 1, 1, 0.28 }
      else
        live.loading.text = ""
      end
    end
  end

  if audio and audio.job then
    local samples, channels, rate = audio.job:poll()
    if samples then
      audio.job = nil
      local clip = UE.AudioClip.Create(MUSIC, #samples // channels, channels, rate, false)
      clip:SetData(samples, 0)
      clip.hideFlags = 32 -- DontUnloadUnusedAsset, it outlives the scene it was made in
      local go = UE.GameObject(MUSIC)
      UE.Object.DontDestroyOnLoad(go)
      local source = go:AddComponent(UE.AudioSource)
      source.clip, source.loop, source.volume, source.playOnAwake = clip, looped(), volume(), false
      source:Play()
      audio.clip, audio.go, audio.source, audio.began = clip, go, source, now()
    end
  end

  -- a track that isn't looped ends by itself: the game's own title music comes back
  if audio and audio.source and il2cpp.alive(audio.source) and not audio.fading and not audio.source.isPlaying
    and now() - (audio.began or 0) > 0.5 then
    dropAudio()
    unmuteGame()
  end

  if audio and audio.fading then
    local gone = (now() - audio.fading) / 0.9
    if gone >= 1 or not (audio.source and il2cpp.alive(audio.source)) then
      dropAudio()
    else
      pcall(function() audio.source.volume = volume() * (1 - gone) end)
    end
  end
end)

local seen = {}

on("scene", function(name)
  if name and not seen[name] then seen[name] = true print("start-screen: scene " .. name) end
  if live then dropScreen() end
  if audio and not audio.fading then audio.fading = now() end
  showingSince = name and name:find(SPLASH) and now() or nil
  probe()
end)

-- the first launch: the title's ui comes up a moment after the scene, so look for it for a while
local probes, looking = 0, nil

looking = every(0.5, function()
  probes = probes + 1
  probe()
  if live or probes >= 240 then looking() end -- a minute and a half is enough to give up
end)

on("setting", function(label, value)
  if label == T.volume and audio and audio.source and il2cpp.alive(audio.source) and not audio.fading then
    pcall(function() audio.source.volume = value end)
  end
end)

on("unload", function()
  dropScreen()
  dropAudio()
end)

-- the settings -----------------------------------------------------------------------------------------------------

local view = ui.view(TAB)
local filter = ""

local function keep(data, extension)
  pcall(function()
    local folder = io.popen(('mkdir -p "%s"'):format(FOLDER))
    if folder then folder:close() end
  end)
  local path = ("%s/%d.%s"):format(FOLDER, os.time(), extension)
  if pcall(phigrospp.write, path, data) then return path end
end

local function forgotten(path)
  if path and path:find(FOLDER, 1, true) then pcall(function() os.remove(path) end) end
end

local function chooseLevel(s)
  local choices = {}
  for _, level in ipairs(LEVELS) do
    local one = s.charts[level]
    if one then
      choices[#choices + 1] = { icon = "layers", label = ("%s  %.1f"):format(level, one.constant or 0),
        colour = C[level], value = level }
    end
  end
  if #choices == 0 then return end
  local level = ui.choose(s.name, choices)
  if not level then return end
  local one = s.charts[level] or {}
  state.chart = { id = s.id, level = level, name = s.name, composer = s.composer, illustrator = s.illustrator,
    constant = one.constant, charter = one.charter }
  pictureBy(ART) -- a chart picked is a chart's art wanted; "Custom image" stays one row away
  save()
  view.hide()
  toast(T.chartSet:format(s.name, level))
  if musicBy() == T.own and not sound(s.id) then
    local id = s.id
    after(1.5, function() toast(T.needMusic:format(id)) end)
  end
end

local function songsOf(text)
  local list, needle = {}, text ~= "" and text:lower() or nil
  for _, s in ipairs(songs()) do
    local name, composer = s.name or "", s.composer or ""
    if not needle or name:lower():find(needle, 1, true) or composer:lower():find(needle, 1, true) then
      list[#list + 1] = s
    end
  end
  table.sort(list, function(a, b) return (a.name or ""):lower() < (b.name or ""):lower() end)
  return list
end

local pick

function pick()
  view.show("charts")
  local list = songsOf(filter)
  view.part("all", filter, function(root)
    view.back(root, view.hide)
    view.text(root, { view.left, view.top }, 44, T.viewTitle)
    view.text(root, { view.width - view.left, view.top }, 26, T.viewNote, C.dim, 5, { 1, 0.5 })
    view.field(root, { view.left, view.top - 158 }, { 760, 76 }, {
      hint = T.search,
      value = filter,
      size = 30,
      done = function(text)
        filter = text or ""
        pick()
      end,
    })
    view.rows(root, {
      bottom = 40,
      height = 88,
      empty = T.empty,
      more = function(count)
        local page = {}
        for i = count + 1, math.min(#list, count + 40) do page[#page + 1] = list[i] end
        return page, count + 40 < #list
      end,
      row = function(row, s)
        view.text(row, { 70, 56 }, 32, s.name or "")
        view.text(row, { 70, 24 }, 22, ("%s  ·  %s"):format(s.composer or "", s.illustrator or ""), C.dim)
      end,
      tap = chooseLevel,
    })
  end)
end

button(function()
  local s, level = chart()
  return s and T.chart:format(s.name, level) or T.pickChart
end, pick, TAB)

button(T.chooseImage, function()
  local data, name = phigrospp.pick("image/*")
  if not data then return toast(name or T.noImage) end
  local extension = (name or ""):match("%.(%w+)$") or "png"
  local path = keep(data, extension)
  if not path then return toast(T.imageUnread) end
  local before = state.image
  state.image = path
  save()
  forgotten(before)
  toast(T.imageSaved)
end, TAB)

button(T.chooseMusic, function()
  local data, name = phigrospp.pick("audio/*", "application/ogg", "application/octet-stream")
  if not data then return toast(name or T.noMusic) end
  if #data > BIG then return toast(T.tooBig) end
  local extension = (name or ""):match("%.(%w+)$") or "ogg"
  local path = keep(data, extension)
  if not path then return toast(T.musicUnread) end
  local before = state.music
  state.music = path
  save()
  forgotten(before)
  toast(T.musicSaved)
end, TAB)

button(T.title, function()
  local title = ui.ask(T.titleAsk, state.title)
  if title == nil then return end
  state.title = title
  save()
  toast(title == "" and T.titleCleared or T.titleSet:format(title))
end, TAB)

-- the guide, chinese and english side by side: it is short enough to fit one page, and the rows it names are the
-- ones of this tab
local HELP = {
  { "选谱面：曲绘 + 曲名 / 曲师 / 难度", "Pick a chart: its art, title and level" },
  { "换图、换乐：Pick the image / Pick the music", "Own picture or music: the two Pick rows" },
  { "谱面带自己的歌：音频存成 <曲目 id>.ogg", "A chart's song: save it as <song id>.ogg" },
  { "放进 phigros++/start-screen/ 就自动播", "in phigros++/start-screen/ and it plays" },
  { "选完谱面弹出的提示里就有曲目 id", "The toast after picking tells the id" },
  { "Preview 先在这里看，再重启看真的", "Preview here first, then restart for real" },
  { "排错：Open the log 搜 start-screen:", "Trouble: Open the log, search start-screen:" },
  { "什么都不选也行：自带的图和自带的歌", "Nothing picked? The sample art and song play" },
}

local function showHelp()
  view.show("help")
  view.part("help", "help", function(root)
    view.back(root, view.hide)
    view.text(root, { view.left, view.top }, 44, "How to use  ·  使用教程")
    local y = view.top - 96
    for _, point in ipairs(HELP) do
      view.text(root, { view.left, y }, 28, point[1])
      view.text(root, { view.left + 720, y }, 24, point[2], C.dim)
      y = y - 56
    end
    y = y - 16
    view.text(root, { view.left, y }, 24, "内置音乐：Desultory Signals（technoplanet）", C.dim)
    view.text(root, { view.left + 720, y }, 22, "Bundled: Desultory Signals (technoplanet)", C.dim)
    y = y - 44
    view.text(root, { view.left, y }, 24, "选中这条谱面就自动播放；别的谱面也可以按 id 配乐", C.dim)
    view.text(root, { view.left + 720, y }, 22, "It plays with that chart; any chart can bring its own", C.dim)
  end)
end

button(T.help, showHelp, TAB)

button(T.preview, function()
  local ok = pcall(build, true)
  if not ok then return toast(T.noPreview) end
  toast(T.closePreview)
  after(15, dropScreen)
end, TAB)
