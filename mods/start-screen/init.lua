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
-- the game's audio is only ever muted while ours plays, and the title screen's own music comes back the moment ours
-- stops: this mod draws and plays, it never touches the chart.

local UE = CS.UnityEngine
local ui = phigrospp.ui
local C = ui.colours

local TAB, SCENE, MUSIC = "Start screen", "SplashScene3", "Start screen music"
local LEVELS = { "EZ", "HD", "IN", "AT" }
local IMAGES, SOUNDS = { "png", "jpg", "jpeg" }, { "ogg", "opus", "mp3", "wav", "flac", "m4a" }
local BIG = 24 * 1000 * 1000 -- a sound bigger than this decodes to more memory than a phone has
local CUSTOM, ART = "自定义图片", "谱面曲绘"

local DIR = phigrospp.dir()
if DIR:sub(-1) ~= "/" then DIR = DIR .. "/" end
local STORE, FOLDER = phigrospp.root .. "/start-screen.json", phigrospp.root .. "/start-screen"

-- settings --------------------------------------------------------------------------------------------------------

local enabled = setting("自定义启动画面", true, TAB)
local pictureBy = setting("画面", CUSTOM, { CUSTOM, ART }, TAB)
local musicBy = setting("音乐", "自定义音乐", { "自定义音乐", "游戏原声" }, TAB)
local looped = setting("循环播放音乐", true, TAB)
local volume = setting("音乐音量", 0.7, { 0, 1, step = 0.05 }, TAB)
local chrome = setting("显示曲目信息", true, TAB)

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

local function sound()
  if size(state.music) then return state.music end
  return first("start", SOUNDS)
end

-- the chart the player picked and the level shown for it: theirs, else the one the song's art is of, else the last it has
local function chart()
  if not (state.chart.id and state.chart.id ~= "") then return end
  local s = song(state.chart.id)
  if not s then return end
  local level = state.chart.level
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
  if bytes > BIG then return toast("启动音乐太大，请换成 1 分钟左右的片段") end
  local ok, job = pcall(phigrospp.decode, path)
  if ok and job then audio = { job = job } else toast("启动音乐读不出来，请换一个文件") end
end

-- the game's own title music, muted while ours plays and put back as it was once ours is gone
local mutes = {}

local function muteGame()
  local sources = UE.Object.FindObjectsOfType(UE.AudioSource)
  for i = 0, #sources - 1 do
    local source = sources[i]
    if il2cpp.alive(source) and source.isPlaying and source.gameObject.name ~= MUSIC and not source.mute then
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
  local placed = false
  if pictureBy() == CUSTOM or preview or not s then -- no chart picked: the player's picture stands in for one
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
  if not placed and s then
    -- one of the game's own bars, the illustration cut to fill it: drawn past the edges since its bottom leans
    placed = pcall(ui.cover, canvas, "start-cover", { -400, 1380 }, { width + 800, 1380 }, s.id, level, true)
  end
  if not placed then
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
      if one.charter and one.charter ~= "" then text({ 60, 86 }, 24, "谱师 " .. one.charter, C.dim) end
    else
      text({ 60, 252 }, 64, state.title ~= "" and state.title or "Phigros++", C.white, 3, nil, true)
      text({ 60, 198 }, 30, "自定义启动画面", C.dim)
    end

    live.hint = text({ width - 60, 150 }, 30, "点击屏幕开始", C.white, 5, { 1, 0.5 })
    live.loading = text({ width - 60, 106 }, 24, "", C.dim, 5, { 1, 0.5 })
  end

  -- a preview closes on a tap: the game's title screen goes on to the game as it always does
  if preview then
    ui.tappable(ui.rect(canvas, "start-close", { width / 2, 540 }, { width, 1080 }, { 0, 0, 0, 0 }, { 0.5, 0.5 }),
      dropScreen)
  end

  local path = sound()
  if path and (preview or musicBy() == "自定义音乐") then
    muteGame()
    play(path)
    -- the title's music may start a moment after the scene does
    local watching = every(0.4, muteGame)
    after(4, function() watching() end)
  end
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
        live.loading.text, live.loading.color = "♪ 正在加载音乐…", { 1, 1, 1, 0.5 }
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

on("scene", function(name)
  if name == SCENE then
    local ok, why = pcall(build)
    if not ok then print("start-screen: " .. tostring(why)) end
  else
    dropScreen()
    if audio and not audio.fading then audio.fading = now() end
  end
end)

on("setting", function(label, value)
  if label == "音乐音量" and audio and audio.source and il2cpp.alive(audio.source) and not audio.fading then
    pcall(function() audio.source.volume = value end)
  end
end)

on("unload", function()
  dropScreen()
  dropAudio()
end)

-- the settings -----------------------------------------------------------------------------------------------------

local view = ui.view("Start screen")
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
  state.chart = { id = s.id, level = level }
  save()
  view.hide()
  toast(("启动画面：%s  [%s]"):format(s.name, level))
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
    view.text(root, { view.left, view.top }, 44, "选择启动画面的谱面")
    view.text(root, { view.width - view.left, view.top }, 26, "点一下曲目，再选难度", C.dim, 5, { 1, 0.5 })
    view.field(root, { view.left, view.top - 158 }, { 760, 76 }, {
      hint = "搜索曲名或曲师",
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
      empty = "没有这样的曲子",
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
  return s and ("选择谱面  ·  %s [%s]"):format(s.name, level) or "选择谱面"
end, pick, TAB)

button("选择图片", function()
  local data, name = phigrospp.pick("image/*")
  if not data then return toast(name or "没有选图片") end
  local extension = (name or ""):match("%.(%w+)$") or "png"
  local path = keep(data, extension)
  if not path then return toast("图片存不下来") end
  local before = state.image
  state.image = path
  save()
  forgotten(before)
  toast("图片已保存，点「预览」看看")
end, TAB)

button("选择音乐", function()
  local data, name = phigrospp.pick("audio/*", "application/ogg", "application/octet-stream")
  if not data then return toast(name or "没有选音乐") end
  if #data > BIG then return toast("音乐太大，请换成 1 分钟左右的片段") end
  local extension = (name or ""):match("%.(%w+)$") or "ogg"
  local path = keep(data, extension)
  if not path then return toast("音乐存不下来") end
  local before = state.music
  state.music = path
  save()
  forgotten(before)
  toast("音乐已保存，点「预览」听听")
end, TAB)

button("标题文字", function()
  local title = ui.ask("启动画面上的标题", state.title)
  if title == nil then return end
  state.title = title
  save()
  toast(title == "" and "标题已清空" or "标题：" .. title)
end, TAB)

button("预览", function()
  local ok = pcall(build, true)
  if not ok then return toast("预览画不出来，看日志") end
  toast("点屏幕任意处关闭预览")
  after(15, dropScreen)
end, TAB)
