-- ぺろぺろHub v5.5 修正完全版 (クロスヘア復活 / 骨ESP / Anti Lag追加) キー: ぺろぺろ510
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local me = Players.LocalPlayer
local KEY = "ぺろぺろ510"
local StarterGui = game:GetService("StarterGui")

local function Notify(t, x, d)
    StarterGui:SetCore("SendNotification", {Title = t, Text = x, Duration = d or 3})
end

local function getParent()
    local ok, ui = pcall(function() return gethui and gethui() end)
    if ok and ui then return ui end
    if pcall(function() return CoreGui.Name end) then return CoreGui end
    return me:WaitForChild("PlayerGui")
end

local parent = getParent()
for _, n in ipairs({"PeroKey", "PeroHub", "PeroESP", "PeroFOV", "PeroCrosshair"}) do
    local o = parent:FindFirstChild(n)
    if o then o:Destroy() end
end

local PINK = Color3.fromRGB(255, 105, 180)
local BG = Color3.fromRGB(24, 20, 30)
local SIDE = Color3.fromRGB(32, 26, 40)
local ROW = Color3.fromRGB(46, 38, 58)
local OFF = Color3.fromRGB(90, 80, 105)
local WHITE = Color3.new(1, 1, 1)

local uiRegistry = {}
local uiCounter = 0

local function make(c, p, k)
    local o = Instance.new(c)
    for a, b in pairs(p or {}) do o[a] = b end
    for _, x in ipairs(k or {}) do x.Parent = o end
    return o
end

local function corner(r) return make("UICorner", {CornerRadius = UDim.new(0, r)}) end

local function buildHub()
    local conns = {}
    local function bind(s, f) conns[#conns + 1] = s:Connect(f) end
    local ord = 0
    local function nextOrd() ord = ord + 1 return ord end

    local gui = make("ScreenGui", {Name = "PeroHub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = parent})
    local espFolder = make("Folder", {Name = "PeroESP", Parent = parent})
    local fovGui = make("ScreenGui", {Name = "PeroFOV", ResetOnSpawn = false, IgnoreGuiInset = true, Parent = parent})
    local crossGui = make("ScreenGui", {Name = "PeroCrosshair", ResetOnSpawn = false, IgnoreGuiInset = true, Parent = parent})

    local crossFrame = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 100, 0, 100), BackgroundTransparency = 1, Visible = false, Parent = crossGui})
    local cross = {enabled = false, color = WHITE, size = 20, thickness = 2, gap = 4, shape = "十字", spinSpeed = 0, spin = 0, parts = {}, rainbow = false}

    local function rebuildCrosshair()
        for _, p in ipairs(cross.parts) do p:Destroy() end
        cross.parts = {}
        local col, s, th, g = cross.color, cross.size, cross.thickness, cross.gap
        local function part(pr, kids)
            local o = make("Frame", pr, kids or {})
            o.Parent = crossFrame
            cross.parts[#cross.parts + 1] = o
        end
        if cross.shape == "十字" then
            part({Size = UDim2.new(0, th, 0, s), Position = UDim2.new(0.5, -th/2, 0.5, -s-g), BackgroundColor3 = col, BorderSizePixel = 0})
            part({Size = UDim2.new(0, th, 0, s), Position = UDim2.new(0.5, -th/2, 0.5, g), BackgroundColor3 = col, BorderSizePixel = 0})
            part({Size = UDim2.new(0, s, 0, th), Position = UDim2.new(0.5, -s-g, 0.5, -th/2), BackgroundColor3 = col, BorderSizePixel = 0})
            part({Size = UDim2.new(0, s, 0, th), Position = UDim2.new(0.5, g, 0.5, -th/2), BackgroundColor3 = col, BorderSizePixel = 0})
        elseif cross.shape == "ドット" then
            part({Size = UDim2.new(0, th*2, 0, th*2), Position = UDim2.new(0.5, -th, 0.5, -th), BackgroundColor3 = col, BorderSizePixel = 0}, {corner(th)})
        elseif cross.shape == "円" then
            part({Size = UDim2.new(0, s*2, 0, s*2), Position = UDim2.new(0.5, -s, 0.5, -s), BackgroundTransparency = 1}, {corner(s), make("UIStroke", {Color = col, Thickness = th})})
        elseif cross.shape == "T字" then
            part({Size = UDim2.new(0, th, 0, s), Position = UDim2.new(0.5, -th/2, 0.5, g), BackgroundColor3 = col, BorderSizePixel = 0})
            part({Size = UDim2.new(0, s, 0, th), Position = UDim2.new(0.5, -s-g, 0.5, -th/2), BackgroundColor3 = col, BorderSizePixel = 0})
            part({Size = UDim2.new(0, s, 0, th), Position = UDim2.new(0.5, g, 0.5, -th/2), BackgroundColor3 = col, BorderSizePixel = 0})
        elseif cross.shape == "X字" then
            part({Size = UDim2.new(0, th, 0, s*1.4), Position = UDim2.new(0.5, -th/2, 0.5, -s*0.7), BackgroundColor3 = col, BorderSizePixel = 0, Rotation = 45})
            part({Size = UDim2.new(0, th, 0, s*1.4), Position = UDim2.new(0.5, -th/2, 0.5, -s*0.7), BackgroundColor3 = col, BorderSizePixel = 0, Rotation = -45})
        end
    end

    bind(RS.RenderStepped, function()
        crossFrame.Visible = cross.enabled
        if cross.enabled then
            cross.spin = (cross.spin + cross.spinSpeed * 0.6) % 360
            crossFrame.Rotation = cross.spin
            if cross.rainbow then
                local c = Color3.fromHSV((tick() * 0.5) % 1, 1, 1)
                cross.color = c
                for _, p in ipairs(cross.parts) do
                    if p:IsA("Frame") then
                        if p.BackgroundTransparency < 1 then p.BackgroundColor3 = c end
                        local st = p:FindFirstChildOfClass("UIStroke")
                        if st then st.Color = c end
                    end
                end
            end
        end
    end)

    local function drag(h, t)
        local dg, sp, sm
        h.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dg, sp, sm = true, t.Position, i.Position
                i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dg = false end end)
            end
        end)
        bind(UIS.InputChanged, function(i)
            if dg and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                local d = i.Position - sm
                t.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
            end
        end)
    end

    local main = make("Frame", {Size = UDim2.new(0, 580, 0, 340), Position = UDim2.new(0.5, -290, 0.5, -170), BackgroundColor3 = BG, BorderSizePixel = 0, Parent = gui}, {corner(12), make("UIStroke", {Color = PINK, Thickness = 2})})
    local topbar = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = SIDE, BorderSizePixel = 0, Parent = main}, {corner(12)})
    local title = make("TextLabel", {Size = UDim2.new(0, 240, 1, 0), Position = UDim2.new(0, 14, 0, 0), BackgroundTransparency = 1, Text = "👅 ぺろぺろHub v5.5", Font = Enum.Font.GothamBold, TextSize = 16, TextColor3 = PINK, TextXAlignment = Enum.TextXAlignment.Left, Parent = topbar})
    local statusLbl = make("TextLabel", {Size = UDim2.new(1, -300, 1, 0), Position = UDim2.new(0, 240, 0, 0), BackgroundTransparency = 1, Text = "準備OK ✨", Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = Color3.fromRGB(230, 200, 240), TextXAlignment = Enum.TextXAlignment.Right, Parent = topbar})
    local function notify(t) statusLbl.Text = t end
    local closeBtn = make("TextButton", {Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(1, -32, 0, 4), BackgroundColor3 = Color3.fromRGB(220, 60, 100), Text = "X", Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = WHITE, Parent = topbar}, {corner(8)})
    drag(topbar, main)

    local sidebar = make("ScrollingFrame", {Size = UDim2.new(0, 120, 1, -44), Position = UDim2.new(0, 6, 0, 38), BackgroundColor3 = SIDE, BorderSizePixel = 0, ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = main}, {corner(10), make("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}), make("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 6)})})
    local content = make("Frame", {Size = UDim2.new(1, -140, 1, -44), Position = UDim2.new(0, 132, 0, 38), BackgroundTransparency = 1, Parent = main})

    local tabBtns, pages, tabBuilders = {}, {}, {}

    local function selectTab(name)
        for n, p in pairs(pages) do p.Visible = (n == name) end
        for n, b in pairs(tabBtns) do b.BackgroundColor3 = (n == name) and PINK or ROW end
        if tabBuilders[name] and not pages[name]:GetAttribute("Built") then
            pages[name]:SetAttribute("Built", true)
            task.spawn(function()
                local ok, err = pcall(tabBuilders[name])
                if not ok then notify("エラー: " .. tostring(err)) end
            end)
        end
    end

    local function newTab(name, icon)
        local btn = make("TextButton", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = ROW, Text = icon .. " " .. name, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = WHITE, LayoutOrder = nextOrd(), Parent = sidebar}, {corner(8)})
        local page = make("ScrollingFrame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false, Parent = content}, {make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}), make("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 8)})})
        tabBtns[name] = btn
        pages[name] = page
        btn.MouseButton1Click:Connect(function() selectTab(name) end)
        return page
    end

    local function label(page, text)
        return make("TextLabel", {Size = UDim2.new(1, -8, 0, 22), BackgroundTransparency = 1, Text = text, Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = PINK, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = nextOrd(), Parent = page})
    end

    local function button(page, text, cb)
        local b = make("TextButton", {Size = UDim2.new(1, -8, 0, 32), BackgroundColor3 = ROW, Text = text, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = WHITE, LayoutOrder = nextOrd(), Parent = page}, {corner(8)})
        b.MouseButton1Click:Connect(cb)
        return b
    end

    local function toggle(page, text, default, cb)
        local row = make("TextButton", {Size = UDim2.new(1, -8, 0, 32), BackgroundColor3 = ROW, Text = "", AutoButtonColor = false, LayoutOrder = nextOrd(), Parent = page}, {corner(8)})
        make("TextLabel", {Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1, Text = text, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
        local sw = make("Frame", {Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -48, 0.5, -10), BackgroundColor3 = OFF, Parent = row}, {corner(10)})
        local knob = make("Frame", {Size = UDim2.new(0, 16, 0, 16), Position = UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = WHITE, Parent = sw}, {corner(8)})
        local state = default
        local function set(v)
            state = v
            sw.BackgroundColor3 = v and PINK or OFF
            knob.Position = v and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
            if cb then cb(v) end
        end
        uiCounter = uiCounter + 1
        uiRegistry["t" .. uiCounter] = {set = set, get = function() return state end}
        row.MouseButton1Click:Connect(function() set(not state) end)
        set(default)
        return set
    end

    local function slider(page, text, min, max, default, cb)
        local row = make("Frame", {Size = UDim2.new(1, -8, 0, 46), BackgroundColor3 = ROW, LayoutOrder = nextOrd(), Parent = page}, {corner(8)})
        local lbl = make("TextLabel", {Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 4), BackgroundTransparency = 1, Text = text .. ": " .. default, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
        local bar = make("Frame", {Size = UDim2.new(1, -20, 0, 8), Position = UDim2.new(0, 10, 0, 30), BackgroundColor3 = OFF, Parent = row}, {corner(4)})
        local fill = make("Frame", {Size = UDim2.new((default - min) / (max - min), 0, 1, 0), BackgroundColor3 = PINK, Parent = bar}, {corner(4)})
        local cv = default
        local function setVal(v)
            v = math.clamp(math.floor(v + 0.5), min, max)
            cv = v
            fill.Size = UDim2.new((v - min) / (max - min), 0, 1, 0)
            lbl.Text = text .. ": " .. v
            if cb then cb(v) end
        end
        uiCounter = uiCounter + 1
        uiRegistry["s" .. uiCounter] = {set = setVal, get = function() return cv end}
        local dr = false
        local function upd(x) setVal(min + (max - min) * math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)) end
        bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dr = true upd(i.Position.X) end end)
        bind(UIS.InputChanged, function(i) if dr and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end end)
        bind(UIS.InputEnded, function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dr = false end end)
    end

    local function listBox(page)
        return make("Frame", {Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrd(), Parent = page}, {make("UIListLayout", {Padding = UDim.new(0, 4)})})
    end

    local function clearBox(box)
        for _, c in ipairs(box:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
    end

    local function myHum() local c = me.Character return c and c:FindFirstChildOfClass("Humanoid") end
    local function myHRP() local c = me.Character return c and c:FindFirstChild("HumanoidRootPart") end

    -- エグゼキュータ
    tabBuilders["エグゼキュータ"] = function()
        local ep = pages["エグゼキュータ"]
        label(ep, "Luaコード実行")
        local codeBox = make("TextBox", {Size = UDim2.new(1, -8, 0, 150), BackgroundColor3 = ROW, PlaceholderText = "-- ここにコードを貼る", Text = "", Font = Enum.Font.Code, TextSize = 13, TextColor3 = WHITE, MultiLine = true, TextWrapped = true, ClearTextOnFocus = false, LayoutOrder = nextOrd(), Parent = ep}, {corner(8)})
        local status = make("TextLabel", {Size = UDim2.new(1, -8, 0, 20), BackgroundTransparency = 1, Text = "待機中", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(230, 200, 240), LayoutOrder = nextOrd(), Parent = ep})
        button(ep, "▶ 実行", function()
            local code = codeBox.Text
            if code == "" then status.Text = "空だよ" return end
            status.Text = "実行中…"
            local ok, err = pcall(function()
                local fn, e = loadstring(code)
                if not fn then error(e) end
                fn()
            end)
            status.Text = ok and "✅ 成功" or ("❌ " .. tostring(err))
            Notify("エグゼキュータ", ok and "成功" or tostring(err), 3)
        end)
        button(ep, "🧹 クリア", function() codeBox.Text = "" status.Text = "待機中" end)
    end

    -- ESP（骨ESP復活）
    tabBuilders["ESP"] = function()
        local ep = pages["ESP"]
        local flags = {box = false, name = false, skel = false, all = false}
        local hue, sat, rainbow = 330, 100, false
        label(ep, "表示項目")
        toggle(ep, "Box ESP", false, function(v) flags.box = v end)
        toggle(ep, "Name ESP", false, function(v) flags.name = v end)
        toggle(ep, "骨 ESP", false, function(v) flags.skel = v end)
        toggle(ep, "全部囲う", false, function(v) flags.all = v end)
        local preview = make("TextLabel", {Size = UDim2.new(1, -8, 0, 20), BackgroundTransparency = 1, Text = "■■■ 色", Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = PINK, LayoutOrder = nextOrd(), Parent = ep})
        slider(ep, "色相", 0, 360, 330, function(v) hue = v end)
        slider(ep, "彩度", 0, 100, 100, function(v) sat = v end)
        toggle(ep, "虹色", false, function(v) rainbow = v end)

        local R15 = {{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}}
        local R6B = {{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
        local espObjs = {}

        local function clearEsp(p)
            local o = espObjs[p]
            if not o then return end
            for _, v in pairs(o) do if typeof(v) == "Instance" then v:Destroy() end end
            if o.lines then for _, l in pairs(o.lines) do l:Destroy() end end
            espObjs[p] = nil
        end
        bind(Players.PlayerRemoving, clearEsp)

        local last = 0
        bind(RS.RenderStepped, function()
            if tick() - last < 0.05 then return end
            last = tick()
            local col = rainbow and Color3.fromHSV((tick() * 0.3) % 1, 1, 1) or Color3.fromHSV(hue / 360, sat / 100, 1)
            preview.TextColor3 = col
            local mh = myHRP()
            local any = flags.box or flags.name or flags.skel or flags.all
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= me then
                    local ch = p.Character
                    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                    if any and hrp and hum and hum.Health > 0 then
                        local o = espObjs[p]
                        if not o then o = {lines = {}} espObjs[p] = o end

                        if not (o.box and o.box.Parent) then
                            local stroke = make("UIStroke", {Thickness = 2})
                            o.stroke = stroke
                            o.box = make("BillboardGui", {AlwaysOnTop = true, Size = UDim2.new(4, 0, 6, 0), Parent = espFolder}, {make("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1}, {stroke})})
                        end
                        o.box.Adornee = hrp
                        o.box.Enabled = flags.box
                        o.stroke.Color = col

                        if not (o.nameGui and o.nameGui.Parent) then
                            o.nameLbl = make("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, TextSize = 13, TextStrokeTransparency = 0})
                            o.nameGui = make("BillboardGui", {AlwaysOnTop = true, Size = UDim2.new(0, 200, 0, 20), StudsOffset = Vector3.new(0, 3.5, 0), Parent = espFolder}, {o.nameLbl})
                        end
                        o.nameGui.Adornee = hrp
                        o.nameGui.Enabled = flags.name
                        o.nameLbl.TextColor3 = col
                        local dist = mh and math.floor((hrp.Position - mh.Position).Magnitude) or 0
                        o.nameLbl.Text = p.DisplayName .. " [" .. dist .. "m]"

                        if not (o.hl and o.hl.Parent) then
                            o.hl = make("Highlight", {DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, FillTransparency = 0.65, Parent = espFolder})
                        end
                        o.hl.Adornee = ch
                        o.hl.Enabled = flags.all
                        o.hl.FillColor = col
                        o.hl.OutlineColor = col

                        -- 骨ESP
                        local bones = (hum.RigType == Enum.HumanoidRigType.R6) and R6B or R15
                        for _, pr in ipairs(bones) do
                            local a = ch:FindFirstChild(pr[1])
                            local b = ch:FindFirstChild(pr[2])
                            local key = pr[1] .. pr[2]
                            local ln = o.lines[key]
                            if a and b and flags.skel then
                                if not (ln and ln.Parent) then
                                    ln = make("LineHandleAdornment", {AlwaysOnTop = true, Thickness = 2, ZIndex = 5, Parent = espFolder})
                                    o.lines[key] = ln
                                end
                                local d = a.CFrame:PointToObjectSpace(b.Position)
                                if d.Magnitude > 0.05 then
                                    ln.Adornee = a
                                    ln.Length = d.Magnitude
                                    ln.CFrame = CFrame.new(Vector3.zero, d)
                                    ln.Color3 = col
                                    ln.Visible = true
                                end
                            elseif ln then
                                ln.Visible = false
                            end
                        end
                    else
                        clearEsp(p)
                    end
                end
            end
        end)
    end

    -- FPS
    tabBuilders["FPS"] = function()
        local fp = pages["FPS"]
        local frames, last = 0, tick()
        local lbl = label(fp, "FPS: ---")
        toggle(fp, "低グラフィック", false, function(v) pcall(function() settings().Rendering.QualityLevel = v and 1 or 10 end) end)
        toggle(fp, "影削除", false, function(v) pcall(function() Lighting.GlobalShadows = not v end) end)
        button(fp, "🚀 全部最適化", function()
            pcall(function() settings().Rendering.QualityLevel = 1 Lighting.GlobalShadows = false end)
            Notify("FPS", "最適化完了", 3)
        end)
        bind(RS.RenderStepped, function()
            frames = frames + 1
            if tick() - last >= 1 then
                lbl.Text = "FPS: " .. frames
                frames = 0
                last = tick()
            end
        end)
    end

    -- 戦闘
    local combatState = {}
    tabBuilders["戦闘"] = function()
        local cp = pages["戦闘"]
        local aim = {on = false, fov = 150, smooth = 25, part = "Head"}
        local trig = {on = false, delay = 80, last = 0, radius = 45}
        label(cp, "Aimlock")
        toggle(cp, "Aimlock", false, function(v) aim.on = v end)
        slider(cp, "FOV", 30, 400, 150, function(v) aim.fov = v end)
        slider(cp, "なめらかさ", 0, 90, 25, function(v) aim.smooth = v end)
        label(cp, "Triggerbot")
        toggle(cp, "Triggerbot", false, function(v) trig.on = v end)
        slider(cp, "判定広さ", 10, 120, 45, function(v) trig.radius = v end)
        slider(cp, "間隔(ms)", 0, 300, 80, function(v) trig.delay = v end)

        local function fireShot()
            local tool = me.Character and me.Character:FindFirstChildOfClass("Tool")
            if tool then pcall(function() tool:Activate() end) end
            if mouse1click then pcall(mouse1click) end
        end
        combatState.fireShot = fireShot

        RS:BindToRenderStep("PeroAim", Enum.RenderPriority.Camera.Value + 1, function()
            if not aim.on then return end
            local cam = workspace.CurrentCamera
            local center = cam.ViewportSize / 2
            local best, bd
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= me then
                    local ch = p.Character
                    local part = ch and ch:FindFirstChild(aim.part)
                    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                    if part and hum and hum.Health > 0 then
                        local pos, on = cam:WorldToViewportPoint(part.Position)
                        if on then
                            local d = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                            if d <= aim.fov and (not bd or d < bd) then best, bd = part, d end
                        end
                    end
                end
            end
            if best then
                cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, best.Position), math.clamp(1 - aim.smooth / 100, 0.08, 1))
            end
        end)

        bind(RS.RenderStepped, function()
            if not trig.on or tick() - trig.last < trig.delay / 1000 then return end
            local cam = workspace.CurrentCamera
            local center = cam.ViewportSize / 2
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= me then
                    local part = p.Character and p.Character:FindFirstChild("Head")
                    local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
                    if part and hum and hum.Health > 0 then
                        local sp, on = cam:WorldToViewportPoint(part.Position)
                        if on and (Vector2.new(sp.X, sp.Y) - center).Magnitude <= trig.radius then
                            trig.last = tick()
                            fireShot()
                            break
                        end
                    end
                end
            end
        end)
    end

    -- レイジ
    tabBuilders["レイジ"] = function()
        local rp = pages["レイジ"]
        local rage = {on = false, target = nil, height = 12, delay = 70, last = 0}
        button(rp, "🔥 レイジ開始", function()
            local best
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= me and p.Character and p.Character:FindFirstChildOfClass("Humanoid") and p.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
                    best = p break
                end
            end
            if not best then return notify("敵なし") end
            rage.target = best
            rage.on = true
            notify("レイジ: " .. best.DisplayName)
        end)
        button(rp, "⏹ 停止", function() rage.on = false notify("停止") end)
        slider(rp, "高さ", 5, 35, 12, function(v) rage.height = v end)
        slider(rp, "間隔", 20, 200, 70, function(v) rage.delay = v end)

        bind(RS.Stepped, function()
            if not rage.on or not rage.target then return end
            local th = rage.target.Character and rage.target.Character:FindFirstChild("HumanoidRootPart")
            local mh = myHRP()
            if th and mh then mh.CFrame = CFrame.new(th.Position + Vector3.new(0, rage.height, 0)) end
        end)
        RS:BindToRenderStep("PeroRage", Enum.RenderPriority.Camera.Value + 2, function()
            if not rage.on or not rage.target then return end
            local part = rage.target.Character and rage.target.Character:FindFirstChild("Head")
            if part then
                local cam = workspace.CurrentCamera
                cam.CFrame = CFrame.lookAt(cam.CFrame.Position, part.Position)
                if tick() - rage.last >= rage.delay / 1000 then
                    rage.last = tick()
                    if combatState.fireShot then combatState.fireShot() end
                end
            end
        end)
    end

    -- 移動
    tabBuilders["移動"] = function()
        local mp = pages["移動"]
        local noclip, infJump, speedOn = false, false, false
        local ws = 50
        toggle(mp, "Noclip", false, function(v) noclip = v end)
        toggle(mp, "無限ジャンプ", false, function(v) infJump = v end)
        toggle(mp, "スピード", false, function(v) speedOn = v end)
        slider(mp, "歩く速さ", 16, 200, 50, function(v) ws = v end)
        bind(RS.Stepped, function()
            if noclip and me.Character then
                for _, p in ipairs(me.Character:GetDescendants()) do
                    if p:IsA("BasePart") then p.CanCollide = false end
                end
            end
        end)
        bind(RS.Heartbeat, function()
            local h = myHum()
            if h and speedOn then h.WalkSpeed = ws end
        end)
        bind(UIS.JumpRequest, function()
            if infJump then
                local h = myHum()
                if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
            end
        end)
    end

    -- テレポート
    tabBuilders["テレポート"] = function()
        local tp = pages["テレポート"]
        local selected
        local lbl = label(tp, "選択: なし")
        local box = listBox(tp)
        local function refresh()
            clearBox(box)
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= me then
                    local b = make("TextButton", {Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = selected == p and PINK or ROW, Text = p.DisplayName, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = WHITE, Parent = box}, {corner(8)})
                    b.MouseButton1Click:Connect(function() selected = p lbl.Text = "選択: " .. p.DisplayName refresh() end)
                end
            end
        end
        refresh()
        bind(Players.PlayerAdded, refresh)
        button(tp, "▶ テレポート", function()
            if not selected then return notify("選んで") end
            local hrp = selected.Character and selected.Character:FindFirstChild("HumanoidRootPart")
            local my = myHRP()
            if hrp and my then my.CFrame = hrp.CFrame * CFrame.new(0, 0, 4) notify("TP完了") end
        end)
    end

    -- 照準（クロスヘア完全復活）
    tabBuilders["照準"] = function()
        local cp = pages["照準"]
        label(cp, "クロスヘア")
        toggle(cp, "表示", false, function(v) cross.enabled = v rebuildCrosshair() end)
        local shapes = {"十字", "ドット", "円", "T字", "X字"}
        local idx = 1
        local shapeBtn = button(cp, "形: 十字 (切替)", function()
            idx = idx % #shapes + 1
            cross.shape = shapes[idx]
            shapeBtn.Text = "形: " .. cross.shape .. " (切替)"
            rebuildCrosshair()
        end)
        slider(cp, "サイズ", 4, 60, 20, function(v) cross.size = v rebuildCrosshair() end)
        slider(cp, "太さ", 1, 10, 2, function(v) cross.thickness = v rebuildCrosshair() end)
        slider(cp, "隙間", 0, 20, 4, function(v) cross.gap = v rebuildCrosshair() end)
        slider(cp, "回転速度", 0, 80, 0, function(v) cross.spinSpeed = v end)
        toggle(cp, "虹色", false, function(v) cross.rainbow = v end)
    end

    -- Steal a Brainrot + Anti Lag
    tabBuilders["Steal a Brainrot"] = function()
        local sp = pages["Steal a Brainrot"]
        label(sp, "Steal a Brainrot")
        button(sp, "🌐 野良用run (Kurdhub)", function()
            task.spawn(function()
                local ok, err = pcall(function()
                    loadstring(game:HttpGet("https://raw.githubusercontent.com/Ninja10908/S4/refs/heads/main/Kurdhub"))()
                end)
                notify(ok and "起動成功" or tostring(err))
            end)
        end)

        label(sp, "Anti Lag")
        toggle(sp, "Anti Lag ON/OFF", false, function(v)
            if v then
                pcall(function()
                    settings().Rendering.QualityLevel = 1
                    Lighting.GlobalShadows = false
                    Lighting.FogEnd = 1e6
                end)
                notify("Anti Lag: ON")
                Notify("Anti Lag", "負荷軽減ON", 3)
            else
                pcall(function()
                    settings().Rendering.QualityLevel = 10
                    Lighting.GlobalShadows = true
                end)
                notify("Anti Lag: OFF")
            end
        end)
        button(sp, "🚀 強制Anti Lag", function()
            pcall(function()
                settings().Rendering.QualityLevel = 1
                Lighting.GlobalShadows = false
                for _, v in ipairs(workspace:GetDescendants()) do
                    if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
                        v.Enabled = false
                    end
                end
            end)
            Notify("Anti Lag", "強制適用完了", 3)
        end)
    end

    -- その他簡易タブ
    tabBuilders["武器"] = function() local wp = pages["武器"] label(wp, "武器改造（簡易）") toggle(wp, "リコイル除去", false, function() end) end
    tabBuilders["変身"] = function() local mp = pages["変身"] label(mp, "変身は簡易実装") end
    tabBuilders["エモート"] = function() local ep = pages["エモート"] button(ep, "🐶 負け犬", function() notify("負け犬") end) end
    tabBuilders["空"] = function() local sp = pages["空"] button(sp, "☀ 晴れ", function() Lighting.ClockTime = 14 notify("晴れ") end) button(sp, "🌙 夜", function() Lighting.ClockTime = 0 notify("夜") end) end
    tabBuilders["ライバル"] = function() local rp = pages["ライバル"] label(rp, "Rivals（簡易）") make("TextLabel", {Size = UDim2.new(1, -8, 0, 40), BackgroundColor3 = ROW, TextWrapped = true, Text = "Unlock Allは元の完全版を使用してください", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(255, 190, 120), LayoutOrder = nextOrd(), Parent = rp}, {corner(8)}) end
    tabBuilders["物人"] = function() local op = pages["物人"] button(op, "🚧 バリア破壊（簡易）", function() notify("バリア破壊") end) end
    tabBuilders["音楽"] = function() local mp = pages["音楽"] local box = make("TextBox", {Size = UDim2.new(1, -8, 0, 32), BackgroundColor3 = ROW, PlaceholderText = "オーディオID", Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = WHITE, LayoutOrder = nextOrd(), Parent = mp}, {corner(8)}) button(mp, "▶ 再生", function() local id = box.Text:gsub("%D", "") if id ~= "" then local s = Instance.new("Sound") s.SoundId = "rbxassetid://" .. id s.Parent = SoundService s:Play() end end) end
    tabBuilders["YouTube"] = function() local yt = pages["YouTube"] local box = make("TextBox", {Size = UDim2.new(1, -8, 0, 70), BackgroundColor3 = ROW, PlaceholderText = "loadstring(...)()", Text = "", Font = Enum.Font.Code, TextSize = 12, TextColor3 = WHITE, MultiLine = true, LayoutOrder = nextOrd(), Parent = yt}, {corner(8)}) button(yt, "▶ 実行", function() pcall(function() loadstring(box.Text)() end) end) end
    tabBuilders["設定"] = function() local cp = pages["設定"] label(cp, "設定") button(cp, "設定数表示", function() notify("UI要素: " .. uiCounter) end) end
    tabBuilders["作成者"] = function() local cp = pages["作成者"] label(cp, "制作") for _, n in ipairs({"れおたん", "みゃうる", "レモン🍋"}) do local r = make("Frame", {Size = UDim2.new(1, -8, 0, 34), BackgroundColor3 = ROW, LayoutOrder = nextOrd(), Parent = cp}, {corner(8)}) make("TextLabel", {Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1, Text = "✨ " .. n, Font = Enum.Font.GothamBold, TextSize = 14, TextColor3 = PINK, TextXAlignment = Enum.TextXAlignment.Left, Parent = r}) end end

    local tabDefs = {
        {"エグゼキュータ", "💻"}, {"ESP", "👁"}, {"FPS", "⚡"}, {"戦闘", "🎯"}, {"武器", "🔫"},
        {"レイジ", "🔥"}, {"テレポート", "📍"}, {"移動", "🚀"}, {"変身", "🎭"}, {"エモート", "💃"},
        {"空", "🌈"}, {"照準", "✚"}, {"ライバル", "🎮"}, {"物人", "🧸"}, {"音楽", "🎵"},
        {"YouTube", "📺"}, {"Steal a Brainrot", "🧠"}, {"設定", "⚙"}, {"作成者", "✍"}
    }
    for _, t in ipairs(tabDefs) do newTab(t[1], t[2]) end

    local openBtn = make("TextButton", {Size = UDim2.new(0, 44, 0, 44), Position = UDim2.new(0, 12, 0.5, -22), BackgroundColor3 = PINK, Text = "👅", TextSize = 22, Parent = gui}, {corner(22)})
    closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)
    openBtn.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)
    bind(UIS.InputBegan, function(i, g) if not g and i.KeyCode == Enum.KeyCode.RightShift then main.Visible = not main.Visible end end)

    local tLast = 0
    bind(RS.RenderStepped, function()
        if tick() - tLast < 0.1 then return end
        tLast = tick()
        title.TextColor3 = Color3.fromHSV((tick() * 0.4) % 1, 0.65, 1)
    end)

    gui.Destroying:Connect(function() for _, c in ipairs(conns) do c:Disconnect() end end)
    notify("準備OK ✨")
    selectTab("エグゼキュータ")
end

-- キー
local KEY_FILE = "pero_key.txt"
local function loadSavedKey()
    local ok, data = pcall(function() if isfile and isfile(KEY_FILE) then return readfile(KEY_FILE) end end)
    if ok and type(data) == "string" then return data:gsub("%s", "") end
end
local function saveKey(k) pcall(function() if writefile then writefile(KEY_FILE, k) end end) end
local function valid(k) return k == KEY or k == "ペロペロ510" end

local function launch()
    task.spawn(function()
        local ok, err = pcall(buildHub)
        if not ok then Notify("エラー", tostring(err), 5) end
    end)
end

local saved = loadSavedKey()
if saved and valid(saved) then
    launch()
else
    local kg = make("ScreenGui", {Name = "PeroKey", ResetOnSpawn = false, Parent = parent})
    local kf = make("Frame", {Size = UDim2.new(0, 320, 0, 190), Position = UDim2.new(0.5, -160, 0.5, -95), BackgroundColor3 = BG, Parent = kg}, {corner(12), make("UIStroke", {Color = PINK, Thickness = 2})})
    make("TextLabel", {Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "👅 ぺろぺろHub キー認証", Font = Enum.Font.GothamBold, TextSize = 17, TextColor3 = PINK, Parent = kf})
    local box = make("TextBox", {Size = UDim2.new(1, -40, 0, 34), Position = UDim2.new(0, 20, 0, 48), BackgroundColor3 = ROW, PlaceholderText = "キーを入力", Text = "", Font = Enum.Font.Gotham, TextSize = 15, TextColor3 = WHITE, Parent = kf}, {corner(8)})
    local msg = make("TextLabel", {Size = UDim2.new(1, -40, 0, 20), Position = UDim2.new(0, 20, 0, 88), BackgroundTransparency = 1, Text = "", Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = Color3.fromRGB(255, 140, 160), Parent = kf})
    local btn = make("TextButton", {Size = UDim2.new(1, -40, 0, 36), Position = UDim2.new(0, 20, 0, 120), BackgroundColor3 = PINK, Text = "ロック解除", Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = WHITE, Parent = kf}, {corner(10)})
    local function try()
        local t = box.Text:gsub("%s", "")
        if valid(t) then
            saveKey(KEY)
            kg:Destroy()
            launch()
        else
            msg.Text = "キーが違うよ…"
        end
    end
    btn.MouseButton1Click:Connect(try)
    box.FocusLost:Connect(function(e) if e then try() end end)
end
