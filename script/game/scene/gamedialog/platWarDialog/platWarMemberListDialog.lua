-- 平台战 入围名单
platWarMemberListDialog = commonDialog:new()

function platWarMemberListDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function platWarMemberListDialog:resetTab()
    local index = 0
    local tabHeight = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80 - tabHeight)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 23 + tabBtnItem:getContentSize().width, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80 - tabHeight)
        elseif index == 2 then
            tabBtnItem:setPosition(521, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80 - tabHeight)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index = index + 1
    end
    
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 150)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width, G_VisibleSizeHeight - 250))
    
    local textPosXTb = {175, 350, 500}
    local textWidthTb = {150, 200, 100}
    local headerTextTb = {getlocal("alliance_scene_button_info_name"), getlocal("serverwar_server_name"), getlocal("city_info_power")}
    for k, v in pairs(headerTextTb) do
        local textLb = GetTTFLabelWrap(v, G_getLS(20, 16), CCSizeMake(textWidthTb[k], 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        textLb:setAnchorPoint(ccp(0.5, 1))
        textLb:setPosition(textPosXTb[k]+19, G_VisibleSizeHeight - 165)
        textLb:setColor(G_subTitleColor)
        self.bgLayer:addChild(textLb)
    end
    
    self.linePosY = G_VisibleSizeHeight - 165 - 35
    
    local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png", CCRect(9, 0, 2, 2), function()end)
    lineSp:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50, lineSp:getContentSize().height))
    lineSp:setPosition(G_VisibleSizeWidth / 2, self.linePosY)
    self.bgLayer:addChild(lineSp)
    
    self.cellWidth = G_VisibleSizeWidth - 40
    self.cellHeight = 80
    
    self.memberNumLb = GetTTFLabelWrap("", G_getLS(22, 18), CCSizeMake(250, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    self.memberNumLb:setAnchorPoint(ccp(0, 0.5))
    self.memberNumLb:setPosition(20, 50)
    self.bgLayer:addChild(self.memberNumLb)

    local mySignFlagStr = platWarVoApi:getSignStatus() == nil and getlocal("platWar_signFlag2") or getlocal("platWar_signFlag1")
    local mySignStatusLb = GetTTFLabelWrap(getlocal("platWar_mySignStatus",{mySignFlagStr}), G_getLS(22, 18), CCSizeMake(self.memberNumLb:getContentSize().width, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentCenter)
    mySignStatusLb:setAnchorPoint(ccp(1, 0.5))
    mySignStatusLb:setPosition(G_VisibleSizeWidth - self.memberNumLb:getPositionX(), self.memberNumLb:getPositionY())
    self.bgLayer:addChild(mySignStatusLb)
end

function platWarMemberListDialog:refreshMemberNum()
    if self.memberNumLb then
        self.memberNumLb:setString(getlocal("alliance_memberNum", {self["tvNum" .. (self.selectedTabIndex + 1)], platWarVoApi:getPlatWarCfg("rankLimit") + platWarVoApi:getPlatWarCfg("auctionLimit")}))
    end
end

function platWarMemberListDialog:tabClick(idx)
    for k, v in pairs(self.allTabs) do
        if v:getTag() == idx then
            v:setEnabled(false)
            self.selectedTabIndex = idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType(idx + 1)
end

function platWarMemberListDialog:getDataByType(tabIdx)
    if(tabIdx == nil)then
        tabIdx = 1
    end
    if(self["tv"..tabIdx] == nil)then
        local platKey = platWarVoApi:getPlatKey(tabIdx)
        local myPlatKey = platWarVoApi:getSignStatus() == 1 and platWarVoApi:getMyPlatKey() or nil
        local function getListHandler()

            self["dataList"..tabIdx] = platWarVoApi:getPlatMemberList(platKey)
            self["tvNum"..tabIdx] = SizeOfTable(self["dataList"..tabIdx])
            
            if platKey == myPlatKey then -- 已经入围 添加标记 在顶部加一行显示自己
                self.myTabIdx = tabIdx
                for k, v in pairs(self["dataList"..tabIdx]) do
                    if G_checkIsSameString(v.uid, playerVoApi:getUid()) == true then
                        self.myRank = k
                        do break end
                    end
                end
            end

            local function callBackTmp(...)
                return self:eventHandler(...)
            end
            local hdTmp = LuaEventHandler:createHandler(callBackTmp)
            local tvHeight = self.linePosY - 3 - 110
            self["tv"..tabIdx] = LuaCCTableView:createWithEventHandler(hdTmp, CCSizeMake(self.cellWidth, tvHeight), nil)
            self["tv"..tabIdx]:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
            self["tv"..tabIdx]:setPosition(20, 110)
            self["tv"..tabIdx]:setMaxDisToBottomOrTop(80)
            self.bgLayer:addChild(self["tv"..tabIdx])

            if self["tvNum"..tabIdx] <= 0 then
                -- 暂无数据
                self["noDataLb"..tabIdx] = GetTTFLabelWrap(getlocal("serverWarLocal_noData"), G_t4, CCSizeMake(300, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                self["noDataLb"..tabIdx]:setAnchorPoint(ccp(0.5, 0.5))
                self["noDataLb"..tabIdx]:setPosition(G_VisibleSizeWidth / 2, 110 + tvHeight / 2)
                self.bgLayer:addChild(self["noDataLb"..tabIdx])
            end

            self:refreshMemberNum()
            self:switchTab(tabIdx)
        end
        platWarVoApi:requestPlatMemberList(getListHandler, platKey)
    else
        self:switchTab(tabIdx)
    end
end

function platWarMemberListDialog:switchTab(type)
    if type == nil then
        type = 1
    end
    for i = 1, 3 do
        if(i == type)then
            if(self["tv"..i] ~= nil)then
                self["tv"..i]:setPosition(20, 110)
                self["tv"..i]:setVisible(true)
            end
            
            if(self["noDataLb"..i] ~= nil)then
                self["noDataLb"..i]:setPositionX(G_VisibleSizeWidth / 2)
                self["noDataLb"..i]:setVisible(true)
            end
        else
            if(self["tv"..i] ~= nil)then
                self["tv"..i]:setPosition(999333, 0)
                self["tv"..i]:setVisible(false)
            end

            if(self["noDataLb"..i] ~= nil)then
                self["noDataLb"..i]:setPositionX(-999333)
                self["noDataLb"..i]:setVisible(false)
            end
        end
    end
    self:refreshMemberNum()
end

function platWarMemberListDialog:initTableView()
end

function platWarMemberListDialog:addCellContent(parent, rank, cellData)

    local textPosXTb = {175, 350, 500}
    local textWidthTb = {150, 200, 100}

    local fontColor = G_ColorWhite
    if G_checkIsSameString(cellData.uid, playerVoApi:getUid()) == true then
        fontColor = G_ownedColor
    end

    local indexLb = GetTTFLabelWrap(rank, G_getLS(20, 16), CCSizeMake(50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    indexLb:setAnchorPoint(ccp(0.5, 0.5))
    indexLb:setPosition(50, self.cellHeight / 2)
    indexLb:setColor(fontColor)
    parent:addChild(indexLb)

    local headerTextTb = {cellData.nickname, platWarVoApi:getServerName(cellData.zid), FormatNumber(cellData.fc)}
    for k, v in pairs(headerTextTb) do
        local textLb = GetTTFLabelWrap(v, G_getLS(20, 16), CCSizeMake(textWidthTb[k], 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        textLb:setAnchorPoint(ccp(0.5, 0.5))
        textLb:setPosition(textPosXTb[k], self.cellHeight / 2)
        textLb:setColor(fontColor)
        parent:addChild(textLb)
    end
    local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png", CCRect(9, 0, 2, 2), function()end)
    lineSp:setAnchorPoint(ccp(0.5, 0.5))
    lineSp:setContentSize(CCSizeMake(self.cellWidth - 10, lineSp:getContentSize().height))
    lineSp:setPosition(self.cellWidth / 2, 0)
    parent:addChild(lineSp)
end

function platWarMemberListDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        local num = self["tvNum"..(self.selectedTabIndex + 1)]
        if self.myTabIdx == (self.selectedTabIndex + 1) then
            num = num + 1
        end
        return num
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        if self.myTabIdx == (self.selectedTabIndex + 1) then
            if idx == 0 then
                self:addCellContent(cell, self.myRank, self["dataList"..self.myTabIdx][self.myRank])
            else
                self:addCellContent(cell, idx, self["dataList"..self.myTabIdx][idx])
            end
        else
            self:addCellContent(cell, idx + 1, self["dataList"..(self.selectedTabIndex + 1)][idx + 1])
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    elseif fn == "ccScrollEnable" then
    end
end

function platWarMemberListDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function platWarMemberListDialog:dispose()
    G_displayAllCommonDialog()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
