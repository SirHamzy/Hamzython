-- UI Library Module for Roblox Studio (responsive / UIScale)
-- Place this in ReplicatedStorage or ServerScriptService as a ModuleScript

local UILibrary = {}
UILibrary.__index = UILibrary

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local DataStoreService = game:GetService("DataStoreService")

-- Data store for saving UI settings
local dataStore = DataStoreService:GetDataStore("UILibraryData")

-- Default theme colors
local defaultTheme = {
    Background = Color3.fromRGB(30, 30, 30),
    Secondary = Color3.fromRGB(40, 40, 40),
    Accent = Color3.fromRGB(0, 162, 255),
    Text = Color3.fromRGB(255, 255, 255),
    TextDark = Color3.fromRGB(150, 150, 150),
    Success = Color3.fromRGB(0, 255, 127),
    Error = Color3.fromRGB(255, 69, 58)
}

-- Create main UI window (responsive)
function UILibrary:CreateWindow(config)
    config = config or {}
    local window = setmetatable({}, UILibrary)
    
    window.Title = config.Title or "UI Library"
    window.Subtitle = config.Subtitle or "Made by Developer"
    window.Theme = config.Theme or defaultTheme
    window.SaveData = config.SaveData ~= false
    window.Tabs = {}
    window.Settings = nil
    window.SavedData = {}
    
    -- Load saved data if enabled
    if window.SaveData then
        pcall(function()
            local player = Players.LocalPlayer
            local data = dataStore:GetAsync(player.UserId .. "_UISettings")
            if data then
                window.SavedData = HttpService:JSONDecode(data)
            end
        end)
    end
    
    -- Create ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "UILibrary"
    screenGui.ResetOnSpawn = false
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    
    -- Global scaling object so UI scales uniformly across devices
    local savedScale = 1
    if window.SavedData and window.SavedData["UIScale"] then
        savedScale = tonumber(window.SavedData["UIScale"]) or 1
    end
    local guiScale = Instance.new("UIScale")
    guiScale.Name = "GlobalUIScale"
    guiScale.Scale = savedScale
    guiScale.Parent = screenGui
    window.UIScale = guiScale
    
    -- Main Frame (responsive)
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    -- Use scale-based size and center with AnchorPoint so it adapts
    mainFrame.Size = UDim2.new(0.6, 0, 0.6, 0)            -- 60% width, 60% height of screen
    mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)        -- centered
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.BackgroundColor3 = window.Theme.Background
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = screenGui
    
    -- Optional: keep a pleasing aspect ratio (uncomment if desired)
    -- local aspect = Instance.new("UIAspectRatioConstraint")
    -- aspect.Parent = mainFrame
    -- aspect.AspectRatio = 3/2
    -- aspect.DominantAxis = Enum.DominantAxis.Height
    
    -- Add rounded corners
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = mainFrame
    
    -- Title Bar (pixel height is fine since UIScale will scale it)
    local titleBar = Instance.new("Frame")
    titleBar.Name = "TitleBar"
    titleBar.Size = UDim2.new(1, 0, 0, 40) -- 40px height; scaled by UIScale
    titleBar.BackgroundColor3 = window.Theme.Secondary
    titleBar.BorderSizePixel = 0
    titleBar.Parent = mainFrame
    
    -- Title Text
    local titleText = Instance.new("TextLabel")
    titleText.Name = "Title"
    titleText.Text = window.Title
    titleText.Size = UDim2.new(0, 200, 0, 25)
    titleText.Position = UDim2.new(0, 10, 0, 5)
    titleText.BackgroundTransparency = 1
    titleText.TextColor3 = window.Theme.Text
    titleText.TextScaled = true
    titleText.Font = Enum.Font.Gotham
    titleText.TextXAlignment = Enum.TextXAlignment.Left
    titleText.Parent = titleBar
    
    -- Subtitle Text
    local subtitleText = Instance.new("TextLabel")
    subtitleText.Name = "Subtitle"
    subtitleText.Text = window.Subtitle
    subtitleText.Size = UDim2.new(0, 200, 0, 10)
    subtitleText.Position = UDim2.new(0, 10, 0, 25)
    subtitleText.BackgroundTransparency = 1
    subtitleText.TextColor3 = window.Theme.TextDark
    subtitleText.TextScaled = true
    subtitleText.Font = Enum.Font.Gotham
    subtitleText.TextXAlignment = Enum.TextXAlignment.Left
    subtitleText.Parent = titleBar
    
    -- Close Button
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Text = "X"
    closeButton.Size = UDim2.new(0, 30, 0, 30)
    closeButton.Position = UDim2.new(1, -35, 0, 5)
    closeButton.BackgroundColor3 = window.Theme.Error
    closeButton.TextColor3 = window.Theme.Text
    closeButton.Font = Enum.Font.GothamBold
    closeButton.TextScaled = true
    closeButton.BorderSizePixel = 0
    closeButton.Parent = titleBar
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 4)
    closeCorner.Parent = closeButton
    
    closeButton.MouseButton1Click:Connect(function()
        window:SaveAllData()
        screenGui:Destroy()
    end)
    
    -- Tab Container (25% width, height minus titleBar)
    local tabContainer = Instance.new("Frame")
    tabContainer.Name = "TabContainer"
    tabContainer.Size = UDim2.new(0.25, 0, 1, -40)         -- 25% of width, minus title height (40px)
    tabContainer.Position = UDim2.new(0, 0, 0, 40)
    tabContainer.BackgroundColor3 = window.Theme.Secondary
    tabContainer.BorderSizePixel = 0
    tabContainer.Parent = mainFrame
    
    -- Content Container (remaining 75%)
    local contentContainer = Instance.new("Frame")
    contentContainer.Name = "ContentContainer"
    contentContainer.Size = UDim2.new(0.75, 0, 1, -40)
    contentContainer.Position = UDim2.new(0.25, 0, 0, 40)
    contentContainer.BackgroundTransparency = 1
    contentContainer.BorderSizePixel = 0
    contentContainer.Parent = mainFrame
    
    -- Make window draggable
    local dragging = false
    local dragStart = nil
    local startPos = nil
    
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    window.GUI = screenGui
    window.MainFrame = mainFrame
    window.TabContainer = tabContainer
    window.ContentContainer = contentContainer
    window.Theme = window.Theme or defaultTheme
    
    return window
end

-- Create a new tab
function UILibrary:CreateTab(name, icon)
    local tab = {}
    tab.Name = name
    tab.Icon = icon
    tab.Elements = {}
    
    -- Tab Button
    local tabButton = Instance.new("TextButton")
    tabButton.Name = name .. "Tab"
    tabButton.Text = name
    tabButton.Size = UDim2.new(1, -10, 0, 35)
    tabButton.Position = UDim2.new(0, 5, 0, 5 + (#self.Tabs * 40))
    tabButton.BackgroundColor3 = self.Theme.Background
    tabButton.TextColor3 = self.Theme.Text
    tabButton.Font = Enum.Font.Gotham
    tabButton.TextScaled = true
    tabButton.BorderSizePixel = 0
    tabButton.Parent = self.TabContainer
    
    local tabCorner = Instance.new("UICorner")
    tabCorner.CornerRadius = UDim.new(0, 6)
    tabCorner.Parent = tabButton
    
    -- Tab Content Frame
    local contentFrame = Instance.new("ScrollingFrame")
    contentFrame.Name = name .. "Content"
    contentFrame.Size = UDim2.new(1, -10, 1, -10)
    contentFrame.Position = UDim2.new(0, 5, 0, 5)
    contentFrame.BackgroundTransparency = 1
    contentFrame.BorderSizePixel = 0
    contentFrame.ScrollBarThickness = 4
    contentFrame.Visible = #self.Tabs == 0
    contentFrame.Parent = self.ContentContainer
    
    local contentLayout = Instance.new("UIListLayout")
    contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
    contentLayout.Padding = UDim.new(0, 5)
    contentLayout.Parent = contentFrame
    
    -- Tab selection
    tabButton.MouseButton1Click:Connect(function()
        for _, t in pairs(self.Tabs) do
            t.Content.Visible = false
            t.Button.BackgroundColor3 = self.Theme.Background
        end
        contentFrame.Visible = true
        tabButton.BackgroundColor3 = self.Theme.Accent
    end)
    
    tab.Button = tabButton
    tab.Content = contentFrame
    tab.Layout = contentLayout
    tab.Window = self
    
    -- If first tab, select it
    if #self.Tabs == 0 then
        tabButton.BackgroundColor3 = self.Theme.Accent
    end
    
    table.insert(self.Tabs, tab)
    
    -- Add element creation methods
    setmetatable(tab, {__index = self})
    
    return tab
end

-- Helper: find tab by name on the window (returns tab or nil)
local function findWindowTab(window, tabName)
    if not window or not window.Tabs then return nil end
    for _, t in ipairs(window.Tabs) do
        if t.Name == tabName then
            return t
        end
    end
    return nil
end

-- Create Toggle Option
-- Works as method on a tab: tab:CreateToggle(config)
-- Supports optional config.Tab = "TabName" to force placement on another tab
function UILibrary:CreateToggle(config)
    config = config or {}
    local element = {}
    element.Name = config.Name or "Toggle"
    element.Default = config.Default or false
    element.Callback = config.Callback or function() end
    element.SaveKey = config.SaveKey
    
    -- Determine target tab (self is the calling tab; allow override with config.Tab)
    local targetTab = self
    if config.Tab and self.Window then
        local override = findWindowTab(self.Window, config.Tab)
        if override then targetTab = override end
    end
    
    -- Check for saved value
    if element.SaveKey and targetTab.Window and targetTab.Window.SavedData[element.SaveKey] ~= nil then
        element.Value = targetTab.Window.SavedData[element.SaveKey]
    else
        element.Value = element.Default
    end
    
    -- Create UI
    local toggleFrame = Instance.new("Frame")
    toggleFrame.Name = element.Name
    toggleFrame.Size = UDim2.new(1, -10, 0, 35)
    toggleFrame.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Secondary
    toggleFrame.BorderSizePixel = 0
    toggleFrame.Parent = targetTab.Content
    
    local toggleCorner = Instance.new("UICorner")
    toggleCorner.CornerRadius = UDim.new(0, 6)
    toggleCorner.Parent = toggleFrame
    
    local toggleLabel = Instance.new("TextLabel")
    toggleLabel.Text = element.Name
    toggleLabel.Size = UDim2.new(0.7, 0, 1, 0)
    toggleLabel.Position = UDim2.new(0, 10, 0, 0)
    toggleLabel.BackgroundTransparency = 1
    toggleLabel.TextColor3 = (targetTab.Window or targetTab).Theme.Text
    toggleLabel.TextScaled = true
    toggleLabel.Font = Enum.Font.Gotham
    toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
    toggleLabel.Parent = toggleFrame
    
    local toggleButton = Instance.new("TextButton")
    toggleButton.Text = ""
    toggleButton.Size = UDim2.new(0, 50, 0, 25)
    toggleButton.Position = UDim2.new(1, -60, 0.5, -12.5)
    toggleButton.BackgroundColor3 = element.Value and (targetTab.Window or targetTab).Theme.Success or (targetTab.Window or targetTab).Theme.Background
    toggleButton.BorderSizePixel = 0
    toggleButton.Parent = toggleFrame
    
    local toggleButtonCorner = Instance.new("UICorner")
    toggleButtonCorner.CornerRadius = UDim.new(0, 12)
    toggleButtonCorner.Parent = toggleButton
    
    local toggleIndicator = Instance.new("Frame")
    toggleIndicator.Size = UDim2.new(0, 20, 0, 20)
    toggleIndicator.Position = element.Value and UDim2.new(1, -22, 0.5, -10) or UDim2.new(0, 2, 0.5, -10)
    toggleIndicator.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Text
    toggleIndicator.BorderSizePixel = 0
    toggleIndicator.Parent = toggleButton
    
    local indicatorCorner = Instance.new("UICorner")
    indicatorCorner.CornerRadius = UDim.new(0, 10)
    indicatorCorner.Parent = toggleIndicator
    
    -- Toggle functionality
    toggleButton.MouseButton1Click:Connect(function()
        element.Value = not element.Value
        
        local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        
        if element.Value then
            TweenService:Create(toggleButton, tweenInfo, {BackgroundColor3 = (targetTab.Window or targetTab).Theme.Success}):Play()
            TweenService:Create(toggleIndicator, tweenInfo, {Position = UDim2.new(1, -22, 0.5, -10)}):Play()
        else
            TweenService:Create(toggleButton, tweenInfo, {BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background}):Play()
            TweenService:Create(toggleIndicator, tweenInfo, {Position = UDim2.new(0, 2, 0.5, -10)}):Play()
        end
        
        -- Save data
        if element.SaveKey and targetTab.Window then
            targetTab.Window.SavedData[element.SaveKey] = element.Value
        end
        
        element.Callback(element.Value)
    end)
    
    -- Run callback with initial value
    element.Callback(element.Value)
    
    return element
end

-- Create Dropdown (One Pick Option)
function UILibrary:CreateDropdown(config)
    config = config or {}
    local element = {}
    element.Name = config.Name or "Dropdown"
    element.Options = config.Options or {"Option 1", "Option 2"}
    element.Default = config.Default or element.Options[1]
    element.Callback = config.Callback or function() end
    element.SaveKey = config.SaveKey
    
    local targetTab = self
    if config.Tab and self.Window then
        local override = findWindowTab(self.Window, config.Tab)
        if override then targetTab = override end
    end
    
    -- Check for saved value
    if element.SaveKey and targetTab.Window and targetTab.Window.SavedData[element.SaveKey] then
        element.Value = targetTab.Window.SavedData[element.SaveKey]
    else
        element.Value = element.Default
    end
    
    -- Create UI
    local dropdownFrame = Instance.new("Frame")
    dropdownFrame.Name = element.Name
    dropdownFrame.Size = UDim2.new(1, -10, 0, 35)
    dropdownFrame.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Secondary
    dropdownFrame.BorderSizePixel = 0
    dropdownFrame.Parent = targetTab.Content
    
    local dropdownCorner = Instance.new("UICorner")
    dropdownCorner.CornerRadius = UDim.new(0, 6)
    dropdownCorner.Parent = dropdownFrame
    
    local dropdownLabel = Instance.new("TextLabel")
    dropdownLabel.Text = element.Name
    dropdownLabel.Size = UDim2.new(0.4, 0, 1, 0)
    dropdownLabel.Position = UDim2.new(0, 10, 0, 0)
    dropdownLabel.BackgroundTransparency = 1
    dropdownLabel.TextColor3 = (targetTab.Window or targetTab).Theme.Text
    dropdownLabel.TextScaled = true
    dropdownLabel.Font = Enum.Font.Gotham
    dropdownLabel.TextXAlignment = Enum.TextXAlignment.Left
    dropdownLabel.Parent = dropdownFrame
    
    local dropdownButton = Instance.new("TextButton")
    dropdownButton.Text = element.Value
    dropdownButton.Size = UDim2.new(0.5, -10, 0, 25)
    dropdownButton.Position = UDim2.new(0.5, 0, 0.5, -12.5)
    dropdownButton.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background
    dropdownButton.TextColor3 = (targetTab.Window or targetTab).Theme.Text
    dropdownButton.Font = Enum.Font.Gotham
    dropdownButton.TextScaled = true
    dropdownButton.BorderSizePixel = 0
    dropdownButton.Parent = dropdownFrame
    
    local dropdownButtonCorner = Instance.new("UICorner")
    dropdownButtonCorner.CornerRadius = UDim.new(0, 4)
    dropdownButtonCorner.Parent = dropdownButton
    
    local dropdownList = Instance.new("Frame")
    dropdownList.Size = UDim2.new(0.5, -10, 0, #element.Options * 25)
    dropdownList.Position = UDim2.new(0.5, 0, 1, 5)
    dropdownList.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background
    dropdownList.BorderSizePixel = 0
    dropdownList.Visible = false
    dropdownList.ZIndex = 10
    dropdownList.Parent = dropdownFrame
    
    local listCorner = Instance.new("UICorner")
    listCorner.CornerRadius = UDim.new(0, 4)
    listCorner.Parent = dropdownList
    
    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = dropdownList
    
    -- Create option buttons
    for _, option in ipairs(element.Options) do
        local optionButton = Instance.new("TextButton")
        optionButton.Text = option
        optionButton.Size = UDim2.new(1, 0, 0, 25)
        optionButton.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background
        optionButton.TextColor3 = (targetTab.Window or targetTab).Theme.Text
        optionButton.Font = Enum.Font.Gotham
        optionButton.TextScaled = true
        optionButton.BorderSizePixel = 0
        optionButton.Parent = dropdownList
        
        optionButton.MouseButton1Click:Connect(function()
            element.Value = option
            dropdownButton.Text = option
            dropdownList.Visible = false
            dropdownFrame.Size = UDim2.new(1, -10, 0, 35)
            
            -- Save data
            if element.SaveKey and targetTab.Window then
                targetTab.Window.SavedData[element.SaveKey] = element.Value
            end
            
            element.Callback(option)
        end)
        
        optionButton.MouseEnter:Connect(function()
            optionButton.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Accent
        end)
        
        optionButton.MouseLeave:Connect(function()
            optionButton.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background
        end)
    end
    
    -- Toggle dropdown
    dropdownButton.MouseButton1Click:Connect(function()
        dropdownList.Visible = not dropdownList.Visible
        if dropdownList.Visible then
            dropdownFrame.Size = UDim2.new(1, -10, 0, 35 + #element.Options * 25 + 5)
        else
            dropdownFrame.Size = UDim2.new(1, -10, 0, 35)
        end
    end)
    
    -- Run callback with initial value
    element.Callback(element.Value)
    
    return element
end

-- Create Multi-Select Dropdown
function UILibrary:CreateMultiDropdown(config)
    config = config or {}
    local element = {}
    element.Name = config.Name or "Multi Select"
    element.Options = config.Options or {"Option 1", "Option 2", "Option 3"}
    element.Default = config.Default or {}
    element.Callback = config.Callback or function() end
    element.SaveKey = config.SaveKey
    
    local targetTab = self
    if config.Tab and self.Window then
        local override = findWindowTab(self.Window, config.Tab)
        if override then targetTab = override end
    end
    
    -- Check for saved value
    if element.SaveKey and targetTab.Window and targetTab.Window.SavedData[element.SaveKey] then
        element.Values = targetTab.Window.SavedData[element.SaveKey]
    else
        element.Values = element.Default
    end
    
    -- Create UI
    local multiFrame = Instance.new("Frame")
    multiFrame.Name = element.Name
    multiFrame.Size = UDim2.new(1, -10, 0, 35)
    multiFrame.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Secondary
    multiFrame.BorderSizePixel = 0
    multiFrame.Parent = targetTab.Content
    
    local multiCorner = Instance.new("UICorner")
    multiCorner.CornerRadius = UDim.new(0, 6)
    multiCorner.Parent = multiFrame
    
    local multiLabel = Instance.new("TextLabel")
    multiLabel.Text = element.Name
    multiLabel.Size = UDim2.new(0.4, 0, 1, 0)
    multiLabel.Position = UDim2.new(0, 10, 0, 0)
    multiLabel.BackgroundTransparency = 1
    multiLabel.TextColor3 = (targetTab.Window or targetTab).Theme.Text
    multiLabel.TextScaled = true
    multiLabel.Font = Enum.Font.Gotham
    multiLabel.TextXAlignment = Enum.TextXAlignment.Left
    multiLabel.Parent = multiFrame
    
    local multiButton = Instance.new("TextButton")
    multiButton.Text = #element.Values > 0 and table.concat(element.Values, ", ") or "Select..."
    multiButton.Size = UDim2.new(0.5, -10, 0, 25)
    multiButton.Position = UDim2.new(0.5, 0, 0.5, -12.5)
    multiButton.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background
    multiButton.TextColor3 = (targetTab.Window or targetTab).Theme.Text
    multiButton.Font = Enum.Font.Gotham
    multiButton.TextScaled = true
    multiButton.TextTruncate = Enum.TextTruncate.AtEnd
    multiButton.BorderSizePixel = 0
    multiButton.Parent = multiFrame
    
    local multiButtonCorner = Instance.new("UICorner")
    multiButtonCorner.CornerRadius = UDim.new(0, 4)
    multiButtonCorner.Parent = multiButton
    
    local multiList = Instance.new("Frame")
    multiList.Size = UDim2.new(0.5, -10, 0, #element.Options * 25)
    multiList.Position = UDim2.new(0.5, 0, 1, 5)
    multiList.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background
    multiList.BorderSizePixel = 0
    multiList.Visible = false
    multiList.ZIndex = 10
    multiList.Parent = multiFrame
    
    local listCorner = Instance.new("UICorner")
    listCorner.CornerRadius = UDim.new(0, 4)
    listCorner.Parent = multiList
    
    local listLayout = Instance.new("UIListLayout")
    listLayout.SortOrder = Enum.SortOrder.LayoutOrder
    listLayout.Parent = multiList
    
    -- Create option toggles
    for _, option in ipairs(element.Options) do
        local optionFrame = Instance.new("Frame")
        optionFrame.Size = UDim2.new(1, 0, 0, 25)
        optionFrame.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background
        optionFrame.BorderSizePixel = 0
        optionFrame.Parent = multiList
        
        local optionButton = Instance.new("TextButton")
        optionButton.Text = ""
        optionButton.Size = UDim2.new(1, 0, 1, 0)
        optionButton.BackgroundTransparency = 1
        optionButton.Parent = optionFrame
        
        local optionText = Instance.new("TextLabel")
        optionText.Text = option
        optionText.Size = UDim2.new(0.8, 0, 1, 0)
        optionText.Position = UDim2.new(0.05, 0, 0, 0)
        optionText.BackgroundTransparency = 1
        optionText.TextColor3 = (targetTab.Window or targetTab).Theme.Text
        optionText.TextScaled = true
        optionText.Font = Enum.Font.Gotham
        optionText.TextXAlignment = Enum.TextXAlignment.Left
        optionText.Parent = optionFrame
        
        local checkBox = Instance.new("Frame")
        checkBox.Size = UDim2.new(0, 15, 0, 15)
        checkBox.Position = UDim2.new(1, -20, 0.5, -7.5)
        checkBox.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Secondary
        checkBox.BorderSizePixel = 0
        checkBox.Parent = optionFrame
        
        local checkCorner = Instance.new("UICorner")
        checkCorner.CornerRadius = UDim.new(0, 3)
        checkCorner.Parent = checkBox
        
        local isSelected = table.find(element.Values, option) ~= nil
        if isSelected then
            checkBox.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Success
        end
        
        optionButton.MouseButton1Click:Connect(function()
            local index = table.find(element.Values, option)
            if index then
                table.remove(element.Values, index)
                checkBox.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Secondary
            else
                table.insert(element.Values, option)
                checkBox.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Success
            end
            
            multiButton.Text = #element.Values > 0 and table.concat(element.Values, ", ") or "Select..."
            
            -- Save data
            if element.SaveKey and targetTab.Window then
                targetTab.Window.SavedData[element.SaveKey] = element.Values
            end
            
            element.Callback(element.Values)
        end)
        
        optionButton.MouseEnter:Connect(function()
            optionFrame.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Accent
        end)
        
        optionButton.MouseLeave:Connect(function()
            optionFrame.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background
        end)
    end
    
    -- Toggle dropdown
    multiButton.MouseButton1Click:Connect(function()
        multiList.Visible = not multiList.Visible
        if multiList.Visible then
            multiFrame.Size = UDim2.new(1, -10, 0, 35 + #element.Options * 25 + 5)
        else
            multiFrame.Size = UDim2.new(1, -10, 0, 35)
        end
    end)
    
    -- Run callback with initial values
    element.Callback(element.Values)
    
    return element
end

-- Create Text Input
function UILibrary:CreateTextInput(config)
    config = config or {}
    local element = {}
    element.Name = config.Name or "Text Input"
    element.Default = config.Default or ""
    element.PlaceholderText = config.PlaceholderText or "Enter text..."
    element.NumbersOnly = config.NumbersOnly or false
    element.MinValue = config.MinValue
    element.MaxValue = config.MaxValue
    element.Callback = config.Callback or function() end
    element.SaveKey = config.SaveKey
    
    local targetTab = self
    if config.Tab and self.Window then
        local override = findWindowTab(self.Window, config.Tab)
        if override then targetTab = override end
    end
    
    -- Check for saved value
    if element.SaveKey and targetTab.Window and targetTab.Window.SavedData[element.SaveKey] then
        element.Value = targetTab.Window.SavedData[element.SaveKey]
    else
        element.Value = element.Default
    end
    
    -- Create UI
    local inputFrame = Instance.new("Frame")
    inputFrame.Name = element.Name
    inputFrame.Size = UDim2.new(1, -10, 0, 35)
    inputFrame.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Secondary
    inputFrame.BorderSizePixel = 0
    inputFrame.Parent = targetTab.Content
    
    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0, 6)
    inputCorner.Parent = inputFrame
    
    local inputLabel = Instance.new("TextLabel")
    inputLabel.Text = element.Name
    inputLabel.Size = UDim2.new(0.4, 0, 1, 0)
    inputLabel.Position = UDim2.new(0, 10, 0, 0)
    inputLabel.BackgroundTransparency = 1
    inputLabel.TextColor3 = (targetTab.Window or targetTab).Theme.Text
    inputLabel.TextScaled = true
    inputLabel.Font = Enum.Font.Gotham
    inputLabel.TextXAlignment = Enum.TextXAlignment.Left
    inputLabel.Parent = inputFrame
    
    local textBox = Instance.new("TextBox")
    textBox.Text = tostring(element.Value)
    textBox.PlaceholderText = element.PlaceholderText
    textBox.Size = UDim2.new(0.5, -10, 0, 25)
    textBox.Position = UDim2.new(0.5, 0, 0.5, -12.5)
    textBox.BackgroundColor3 = (targetTab.Window or targetTab).Theme.Background
    textBox.TextColor3 = (targetTab.Window or targetTab).Theme.Text
    textBox.PlaceholderColor3 = (targetTab.Window or targetTab).Theme.TextDark
    textBox.Font = Enum.Font.Gotham
    textBox.TextScaled = true
    textBox.BorderSizePixel = 0
    textBox.Parent = inputFrame
    
    local textBoxCorner = Instance.new("UICorner")
    textBoxCorner.CornerRadius = UDim.new(0, 4)
    textBoxCorner.Parent = textBox
    
    -- Add range label if applicable
    if element.NumbersOnly and (element.MinValue or element.MaxValue) then
        local rangeLabel = Instance.new("TextLabel")
        local rangeText = ""
        if element.MinValue and element.MaxValue then
            rangeText = string.format("(%d - %d)", element.MinValue, element.MaxValue)
        elseif element.MinValue then
            rangeText = string.format("(Min: %d)", element.MinValue)
        elseif element.MaxValue then
            rangeText = string.format("(Max: %d)", element.MaxValue)
        end
        rangeLabel.Text = rangeText
        rangeLabel.Size = UDim2.new(0.3, 0, 0.5, 0)
        rangeLabel.Position = UDim2.new(0.1, 0, 0.5, 0)
        rangeLabel.BackgroundTransparency = 1
        rangeLabel.TextColor3 = (targetTab.Window or targetTab).Theme.TextDark
        rangeLabel.TextScaled = true
        rangeLabel.Font = Enum.Font.Gotham
        rangeLabel.TextXAlignment = Enum.TextXAlignment.Left
        rangeLabel.Parent = inputFrame
    end
    
    -- Input validation
    textBox.FocusLost:Connect(function(enterPressed)
        local text = textBox.Text
        
        if element.NumbersOnly then
            local num = tonumber(text)
            if not num then
                textBox.Text = tostring(element.Value)
                return
            end
            
            if element.MinValue and num < element.MinValue then
                num = element.MinValue
            elseif element.MaxValue and num > element.MaxValue then
                num = element.MaxValue
            end
            
            element.Value = num
            textBox.Text = tostring(num)
        else
            element.Value = text
        end
        
        -- Save data
        if element.SaveKey and targetTab.Window then
            targetTab.Window.SavedData[element.SaveKey] = element.Value
        end
        
        element.Callback(element.Value)
    end)
    
    -- Run callback with initial value
    element.Callback(element.Value)
    
    return element
end

-- Create Settings Tab
function UILibrary:CreateSettings()
    if self.Settings then return self.Settings end
    
    local settings = self:CreateTab("Settings", "⚙️")
    self.Settings = settings
    
    -- Add theme customization
    settings:CreateDropdown({
        Name = "Theme",
        Options = {"Dark", "Light", "Blue", "Red", "Green"},
        Default = "Dark",
        SaveKey = "Theme",
        Callback = function(value)
            local themes = {
                Dark = defaultTheme,
                Light = {
                    Background = Color3.fromRGB(240, 240, 240),
                    Secondary = Color3.fromRGB(220, 220, 220),
                    Accent = Color3.fromRGB(0, 122, 255),
                    Text = Color3.fromRGB(0, 0, 0),
                    TextDark = Color3.fromRGB(100, 100, 100),
                    Success = Color3.fromRGB(52, 199, 89),
                    Error = Color3.fromRGB(255, 59, 48)
                },
                Blue = {
                    Background = Color3.fromRGB(20, 30, 48),
                    Secondary = Color3.fromRGB(30, 40, 58),
                    Accent = Color3.fromRGB(52, 152, 219),
                    Text = Color3.fromRGB(255, 255, 255),
                    TextDark = Color3.fromRGB(150, 150, 150),
                    Success = Color3.fromRGB(46, 204, 113),
                    Error = Color3.fromRGB(231, 76, 60)
                },
                Red = {
                    Background = Color3.fromRGB(48, 20, 20),
                    Secondary = Color3.fromRGB(58, 30, 30),
                    Accent = Color3.fromRGB(219, 52, 52),
                    Text = Color3.fromRGB(255, 255, 255),
                    TextDark = Color3.fromRGB(150, 150, 150),
                    Success = Color3.fromRGB(46, 204, 113),
                    Error = Color3.fromRGB(231, 76, 60)
                },
                Green = {
                    Background = Color3.fromRGB(20, 48, 30),
                    Secondary = Color3.fromRGB(30, 58, 40),
                    Accent = Color3.fromRGB(52, 219, 152),
                    Text = Color3.fromRGB(255, 255, 255),
                    TextDark = Color3.fromRGB(150, 150, 150),
                    Success = Color3.fromRGB(46, 204, 113),
                    Error = Color3.fromRGB(231, 76, 60)
                }
            }
            
            if themes[value] then
                self:ChangeTheme(themes[value])
            end
        end
    })
    
    -- Add UI scale (now updates UIScale instead of manual frame resize)
    settings:CreateTextInput({
        Name = "UI Scale",
        Default = tostring((self.SavedData and self.SavedData["UIScale"]) or 1),
        PlaceholderText = "0.5 - 2",
        NumbersOnly = true,
        MinValue = 0.5,
        MaxValue = 2,
        SaveKey = "UIScale",
        Callback = function(value)
            local scale = tonumber(value) or 1
            -- clamp
            if scale < 0.5 then scale = 0.5 end
            if scale > 2 then scale = 2 end

            -- apply global UIScale
            if self.UIScale then
                self.UIScale.Scale = scale
            elseif self.Window and self.Window.UIScale then
                self.Window.UIScale.Scale = scale
            end

            -- persist new value
            if self.SavedData then
                self.SavedData["UIScale"] = scale
            end
        end
    })
    
    -- Add transparency
    settings:CreateTextInput({
        Name = "Transparency",
        Default = "0",
        PlaceholderText = "0 - 1",
        NumbersOnly = true,
        MinValue = 0,
        MaxValue = 0.9,
        SaveKey = "Transparency",
        Callback = function(value)
            local transparency = tonumber(value) or 0
            if self.MainFrame then
                self.MainFrame.BackgroundTransparency = transparency
            elseif self.Window and self.Window.MainFrame then
                self.Window.MainFrame.BackgroundTransparency = transparency
            end
        end
    })
    
    return settings
end

-- Change theme
function UILibrary:ChangeTheme(newTheme)
    self.Theme = newTheme
    
    -- Update main frame and a few high-level parts; for full coverage you'd iterate stored elements
    if self.MainFrame then
        self.MainFrame.BackgroundColor3 = newTheme.Background
    end
    if self.TabContainer then
        self.TabContainer.BackgroundColor3 = newTheme.Secondary
    end
    if self.ContentContainer then
        -- content container is transparent; child elements inherit theme when created
    end
    -- Update other top-level things if present (titlebar, buttons)
    if self.MainFrame and self.MainFrame:FindFirstChild("TitleBar") then
        local tb = self.MainFrame.TitleBar
        tb.BackgroundColor3 = newTheme.Secondary
        if tb:FindFirstChild("Title") then
            tb.Title.TextColor3 = newTheme.Text
        end
        if tb:FindFirstChild("Subtitle") then
            tb.Subtitle.TextColor3 = newTheme.TextDark
        end
        if tb:FindFirstChild("CloseButton") then
            tb.CloseButton.BackgroundColor3 = newTheme.Error
            tb.CloseButton.TextColor3 = newTheme.Text
        end
    end
end

-- Save all data
function UILibrary:SaveAllData()
    if not self.SaveData then return end
    
    pcall(function()
        local player = Players.LocalPlayer
        dataStore:SetAsync(player.UserId .. "_UISettings", HttpService:JSONEncode(self.SavedData))
    end)
end

return UILibrary
