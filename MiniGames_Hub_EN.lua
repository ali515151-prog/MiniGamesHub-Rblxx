-- ╔════════════════════════════════════════╗
-- ║       MiniGames Hub - Rayfield UI      ║
-- ║   Snake, Tetris, XOX, +7 more games   ║
-- ╚════════════════════════════════════════╝

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

-- Load Rayfield
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "🎮 MiniGames Hub",
    Icon = 0,
    LoadingTitle = "MiniGames Hub",
    LoadingSubtitle = "10+ Offline Games",
    Theme = "Default",
    DisableRayfieldPrompts = true,
    DisableBuildWarnings = true,
    ConfigurationSaving = {
        Enabled = false,
    },
    KeySystem = false,
})

-- ══════════════════════════════════════
--             THEME SYSTEM
-- ══════════════════════════════════════

local Themes = {
    Default = {
        name = "🌙 Default",
        bg = Color3.fromRGB(20, 20, 30),
        primary = Color3.fromRGB(80, 120, 255),
        secondary = Color3.fromRGB(50, 50, 70),
        text = Color3.fromRGB(255, 255, 255),
        accent = Color3.fromRGB(100, 200, 255),
        emoji = "🎮"
    },
    Cat = {
        name = "🐱 Cat Theme",
        bg = Color3.fromRGB(255, 240, 245),
        primary = Color3.fromRGB(255, 150, 180),
        secondary = Color3.fromRGB(255, 200, 220),
        text = Color3.fromRGB(80, 40, 60),
        accent = Color3.fromRGB(255, 100, 150),
        emoji = "🐱"
    },
    Space = {
        name = "🚀 Space Theme",
        bg = Color3.fromRGB(5, 5, 20),
        primary = Color3.fromRGB(100, 50, 255),
        secondary = Color3.fromRGB(20, 10, 50),
        text = Color3.fromRGB(200, 200, 255),
        accent = Color3.fromRGB(50, 255, 200),
        emoji = "🚀"
    },
    Forest = {
        name = "🌿 Forest Theme",
        bg = Color3.fromRGB(20, 40, 20),
        primary = Color3.fromRGB(50, 180, 50),
        secondary = Color3.fromRGB(30, 70, 30),
        text = Color3.fromRGB(200, 255, 200),
        accent = Color3.fromRGB(150, 255, 100),
        emoji = "🌿"
    },
    Retro = {
        name = "👾 Retro Theme",
        bg = Color3.fromRGB(0, 0, 0),
        primary = Color3.fromRGB(0, 255, 0),
        secondary = Color3.fromRGB(0, 50, 0),
        text = Color3.fromRGB(0, 255, 0),
        accent = Color3.fromRGB(255, 255, 0),
        emoji = "👾"
    }
}

local currentTheme = "Default"
local activeGame = nil
local gameGui = nil

-- ══════════════════════════════════════
--           GUI HELPER FUNCTIONS
-- ══════════════════════════════════════

local function createGameGui(title)
    if gameGui then gameGui:Destroy() end

    local theme = Themes[currentTheme]

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "MiniGameGui"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 520, 0, 580)
    MainFrame.Position = UDim2.new(0.5, -260, 0.5, -290)
    MainFrame.BackgroundColor3 = theme.bg
    MainFrame.BorderSizePixel = 0
    MainFrame.Parent = ScreenGui

    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 16)
    Corner.Parent = MainFrame

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = theme.primary
    Stroke.Thickness = 2
    Stroke.Parent = MainFrame

    -- Title bar
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 50)
    TitleBar.BackgroundColor3 = theme.secondary
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = MainFrame

    local TitleCorner = Instance.new("UICorner")
    TitleCorner.CornerRadius = UDim.new(0, 16)
    TitleCorner.Parent = TitleBar

    local TitleFix = Instance.new("Frame")
    TitleFix.Size = UDim2.new(1, 0, 0.5, 0)
    TitleFix.Position = UDim2.new(0, 0, 0.5, 0)
    TitleFix.BackgroundColor3 = theme.secondary
    TitleFix.BorderSizePixel = 0
    TitleFix.Parent = TitleBar

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -60, 1, 0)
    TitleLabel.Position = UDim2.new(0, 15, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Text = theme.emoji .. " " .. title
    TitleLabel.TextColor3 = theme.text
    TitleLabel.TextScaled = true
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = TitleBar

    -- Close button
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 35, 0, 35)
    CloseBtn.Position = UDim2.new(1, -45, 0.5, -17)
    CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 70, 70)
    CloseBtn.Text = "✕"
    CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CloseBtn.TextScaled = true
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.BorderSizePixel = 0
    CloseBtn.Parent = TitleBar

    local CloseCorner = Instance.new("UICorner")
    CloseCorner.CornerRadius = UDim.new(0, 8)
    CloseCorner.Parent = CloseBtn

    CloseBtn.MouseButton1Click:Connect(function()
        if activeGame then activeGame = false end
        ScreenGui:Destroy()
        gameGui = nil
    end)

    -- Drag support
    local dragging, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end)
    TitleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    gameGui = ScreenGui
    return ScreenGui, MainFrame
end

local function createLabel(parent, text, size, pos, color)
    local theme = Themes[currentTheme]
    local lbl = Instance.new("TextLabel")
    lbl.Size = size or UDim2.new(1, 0, 0, 30)
    lbl.Position = pos or UDim2.new(0, 0, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = color or theme.text
    lbl.TextScaled = true
    lbl.Font = Enum.Font.GothamBold
    lbl.Parent = parent
    return lbl
end

local function createButton(parent, text, pos, size, callback)
    local theme = Themes[currentTheme]
    local btn = Instance.new("TextButton")
    btn.Size = size or UDim2.new(0, 120, 0, 40)
    btn.Position = pos or UDim2.new(0, 0, 0, 0)
    btn.BackgroundColor3 = theme.primary
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamBold
    btn.BorderSizePixel = 0
    btn.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ══════════════════════════════════════
--           GAME 1: SNAKE
-- ══════════════════════════════════════

local function startSnake()
    activeGame = true
    local theme = Themes[currentTheme]
    local isCat = currentTheme == "Cat"

    local Screen, Frame = createGameGui(isCat and "🐱 Cat Snake Game" or "🐍 Snake Game")

    local COLS, ROWS = 20, 20
    local CELL = 22
    local BOARD_SIZE = COLS * CELL

    local ScoreLabel = createLabel(Frame, "Score: 0", UDim2.new(1, -20, 0, 30), UDim2.new(0, 10, 0, 55), theme.accent)

    local BoardFrame = Instance.new("Frame")
    BoardFrame.Size = UDim2.new(0, BOARD_SIZE, 0, BOARD_SIZE)
    BoardFrame.Position = UDim2.new(0.5, -BOARD_SIZE/2, 0, 95)
    BoardFrame.BackgroundColor3 = theme.secondary
    BoardFrame.BorderSizePixel = 0
    BoardFrame.Parent = Frame
    local BoardCorner = Instance.new("UICorner")
    BoardCorner.CornerRadius = UDim.new(0, 8)
    BoardCorner.Parent = BoardFrame

    local cells = {}
    for r = 1, ROWS do
        cells[r] = {}
        for c = 1, COLS do
            local cell = Instance.new("Frame")
            cell.Size = UDim2.new(0, CELL-1, 0, CELL-1)
            cell.Position = UDim2.new(0, (c-1)*CELL, 0, (r-1)*CELL)
            cell.BackgroundColor3 = theme.bg
            cell.BorderSizePixel = 0
            cell.Parent = BoardFrame
            cells[r][c] = cell
        end
    end

    local snake = {{r=10,c=10},{r=10,c=9},{r=10,c=8}}
    local dir = {dr=0,dc=1}
    local nextDir = {dr=0,dc=1}
    local food = {r=5,c=15}
    local score = 0
    local gameOver = false

    local function placeFood()
        food.r = math.random(1, ROWS)
        food.c = math.random(1, COLS)
    end

    local function draw()
        for r=1,ROWS do for c=1,COLS do cells[r][c].BackgroundColor3 = theme.bg end end
        if cells[food.r] and cells[food.r][food.c] then
            cells[food.r][food.c].BackgroundColor3 = isCat and Color3.fromRGB(100,200,255) or Color3.fromRGB(255,80,80)
        end
        for i, seg in ipairs(snake) do
            if cells[seg.r] and cells[seg.r][seg.c] then
                cells[seg.r][seg.c].BackgroundColor3 = i==1 and
                    (isCat and Color3.fromRGB(255,150,180) or theme.primary) or
                    (isCat and Color3.fromRGB(255,200,220) or theme.accent)
            end
        end
    end

    local inputConn = UserInputService.InputBegan:Connect(function(inp, p)
        if p then return end
        if inp.KeyCode == Enum.KeyCode.W or inp.KeyCode == Enum.KeyCode.Up then
            if dir.dr ~= 1 then nextDir = {dr=-1,dc=0} end
        elseif inp.KeyCode == Enum.KeyCode.S or inp.KeyCode == Enum.KeyCode.Down then
            if dir.dr ~= -1 then nextDir = {dr=1,dc=0} end
        elseif inp.KeyCode == Enum.KeyCode.A or inp.KeyCode == Enum.KeyCode.Left then
            if dir.dc ~= 1 then nextDir = {dr=0,dc=-1} end
        elseif inp.KeyCode == Enum.KeyCode.D or inp.KeyCode == Enum.KeyCode.Right then
            if dir.dc ~= -1 then nextDir = {dr=0,dc=1} end
        elseif inp.KeyCode == Enum.KeyCode.R and gameOver then
            snake = {{r=10,c=10},{r=10,c=9},{r=10,c=8}}
            dir={dr=0,dc=1}; nextDir={dr=0,dc=1}; food={r=5,c=15}
            score=0; gameOver=false; ScoreLabel.Text="Score: 0"
        end
    end)

    -- On-screen controls
    local ctrlFrame = Instance.new("Frame")
    ctrlFrame.Size = UDim2.new(0,120,0,90)
    ctrlFrame.Position = UDim2.new(1,-130,0,100)
    ctrlFrame.BackgroundTransparency = 1
    ctrlFrame.Parent = Frame
    local function makeCtrl(text, pos, dr, dc)
        createButton(ctrlFrame, text, pos, UDim2.new(0,35,0,35), function()
            if dir.dr ~= -dr or dir.dc ~= -dc then nextDir={dr=dr,dc=dc} end
        end)
    end
    makeCtrl("▲", UDim2.new(0,42,0,0), -1, 0)
    makeCtrl("◄", UDim2.new(0,0,0,40), 0, -1)
    makeCtrl("▼", UDim2.new(0,42,0,40), 1, 0)
    makeCtrl("►", UDim2.new(0,84,0,40), 0, 1)

    local timer, speed = 0, 0.18
    local conn
    conn = RunService.Heartbeat:Connect(function(dt)
        if not activeGame or gameOver then inputConn:Disconnect(); conn:Disconnect(); return end
        timer = timer + dt
        if timer < speed then return end
        timer = 0
        dir = nextDir
        local head = snake[1]
        local newHead = {r=head.r+dir.dr, c=head.c+dir.dc}
        if newHead.r<1 then newHead.r=ROWS elseif newHead.r>ROWS then newHead.r=1 end
        if newHead.c<1 then newHead.c=COLS elseif newHead.c>COLS then newHead.c=1 end
        for _,seg in ipairs(snake) do
            if seg.r==newHead.r and seg.c==newHead.c then
                gameOver=true
                ScoreLabel.Text="💀 Game Over! Score: "..score.." | Press R to restart"
                return
            end
        end
        table.insert(snake, 1, newHead)
        if newHead.r==food.r and newHead.c==food.c then
            score=score+10; ScoreLabel.Text="Score: "..score
            speed=math.max(0.06,speed-0.002); placeFood()
        else table.remove(snake) end
        draw()
    end)
    draw()
end

-- ══════════════════════════════════════
--           GAME 2: TETRIS
-- ══════════════════════════════════════

local function startTetris()
    activeGame = true
    local theme = Themes[currentTheme]

    local Screen, Frame = createGameGui("🟦 Tetris")

    local COLS, ROWS = 10, 20
    local CELL = 24

    local ScoreLabel = createLabel(Frame, "Score: 0", UDim2.new(0,200,0,30), UDim2.new(0,10,0,55), theme.accent)
    local LevelLabel = createLabel(Frame, "Level: 1", UDim2.new(0,150,0,30), UDim2.new(0,220,0,55), theme.text)

    local BoardFrame = Instance.new("Frame")
    BoardFrame.Size = UDim2.new(0,COLS*CELL,0,ROWS*CELL)
    BoardFrame.Position = UDim2.new(0,15,0,90)
    BoardFrame.BackgroundColor3 = Color3.fromRGB(10,10,20)
    BoardFrame.BorderSizePixel = 0
    BoardFrame.Parent = Frame

    local cells, board = {}, {}
    for r=1,ROWS do
        cells[r]={}; board[r]={}
        for c=1,COLS do
            local cell = Instance.new("Frame")
            cell.Size = UDim2.new(0,CELL-1,0,CELL-1)
            cell.Position = UDim2.new(0,(c-1)*CELL,0,(r-1)*CELL)
            cell.BackgroundColor3 = Color3.fromRGB(15,15,25)
            cell.BorderSizePixel = 0
            cell.Parent = BoardFrame
            cells[r][c]=cell; board[r][c]=nil
        end
    end

    local PIECES = {
        {shape={{1,1,1,1}},color=Color3.fromRGB(0,220,220)},
        {shape={{1,1},{1,1}},color=Color3.fromRGB(220,220,0)},
        {shape={{0,1,0},{1,1,1}},color=Color3.fromRGB(150,0,220)},
        {shape={{0,1,1},{1,1,0}},color=Color3.fromRGB(0,220,0)},
        {shape={{1,1,0},{0,1,1}},color=Color3.fromRGB(220,0,0)},
        {shape={{1,0,0},{1,1,1}},color=Color3.fromRGB(0,0,220)},
        {shape={{0,0,1},{1,1,1}},color=Color3.fromRGB(220,120,0)},
    }

    local score,level,lines = 0,1,0
    local gameOver = false
    local curPiece,curR,curC,curColor

    local function newPiece()
        local p=PIECES[math.random(#PIECES)]
        curPiece=p.shape; curColor=p.color
        curR=1; curC=math.floor((COLS-#curPiece[1])/2)+1
    end

    local function isValid(shape,r,c)
        for dr,row in ipairs(shape) do
            for dc,v in ipairs(row) do
                if v==1 then
                    local nr,nc=r+dr-1,c+dc-1
                    if nr<1 or nr>ROWS or nc<1 or nc>COLS then return false end
                    if board[nr][nc] then return false end
                end
            end
        end
        return true
    end

    local function rotatePiece(shape)
        local rows,cols=#shape,#shape[1]
        local rotated={}
        for c=1,cols do
            rotated[c]={}
            for r=1,rows do rotated[c][r]=shape[rows-r+1][c] end
        end
        return rotated
    end

    local function placePiece()
        for dr,row in ipairs(curPiece) do
            for dc,v in ipairs(row) do
                if v==1 then
                    local nr,nc=curR+dr-1,curC+dc-1
                    if nr>=1 and nr<=ROWS then board[nr][nc]=curColor end
                end
            end
        end
        local cleared=0
        for r=ROWS,1,-1 do
            local full=true
            for c=1,COLS do if not board[r][c] then full=false;break end end
            if full then
                table.remove(board,r)
                local newRow={}; for c=1,COLS do newRow[c]=nil end
                table.insert(board,1,newRow); cleared=cleared+1
            end
        end
        lines=lines+cleared; score=score+cleared*100*level; level=math.floor(lines/10)+1
        ScoreLabel.Text="Score: "..score; LevelLabel.Text="Level: "..level
        newPiece()
        if not isValid(curPiece,curR,curC) then gameOver=true; ScoreLabel.Text="💀 Game Over! Score: "..score end
    end

    local function draw()
        for r=1,ROWS do for c=1,COLS do cells[r][c].BackgroundColor3=board[r][c] or Color3.fromRGB(15,15,25) end end
        if curPiece then
            for dr,row in ipairs(curPiece) do
                for dc,v in ipairs(row) do
                    if v==1 then
                        local nr,nc=curR+dr-1,curC+dc-1
                        if nr>=1 and nr<=ROWS and nc>=1 and nc<=COLS then cells[nr][nc].BackgroundColor3=curColor end
                    end
                end
            end
        end
    end

    local inputConn = UserInputService.InputBegan:Connect(function(inp,p)
        if p or gameOver then return end
        if inp.KeyCode==Enum.KeyCode.A or inp.KeyCode==Enum.KeyCode.Left then
            if isValid(curPiece,curR,curC-1) then curC=curC-1 end
        elseif inp.KeyCode==Enum.KeyCode.D or inp.KeyCode==Enum.KeyCode.Right then
            if isValid(curPiece,curR,curC+1) then curC=curC+1 end
        elseif inp.KeyCode==Enum.KeyCode.S or inp.KeyCode==Enum.KeyCode.Down then
            if isValid(curPiece,curR+1,curC) then curR=curR+1 else placePiece() end
        elseif inp.KeyCode==Enum.KeyCode.W or inp.KeyCode==Enum.KeyCode.Up then
            local rot=rotatePiece(curPiece); if isValid(rot,curR,curC) then curPiece=rot end
        elseif inp.KeyCode==Enum.KeyCode.Space then
            while isValid(curPiece,curR+1,curC) do curR=curR+1 end; placePiece()
        end
        draw()
    end)

    newPiece()
    local timer=0
    local conn
    conn=RunService.Heartbeat:Connect(function(dt)
        if not activeGame or gameOver then inputConn:Disconnect();conn:Disconnect();return end
        timer=timer+dt
        local speed=math.max(0.1,0.8-(level-1)*0.07)
        if timer<speed then return end
        timer=0
        if isValid(curPiece,curR+1,curC) then curR=curR+1 else placePiece() end
        draw()
    end)
end

-- ══════════════════════════════════════
--           GAME 3: TIC-TAC-TOE
-- ══════════════════════════════════════

local function startXOX()
    activeGame = true
    local theme = Themes[currentTheme]
    local isCat = currentTheme == "Cat"

    local P1 = isCat and "🐱" or "❌"
    local P2 = isCat and "🐶" or "⭕"

    local Screen, Frame = createGameGui(isCat and "🐱 vs 🐶 Tic-Tac-Toe" or "❌ Tic-Tac-Toe ⭕")

    local StatusLabel = createLabel(Frame, P1.." Turn: Player 1", UDim2.new(1,-20,0,35), UDim2.new(0,10,0,55), theme.accent)

    local boardData = {nil,nil,nil,nil,nil,nil,nil,nil,nil}
    local currentPlayer = 1
    local gameOver = false

    local CELL_SIZE = 140
    local boardFrame = Instance.new("Frame")
    boardFrame.Size = UDim2.new(0,CELL_SIZE*3,0,CELL_SIZE*3)
    boardFrame.Position = UDim2.new(0.5,-CELL_SIZE*1.5,0,100)
    boardFrame.BackgroundTransparency = 1
    boardFrame.Parent = Frame

    local cells = {}

    local function checkWinner()
        local wins={{1,2,3},{4,5,6},{7,8,9},{1,4,7},{2,5,8},{3,6,9},{1,5,9},{3,5,7}}
        for _,w in ipairs(wins) do
            if boardData[w[1]] and boardData[w[1]]==boardData[w[2]] and boardData[w[2]]==boardData[w[3]] then
                return boardData[w[1]]
            end
        end
        local full=true
        for _,v in ipairs(boardData) do if not v then full=false;break end end
        if full then return "draw" end
        return nil
    end

    for i=1,9 do
        local r=math.ceil(i/3)
        local c=((i-1)%3)+1
        local cell = Instance.new("TextButton")
        cell.Size = UDim2.new(0,CELL_SIZE-4,0,CELL_SIZE-4)
        cell.Position = UDim2.new(0,(c-1)*CELL_SIZE+2,0,(r-1)*CELL_SIZE+2)
        cell.BackgroundColor3 = theme.secondary
        cell.Text = ""
        cell.TextScaled = true
        cell.Font = Enum.Font.GothamBold
        cell.TextColor3 = theme.text
        cell.BorderSizePixel = 0
        cell.Parent = boardFrame
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0,12)
        corner.Parent = cell

        local idx = i
        cell.MouseButton1Click:Connect(function()
            if gameOver or boardData[idx] then return end
            boardData[idx] = currentPlayer
            cell.Text = currentPlayer==1 and P1 or P2
            cell.TextColor3 = currentPlayer==1 and theme.primary or theme.accent
            local winner = checkWinner()
            if winner then
                gameOver = true
                if winner=="draw" then StatusLabel.Text="🤝 It's a Draw!"
                else StatusLabel.Text=(winner==1 and P1 or P2).." Player "..winner.." Wins! 🎉" end
            else
                currentPlayer = currentPlayer==1 and 2 or 1
                StatusLabel.Text=(currentPlayer==1 and P1 or P2).." Turn: Player "..currentPlayer
            end
        end)
        cells[i] = cell
    end

    createButton(Frame, "🔄 Restart", UDim2.new(0.5,-60,1,-55), UDim2.new(0,120,0,40), function()
        boardData={nil,nil,nil,nil,nil,nil,nil,nil,nil}
        currentPlayer=1; gameOver=false
        StatusLabel.Text=P1.." Turn: Player 1"
        for _,cell in ipairs(cells) do cell.Text="" end
    end)
end

-- ══════════════════════════════════════
--           GAME 4: MEMORY MATCH
-- ══════════════════════════════════════

local function startMemory()
    activeGame = true
    local theme = Themes[currentTheme]
    local isCat = currentTheme == "Cat"

    local Screen, Frame = createGameGui("🃏 Memory Match")

    local emojis = isCat and
        {"🐱","🐱","🐶","🐶","🐰","🐰","🦊","🦊","🐻","🐻","🐼","🐼","🐨","🐨","🐯","🐯"} or
        {"🍎","🍎","🍊","🍊","🍋","🍋","🍇","🍇","🍓","🍓","🍑","🍑","🍍","🍍","🥝","🥝"}

    for i=#emojis,2,-1 do
        local j=math.random(i); emojis[i],emojis[j]=emojis[j],emojis[i]
    end

    local MoveLabel = createLabel(Frame,"Moves: 0 | Matched: 0/8",UDim2.new(1,-20,0,30),UDim2.new(0,10,0,55),theme.accent)

    local COLS_G,ROWS_G=4,4; local CELL_S=100
    local boardFrame = Instance.new("Frame")
    boardFrame.Size = UDim2.new(0,COLS_G*CELL_S,0,ROWS_G*CELL_S)
    boardFrame.Position = UDim2.new(0.5,-COLS_G*CELL_S/2,0,90)
    boardFrame.BackgroundTransparency = 1
    boardFrame.Parent = Frame

    local moves,matched=0,0
    local flipped={}; local locked=false
    local buttons={}

    for i=1,16 do
        local r=math.ceil(i/COLS_G); local c=((i-1)%COLS_G)+1
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(0,CELL_S-4,0,CELL_S-4)
        btn.Position = UDim2.new(0,(c-1)*CELL_S+2,0,(r-1)*CELL_S+2)
        btn.BackgroundColor3 = theme.primary
        btn.Text = "?"
        btn.TextScaled = true
        btn.Font = Enum.Font.GothamBold
        btn.TextColor3 = Color3.fromRGB(255,255,255)
        btn.BorderSizePixel = 0
        btn.Parent = boardFrame
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0,10)
        corner.Parent = btn
        buttons[i]={btn=btn,solved=false}

        local idx=i
        btn.MouseButton1Click:Connect(function()
            if locked or buttons[idx].solved then return end
            if #flipped==2 then return end
            if #flipped==1 and flipped[1].idx==idx then return end
            btn.Text=emojis[idx]; btn.BackgroundColor3=theme.secondary
            table.insert(flipped,{idx=idx,btn=btn,emoji=emojis[idx]})
            if #flipped==2 then
                moves=moves+1; locked=true
                task.delay(0.8,function()
                    if flipped[1].emoji==flipped[2].emoji then
                        matched=matched+1
                        buttons[flipped[1].idx].solved=true; buttons[flipped[2].idx].solved=true
                        flipped[1].btn.BackgroundColor3=Color3.fromRGB(50,200,50)
                        flipped[2].btn.BackgroundColor3=Color3.fromRGB(50,200,50)
                        if matched==8 then MoveLabel.Text="🎉 Completed in "..moves.." moves!" end
                    else
                        flipped[1].btn.Text="?"; flipped[1].btn.BackgroundColor3=theme.primary
                        flipped[2].btn.Text="?"; flipped[2].btn.BackgroundColor3=theme.primary
                    end
                    flipped={}; locked=false
                    if matched<8 then MoveLabel.Text="Moves: "..moves.." | Matched: "..matched.."/8" end
                end)
            end
        end)
    end
end

-- ══════════════════════════════════════
--           GAME 5: PONG
-- ══════════════════════════════════════

local function startPong()
    activeGame = true
    local theme = Themes[currentTheme]

    local Screen, Frame = createGameGui("🏓 Pong")

    local W,H=480,360
    local gameArea = Instance.new("Frame")
    gameArea.Size = UDim2.new(0,W,0,H)
    gameArea.Position = UDim2.new(0.5,-W/2,0,100)
    gameArea.BackgroundColor3 = Color3.fromRGB(5,5,15)
    gameArea.BorderSizePixel = 0
    gameArea.Parent = Frame

    local ScoreLabel = createLabel(Frame,"0  :  0",UDim2.new(1,0,0,30),UDim2.new(0,0,0,55),theme.accent)
    ScoreLabel.TextXAlignment = Enum.TextXAlignment.Center

    local infoLabel = createLabel(Frame,"AI vs You (↑↓ keys)",UDim2.new(1,0,0,25),UDim2.new(0,0,1,-35),theme.text)
    infoLabel.TextXAlignment = Enum.TextXAlignment.Center

    local PADDLE_W,PADDLE_H=12,70; local BALL_S=14

    local p1=Instance.new("Frame")
    p1.Size=UDim2.new(0,PADDLE_W,0,PADDLE_H); p1.Position=UDim2.new(0,10,0.5,-PADDLE_H/2)
    p1.BackgroundColor3=theme.primary; p1.BorderSizePixel=0; p1.Parent=gameArea

    local p2=Instance.new("Frame")
    p2.Size=UDim2.new(0,PADDLE_W,0,PADDLE_H); p2.Position=UDim2.new(1,-10-PADDLE_W,0.5,-PADDLE_H/2)
    p2.BackgroundColor3=theme.accent; p2.BorderSizePixel=0; p2.Parent=gameArea

    local ball=Instance.new("Frame")
    ball.Size=UDim2.new(0,BALL_S,0,BALL_S); ball.Position=UDim2.new(0.5,-BALL_S/2,0.5,-BALL_S/2)
    ball.BackgroundColor3=Color3.fromRGB(255,255,255); ball.BorderSizePixel=0; ball.Parent=gameArea
    local bc=Instance.new("UICorner"); bc.CornerRadius=UDim.new(1,0); bc.Parent=ball

    local bx,by=W/2,H/2; local bdx,bdy=250,200; local s1,s2=0,0

    local conn
    conn=RunService.Heartbeat:Connect(function(dt)
        if not activeGame then conn:Disconnect();return end
        local p1y=p1.Position.Y.Offset
        if by>p1y+PADDLE_H/2+5 then p1y=p1y+180*dt
        elseif by<p1y+PADDLE_H/2-5 then p1y=p1y-180*dt end
        p1y=math.clamp(p1y,0,H-PADDLE_H)
        p1.Position=UDim2.new(0,10,0,p1y)

        local p2y=p2.Position.Y.Offset
        if UserInputService:IsKeyDown(Enum.KeyCode.Up) then p2y=p2y-280*dt
        elseif UserInputService:IsKeyDown(Enum.KeyCode.Down) then p2y=p2y+280*dt end
        p2y=math.clamp(p2y,0,H-PADDLE_H)
        p2.Position=UDim2.new(1,-10-PADDLE_W,0,p2y)

        bx=bx+bdx*dt; by=by+bdy*dt
        if by<=0 then bdy=math.abs(bdy) end
        if by>=H-BALL_S then bdy=-math.abs(bdy) end
        if bx<=10+PADDLE_W and by+BALL_S>=p1y and by<=p1y+PADDLE_H then
            bdx=math.abs(bdx)*1.04; bdy=bdy+(math.random()-0.5)*50
        end
        if bx+BALL_S>=W-10-PADDLE_W and by+BALL_S>=p2y and by<=p2y+PADDLE_H then
            bdx=-math.abs(bdx)*1.04; bdy=bdy+(math.random()-0.5)*50
        end
        if bx<0 then s2=s2+1;bx=W/2;by=H/2;bdx=250;bdy=200;ScoreLabel.Text=s1.."  :  "..s2 end
        if bx>W then s1=s1+1;bx=W/2;by=H/2;bdx=-250;bdy=200;ScoreLabel.Text=s1.."  :  "..s2 end
        bdx=math.clamp(bdx,-500,500)
        ball.Position=UDim2.new(0,bx,0,by)
    end)
end

-- ══════════════════════════════════════
--           GAME 6: COLOR GUESS
-- ══════════════════════════════════════

local function startColorGuess()
    activeGame = true
    local theme = Themes[currentTheme]

    local Screen, Frame = createGameGui("🎨 Color Guess")

    local colors = {
        {name="Red",   color=Color3.fromRGB(220,50,50)},
        {name="Blue",  color=Color3.fromRGB(50,100,220)},
        {name="Green", color=Color3.fromRGB(50,200,50)},
        {name="Yellow",color=Color3.fromRGB(220,200,0)},
        {name="Purple",color=Color3.fromRGB(150,0,200)},
        {name="Orange",color=Color3.fromRGB(220,120,0)},
        {name="Pink",  color=Color3.fromRGB(220,100,150)},
        {name="Cyan",  color=Color3.fromRGB(0,200,200)},
    }

    local score,lives=0,3
    local target=nil
    local buttons={}

    local ScoreLabel=createLabel(Frame,"Score: 0 | Lives: ❤️❤️❤️",UDim2.new(1,-20,0,30),UDim2.new(0,10,0,55),theme.accent)
    local QuestionLabel=createLabel(Frame,"Find this color:",UDim2.new(1,-20,0,35),UDim2.new(0,10,0,90),theme.text)
    QuestionLabel.TextXAlignment=Enum.TextXAlignment.Center

    local ColorShow=Instance.new("Frame")
    ColorShow.Size=UDim2.new(0,100,0,60)
    ColorShow.Position=UDim2.new(0.5,-50,0,130)
    ColorShow.BorderSizePixel=0; ColorShow.Parent=Frame
    local csc=Instance.new("UICorner"); csc.CornerRadius=UDim.new(0,10); csc.Parent=ColorShow

    local grid=Instance.new("Frame")
    grid.Size=UDim2.new(1,-20,0,280)
    grid.Position=UDim2.new(0,10,0,200)
    grid.BackgroundTransparency=1; grid.Parent=Frame

    local function updateHearts()
        local h=""
        for i=1,lives do h=h.."❤️" end
        for i=lives+1,3 do h=h.."🖤" end
        ScoreLabel.Text="Score: "..score.." | Lives: "..h
    end

    local function nextRound()
        target=colors[math.random(#colors)]
        ColorShow.BackgroundColor3=target.color
        local options={target}; local used={[target.name]=true}
        while #options<4 do
            local c=colors[math.random(#colors)]
            if not used[c.name] then used[c.name]=true;table.insert(options,c) end
        end
        for i=#options,2,-1 do local j=math.random(i);options[i],options[j]=options[j],options[i] end
        for i,btn in ipairs(buttons) do
            if options[i] then
                btn.BackgroundColor3=options[i].color
                btn.Text=options[i].name
                btn:SetAttribute("colorName",options[i].name)
            end
        end
    end

    for i=1,4 do
        local r=math.ceil(i/2); local c=((i-1)%2)+1
        local btn=Instance.new("TextButton")
        btn.Size=UDim2.new(0,220,0,60)
        btn.Position=UDim2.new(0,(c-1)*235,0,(r-1)*70)
        btn.BackgroundColor3=Color3.fromRGB(100,100,100)
        btn.Text=""; btn.TextColor3=Color3.fromRGB(255,255,255)
        btn.TextScaled=true; btn.Font=Enum.Font.GothamBold
        btn.BorderSizePixel=0; btn.Parent=grid
        local bc=Instance.new("UICorner"); bc.CornerRadius=UDim.new(0,10); bc.Parent=btn
        btn.MouseButton1Click:Connect(function()
            if btn:GetAttribute("colorName")==target.name then
                score=score+10; nextRound()
            else
                lives=lives-1
                if lives<=0 then ScoreLabel.Text="💀 Game Over! Score: "..score; return end
            end
            updateHearts()
        end)
        buttons[i]=btn
    end
    nextRound()
end

-- ══════════════════════════════════════
--           GAME 7: CLICK RUSH
-- ══════════════════════════════════════

local function startClickGame()
    activeGame = true
    local theme = Themes[currentTheme]

    local Screen, Frame = createGameGui("⚡ Click Rush!")

    local score=0; local timeLeft=15; local gameRunning=false

    local ScoreLabel=createLabel(Frame,"Score: 0",UDim2.new(1,-20,0,30),UDim2.new(0,10,0,55),theme.accent)
    ScoreLabel.TextXAlignment=Enum.TextXAlignment.Center
    local TimerLabel=createLabel(Frame,"⏱ 15s",UDim2.new(1,-20,0,35),UDim2.new(0,10,0,90),theme.text)
    TimerLabel.TextXAlignment=Enum.TextXAlignment.Center

    local playArea=Instance.new("Frame")
    playArea.Size=UDim2.new(1,-20,0,380)
    playArea.Position=UDim2.new(0,10,0,135)
    playArea.BackgroundColor3=theme.secondary
    playArea.BorderSizePixel=0; playArea.Parent=Frame
    local pac=Instance.new("UICorner"); pac.CornerRadius=UDim.new(0,12); pac.Parent=playArea

    local target=Instance.new("TextButton")
    target.Size=UDim2.new(0,60,0,60)
    target.BackgroundColor3=Color3.fromRGB(255,80,80)
    target.Text="🎯"; target.TextScaled=true
    target.BorderSizePixel=0; target.Parent=playArea
    local tc=Instance.new("UICorner"); tc.CornerRadius=UDim.new(1,0); tc.Parent=target

    local function moveTarget()
        local maxX=math.max(10, playArea.AbsoluteSize.X-60)
        local maxY=math.max(10, playArea.AbsoluteSize.Y-60)
        target.Position=UDim2.new(0,math.random(0,maxX),0,math.random(0,maxY))
    end

    local StartBtn
    StartBtn=createButton(Frame,"▶ Start!",UDim2.new(0.5,-60,0.5,-20),UDim2.new(0,120,0,40),function()
        if gameRunning then return end
        gameRunning=true; score=0; timeLeft=15
        StartBtn.Visible=false
        target.MouseButton1Click:Connect(function()
            if not gameRunning then return end
            score=score+1; ScoreLabel.Text="Score: "..score; moveTarget()
        end)
        local timer=0
        local conn
        conn=RunService.Heartbeat:Connect(function(dt)
            if not activeGame then conn:Disconnect();return end
            timer=timer+dt
            if timer>=1 then
                timer=0; timeLeft=timeLeft-1
                TimerLabel.Text="⏱ "..timeLeft.."s"; moveTarget()
                if timeLeft<=0 then
                    gameRunning=false
                    ScoreLabel.Text="🏆 Done! "..score.." clicks!"
                    TimerLabel.Text="⏱ 0s"
                    conn:Disconnect()
                    StartBtn.Text="🔄 Play Again"; StartBtn.Visible=true
                end
            end
        end)
        moveTarget()
    end)
    moveTarget()
end

-- ══════════════════════════════════════
--           GAME 8: 2048
-- ══════════════════════════════════════

local function start2048()
    activeGame = true
    local theme = Themes[currentTheme]

    local Screen, Frame = createGameGui("🔢 2048")

    local GRID=4; local CELL_S=105
    local board={}; local score=0

    local ScoreLabel=createLabel(Frame,"Score: 0",UDim2.new(1,-20,0,30),UDim2.new(0,10,0,55),theme.accent)
    ScoreLabel.TextXAlignment=Enum.TextXAlignment.Center
    local HintLabel=createLabel(Frame,"WASD or Arrow Keys to move",UDim2.new(1,-20,0,25),UDim2.new(0,10,0,88),theme.text)
    HintLabel.TextXAlignment=Enum.TextXAlignment.Center

    local boardFrame=Instance.new("Frame")
    boardFrame.Size=UDim2.new(0,GRID*CELL_S,0,GRID*CELL_S)
    boardFrame.Position=UDim2.new(0.5,-GRID*CELL_S/2,0,118)
    boardFrame.BackgroundColor3=Color3.fromRGB(30,30,40)
    boardFrame.BorderSizePixel=0; boardFrame.Parent=Frame
    local bfc=Instance.new("UICorner"); bfc.CornerRadius=UDim.new(0,12); bfc.Parent=boardFrame

    local cells={}
    for r=1,GRID do
        cells[r]={};board[r]={}
        for c=1,GRID do
            board[r][c]=0
            local cell=Instance.new("TextLabel")
            cell.Size=UDim2.new(0,CELL_S-6,0,CELL_S-6)
            cell.Position=UDim2.new(0,(c-1)*CELL_S+3,0,(r-1)*CELL_S+3)
            cell.BackgroundColor3=Color3.fromRGB(40,40,55)
            cell.Text=""; cell.TextScaled=true
            cell.Font=Enum.Font.GothamBold
            cell.TextColor3=Color3.fromRGB(255,255,255)
            cell.BorderSizePixel=0; cell.Parent=boardFrame
            local cc=Instance.new("UICorner"); cc.CornerRadius=UDim.new(0,8); cc.Parent=cell
            cells[r][c]=cell
        end
    end

    local numColors={
        [2]=Color3.fromRGB(60,60,80),[4]=Color3.fromRGB(80,60,100),
        [8]=Color3.fromRGB(200,100,50),[16]=Color3.fromRGB(220,80,30),
        [32]=Color3.fromRGB(220,50,50),[64]=Color3.fromRGB(200,30,30),
        [128]=Color3.fromRGB(220,180,30),[256]=Color3.fromRGB(220,200,30),
        [512]=Color3.fromRGB(50,180,50),[1024]=Color3.fromRGB(50,50,200),
        [2048]=Color3.fromRGB(180,50,180),
    }

    local function draw()
        for r=1,GRID do for c=1,GRID do
            local v=board[r][c]
            cells[r][c].Text=v>0 and tostring(v) or ""
            cells[r][c].BackgroundColor3=numColors[v] or Color3.fromRGB(40,40,55)
        end end
        ScoreLabel.Text="Score: "..score
    end

    local function addRandom()
        local empty={}
        for r=1,GRID do for c=1,GRID do
            if board[r][c]==0 then table.insert(empty,{r,c}) end
        end end
        if #empty>0 then
            local pos=empty[math.random(#empty)]
            board[pos[1]][pos[2]]=math.random()<0.9 and 2 or 4
        end
    end

    local function slide(row)
        local new={}
        for _,v in ipairs(row) do if v~=0 then table.insert(new,v) end end
        local i=1
        while i<#new do
            if new[i]==new[i+1] then new[i]=new[i]*2;score=score+new[i];table.remove(new,i+1) end
            i=i+1
        end
        while #new<GRID do table.insert(new,0) end
        return new
    end

    local function move(dir)
        local changed=false
        if dir=="left" then
            for r=1,GRID do
                local old={table.unpack(board[r])}; board[r]=slide(board[r])
                for c=1,GRID do if old[c]~=board[r][c] then changed=true end end
            end
        elseif dir=="right" then
            for r=1,GRID do
                local rev={}; for c=GRID,1,-1 do table.insert(rev,board[r][c]) end
                local slid=slide(rev)
                for c=1,GRID do if board[r][c]~=slid[GRID-c+1] then changed=true end; board[r][c]=slid[GRID-c+1] end
            end
        elseif dir=="up" then
            for c=1,GRID do
                local col={}; for r=1,GRID do table.insert(col,board[r][c]) end
                local slid=slide(col)
                for r=1,GRID do if board[r][c]~=slid[r] then changed=true end; board[r][c]=slid[r] end
            end
        elseif dir=="down" then
            for c=1,GRID do
                local col={}; for r=GRID,1,-1 do table.insert(col,board[r][c]) end
                local slid=slide(col)
                for r=1,GRID do if board[r][c]~=slid[GRID-r+1] then changed=true end; board[r][c]=slid[GRID-r+1] end
            end
        end
        if changed then addRandom() end
        draw()
    end

    addRandom();addRandom();draw()

    UserInputService.InputBegan:Connect(function(inp,p)
        if p then return end
        if inp.KeyCode==Enum.KeyCode.Left  or inp.KeyCode==Enum.KeyCode.A then move("left")
        elseif inp.KeyCode==Enum.KeyCode.Right or inp.KeyCode==Enum.KeyCode.D then move("right")
        elseif inp.KeyCode==Enum.KeyCode.Up    or inp.KeyCode==Enum.KeyCode.W then move("up")
        elseif inp.KeyCode==Enum.KeyCode.Down  or inp.KeyCode==Enum.KeyCode.S then move("down")
        end
    end)
end

-- ══════════════════════════════════════
--           GAME 9: WORD GUESS
-- ══════════════════════════════════════

local function startWordGuess()
    activeGame = true
    local theme = Themes[currentTheme]

    local Screen, Frame = createGameGui("📝 Word Guess")

    local words={"ROBLOX","GAMING","KEYBOARD","COMPUTER","MONITOR","INTERNET","SOFTWARE","CHARACTER","MOVEMENT","EXPLOSION","SUMMIT","EAGLE","LION","TIGER","PLANET"}
    local word=words[math.random(#words)]
    local guessed={}; local lives=6; local gameOver=false

    local HangLabel=createLabel(Frame,"Wrong: 0/6",UDim2.new(1,-20,0,30),UDim2.new(0,10,0,55),Color3.fromRGB(220,80,80))
    local WordLabel=createLabel(Frame,"",UDim2.new(1,-20,0,60),UDim2.new(0,10,0,90),theme.accent)
    WordLabel.TextXAlignment=Enum.TextXAlignment.Center; WordLabel.Font=Enum.Font.Code
    local GuessedLabel=createLabel(Frame,"Guesses: 0 wrong",UDim2.new(1,-20,0,30),UDim2.new(0,10,0,158),theme.text)
    GuessedLabel.TextXAlignment=Enum.TextXAlignment.Center

    local function updateWord()
        local display=""
        for i=1,#word do
            local ch=word:sub(i,i)
            display=display..(guessed[ch] and ch or "_").." "
        end
        WordLabel.Text=display
        local won=true
        for i=1,#word do if not guessed[word:sub(i,i)] then won=false;break end end
        if won then HangLabel.Text="🎉 You Win! Word: "..word; gameOver=true end
    end

    local letters="ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    local letterFrame=Instance.new("Frame")
    letterFrame.Size=UDim2.new(1,-20,0,290)
    letterFrame.Position=UDim2.new(0,10,0,195)
    letterFrame.BackgroundTransparency=1; letterFrame.Parent=Frame
    local grid=Instance.new("UIGridLayout")
    grid.CellSize=UDim2.new(0,44,0,38); grid.CellPadding=UDim2.new(0,3,0,3)
    grid.Parent=letterFrame

    for i=1,#letters do
        local ch=letters:sub(i,i)
        local btn=Instance.new("TextButton")
        btn.BackgroundColor3=theme.secondary; btn.Text=ch
        btn.TextColor3=theme.text; btn.TextScaled=true
        btn.Font=Enum.Font.GothamBold; btn.BorderSizePixel=0
        btn.Parent=letterFrame
        local bc=Instance.new("UICorner"); bc.CornerRadius=UDim.new(0,6); bc.Parent=btn
        btn.MouseButton1Click:Connect(function()
            if gameOver or guessed[ch] then return end
            guessed[ch]=true
            btn.BackgroundColor3=Color3.fromRGB(50,50,70)
            btn.TextColor3=Color3.fromRGB(100,100,120)
            if not word:find(ch) then
                lives=lives-1
                HangLabel.Text="Wrong: "..(6-lives).."/6"
                btn.BackgroundColor3=Color3.fromRGB(150,40,40)
                if lives<=0 then gameOver=true; HangLabel.Text="💀 Game Over! Word was: "..word end
            else
                btn.BackgroundColor3=Color3.fromRGB(40,150,40)
            end
            updateWord()
            GuessedLabel.Text="Guesses: "..(6-lives).." wrong, "..(6-math.max(0,lives)).." used"
        end)
    end
    updateWord()
end

-- ══════════════════════════════════════
--           GAME 10: NUMBER RAIN
-- ══════════════════════════════════════

local function startNumberRain()
    activeGame = true
    local theme = Themes[currentTheme]

    local Screen, Frame = createGameGui("🔢 Number Rain")

    local target=math.random(1,9)
    local score,lives=0,3; local gameOver=false

    local TitleInfo=createLabel(Frame,"Target: "..target.." | Click the matching number!",UDim2.new(1,-20,0,30),UDim2.new(0,10,0,55),theme.accent)
    TitleInfo.TextXAlignment=Enum.TextXAlignment.Center
    local ScoreLabel=createLabel(Frame,"Score: 0 | ❤️❤️❤️",UDim2.new(1,-20,0,25),UDim2.new(0,10,0,90),theme.text)
    ScoreLabel.TextXAlignment=Enum.TextXAlignment.Center

    local playArea=Instance.new("Frame")
    playArea.Size=UDim2.new(1,-20,0,410)
    playArea.Position=UDim2.new(0,10,0,120)
    playArea.BackgroundColor3=theme.secondary
    playArea.BorderSizePixel=0; playArea.Parent=Frame
    local pac=Instance.new("UICorner"); pac.CornerRadius=UDim.new(0,10); pac.Parent=playArea

    local activeDrops={}

    local function updateUI()
        local h=""
        for i=1,lives do h=h.."❤️" end
        for i=lives+1,3 do h=h.."🖤" end
        ScoreLabel.Text="Score: "..score.." | "..h
    end

    local function newDrop()
        if gameOver then return end
        local num=math.random(1,9)
        local isTarget=math.random()<0.4
        if isTarget then num=target end
        local drop=Instance.new("TextButton")
        drop.Size=UDim2.new(0,50,0,50)
        drop.Position=UDim2.new(0,math.random(0,380),0,0)
        drop.BackgroundColor3=num==target and theme.primary or Color3.fromRGB(80,80,100)
        drop.Text=tostring(num); drop.TextScaled=true
        drop.Font=Enum.Font.GothamBold
        drop.TextColor3=Color3.fromRGB(255,255,255)
        drop.BorderSizePixel=0; drop.Parent=playArea
        local dc=Instance.new("UICorner"); dc.CornerRadius=UDim.new(1,0); dc.Parent=drop
        local clicked=false
        drop.MouseButton1Click:Connect(function()
            if clicked or gameOver then return end
            clicked=true
            if num==target then
                score=score+5; drop.BackgroundColor3=Color3.fromRGB(50,200,50)
            else
                lives=lives-1; drop.BackgroundColor3=Color3.fromRGB(200,50,50)
                if lives<=0 then gameOver=true; ScoreLabel.Text="💀 Game Over! Score: "..score end
            end
            updateUI(); task.delay(0.2,function() drop:Destroy() end)
        end)
        table.insert(activeDrops,{drop=drop})
    end

    local spawnTimer=0
    local conn
    conn=RunService.Heartbeat:Connect(function(dt)
        if not activeGame or gameOver then conn:Disconnect();return end
        spawnTimer=spawnTimer+dt
        if spawnTimer>0.8 then spawnTimer=0;newDrop() end
        for i=#activeDrops,1,-1 do
            local d=activeDrops[i]
            if d.drop and d.drop.Parent then
                local newY=d.drop.Position.Y.Offset+90*dt
                d.drop.Position=UDim2.new(0,d.drop.Position.X.Offset,0,newY)
                if newY>380 then
                    if d.drop.Text==tostring(target) then
                        lives=lives-1; updateUI()
                        if lives<=0 then gameOver=true;ScoreLabel.Text="💀 Game Over! Score: "..score end
                    end
                    d.drop:Destroy(); table.remove(activeDrops,i)
                end
            end
        end
    end)
end

-- ══════════════════════════════════════
--        RAYFIELD — TABS SETUP
-- ══════════════════════════════════════

-- HOME TAB
local HomeTab = Window:CreateTab("🏠 Home", 4483362458)

HomeTab:CreateSection("🎮 Welcome to MiniGames Hub!")

HomeTab:CreateParagraph({
    Title = "How to Play",
    Content = "Pick a game from the Games tab and click Play!\nA game window will appear — drag the title bar to move it.\nClose it with the ✕ button.\nUse WASD or Arrow Keys to control most games."
})

HomeTab:CreateParagraph({
    Title = "📋 Game List",
    Content = "🐍 Snake | 🟦 Tetris | ❌ Tic-Tac-Toe\n🃏 Memory Match | 🏓 Pong | 🎨 Color Guess\n⚡ Click Rush | 🔢 2048 | 📝 Word Guess\n🔢 Number Rain"
})

-- THEMES TAB
local ThemeTab = Window:CreateTab("🎨 Themes", 4483362458)

ThemeTab:CreateSection("🖌️ Pick a Theme")

ThemeTab:CreateParagraph({
    Title = "ℹ️ About Themes",
    Content = "Themes change the look AND feel of games!\n🐱 Cat Theme: Snake becomes Cat Snake 🐱,\nTic-Tac-Toe becomes 🐱 vs 🐶,\nMemory Match uses animal emojis!"
})

for themeName, themeData in pairs(Themes) do
    local tName = themeName
    ThemeTab:CreateButton({
        Name = themeData.name,
        Callback = function()
            currentTheme = tName
            Rayfield:Notify({
                Title = "Theme Changed!",
                Content = themeData.name .. " applied! Open a game to see it.",
                Duration = 3,
            })
        end
    })
end

-- GAMES TAB
local GamesTab = Window:CreateTab("🎮 Games", 4483362458)

GamesTab:CreateSection("🕹️ Select a Game to Play")

local gameList = {
    {name="🐍 Snake",        desc="WASD to move, eat food, grow!",       fn=startSnake},
    {name="🟦 Tetris",       desc="WASD move, Space = hard drop",         fn=startTetris},
    {name="❌ Tic-Tac-Toe",  desc="2-player turn-based classic",          fn=startXOX},
    {name="🃏 Memory Match", desc="Find all matching pairs!",             fn=startMemory},
    {name="🏓 Pong",         desc="AI vs You — use Arrow keys",           fn=startPong},
    {name="🎨 Color Guess",  desc="Select the color shown!",              fn=startColorGuess},
    {name="⚡ Click Rush",   desc="Click the target 15 times fast!",      fn=startClickGame},
    {name="🔢 2048",         desc="WASD to slide, reach 2048!",           fn=start2048},
    {name="📝 Word Guess",   desc="Click letters to guess the word",      fn=startWordGuess},
    {name="🔢 Number Rain",  desc="Tap falling numbers that match!",      fn=startNumberRain},
}

for _, game in ipairs(gameList) do
    GamesTab:CreateButton({
        Name = game.name .. "  —  " .. game.desc,
        Callback = function()
            if activeGame then
                activeGame = false
                if gameGui then
                    task.delay(0.05, function() game.fn() end)
                    return
                end
            end
            game.fn()
        end
    })
end

-- ABOUT TAB
local AboutTab = Window:CreateTab("ℹ️ About", 4483362458)

AboutTab:CreateSection("📌 Info")

AboutTab:CreateParagraph({
    Title = "MiniGames Hub v1.0",
    Content = "10 fully offline mini-games.\nPowered by Rayfield UI.\nNo data is sent to any server."
})

AboutTab:CreateParagraph({
    Title = "🎮 Controls Reference",
    Content = "WASD / Arrow Keys = Move\nSpace = Hard drop (Tetris)\nMouse = Click-based games\nR = Restart (Snake)\n✕ Button = Close game window"
})

AboutTab:CreateParagraph({
    Title = "🌟 Themes",
    Content = "5 themes available in the Themes tab.\n🐱 Cat Theme changes Snake, XOX & Memory Match!\nTheme applies when you open the next game."
})

-- Startup notification
Rayfield:Notify({
    Title = "🎮 MiniGames Hub Loaded!",
    Content = "10 games ready! Check the 🎨 Themes tab to customize!",
    Duration = 5,
})
