platWarDialogTab1 = {}

function platWarDialogTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.subTabs = {}
    self.tab1 = nil
    self.layerTab1 = nil
    self.tab2 = nil
    self.layerTab2 = nil
    self.tab3 = nil
    self.layerTab3 = nil
    self.curTab = 1
    
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDialogSubTab11"
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDialogSubTab12"
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarDialogSubTab14"
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarScheduleScene"
    require "luascript/script/game/scene/gamedialog/platWarDialog/platWarFinalScene"
    return nc
end

function platWarDialogTab1:init(layerNum, parent)
    
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWar.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWar3.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acTankjianianhua.plist")
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self:initSubTab()
    -- self:initChat()
    return self.bgLayer
end

function platWarDialogTab1:initSubTab()
    local tabStr = {getlocal("world_war_sub_title11"), getlocal("platWar_lose"), getlocal("world_war_sub_title14")}
    local tabPosX = G_getIconSequencePosx(2,140,G_VisibleSizeWidth/2,SizeOfTable(tabStr))
    local function tabSubClick(idx)
        return self:switchSubTab(idx, true)
    end
    local subTabBtn = CCMenu:create()
    local tabPicName, tabPicNameDown = G_getTabPicName(3)
    for k, v in pairs(tabStr) do
        
        local subTabItem = CCMenuItemImage:create(tabPicName, tabPicNameDown, tabPicNameDown)
        subTabItem:registerScriptTapHandler(tabSubClick)
        subTabItem:setAnchorPoint(ccp(0.5,0))
        subTabItem:setPosition(tabPosX[k], G_VisibleSizeHeight - 210)
        subTabBtn:addChild(subTabItem)
        subTabItem:setTag(k)
        self.subTabs[k] = subTabItem

        local lb = GetTTFLabelWrap(v, G_getLS(20,16), CCSizeMake(subTabItem:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(subTabItem:getContentSize().width / 2, subTabItem:getContentSize().height / 2))
        subTabItem:addChild(lb)
        
        local tipSp = CCSprite:createWithSpriteFrameName("IconTip.png");
        tipSp:setAnchorPoint(CCPointMake(1, 0.5))
        tipSp:setPosition(ccp(subTabItem:getContentSize().width, subTabItem:getContentSize().height - 15))
        tipSp:setTag(101)
        tipSp:setVisible(false)
        subTabItem:addChild(tipSp)
    end
    subTabBtn:setPosition(0,0)
    subTabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(subTabBtn,10)

    if platWarVoApi:checkStatus() >= 30 and platWarVoApi:checkStatus() < 40 then
        self:switchSubTab(2)
    else
        self:switchSubTab(1)
    end
end

function platWarDialogTab1:initChat()
    local chatBg, chatMenu = G_initChat(self.bgLayer, self.layerNum + 1, true, 1, 12, 10, G_VisibleSizeWidth - 40, 0)
    chatBg:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
    chatMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    chatMenu:setPosition(ccp(chatMenu:getPositionX(), chatMenu:getPositionY() + 4))
    self.chatBg = chatBg
end

function platWarDialogTab1:setIconTipVisibleByIdx(isVisible, idx)
    if self == nil then
        do
            return
        end
    end
    local tabBtnItem = self.subTabs[idx]
    if tabBtnItem then
        local temTabBtnItem = tolua.cast(tabBtnItem, "CCNode")
        local tipSp = temTabBtnItem:getChildByTag(101)
        if tipSp ~= nil then
            if tipSp:isVisible() ~= isVisible then
                tipSp:setVisible(isVisible)
            end
        end
    end
end

function platWarDialogTab1:switchSubTab(type, isEffect)
    if isEffect == false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    if type == nil then
        type = 1
    end
    for k, v in pairs(self.subTabs) do
        if k == type then
            v:setEnabled(false)
            self.curTab = type
        else
            v:setEnabled(true)
        end
    end
    
    if(type == 1)then
        if(self.tab1 == nil)then
            self.tab1 = platWarDialogSubTab11:new()
            self.layerTab1 = self.tab1:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab1, 1)
        end
    elseif(type == 2)then
        if(self.tab2 == nil)then
            self.tab2 = platWarDialogSubTab12:new()
            self.layerTab2 = self.tab2:init(self.layerNum, self)
            self.bgLayer:addChild(self.layerTab2, 1)
        end
    elseif(type == 3)then
        local function formatRankListHandler()
            if(self.tab3 == nil)then
                self.tab3 = platWarDialogSubTab14:new()
                self.layerTab3 = self.tab3:init(self.layerNum, self)
                self.bgLayer:addChild(self.layerTab3, 1)
            end
        end
        platWarVoApi:formatRankList(1, formatRankListHandler)
    end
    
    for i = 1, 3 do
        if self["layerTab"..i] then
            if i == type then
                self["layerTab"..i]:setPositionX(0)
                self["layerTab"..i]:setVisible(true)
            else
                self["layerTab"..i]:setPositionX(999333)
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function platWarDialogTab1:refresh()
    
end

function platWarDialogTab1:tick()
    -- if self.chatBg then
    --     G_setLastChat(self.chatBg, false, 1, 12)
    -- end
    for i = 1, 3 do
        if self["tab"..i] ~= nil and self["tab"..i].tick then
            self["tab"..i]:tick()
        end
    end
end

function platWarDialogTab1:dispose()
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("serverWar/serverWar.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("serverWar/serverWar.pvr.ccz")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("serverWar/serverWar3.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("serverWar/serverWar3.pvr.ccz")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/activity/acTankjianianhua.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/acTankjianianhua.pvr.ccz")
    if(self.tab1)then
        self.tab1:dispose()
    end
    if(self.tab2)then
        self.tab2:dispose()
    end
    if(self.tab3)then
        self.tab3:dispose()
    end
    
    self.subTabs = {}
    self.tab1 = nil
    self.layerTab1 = nil
    self.tab2 = nil
    self.layerTab2 = nil
    self.tab3 = nil
    self.layerTab3 = nil
    self.curTab = 1
end
