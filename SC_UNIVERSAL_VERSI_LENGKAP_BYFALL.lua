-- SC FALL HUB | Universal
repeat task.wait() until game:IsLoaded()
local Players, Input, Run = game:GetService("Players"), game:GetService("UserInputService"), game:GetService("RunService")
local Lighting, Teleport, Http = game:GetService("Lighting"), game:GetService("TeleportService"), game:GetService("HttpService")
local player = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.SCHUB_CLOSE then pcall(env.SCHUB_CLOSE) end

local gui = Instance.new("ScreenGui")
gui.ResetOnSpawn, gui.DisplayOrder = false, 50
gui.Parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local connections, cleanups = {}, {}
local function on(signal, fn) table.insert(connections, signal:Connect(fn)) end
local rgb = Color3.fromRGB
local BG, ROW, BTN, GREEN, WHITE = rgb(64, 73, 134), rgb(39, 48, 115), rgb(176, 183, 249), rgb(60, 170, 90), Color3.new(1, 1, 1)

local function make(class, parent, x, y, w, h, color, label, size)
    local o = Instance.new(class, parent)
    o.Position, o.Size, o.BorderSizePixel = UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), 0
    if color then o.BackgroundColor3 = color else o.BackgroundTransparency = 1 end
    if label then o.Text, o.TextColor3, o.Font, o.TextSize = label, WHITE, Enum.Font.Arcade, size or 13 end
    Instance.new("UICorner", o).CornerRadius = UDim.new(0, 10)
    local role = color == BG and "bg" or color == ROW and "row" or color == BTN and "btn"
        or color == rgb(20, 24, 50) and "win"
    if role then o:SetAttribute("role", role) end
    return o
end
local function character()
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if hum and root then return char, hum, root end
end

---------------- JENDELA DAN TAB ----------------
local main = make("Frame", gui, 0, 0, 420, 290, rgb(20, 24, 50))
main.Position, main.Active, main.Draggable = UDim2.new(0.5, -210, 0, 30), true, true
local view = workspace.CurrentCamera.ViewportSize
local scale = Instance.new("UIScale", main)
scale.Scale = math.min(1, view.Y * 0.8 / 290)
make("TextLabel", main, 14, 8, 200, 24, nil, "SC FALL HUB", 20).TextXAlignment = Enum.TextXAlignment.Left
local mini = make("TextButton", main, 348, 6, 28, 28, BG, "_", 20)
local close = make("TextButton", main, 384, 6, 28, 28, rgb(200, 50, 60), "X", 18)
local pages, tabs, page, count = {}, {}, nil, 0
local current
local function show(name)
    current = name
    for key, p in pairs(pages) do
        p.Visible = key == name
        tabs[key].BackgroundColor3 = key == name and BTN or ROW
    end
end
local tabCount = 0
local function newPage(name)
    tabs[name] = make("TextButton", main, 8, 40 + tabCount * 30, 92, 27, ROW, name, 12)
    tabCount += 1
    page = make("ScrollingFrame", main, 108, 40, 304, 242, BG)
    page.CanvasSize, page.ScrollBarThickness = UDim2.new(), 4
    pages[name], count = page, 0
    local layout = Instance.new("UIListLayout", page)
    layout.Padding, layout.SortOrder = UDim.new(0, 4), Enum.SortOrder.LayoutOrder
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tabs[name].MouseButton1Click:Connect(function() show(name) end)
end
local function row(name)
    local f = make("Frame", page, 6, 6 + count * 36, 288, 32, ROW)
    count += 1
    f.LayoutOrder = count
    if name then make("TextLabel", f, 10, 0, 180, 32, nil, name).TextXAlignment = Enum.TextXAlignment.Left end
    return f
end
local function button(name, label, fn)
    local b = make("TextButton", row(name), 196, 5, 86, 22, BTN, label, 12)
    on(b.MouseButton1Click, function() fn(b) end)
    return b
end
local function toggle(name, fn)
    local state = false
    local function set(b, value)
        state, b.Text, b.BackgroundColor3 = value, value and "ON" or "OFF", value and GREEN or BTN
        fn(value)
    end
    local b = button(name, "OFF", function(b) set(b, not state) end)
    table.insert(cleanups, function() if state then set(b, false) end end)
end
local function stepper(name, low, high, step, value, fn)
    local f = row(name .. ": " .. value)
    local title = f:FindFirstChildOfClass("TextLabel")
    for i, sign in ipairs({-1, 1}) do
        local b = make("TextButton", f, 196 + (i - 1) * 45, 5, 41, 22, BTN, sign < 0 and "-" or "+", 16)
        on(b.MouseButton1Click, function()
            value = math.clamp(value + sign * step, low, high)
            title.Text = name .. ": " .. value
            fn(value)
        end)
    end
end

---------------- DROPDOWN ----------------
local PALETTE = {{"Putih", WHITE}, {"Hitam", rgb(10, 10, 10)}, {"Abu", rgb(130, 130, 140)},
    {"Merah", rgb(230, 50, 50)}, {"Jingga", rgb(250, 140, 30)}, {"Kuning", rgb(245, 215, 40)},
    {"Hijau", rgb(40, 180, 80)}, {"Cyan", rgb(30, 200, 220)}, {"Biru", rgb(60, 100, 230)},
    {"Ungu", rgb(150, 70, 230)}, {"Pink", rgb(240, 90, 180)}, {"Coklat", rgb(140, 90, 50)}}
local function dropdown(name, items, fn) -- items: {nama, warna atau nil}
    local head = make("TextButton", row(name), 176, 5, 106, 22, BTN, "PILIH v", 11)
    count += 1
    local list = make("Frame", page, 0, 0, 288, math.ceil(#items / 3) * 26 + 6, ROW)
    list.LayoutOrder, list.Visible = count, false
    local grid = Instance.new("UIGridLayout", list)
    grid.CellSize, grid.CellPadding = UDim2.fromOffset(90, 22), UDim2.fromOffset(4, 4)
    grid.HorizontalAlignment, grid.SortOrder = Enum.HorizontalAlignment.Center, Enum.SortOrder.LayoutOrder
    for i, item in ipairs(items) do
        local b = make("TextButton", list, 0, 0, 90, 22, item[2] or rgb(90, 90, 120), item[1], 10)
        b.LayoutOrder, b.TextStrokeTransparency = i, 0
        b:SetAttribute("swatch", true)
        on(b.MouseButton1Click, function()
            list.Visible, head.Text = false, item[1] .. " v"
            fn(item)
        end)
    end
    on(head.MouseButton1Click, function() list.Visible = not list.Visible end)
end

---------------- GERAK ----------------
newPage("GERAK")
local walkOn, walk, oldWalk = false, 50, 16
toggle("WalkSpeed", function(v)
    local _, hum = character()
    if v and hum then oldWalk = hum.WalkSpeed elseif hum then hum.WalkSpeed = oldWalk end
    walkOn = v
end)
stepper("Kecepatan jalan", 16, 300, 10, 50, function(v) walk = v end)
local jumpOn, jump, oldJump, oldUse = false, 100, 50, true
toggle("JumpPower", function(v)
    local _, hum = character()
    if v and hum then oldJump, oldUse = hum.JumpPower, hum.UseJumpPower
    elseif hum then hum.JumpPower, hum.UseJumpPower = oldJump, oldUse end
    jumpOn = v
end)
stepper("Tinggi lompat", 50, 500, 25, 100, function(v) jump = v end)
local infJump = false
toggle("Inf Jump", function(v) infJump = v end)
on(Input.JumpRequest, function()
    local _, hum = character()
    if infJump and hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)
local flySpeed, velocity, gyro = 60, nil, nil
local function fly(v)
    if velocity then velocity:Destroy() gyro:Destroy() velocity = nil end
    local _, hum, root = character()
    if hum then hum.PlatformStand = v end
    if v and root then
        velocity, gyro = Instance.new("BodyVelocity", root), Instance.new("BodyGyro", root)
        velocity.MaxForce, gyro.MaxTorque = Vector3.one * 1e6, Vector3.one * 1e6
    end
end
toggle("Fly", fly)
stepper("Kecepatan fly", 20, 300, 20, 60, function(v) flySpeed = v end)
local noclip, changed = false, {}
toggle("NoClip", function(v)
    noclip = v
    if not v then
        for part in pairs(changed) do part.CanCollide = true end
        changed = {}
    end
end)
local gravity = workspace.Gravity
toggle("Gravitasi bulan", function(v) workspace.Gravity = v and 35 or gravity end)

-- jalan melayang setinggi lantai terakhir
local floor, floorY
toggle("Jalan melayang", function(v)
    if floor then floor:Destroy() floor = nil end
    local _, hum, root = character()
    if v and root then
        floorY = root.Position.Y - (hum.HipHeight > 0 and hum.HipHeight + root.Size.Y / 2 or 3)
        floor = Instance.new("Part")
        floor.Anchored, floor.Transparency, floor.Size = true, 1, Vector3.new(8, 1, 8)
        floor.Parent = workspace
    end
end)
on(Run.Stepped, function()
    local char, hum, root = character()
    if not (floor and hum) then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {char, floor}
    local hit = workspace:Raycast(root.Position, Vector3.new(0, -4.5, 0), params)
    if hit and hit.Instance.CanCollide then floorY = hit.Position.Y end
    floor.Position = Vector3.new(root.Position.X, floorY - 0.55, root.Position.Z)
end)

-- anti knockback
local anti, safe = false, nil
local MOVERS = {"BodyVelocity", "BodyForce", "BodyThrust", "BodyAngularVelocity", "LinearVelocity",
    "VectorForce", "AngularVelocity"}
toggle("Anti Knockback", function(v)
    anti, safe = v, nil
    local _, hum = character()
    if hum then
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not v)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not v)
        end

end)
local function guard()
    local char, hum, root = character()
    if not (anti and hum) or velocity then return end
    for _, o in ipairs(char:GetDescendants()) do
        if table.find(MOVERS, o.ClassName) then o:Destroy() end
    end
    -- pemain lain tidak bisa mendorong badan kita
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and other.Character then
            for _, o in ipairs(other.Character:GetDescendants()) do
                if o:IsA("BasePart") then o.CanCollide = false end
            end
        end
    end
    local v = root.AssemblyLinearVelocity
    local flat = Vector3.new(v.X, 0, v.Z).Magnitude
    if flat > hum.WalkSpeed * 1.4 + 8 or v.Y > 90 then
        root.AssemblyLinearVelocity = hum.MoveDirection * hum.WalkSpeed
        root.AssemblyAngularVelocity = Vector3.zero
        if safe and (root.Position - safe.Position).Magnitude < 60 then root.CFrame = safe end
        hum.PlatformStand = false
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    else
        safe = root.CFrame
    end
end
on(Run.Stepped, guard)
on(Run.Heartbeat, guard)

on(Run.Stepped, function()
    local char, hum = character()
    if not hum then return end
    if walkOn then hum.WalkSpeed = walk end
    if jumpOn then hum.UseJumpPower, hum.JumpPower = true, jump end
    if noclip then
        for _, o in ipairs(char:GetDescendants()) do
            if o:IsA("BasePart") and o.CanCollide then changed[o], o.CanCollide = true, false end
        end
    end
end)
on(Run.RenderStepped, function()
    local _, hum = character()
    if not (velocity and velocity.Parent and hum) then return end
    local cam = workspace.CurrentCamera.CFrame
    local look = Vector3.new(cam.LookVector.X, 0, cam.LookVector.Z)
    local move = Vector3.zero
    if look.Magnitude > 0.01 then
        local rel = CFrame.lookAt(Vector3.zero, look):VectorToObjectSpace(hum.MoveDirection)
        move = cam.LookVector * -rel.Z + cam.RightVector * rel.X
    end
    velocity.Velocity, gyro.CFrame = move * flySpeed, cam
end)

---------------- TELEPORT ----------------
newPage("TELEPORT")
local saved
button("Simpan posisi", "SAVE", function(b)
    local _, _, root = character()
    if root then saved, b.Text = root.CFrame, "SAVED" end
end)
button("Ke posisi tersimpan", "GO", function()
    local char = character()
    if char and saved then char:PivotTo(saved) end
end)
local index, target = 0, nil
button("Pilih player (ketuk ganti)", "-", function(b)
    local list = Players:GetPlayers()
    table.remove(list, table.find(list, player))
    if #list == 0 then b.Text = "kosong" return end
    index = index % #list + 1
    target = list[index]
    b.Text = string.sub(target.Name, 1, 10)
end)
button("TP ke player", "GO", function()
    local char = character()
    if char and target and target.Character then
        char:PivotTo(target.Character:GetPivot() * CFrame.new(0, 0, 4))
    end
end)
local clickTp = false
toggle("Tap untuk teleport", function(v) clickTp = v end)
on(Input.TouchTapInWorld, function(pos, processed)
    local char = character()
    if not (clickTp and char) or processed then return end
    local ray = workspace.CurrentCamera:ViewportPointToRay(pos.X, pos.Y)
    local hit = workspace:Raycast(ray.Origin, ray.Direction * 1000)
    if hit then char:PivotTo(CFrame.new(hit.Position + Vector3.new(0, 4, 0))) end
end)

---------------- VISUAL ----------------
newPage("VISUAL")
local esp, color, marks = false, Color3.new(1, 1, 1), {}
local function clear()
    for _, o in ipairs(marks) do o:Destroy() end
    marks = {}
end
local function draw()
    clear()
    if not esp then return end
    local c = color or Color3.fromHSV(os.clock() * 0.3 % 1, 1, 1)
    for _, other in ipairs(Players:GetPlayers()) do
        local head = other ~= player and other.Character and other.Character:FindFirstChild("Head")
        if head then
            local h = Instance.new("Highlight", gui)
            h.Adornee, h.FillColor, h.OutlineColor = other.Character, c, c
            local tag = Instance.new("BillboardGui", gui)
            tag.Adornee, tag.AlwaysOnTop, tag.Size = head, true, UDim2.fromOffset(200, 24)
            tag.StudsOffset = Vector3.new(0, 2.5, 0)
            make("TextLabel", tag, 0, 0, 200, 24, nil, other.DisplayName, 18).TextColor3 = c
            table.insert(marks, h)
            table.insert(marks, tag)
        end
    end
end
toggle("ESP player + nama", function(v) esp = v draw() end)
local espColors = table.clone(PALETTE)
table.insert(espColors, {"Pelangi"})
dropdown("Warna ESP", espColors, function(item)
    color = item[2]
    draw()
end)
local light = {}
toggle("Full bright", function(v)
    if v then
        light = {Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows, Lighting.Ambient}
        Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd = 2, 14, 1e6
        Lighting.GlobalShadows, Lighting.Ambient = false, rgb(180, 180, 180)
    else
        Lighting.Brightness, Lighting.ClockTime, Lighting.FogEnd, Lighting.GlobalShadows, Lighting.Ambient = table.unpack(light)
    end
end)
local fov = workspace.CurrentCamera.FieldOfView
stepper("Sudut pandang", 50, 120, 10, math.floor(fov), function(v) workspace.CurrentCamera.FieldOfView = v end)
table.insert(cleanups, function() workspace.CurrentCamera.FieldOfView = fov clear() end)

---------------- LAINNYA ----------------
newPage("LAINNYA")
local antiAfk = false
toggle("Anti AFK", function(v) antiAfk = v end)
on(player.Idled, function()
    if not antiAfk then return end
    pcall(function()
        local virtual = game:GetService("VirtualUser")
        virtual:CaptureController()
        virtual:ClickButton2(Vector2.new())
    end)
end)
button("Rejoin server", "GO", function()
    Teleport:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
end)
button("Pindah server sepi", "GO", function(b)
    local ok, data = pcall(function()
        return Http:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId
            .. "/servers/Public?sortOrder=Asc&limit=100"))
    end)
    for _, s in ipairs(ok and data.data or {}) do
        if s.id ~= game.JobId and s.playing and s.playing < s.maxPlayers then
            return Teleport:TeleportToPlaceInstance(game.PlaceId, s.id, player)
        end
    end
    b.Text = "GAGAL"
end)
button("Reset karakter", "GO", function()
    local _, hum = character()
    if hum then hum.Health = 0 end
end)

---------------- EMOTE ----------------
newPage("EMOTE")
local track, emoteSpeed = nil, 1
local function stopEmote()
    if track then track:Stop() track = nil end
end
-- ambil animasi dari script Animate milik karakter (R6 maupun R15)
local function emote(folderName, label)
    button(label, "PLAY", function(b)
        stopEmote()
        local char, hum = character()
        local animate = char and char:FindFirstChild("Animate")
        local folder = animate and animate:FindFirstChild(folderName)
        local anim = folder and folder:FindFirstChildOfClass("Animation")
        local animator = hum and hum:FindFirstChildOfClass("Animator")
        if not (anim and animator) then b.Text = "TIDAK ADA" return end
        local ok, result = pcall(function() return animator:LoadAnimation(anim) end)
        if not ok then b.Text = "GAGAL" return end
        track = result
        track.Priority, track.Looped = Enum.AnimationPriority.Action, true
        track:Play()
        track:AdjustSpeed(emoteSpeed)
    end)
end
button("Hentikan emote", "STOP", stopEmote)
stepper("Kecepatan emote", 1, 5, 1, 1, function(v)
    emoteSpeed = v
    if track then track:AdjustSpeed(v) end
end)
emote("wave", "Lambaikan tangan")
emote("point", "Menunjuk")
emote("cheer", "Bersorak")
emote("laugh", "Tertawa")
emote("dance", "Joget 1")
emote("dance2", "Joget 2")
emote("dance3", "Joget 3")
on(player.CharacterAdded, stopEmote)
table.insert(cleanups, stopEmote)

---------------- EMOTE ----------------
newPage("EMOTE")
local emote, tenths = nil, 10
local function stopEmote()
    if emote then emote:Stop() emote = nil end
end
local speedRow = row("Kecepatan: 1.0x")
for i, sign in ipairs({-1, 1}) do
    local b = make("TextButton", speedRow, 196 + (i - 1) * 45, 5, 41, 22, BTN, sign < 0 and "-" or "+", 16)
    on(b.MouseButton1Click, function()
        -- langkah 0.1 di bawah 1x
        local step = (tenths + (sign > 0 and 1 or 0) <= 10) and 1 or 5
        tenths = math.clamp(tenths + sign * step, 1, 30)
        speedRow:FindFirstChildOfClass("TextLabel").Text = string.format("Kecepatan: %.1fx", tenths / 10)
    end)
end
on(Run.Heartbeat, function()
    if emote and emote.IsPlaying then emote:AdjustSpeed(tenths / 10) end
end)
button("Hentikan emote", "STOP", stopEmote)
local function playing(hum)
    local animator = hum:FindFirstChildOfClass("Animator")
    return animator and animator:GetPlayingAnimationTracks() or {}
end
for _, name in ipairs({"dance", "dance2", "dance3", "wave", "cheer", "laugh", "point"}) do
    button(name, "PLAY", function()
        local _, hum = character()
        if not hum then return end
        stopEmote()
        local before = {}
        for _, t in ipairs(playing(hum)) do before[t] = true end
        pcall(function() hum:PlayEmote(name) end)
        task.wait(0.1)
        for _, t in ipairs(playing(hum)) do
            if not before[t] then emote = t end
        end
    end)
end
-- emote yang terpasang di avatarmu
pcall(function()
    local _, hum = character()
    for name, ids in pairs(hum:GetAppliedDescription():GetEmotes()) do
        button(string.sub(name, 1, 22), "PLAY", function()
            local _, h = character()
            stopEmote()
            pcall(function()
                local ok, track = h:PlayEmoteAndGetAnimTrackById(ids[1])
                if ok then emote = track end
            end)
        end)
    end
end)
table.insert(cleanups, stopEmote)

---------------- AI (GEMINI) ----------------
newPage("AI")
page:FindFirstChildOfClass("UIListLayout"):Destroy()
local MODEL = "gemini-3.8-flash"
local KEY_FILE = "scfall_key.txt" -- disimpan di HP, jangan taruh key di script
local request = request or http_request or (syn and syn.request)
local key, lastId, busy = nil, nil, false
pcall(function() if isfile(KEY_FILE) then key = readfile(KEY_FILE) end end)

local function inputBox(y, w, hint)
    local b = make("TextBox", page, 6, y, w, 28, ROW, "", 12)
    b.Font, b.PlaceholderText, b.ClearTextOnFocus = Enum.Font.Gotham, hint, false
    b.ClipsDescendants = true
    return b
end
local keyBox = inputBox(6, 200, key and "Key tersimpan" or "Tempel API key di sini")
local saveKey = make("TextButton", page, 212, 6, 82, 28, BTN, "SIMPAN", 12)
local askBox = inputBox(40, 200, "Ketik pertanyaan...")
local send = make("TextButton", page, 212, 40, 82, 28, GREEN, "KIRIM", 12)
local answer = make("TextLabel", page, 8, 76, 282, 20, nil, "Jawaban muncul di sini.", 13)
answer.Font, answer.TextWrapped, answer.AutomaticSize = Enum.Font.Gotham, true, Enum.AutomaticSize.Y
answer.TextXAlignment, answer.TextYAlignment = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top
page.AutomaticCanvasSize = Enum.AutomaticSize.Y

on(saveKey.MouseButton1Click, function()
    local typed = keyBox.Text:gsub("%s", "")
    if typed == "" then return end
    key, lastId = typed, nil
    pcall(function() writefile(KEY_FILE, key) end)
    keyBox.Text, keyBox.PlaceholderText = "", "Key tersimpan"
end)

local function readAnswer(data)
    local out = {}
    for _, step in ipairs(data.steps or {}) do
        if step.type == "model_output" then
            for _, c in ipairs(step.content or {}) do
                if c.text then table.insert(out, c.text) end
            end
        end
    end
    for _, c in ipairs(data.outputs or {}) do
        if c.type == "text" and c.text then table.insert(out, c.text) end
    end
    return data.output_text or table.concat(out, "\n")
end

on(send.MouseButton1Click, function()
    local question = askBox.Text
    if busy or question == "" then return end
    if not key then answer.Text = "Simpan API key dulu." return end
    if not request then answer.Text = "Executor tidak mendukung request." return end
    busy, send.Text, answer.Text = true, "...", "Menunggu jawaban..."
    task.delay(30, function()
        if busy then busy, send.Text, answer.Text = false, "KIRIM", "Tidak ada balasan, coba lagi." end
    end)
    local ok, result = pcall(function()
        local res = request({
            Url = "https://generativelanguage.googleapis.com/v1beta/interactions",
            Method = "POST",
            Headers = {["Content-Type"] = "application/json", ["x-goog-api-key"] = key},
            Body = Http:JSONEncode({
                model = MODEL, input = question, previous_interaction_id = lastId,
                system_instruction = "Jawab singkat dalam bahasa pengguna, tanpa markdown.",
            }),
        })
        local data = Http:JSONDecode(res.Body)
        if res.StatusCode ~= 200 then
            lastId = nil
            return "Error " .. res.StatusCode .. ": " .. tostring(data.error and data.error.message)
        end
        lastId = data.id
        local text = readAnswer(data)
        return text ~= "" and text or "Jawaban kosong, coba lagi."
    end)
    answer.Text = ok and result or ("Gagal: " .. tostring(result):sub(-200))
    askBox.Text, busy, send.Text = "", false, "KIRIM"
end)

---------------- PENGATURAN UI ----------------
newPage("UI")
local UI_FILE = "scfall_ui.json"
local cfg = {theme = {64, 73, 134}, accent = {176, 183, 249}, text = {255, 255, 255},
    alpha = 0, bright = 0, corner = 10, font = "Arcade"}
pcall(function() for k, v in pairs(Http:JSONDecode(readfile(UI_FILE))) do cfg[k] = v end end)
local function shade(c, amount)
    return c:Lerp(amount > 0 and Color3.new(1, 1, 1) or Color3.new(0, 0, 0), math.abs(amount))
end
local function apply()
    local theme, k = rgb(table.unpack(cfg.theme)), cfg.bright / 100
    BG, ROW = shade(theme, k), shade(shade(theme, -0.4), k)
    BTN = shade(rgb(table.unpack(cfg.accent)), k)
    local colors = {bg = BG, row = ROW, btn = BTN, win = shade(shade(theme, -0.7), k)}
    for _, o in ipairs(gui:GetDescendants()) do
        if not o:FindFirstAncestorWhichIsA("BillboardGui") then
            local role = o:GetAttribute("role")
            if role then
                if o.BackgroundColor3 ~= GREEN then o.BackgroundColor3 = colors[role] end
                o.BackgroundTransparency = cfg.alpha / 100
            end
            if o:IsA("UICorner") and o.Parent.Name ~= "Logo" then o.CornerRadius = UDim.new(0, cfg.corner) end
            if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                if not o:GetAttribute("swatch") then
                    o.TextColor3, o.Font = rgb(table.unpack(cfg.text)), Enum.Font[cfg.font]
                end
            end
        end
    end
    show(current)
    pcall(function() writefile(UI_FILE, Http:JSONEncode(cfg)) end)
end
local function colorChoice(name, key)
    dropdown(name, PALETTE, function(item)
        local c = item[2]
        cfg[key] = {math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255)}
        apply()
    end)
end
colorChoice("Warna tema", "theme")
colorChoice("Warna tombol", "accent")
colorChoice("Warna tulisan", "text")
dropdown("Font", {{"Arcade"}, {"Gotham"}, {"GothamBlack"}, {"Code"}, {"Cartoon"}, {"SciFi"}},
    function(item) cfg.font = item[1] apply() end)
stepper("Transparan %", 0, 80, 10, cfg.alpha, function(v) cfg.alpha = v apply() end)
stepper("Cahaya UI", -50, 50, 10, cfg.bright, function(v) cfg.bright = v apply() end)
stepper("Sudut bulat", 0, 16, 2, cfg.corner, function(v) cfg.corner = v apply() end)
local exposure = Lighting.ExposureCompensation
stepper("Cahaya game", -3, 3, 1, 0, function(v) Lighting.ExposureCompensation = exposure + v end)
table.insert(cleanups, function() Lighting.ExposureCompensation = exposure end)

---------------- TUTUP, KECILKAN, UKURAN ----------------
show("GERAK")
local logo = make("TextButton", gui, 20, 90, 54, 54, rgb(244, 67, 54), "X", 30)
logo.Visible, logo.Draggable, logo.Name = false, true, "Logo"
logo:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)
on(mini.MouseButton1Click, function() main.Visible, logo.Visible = false, true end)
on(logo.MouseButton1Click, function() main.Visible, logo.Visible = true, false end)
local grip = make("TextButton", main, 8, 262, 26, 24, BG, "✥", 18)
local from, start
local function press(t) return t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 end
on(grip.InputBegan, function(i)
    if press(i.UserInputType) then from, start, main.Draggable = i.Position, scale.Scale, false end
end)
on(Input.InputChanged, function(i)
    if from and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
        local d = i.Position - from
        scale.Scale = math.clamp(start + (d.Y - d.X) / 400, 0.5, 1.8)
    end
end)
on(Input.InputEnded, function(i)
    if press(i.UserInputType) then from, main.Draggable = nil, true end
end)
apply()
task.spawn(function()
    while gui.Parent do
        if esp then draw() end
        task.wait(1)
    end
end)
local function shutdown()
    for _, fn in ipairs(cleanups) do pcall(fn) end
    for _, c in ipairs(connections) do c:Disconnect() end
    gui:Destroy()
end
env.SCHUB_CLOSE = shutdown
on(close.MouseButton1Click, shutdown)
