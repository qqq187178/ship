platWarDialogSubTab14 = {}

function platWarDialogSubTab14:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.selectedTabIndex = 0
    nc.bgLayer1 = nil
    nc.bgLayer2 = nil
    nc.bgLayer3 = nil
    nc.bgLayer4 = nil
    
    nc.rankList = {}
    nc.tvNum = {}
    
    nc.cellHeight = 76
    nc.noRankLb = nil
    
    spriteController:addPlist("public/acZlhk/acZlhkImages.plist")
    spriteController:addTexture("public/acZlhk/acZlhkImages.pvr.ccz")
    return nc
end

function platWarDialogSubTab14:getRankList(type)
    return platWarVoApi:getRankList(type)
end

function platWarDialogSubTab14:init(layerNum)
    self.layerNum = layerNum
    local status = platWarVoApi:checkStatus()
    local dType = 1
    if status >= 40 then
        dType = 2
    end
    if dType == 1 then -- 积分赛
        self.selectedTabIndex = 0
    else -- 淘汰赛
        self.selectedTabIndex = 1
    end
    
    self.bgLayer = CCLayer:create()

    self.startPosY = G_VisibleSizeHeight-215

    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("platWar_blueBorder1.png",CCRect(17, 9, 2, 2),function()end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, self.startPosY - 75))
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setPosition(G_VisibleSizeWidth / 2, self.startPosY)
    self.bgLayer:addChild(backSprie)

    self:resetTab()

    return self.bgLayer
end

function platWarDialogSubTab14:initTab(tabTb)
    local tabBtn = CCMenu:create()
    local tabIndex = 0
    local tabPicName, tabPicNameDown = G_getTabPicName(3)
    local function tabClick(idx)
        return self:tabClick(idx)
    end
    if tabTb ~= nil then
        for k, v in pairs(tabTb) do
            local tabBtnItem = CCMenuItemImage:create(tabPicName, tabPicNameDown, tabPicNameDown)
            tabBtnItem:setAnchorPoint(CCPointMake(0.5, 0.5))
            tabBtnItem:registerScriptTapHandler(tabClick)
            
            local lb = GetTTFLabelWrap(v, 20, CCSizeMake(tabBtnItem:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width / 2, tabBtnItem:getContentSize().height / 2))
            tabBtnItem:addChild(lb)
            lb:setTag(31)

            self.allTabs[k] = tabBtnItem
            tabBtn:addChild(tabBtnItem)
            tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
            tabBtnItem:setTag(tabIndex)
            tabIndex = tabIndex + 1
        end
    end
    tabBtn:setPosition(0, 0)
    self.bgLayer:addChild(tabBtn, 1)
    
end

function platWarDialogSubTab14:resetTab()
    self.allTabs = {}
    for i = 1, 2 do
        table.insert(self.allTabs, getlocal("platWar_matchType_"..i))
    end
    self:initTab(self.allTabs)
    local index = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        local posY = 38
        if index == 0 then
            tabBtnItem:setPosition(G_VisibleSizeWidth/2-70, posY)
        elseif index == 1 then
            tabBtnItem:setPosition(G_VisibleSizeWidth/2+70, posY)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index = index + 1
    end
    self:switchTab(self.selectedTabIndex + 1)
end

function platWarDialogSubTab14:initTabLayer(type)
    self["bgLayer"..type] = CCLayer:create()
    self.bgLayer:addChild(self["bgLayer"..type], 2)
    
    self.rankList[type] = self:getRankList(type)
    self.tvNum[type] = SizeOfTable(self.rankList[type])
    
    local function callBack(handler, fn, idx, cel)
        return self:eventHandler(handler, fn, idx, cel, type)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self["tv"..type] = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 30, self.startPosY - 50 - 80), nil)
    self["tv"..type]:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self["tv"..type]:setPosition(ccp(15, 80))
    self["tv"..type]:setMaxDisToBottomOrTop(60)
    self["bgLayer"..type]:addChild(self["tv"..type])
    
    local height = self.bgLayer:getContentSize().height - 175 - 63
    local widthSpace = 65
    local rankLabel = GetTTFLabel(getlocal("RankScene_rank"), G_getLS(20,16))
    rankLabel:setPosition(widthSpace, height)
    self["bgLayer"..type]:addChild(rankLabel, 1)

    local nameLabel = GetTTFLabel(getlocal("RankScene_name"), G_getLS(20,16))
    nameLabel:setPosition(widthSpace + 150, height)
    self["bgLayer"..type]:addChild(nameLabel, 1)

    local serverLabel = GetTTFLabel(getlocal("platWar_plat"), G_getLS(20,16))
    serverLabel:setPosition(widthSpace + 150 * 2 + 30, height)
    self["bgLayer"..type]:addChild(serverLabel, 1)

    if type == 1 then
        local valueLabel = GetTTFLabel(getlocal("world_war_rank_point"), G_getLS(20,16))
        valueLabel:setPosition(widthSpace + 150 * 3 + 30, height)
        self["bgLayer"..type]:addChild(valueLabel, 1)
    else
        local valueLabel = GetTTFLabel(getlocal("RankScene_power"), G_getLS(20,16))
        valueLabel:setPosition(widthSpace + 150 * 3 + 30, height)
        self["bgLayer"..type]:addChild(valueLabel, 1)
    end
    
    local index = self.selectedTabIndex + 1
    local str = getlocal("platWar_no_rank"..index)
    local noRankLb = GetTTFLabelWrap(str, G_t4, CCSizeMake(self.bgLayer:getContentSize().width - 100, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    noRankLb:setPosition(getCenterPoint(self["bgLayer"..type]))
    noRankLb:setTag(1101)
    self["bgLayer"..type]:addChild(noRankLb, 1)
    noRankLb:setColor(G_ColorYellowPro)
    
    if self.tvNum[type] and self.tvNum[type] > 0 then
        noRankLb:setVisible(false)
    end
end

function platWarDialogSubTab14:eventHandler(handler, fn, idx, cel, type)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum[self.selectedTabIndex + 1]
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth-30, self.cellHeight)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        
        local rankList = self.rankList[self.selectedTabIndex + 1]
        
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local rect = CCRect(0, 0, 50, 50)
        local capInSet = CCRect(40, 40, 10, 10)
        local capInSetNew = CCRect(20, 20, 10, 10)
        local backSprie
        local function cellClick1(hd, fn, idx)
        end
        if idx == 0 then
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("rank1ItemBg.png", capInSetNew, cellClick1)
        elseif idx == 1 then
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("rank2ItemBg.png", capInSetNew, cellClick1)
        elseif idx == 2 then
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("rank3ItemBg.png", capInSetNew, cellClick1)
        else
            backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png", capInSet, cellClick1)
        end
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-30, self.cellHeight))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        backSprie:setOpacity(0)
        cell:addChild(backSprie, 1)

        local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png", CCRect(9, 0, 2, 2), function()end)
        lineSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-35, lineSp:getContentSize().height))
        lineSp:setPosition((G_VisibleSizeWidth-30) / 2, 3)
        cell:addChild(lineSp)

        local height = backSprie:getContentSize().height / 2
        local widthSpace = 50
        local lbSize = G_getLS(20,16)

        local rankVo = rankList[idx + 1] or {}
        local rankStr = ""
        local nameStr = ""
        local serverStr = ""
        local valueStr = ""
        if rankVo then
            rankStr = rankVo.rank
            nameStr = rankVo.name or ""
            serverStr = rankVo.server or ""
            if self.selectedTabIndex == 0 then
                valueStr = rankVo.value or 0
            else
                valueStr = FormatNumber(rankVo.value or 0)
            end
        end
        
        local rankLabel = GetTTFLabel(rankStr, lbSize)
        rankLabel:setPosition(widthSpace, height)
        cell:addChild(rankLabel, 2)

        if idx < 3 then
            local titleBgSp = CCSprite:createWithSpriteFrameName("acZlhk_rank"..(idx + 1)..".png")
            titleBgSp:setAnchorPoint(ccp(0,0.5))
            titleBgSp:setPosition(0,height)
            cell:addChild(titleBgSp,1)
        end
        
        local rankSp
        if tonumber(rankStr) == 1 then
            rankSp = CCSprite:createWithSpriteFrameName("top1.png")
        elseif tonumber(rankStr) == 2 then
            rankSp = CCSprite:createWithSpriteFrameName("top2.png")
        elseif tonumber(rankStr) == 3 then
            rankSp = CCSprite:createWithSpriteFrameName("top3.png")
        end
        if rankSp then
            rankSp:setPosition(ccp(widthSpace, height))
            cell:addChild(rankSp, 3)
            rankLabel:setVisible(false)
        end
        
        local nameLabel = GetTTFLabel(nameStr, lbSize)
        nameLabel:setPosition(widthSpace + 150, height)
        nameLabel:setColor(G_ColorWhite)
        cell:addChild(nameLabel, 2)
        
        local serverLabel = GetTTFLabel(serverStr, lbSize)
        serverLabel:setPosition(widthSpace + 150 * 2 + 30, height)
        cell:addChild(serverLabel, 2)
        
        local valueLabel = GetTTFLabel(valueStr, lbSize)
        valueLabel:setPosition(widthSpace + 150 * 3 + 30, height)
        cell:addChild(valueLabel, 2)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        
    end
end

function platWarDialogSubTab14:tabClick(idx)
    
    PlayEffect(audioCfg.mouseClick)
    
    for k, v in pairs(self.allTabs) do
        if v:getTag() == idx then
            v:setEnabled(false)
            self.selectedTabIndex = idx
        else
            v:setEnabled(true)
        end
    end
    
    self:switchTab(self.selectedTabIndex + 1)
    
end

function platWarDialogSubTab14:switchTab(type)
    if type == nil then
        type = 1
    end
    for i = 1, 2 do
        if(i == type)then
            if(self["bgLayer"..i] == nil)then
                local function formatRankListHandler()
                    self:initTabLayer(i)
                end
                platWarVoApi:formatRankList(i, formatRankListHandler)
            end
            if(self["bgLayer"..i] ~= nil)then
                self["bgLayer"..i]:setPosition(ccp(0, 0))
                self["bgLayer"..i]:setVisible(true)
            end
        else
            if(self["bgLayer"..i] ~= nil)then
                self["bgLayer"..i]:setPosition(ccp(999333, 0))
                self["bgLayer"..i]:setVisible(false)
            end
        end
    end
end

function platWarDialogSubTab14:tick()
    local rankExpireTime = platWarVoApi:getRankExpireTime(self.selectedTabIndex + 1)
    if rankExpireTime and base.serverTime > rankExpireTime then
        local function formatRankListHandler(isSuccess)
            if isSuccess == true then
                if self["bgLayer"..(self.selectedTabIndex + 1)] then
                    if self["tv"..(self.selectedTabIndex + 1)] then
                        self["tv"..(self.selectedTabIndex + 1)]:reloadData()
                    end
                    self.rankList[self.selectedTabIndex + 1] = self:getRankList(self.selectedTabIndex + 1)
                    self.tvNum[self.selectedTabIndex + 1] = SizeOfTable(self.rankList[self.selectedTabIndex + 1])
                    if self.tvNum[self.selectedTabIndex + 1] and self.tvNum[self.selectedTabIndex + 1] > 0 then
                        local lb = tolua.cast(self["bgLayer"..self.selectedTabIndex + 1]:getChildByTag(1101), "CCLabelTTF")
                        if lb then
                            lb:setVisible(false)
                        end
                    end
                end
            end
        end
        platWarVoApi:formatRankList(self.selectedTabIndex + 1, formatRankListHandler)
    end
end

function platWarDialogSubTab14:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    for i = 1, 2 do
        self["bgLayer"..i] = nil
    end
    for i = 1, 2 do
        self["tv"..i] = nil
    end
    self.selectedTabIndex = 0
    self.tv = nil
    self.layerNum = nil
    self.bgLayer = nil
    self.noRankLb = nil

    spriteController:removePlist("public/acZlhk/acZlhkImages.plist")
    spriteController:removeTexture("public/acZlhk/acZlhkImages.pvr.ccz")
end
