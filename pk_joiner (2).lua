-- ===== PK SHOP JOBID JOINER =====
-- Dan JobId (tu Banana Cat Hub) -> bam JOIN -> tu dong vao server

local Players         = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local UserInputService = game:GetService("UserInputService")
local TweenService    = game:GetService("TweenService")
local lp              = Players.LocalPlayer

local UUID = "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$"

local COLORS = {
    bg     = Color3.fromRGB(18, 18, 24),
    panel  = Color3.fromRGB(28, 28, 38),
    accent = Color3.fromRGB(241, 196, 15),
    text   = Color3.fromRGB(235, 235, 240),
    muted  = Color3.fromRGB(140, 140, 155),
    ok     = Color3.fromRGB(46, 204, 113),
    warn   = Color3.fromRGB(241, 196, 15),
    err    = Color3.fromRGB(231, 76, 60),
}

-- ---------- tao GUI ----------
local parent = (gethui and gethui()) or game:GetService("CoreGui")
pcall(function()
    local old = parent:FindFirstChild("PKJobJoiner")
    if old then old:Destroy() end
end)

local function new(class, props, kids)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    for _, c in ipairs(kids or {}) do c.Parent = o end
    return o
end

local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }) end

local gui = new("ScreenGui", { Name = "PKJobJoiner", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })

local main = new("Frame", {
    Size = UDim2.fromOffset(330, 176),
    Position = UDim2.new(0.5, -165, 0.3, 0),
    BackgroundColor3 = COLORS.bg,
    BorderSizePixel = 0,
    Parent = gui,
}, { corner(12), new("UIStroke", { Color = COLORS.accent, Thickness = 1.5, Transparency = 0.3 }) })

local title = new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 36),
    Position = UDim2.fromOffset(14, 4),
    BackgroundTransparency = 1,
    Text = "PK SHOP  •  Server Joiner",
    TextColor3 = COLORS.accent,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = main,
})

local closeBtn = new("TextButton", {
    Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(1, -34, 0, 9),
    BackgroundColor3 = COLORS.panel,
    Text = "X",
    TextColor3 = COLORS.muted,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    AutoButtonColor = true,
    Parent = main,
}, { corner(6) })

local function label(text, y)
    return new("TextLabel", {
        Size = UDim2.new(1, -28, 0, 16),
        Position = UDim2.fromOffset(14, y),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = COLORS.muted,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = main,
    })
end

local function box(placeholder, y, default)
    return new("TextBox", {
        Size = UDim2.new(1, -28, 0, 32),
        Position = UDim2.fromOffset(14, y),
        BackgroundColor3 = COLORS.panel,
        Text = default or "",
        PlaceholderText = placeholder,
        PlaceholderColor3 = COLORS.muted,
        TextColor3 = COLORS.text,
        Font = Enum.Font.Code,
        TextSize = 13,
        ClearTextOnFocus = false,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = main,
    }, { corner(8), new("UIPadding", { PaddingLeft = UDim.new(0, 10) }) })
end

label("JobId (copy tu Banana Cat Hub) - tu nhan dien map", 44)
local jobBox = box("bf5049cb-b391-4f7e-9c0a-e43ecbca5047", 62)

local joinBtn = new("TextButton", {
    Size = UDim2.new(0.5, -18, 0, 34),
    Position = UDim2.fromOffset(14, 112),
    BackgroundColor3 = COLORS.accent,
    Text = "JOIN SERVER",
    TextColor3 = Color3.fromRGB(20, 20, 20),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = true,
    Parent = main,
}, { corner(8) })

local copyBtn = new("TextButton", {
    Size = UDim2.new(0.5, -18, 0, 34),
    Position = UDim2.new(0.5, 4, 0, 112),
    BackgroundColor3 = COLORS.panel,
    Text = "COPY LINK",
    TextColor3 = COLORS.accent,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    AutoButtonColor = true,
    Parent = main,
}, { corner(8), new("UIStroke", { Color = COLORS.accent, Thickness = 1, Transparency = 0.5 }) })

local statusLbl = new("TextLabel", {
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.fromOffset(14, 152),
    BackgroundTransparency = 1,
    Text = "San sang",
    TextColor3 = COLORS.muted,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = main,
})

gui.Parent = parent

-- ---------- keo tha ----------
do
    local dragging, dragStart, startPos
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPos = true, input.Position, main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- ---------- logic ----------
local function setStatus(text, color)
    statusLbl.Text = text
    statusLbl.TextColor3 = color or COLORS.muted
end

local function trim(s)
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

local joining = false
local currentJob, candidates, idx, gen = nil, {}, 0, 0

-- Roblox khong cho biet JobId thuoc map nao, nen tu thu lan luot:
-- map hien tai truoc, roi cac Sea cua Blox Fruits
local function buildCandidates()
    local list, seen = {}, {}
    local function add(id)
        if id and not seen[id] then
            seen[id] = true
            table.insert(list, id)
        end
    end
    add(game.PlaceId)
    add(2753915549) -- Sea 1
    add(4442272183) -- Sea 2
    add(7449423635) -- Sea 3
    return list
end

local function tryNext()
    idx = idx + 1
    local placeId = candidates[idx]
    if not placeId then
        joining = false
        setStatus("Game chan teleport (773). Bam COPY LINK de vao bang trinh duyet", COLORS.err)
        return
    end
    setStatus("Dang tu nhan dien map (" .. idx .. "/" .. #candidates .. ")...", COLORS.warn)
    local ok = pcall(function()
        TeleportService:TeleportToPlaceInstance(placeId, currentJob, lp)
    end)
    if not ok then
        task.defer(tryNext)
    end
end

local function join()
    if joining then return end

    local jobId = trim(jobBox.Text)

    if not jobId:match(UUID) then
        setStatus("JobId khong hop le (phai dang xxxxxxxx-xxxx-...)", COLORS.err)
        return
    end
    if jobId == game.JobId then
        setStatus("Ban dang o server nay roi", COLORS.warn)
        return
    end

    joining = true
    currentJob = jobId
    candidates = buildCandidates()
    idx = 0
    gen = gen + 1
    local myGen = gen

    if getgenv().PK and getgenv().PK.SetStatus then
        pcall(getgenv().PK.SetStatus, "Đang xử lý", "Đang join server " .. jobId:sub(1, 8) .. "...")
    end

    tryNext()

    -- 40s van chua chuyen duoc thi mo khoa de thu lai
    task.delay(40, function()
        if joining and gen == myGen then
            joining = false
            setStatus("Chua vao duoc, thu lai hoac kiem tra JobId", COLORS.warn)
        end
    end)
end

TeleportService.TeleportInitFailed:Connect(function(_, result)
    if not joining then return end
    if tostring(result):find("GameFull") then
        joining = false
        setStatus("Server day roi", COLORS.err)
        return
    end
    -- sai map / bi han che (773...) -> thu map tiep theo
    task.wait(0.6)
    tryNext()
end)

local function copyLink()
    local jobId = trim(jobBox.Text)
    if not jobId:match(UUID) then
        setStatus("JobId khong hop le", COLORS.err)
        return
    end
    local link = "roblox://experiences/start?placeId=" .. string.format("%.0f", game.PlaceId) .. "&gameInstanceId=" .. jobId
    if setclipboard then
        setclipboard(link)
        setStatus("Da copy link - dan vao trinh duyet de vao server", COLORS.ok)
    else
        setStatus("Executor khong ho tro setclipboard", COLORS.err)
    end
end

joinBtn.MouseButton1Click:Connect(join)
copyBtn.MouseButton1Click:Connect(copyLink)
jobBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then join() end
end)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

getgenv().PKJoin = join
-- ===== END JOINER =====
