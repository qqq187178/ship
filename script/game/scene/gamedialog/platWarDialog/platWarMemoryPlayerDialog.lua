-- 平台战 历届名单
platWarMemoryPlayerDialog = commonDialog:new()

function platWarMemoryPlayerDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    spriteController:addPlist("public/acZlhk/acZlhkImages.plist")
    spriteController:addTexture("public/acZlhk/acZlhkImages.pvr.ccz")
    return nc
end

function platWarMemoryPlayerDialog:initTableView()
    
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width, G_VisibleSizeHeight - 180))
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 100)
    
    local textPosXTb = {45, 180, 320, 415, 520}
    local textWidthTb = {50, 150, 150, 100, 100}
    local headerTextTb = {getlocal("rank"), getlocal("alliance_scene_button_info_name"), getlocal("platWar_plat"), getlocal("serverwar_server_name"), getlocal("city_info_power")}
    for k, v in pairs(headerTextTb) do
        local textLb = GetTTFLabelWrap(v, G_getLS(20, 16), CCSizeMake(textWidthTb[k], 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
        textLb:setAnchorPoint(ccp(0.5, 1))
        textLb:setPosition(textPosXTb[k] + 25, G_VisibleSizeHeight - 115)
        textLb:setColor(G_subTitleColor)
        self.bgLayer:addChild(textLb)
    end
    
    self.cellWidth = G_VisibleSizeWidth - 40
    self.cellHeight = 76
    
    self:formatListData()
    
    local tvHeight = self.panelLineBg:getContentSize().height - 45 - 10
    local function callBack1(...)
        return self:eventHandler(...)
    end
    local hd1 = LuaEventHandler:createHandler(callBack1)
    self.tv1 = LuaCCTableView:createWithEventHandler(hd1, CCSizeMake(self.cellWidth, tvHeight), nil)
    self.tv1:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv1:setPosition(20, 85)
    self.tv1:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.tv1)
    
    if self.tvNum <= 0 then
        local noRecordLb = GetTTFLabelWrap(getlocal("platWar_noRecord"), G_t4, CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        noRecordLb:setAnchorPoint(ccp(0.5, 0.5))
        noRecordLb:setPosition(G_VisibleSizeWidth / 2, 85 + tvHeight / 2)
        self.bgLayer:addChild(noRecordLb)
    end
end

-- 处理数据
function platWarMemoryPlayerDialog:formatListData()
    self.tvNum = 0
    self.dataList = {}
    self.playerNum = platWarVoApi:getPlatWarCfg("rankRecordNums") + 1 -- 一届8个人 加一行 显示第几节名单标题
    local tmpData = platWarVoApi:getMemoryPlayerList()
    local len = #tmpData
    len = len - 1 -- 最近的一届不在此展示
    if len > 0 then
        for k = len, 1, -1 do
            table.insert(self.dataList, tmpData[k])
        end
        self.tvNum = SizeOfTable(self.dataList) * self.playerNum
    end
end

function platWarMemoryPlayerDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        if (idx % self.playerNum) == 0 then -- 第几届标识
            local titleBgSp = CCSprite:createWithSpriteFrameName("platWar_memoryCell.jpg")
            titleBgSp:setAnchorPoint(ccp(0, 0))
            titleBgSp:setPosition(0, 10)
            cell:addChild(titleBgSp)
            
            local matchIdx = 0
            local tmp = math.floor(idx / self.playerNum)
            if self.dataList[tmp + 1] then
                matchIdx = self.dataList[tmp + 1].dateIdx
            end
            local titleLb = GetTTFLabel(getlocal("platWar_listTitle", {matchIdx}), G_getLS(24, 20))
            titleLb:setAnchorPoint(ccp(0, 0.5))
            titleLb:setPosition(10, titleBgSp:getContentSize().height / 2)
            titleBgSp:addChild(titleLb)
        else
            local matchIdx = math.floor(idx / self.playerNum)
            local playerRank = math.floor(idx % self.playerNum)
            local cellData = nil
            if self.dataList[matchIdx + 1] and self.dataList[matchIdx + 1][tostring(playerRank)] then
                cellData = self.dataList[matchIdx + 1][tostring(playerRank)]
            end
            if cellData then
                if playerRank < 4 then
                    local titleBgSp = CCSprite:createWithSpriteFrameName("acZlhk_rank" .. playerRank .. ".png")
                    titleBgSp:setAnchorPoint(ccp(0, 0.5))
                    titleBgSp:setPosition(0, self.cellHeight / 2)
                    cell:addChild(titleBgSp)
                end
                
                local textPosXTb = {50, 170, 315, 410, 510}
                local textWidthTb = {50, 150, 150, 100, 100}
                local headerTextTb = {playerRank, cellData.nickname, platWarVoApi:getPlatNameStr(cellData.plat), platWarVoApi:getServerName(cellData.zid), FormatNumber(cellData.fc)}
                for k, v in pairs(headerTextTb) do
                    if k == 1 then
                        local rankSp
                        if tonumber(v) == 1 then
                            rankSp = CCSprite:createWithSpriteFrameName("top1.png")
                        elseif tonumber(v) == 2 then
                            rankSp = CCSprite:createWithSpriteFrameName("top2.png")
                        elseif tonumber(v) == 3 then
                            rankSp = CCSprite:createWithSpriteFrameName("top3.png")
                        end
                        if rankSp then
                            rankSp:setPosition(textPosXTb[k], self.cellHeight / 2)
                            cell:addChild(rankSp)
                        else
                            local rankLabel = GetTTFLabel(v, G_getLS(22, 18))
                            rankLabel:setPosition(textPosXTb[k], self.cellHeight / 2)
                            cell:addChild(rankLabel)
                        end
                    else
                        local textLb = GetTTFLabelWrap(v, G_getLS(20, 16), CCSizeMake(textWidthTb[k], 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
                        textLb:setAnchorPoint(ccp(0.5, 1))
                        textLb:setPosition(textPosXTb[k] + 15, self.cellHeight/2)
                        textLb:setColor(G_subTitleColor)
                        cell:addChild(textLb)
                    end
                end
            end

            local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png", CCRect(9, 0, 2, 2), function()end)
            lineSp:setAnchorPoint(ccp(0.5, 0.5))
            lineSp:setContentSize(CCSizeMake(self.cellWidth - 10, lineSp:getContentSize().height))
            lineSp:setPosition(self.cellWidth / 2, 0)
            cell:addChild(lineSp)
        end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    elseif fn == "ccScrollEnable" then
    end
end

function platWarMemoryPlayerDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    spriteController:removePlist("public/acZlhk/acZlhkImages.plist")
    spriteController:removeTexture("public/acZlhk/acZlhkImages.pvr.ccz")
end
