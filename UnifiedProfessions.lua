-- UnifiedProfessions Addon
-- version: 1.0
-- target: 3.3.5 / Ascension

local ADDON_NAME = "UnifiedProfessions"

local knownProfessions = {
    ["Cooking"] = true,
    ["First Aid"] = true,
    ["Woodcutting"] = true,
	["Apprentice Woodworking"] = true,

	["Alchemy"] = true,
    ["Blacksmithing"] = true,
    ["Leatherworking"] = true,
    ["Enchanting"] = true,
	["Engineering"] = true,
	["Smelting"] = true,
    ["Tailoring"] = true,
    ["Jewelcrafting"] = true,
    ["Inscription"] = true,
    
    -- QoL Additions
    ["Disenchant"] = true,
    ["Basic Campfire"] = true,
}

local unsupportedSpells = {
    ["Disenchant"] = true,
    ["Basic Campfire"] = true,
}

local playerProfessions = {}

-- Main Frame
local UP_Frame = CreateFrame("Frame", "UnifiedProfessionsFrame", UIParent)
UP_Frame:SetSize(250, 400)
UP_Frame:SetPoint("CENTER")
UP_Frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 }
})
UP_Frame:EnableMouse(true)
UP_Frame:SetMovable(true)
UP_Frame:RegisterForDrag("LeftButton")
UP_Frame:SetScript("OnDragStart", UP_Frame.StartMoving)
UP_Frame:SetScript("OnDragStop", UP_Frame.StopMovingOrSizing)
UP_Frame:SetScript("OnHide", function()
    if Config_Frame and Config_Frame:IsShown() then
        Config_Frame:Hide()
    end
end)
UP_Frame:Hide() -- initially hidden
tinsert(UISpecialFrames, "UnifiedProfessionsFrame")

-- Title
local title = UP_Frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
title:SetPoint("TOP", 0, -15)
title:SetText("Unified Professions")

-- Close Button
local closeButton = CreateFrame("Button", nil, UP_Frame, "UIPanelCloseButton")
closeButton:SetPoint("TOPRIGHT", -5, -5)

-- Config Button (Cogwheel)
local configButton = CreateFrame("Button", nil, UP_Frame)
configButton:SetSize(24, 24)
configButton:SetPoint("TOPRIGHT", closeButton, "TOPLEFT", 0, -3)
configButton:SetNormalTexture("Interface\\Buttons\\UI-OptionsButton")
configButton:SetHighlightTexture("Interface\\Buttons\\UI-OptionsButton", "ADD")

-- Settings Window
local Config_Frame = CreateFrame("Frame", "UnifiedProfessionsConfigFrame", UP_Frame)
Config_Frame:SetSize(200, 100)
Config_Frame:SetPoint("TOPLEFT", UP_Frame, "TOPRIGHT", 5, 0)
Config_Frame:SetBackdrop({
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
    tile = true, tileSize = 32, edgeSize = 32,
    insets = { left = 11, right = 12, top = 12, bottom = 11 }
})
Config_Frame:Hide()

local configTitle = Config_Frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
configTitle:SetPoint("TOP", 0, -15)
configTitle:SetText("Settings")
tinsert(UISpecialFrames, "UnifiedProfessionsConfigFrame")

-- Config Close Button
local configCloseButton = CreateFrame("Button", nil, Config_Frame, "UIPanelCloseButton")
configCloseButton:SetPoint("TOPRIGHT", -5, -5)

-- Checkbox for Icons
local iconCheckbox = CreateFrame("CheckButton", nil, Config_Frame, "UICheckButtonTemplate")
iconCheckbox:SetPoint("TOPLEFT", 15, -40)
iconCheckbox.text = iconCheckbox:CreateFontString(nil, "OVERLAY", "GameFontNormal")
iconCheckbox.text:SetPoint("LEFT", iconCheckbox, "RIGHT", 5, 0)
iconCheckbox.text:SetText("Use Icon Layout")

iconCheckbox:SetScript("OnShow", function(self)
    -- Load the saved setting when the checkbox is shown visually
    if UnifiedProfessionsDB then
        self:SetChecked(UnifiedProfessionsDB.useIcons)
    end
end)

local function UpdateUI()
    -- declared later, empty reference for now
end

iconCheckbox:SetScript("OnClick", function(self)
    if not UnifiedProfessionsDB then return end
    UnifiedProfessionsDB.useIcons = self:GetChecked()
    if UP_Frame:IsShown() then
        UpdateUI() -- Rebuild immediately
    end
end)

configButton:SetScript("OnClick", function()
    if Config_Frame:IsShown() then
        Config_Frame:Hide()
    else
        Config_Frame:Show()
    end
end)


local startY = -45
local textButtons = {}
local iconButtons = {}

local function HideAllButtons()
    for _, btn in ipairs(textButtons) do btn:Hide() end
    for _, btn in ipairs(iconButtons) do btn:Hide() end
end

local function UpdateProfessions()
    playerProfessions = {}
    local i = 1
    while true do
        local spellName, spellRank = GetSpellName(i, BOOKTYPE_SPELL)
        if not spellName then
            break -- Reached end of spellbook
        end
        if knownProfessions[spellName] then
            if not playerProfessions[spellName] then
                playerProfessions[spellName] = i
            end
        end
        i = i + 1
    end
end

UpdateUI = function()
    if InCombatLockdown() then return end
    HideAllButtons()
    
    local sortedProfs = {}
    for k, _ in pairs(playerProfessions) do
        table.insert(sortedProfs, k)
    end
    table.sort(sortedProfs)
    
    -- Ensure DB is ready before drawing
    if not UnifiedProfessionsDB then return end
    
    if not UnifiedProfessionsDB.useIcons then
        -- Text layout (Classic mode)
        local btnHeight = 30
        local btnSpacing = 5
        local yOffset = startY
        local btnIndex = 1
        
        for _, profName in ipairs(sortedProfs) do
            local btn = textButtons[btnIndex]
            local spellIndex = playerProfessions[profName]
            
            if not btn then
                btn = CreateFrame("Button", nil, UP_Frame, "UIPanelButtonTemplate")
                btn:SetSize(200, btnHeight)
                table.insert(textButtons, btn)
            end
            
            btn:SetText(profName)
            btn:SetPoint("TOP", UP_Frame, "TOP", 0, yOffset)
            
            -- Clear any leftover attributes from previous secure templates
            btn:SetAttribute("type", nil)
            btn:SetAttribute("macrotext", nil)
            
            if unsupportedSpells[profName] then
                btn:GetFontString():SetTextColor(0.5, 0.5, 0.5)
                btn:SetScript("OnClick", function() end)
                btn:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetText(profName)
                    GameTooltip:AddLine("This skill will never work in an addon, please move it to a button bar from the spellbook.", 1, 0.2, 0.2, true)
                    GameTooltip:Show()
                end)
                btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
            else
                btn:GetFontString():SetTextColor(1, 0.82, 0)
                btn:SetScript("OnClick", function()
                    CastSpell(spellIndex, BOOKTYPE_SPELL)
                end)
                btn:SetScript("OnEnter", nil)
                btn:SetScript("OnLeave", nil)
            end
            
            btn:Show()
            yOffset = yOffset - (btnHeight + btnSpacing)
            btnIndex = btnIndex + 1
        end
        
        local calculatedHeight = math.abs(startY) + ((btnIndex - 1) * (btnHeight + btnSpacing)) + 20
        if calculatedHeight < 100 then calculatedHeight = 100 end
        UP_Frame:SetHeight(calculatedHeight)
        UP_Frame:SetWidth(250)
    else
        -- Icon Layout mode
        local iconSize = 40
        local iconSpacingX = 10
        local iconSpacingY = 10
        local cols = 4  -- Number of icons per row
        
        local btnIndex = 1
        
        for i, profName in ipairs(sortedProfs) do
            local btn = iconButtons[btnIndex]
            local spellIndex = playerProfessions[profName]
            
            if not btn then
                -- Raw button for icon since UIPanelButtonTemplate has borders
                btn = CreateFrame("Button", nil, UP_Frame)
                
                btn:SetSize(iconSize, iconSize)
                btn:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
                
                local tex = btn:CreateTexture(nil, "BACKGROUND")
                tex:SetAllPoints()
                btn.tex = tex
                
                table.insert(iconButtons, btn)
            end
            
            local texture = GetSpellTexture(spellIndex, BOOKTYPE_SPELL)
            btn.tex:SetTexture(texture)
            
            local col = (btnIndex - 1) % cols
            local row = math.floor((btnIndex - 1) / cols)
            
            local totalWidth = (cols * iconSize) + ((cols - 1) * iconSpacingX)
            local xOffset = -totalWidth/2 + (col * (iconSize + iconSpacingX)) + (iconSize/2)
            local yOffset = startY - (row * (iconSize + iconSpacingY))
            
            btn:SetPoint("TOP", UP_Frame, "TOP", xOffset, yOffset)
            
            -- Clear any leftover attributes from previous secure templates
            btn:SetAttribute("type", nil)
            btn:SetAttribute("macrotext", nil)
            
            if unsupportedSpells[profName] then
                btn.tex:SetDesaturated(true)
                btn.tex:SetVertexColor(0.5, 0.5, 0.5)
                btn:SetScript("OnClick", function() end)
                
                -- Hover tooltip
                btn:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetSpell(spellIndex, BOOKTYPE_SPELL)
                    GameTooltip:AddLine(" ")
                    GameTooltip:AddLine("This skill will never work in an addon, please move it to a button bar from the spellbook.", 1, 0.2, 0.2, true)
                    GameTooltip:Show()
                end)
                btn:SetScript("OnLeave", function()
                    GameTooltip:Hide()
                end)
            else
                btn.tex:SetDesaturated(false)
                btn.tex:SetVertexColor(1, 1, 1)
                btn:SetScript("OnClick", function()
                    CastSpell(spellIndex, BOOKTYPE_SPELL)
                end)
                
                -- Hover tooltip
                btn:SetScript("OnEnter", function(self)
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    GameTooltip:SetSpell(spellIndex, BOOKTYPE_SPELL)
                    GameTooltip:Show()
                end)
                btn:SetScript("OnLeave", function()
                    GameTooltip:Hide()
                end)
            end
            
            btn:Show()
            btnIndex = btnIndex + 1
        end
        
        -- Adjust height based on number of rows
        local rows = math.ceil(#sortedProfs / cols)
        local calculatedHeight = math.abs(startY) + (rows * (iconSize + iconSpacingY)) + 20
        if calculatedHeight < 100 then calculatedHeight = 100 end
        UP_Frame:SetHeight(calculatedHeight)
        UP_Frame:SetWidth(math.max(250, (cols * (iconSize + iconSpacingX)) + 40))
    end
end

-- Slash Command Handler
SLASH_UNIFIEDPROFESSIONS1 = "/prof"
SlashCmdList["UNIFIEDPROFESSIONS"] = function(msg)
    if InCombatLockdown() then
        print("|cFFFF0000Cannot open or close Unified Professions during combat.|r")
        return
    end
    if UP_Frame:IsShown() then
        UP_Frame:Hide()
        Config_Frame:Hide()
    else
        UpdateProfessions()
        UpdateUI()
        UP_Frame:Show()
    end
end

-- Addon loading events
local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(self, event, arg1, ...)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        -- Initialize SavedVariables dictionary if it doesn't exist
        if type(UnifiedProfessionsDB) ~= "table" then
            UnifiedProfessionsDB = { useIcons = false }
        end
    elseif event == "PLAYER_LOGIN" then
        print("|cFF00FF00UnifiedProfessions|r loaded. Type |cFFFFFF00/prof|r to open.")
    end
end)
