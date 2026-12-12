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
    Size = UDim2.fromOffset(330, 220),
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

label("JobId (copy tu Banana Cat Hub)", 44)
local jobBox = box("bf5049cb-b391-4f7e-9c0a-e43ecbca5047", 62)

label("PlaceId (de nguyen neu cung map)", 100)
local placeBox = box("PlaceId", 118, tostring(game.PlaceId))

local joinBtn = new("TextButton", {
    Size = UDim2.new(1, -28, 0, 34),
    Position = UDim2.fromOffset(14, 158),
    BackgroundColor3 = COLORS.accent,
    Text = "JOIN SERVER",
    TextColor3 = Color3.fromRGB(20, 20, 20),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    AutoButtonColor = true,
    Parent = main,
}, { corner(8) })

local statusLbl = new("TextLabel", {
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.fromOffset(14, 196),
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

local function join()
    if joining then return end

    local jobId = trim(jobBox.Text)
    local placeId = tonumber(trim(placeBox.Text)) or game.PlaceId

    if not jobId:match(UUID) then
        setStatus("JobId khong hop le (phai dang xxxxxxxx-xxxx-...)", COLORS.err)
        return
    end
    if jobId == game.JobId then
        setStatus("Ban dang o server nay roi", COLORS.warn)
        return
    end

    joining = true
    setStatus("Dang vao server...", COLORS.warn)

    if getgenv().PK and getgenv().PK.SetStatus then
        pcall(getgenv().PK.SetStatus, "Đang xử lý", "Đang join server " .. jobId:sub(1, 8) .. "...")
    end

    local ok, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(placeId, jobId, lp)
    end)

    if not ok then
        joining = false
        setStatus("Loi: " .. tostring(err), COLORS.err)
    else
        -- neu 15s van chua chuyen server thi mo khoa nut de thu lai
        task.delay(15, function()
            if joining then
                joining = false
                setStatus("Chua vao duoc, thu lai hoac kiem tra JobId", COLORS.warn)
            end
        end)
    end
end

TeleportService.TeleportInitFailed:Connect(function(_, result, msg)
    joining = false
    local reason = tostring(result):gsub("Enum.TeleportResult.", "")
    if tostring(result):find("GameFull") then
        setStatus("Server day roi", COLORS.err)
    elseif tostring(result):find("GameEnded") then
        setStatus("Server da dong (JobId het han)", COLORS.err)
    else
        setStatus("Join that bai: " .. reason, COLORS.err)
    end
end)

joinBtn.MouseButton1Click:Connect(join)
jobBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then join() end
end)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)

getgenv().PKJoin = join
-- ===== END JOINER =====
