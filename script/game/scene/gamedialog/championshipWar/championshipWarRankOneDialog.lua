championshipWarRankOneDialog = {}

function championshipWarRankOneDialog:new(listData, layerNum)
    local nc = {
        listData = listData,
        layerNum = layerNum,
        cellHeight = 70
    }
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function championshipWarRankOneDialog:init()
    self.bgLayer = CCLayer:create()
    self:initUI()
    return self.bgLayer
end

function championshipWarRankOneDialog:initUI()
    local warCfg = championshipWarVoApi:getWarCfg()
    self.allianceJoinNum = warCfg.allianceJoinNum
    self.totalFight = 0
    self.cellNum = self.listData and SizeOfTable(self.listData) or 0
    if self.listData then
        local playedMembers = {} --出战的成员
        local applyMembers = {} --剔除出战的已经报名的成员
        for k, v in pairs(self.listData) do
            if k <= self.allianceJoinNum then
                if v and v[3] then
                    self.totalFight = self.totalFight + v[3]
                end
                table.insert(playedMembers, v)
            else
                table.insert(applyMembers, v)
            end
        end
        local function sort(a, b)
            if a and b and a[3] and b[3] and tonumber(a[3]) < tonumber(b[3]) then
                return true
            end
            return false
        end
        table.sort(playedMembers, sort) --出战名单按照战力从低到高排序，为出战的按照从高到底排序
        self.listData = {}
        for k, v in pairs(playedMembers) do
            table.insert(self.listData, v)
        end
        for k, v in pairs(applyMembers) do
            table.insert(self.listData, v)
        end
    end

    local str = getlocal("championshipWar_membersList_desc", {FormatNumber(self.totalFight), self.cellNum})
    local lbW = G_VisibleSizeWidth - 60
    local descLb, lbHeight = G_getRichTextLabel(str, nil, 22, lbW, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
    descLb:setAnchorPoint(ccp(0, 1))
    descLb:setPosition(20,G_VisibleSizeHeight - 180)
    self.bgLayer:addChild(descLb)

    local tipsLb,tipLbHeight = G_getRichTextLabel(getlocal("championshipWar_membersList_tips"), nil, G_t15, G_VisibleSizeWidth - 40, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop,nil,true)
    tipsLb:setAnchorPoint(ccp(0, 1))
    tipsLb:setPosition(20, 30+tipLbHeight)
    self.bgLayer:addChild(tipsLb)
    
    local tvBgY = tipsLb:getPositionY() + 20
    local tvBgH = descLb:getPositionY() - lbHeight - 20 - tvBgY
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10), function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, tvBgH))
    tvBg:setAnchorPoint(ccp(0.5, 0))
    tvBg:setPosition(G_VisibleSizeWidth / 2,tvBgY)
    self.bgLayer:addChild(tvBg)
    local lb1 = GetTTFLabel(getlocal("championshipWar_signUpRank"), G_t4)
    local lb2 = GetTTFLabel(getlocal("RankScene_name"), G_t4)
    local lb3 = GetTTFLabel(getlocal("city_info_power"), G_t4)
    lb1:setPosition(tvBg:getContentSize().width * 0.2, tvBg:getContentSize().height - 30)
    lb2:setPosition(tvBg:getContentSize().width * 0.5, tvBg:getContentSize().height - 30)
    lb3:setPosition(tvBg:getContentSize().width * 0.8, tvBg:getContentSize().height - 30)
    tvBg:addChild(lb1)
    tvBg:addChild(lb2)
    tvBg:addChild(lb3)
    local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
    lineSp:setContentSize(CCSizeMake(tvBg:getContentSize().width,lineSp:getContentSize().height))
    lineSp:setAnchorPoint(ccp(0,0))
    lineSp:setPosition(ccp(0,tvBg:getContentSize().height - 60))
    tvBg:addChild(lineSp)

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(tvBg:getContentSize().width, lineSp:getPositionY() - 3), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setMaxDisToBottomOrTop(100)
    self.tv:setPosition(0, 3)
    tvBg:addChild(self.tv)
    
    if self.cellNum == 0 then
        local noDataLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"), G_t5, CCSizeMake(tvBg:getContentSize().width - 10, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        noDataLb:setPosition(tvBg:getContentSize().width / 2, tvBg:getContentSize().height / 2)
        -- noDataLb:setColor(G_ColorYellowPro)
        tvBg:addChild(noDataLb)
    end
end

function championshipWarRankOneDialog:eventHandler(handler, fn, index, cel)
    if fn == "numberOfCellsInTableView" then
        return self.cellNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 40, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local cellW, cellH = G_VisibleSizeWidth - 40, self.cellHeight
        
        local data = self.listData[index + 1]
        local name = data[2] or ""
        local fight = data[3] or 0
        local rankStr = ""
        if (index + 1) <= self.allianceJoinNum then
            rankStr = tostring(index + 1)
        else
            rankStr = "~"..tostring(index + 1 - self.allianceJoinNum)
        end
        local rankLb = GetTTFLabel(rankStr, 24)
        local nameLb = GetTTFLabel(name, 24)
        local fightLb = GetTTFLabel(tostring(FormatNumber(fight)), 24)
        local troopsInfo = {}
        if data[4] then --部队信息
            local tank, hero, superEquip, plane, sequipSkill = data[4][1], data[4][2], data[4][3], data[4][4], data[4][5]
            if plane then
                plane = tonumber(plane) or tonumber(RemoveFirstChar(plane))
            end
            local at=data[4][6]
            local airShipId=data[4][7]
            troopsInfo = {tank = tank, hero = hero, equip = superEquip, plane = plane, sequipSkill=sequipSkill, at=at, airShipId=airShipId}
        end
        local function checkTroop()
            if self and self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                --查看军团成员部队情况
                championshipWarVoApi:showMemberTroopDialog(name, troopsInfo, self.layerNum + 1)
            end
        end
        
        local bgSp
        if index == 0 then
            bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("rank1ItemBg.png", CCRect(20, 20, 10, 10), checkTroop)
        elseif index == 1 then
            bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("rank2ItemBg.png", CCRect(20, 20, 10, 10), checkTroop)
        elseif index == 2 then
            bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("rank3ItemBg.png", CCRect(20, 20, 10, 10), checkTroop)
        else
            bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png", CCRect(40, 40, 10, 10), checkTroop)
        end
        bgSp:setContentSize(CCSizeMake(cellW - 10, cellH - 5))
        bgSp:setAnchorPoint(ccp(0.5, 1))
        bgSp:setPosition(cellW / 2, cellH)
        bgSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        bgSp:setOpacity(0)
        cell:addChild(bgSp)
        
        rankLb:setPosition(bgSp:getContentSize().width * 0.2, bgSp:getContentSize().height / 2)
        nameLb:setPosition(bgSp:getContentSize().width * 0.5, bgSp:getContentSize().height / 2)
        fightLb:setPosition(bgSp:getContentSize().width * 0.8, bgSp:getContentSize().height / 2)
        bgSp:addChild(rankLb)
        bgSp:addChild(nameLb)
        bgSp:addChild(fightLb)
        
        if (index + 1) > self.allianceJoinNum then
            rankLb:setColor(G_ColorGray)
            nameLb:setColor(G_ColorGray)
            fightLb:setColor(G_ColorGray)
        end
        
        local eyeSp = CCSprite:createWithSpriteFrameName("datebaseShow2.png")
        eyeSp:setPosition(bgSp:getContentSize().width - eyeSp:getContentSize().width / 2 - 10, bgSp:getContentSize().height / 2)
        bgSp:addChild(eyeSp)

        local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png",CCRect(9,0,2,2),function()end)
        lineSp:setContentSize(CCSizeMake(bgSp:getContentSize().width,lineSp:getContentSize().height))
        lineSp:setAnchorPoint(ccp(0,0))
        lineSp:setPosition(ccp(0,0))
        bgSp:addChild(lineSp)
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function championshipWarRankOneDialog:dispose()
    self = nil
end
