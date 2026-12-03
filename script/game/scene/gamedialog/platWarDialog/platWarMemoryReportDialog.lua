platWarMemoryReportDialog = commonDialog:new()

function platWarMemoryReportDialog:new(userRank)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    self.normalHeight = 158
    self.tvHeight = nil
    self.mailClick = 0
    self.noEmailLabel = nil

    self.bgLayer = nil
    self.layerNum = nil
    self.reportNum = 0
    self.reportList = nil

    self.userRank = tostring(userRank)

    return nc
end

function platWarMemoryReportDialog:updateReportNum()
    self.reportList = platWarVoApi:getMemoryPlayerBattleLog(self.userRank)
    if self.reportList then
        self.reportNum = SizeOfTable(self.reportList)
    end
end

--设置对话框里的tableView
function platWarMemoryReportDialog:initTableView()
    
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 30, G_VisibleSize.height - 100 - 20))
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 100)
    
    self.tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(5, 5, 2, 2), function()end)
    self.tvBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width, self.panelLineBg:getContentSize().height))
    self.tvBg:setAnchorPoint(ccp(0.5, 1))
    self.tvBg:setPosition(self.panelLineBg:getPosition())
    self.tvBg:setOpacity(0)
    self.bgLayer:addChild(self.tvBg)
    
    self.tvWidth = self.panelLineBg:getContentSize().width
    self.tvHeight = self.tvBg:getContentSize().height - 20

    self.noEmailLabel = GetTTFLabel(getlocal("alliance_war_no_record"), 30)
    self.noEmailLabel:setPosition(getCenterPoint(self.tvBg))
    self.noEmailLabel:setColor(G_ColorGray)
    self.tvBg:addChild(self.noEmailLabel, 2)
    self.noEmailLabel:setVisible(false)

    self:updateReportNum()
    self:initTv()
    if self.reportNum == 0 and self.noEmailLabel then
        self.noEmailLabel:setVisible(true)
    end
end

function platWarMemoryReportDialog:initTv()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvWidth, self.tvHeight), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(0, 10)
    self.tvBg:addChild(self.tv, 2)
    self.tv:setMaxDisToBottomOrTop(80)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function platWarMemoryReportDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.reportNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth, self.normalHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local list = self.reportList
        local reportVo = list[idx + 1] or {}
        local battleVo = reportVo or {}
        local selfID = battleVo.id1
        local isVictory = 0
        local id1 = battleVo.id1
        local id2 = battleVo.id2
        local player1 = battleVo.player1
        local player2 = battleVo.player2
        local roundID = battleVo.roundID
        local battleID = battleVo.battleID
        if battleVo.winnerID == selfID then
            isVictory = 1
        end
        local isEmpty = false
        if id1 == nil or id2 == nil or id1 == "" or id2 == "" then
            isEmpty = true
        end
        
        local isRead = reportVo.isRead
        local point = reportVo.point or 0
        local rankPoint = reportVo.rankPoint or 0
        local roundIndex = reportVo.roundIndex or 0
        local serverName = ""
        local enemyName = ""
        if selfID == id1 then
            if player2 then
                enemyName = player2.name or ""
                serverName = player2.serverName or ""
            end
        else
            if player1 then
                enemyName = player1.name or ""
                serverName = player1.serverName or ""
            end
        end
        
        local function cellClick(hd, fn, idx)
            return self:cellClick(idx)
        end

        local backSprie = LuaCCSprite:createWithSpriteFrameName("platWar_reportCell.png", cellClick)
        backSprie:setAnchorPoint(ccp(0.5, 0.5))
        backSprie:setTag(idx)
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        backSprie:setPosition(self.tvWidth / 2, self.normalHeight / 2)
        cell:addChild(backSprie, 1)
        
        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local emailIcon
        if isRead == 1 then
            emailIcon = CCSprite:createWithSpriteFrameName("platWar_readFlag1.png")
        else
            emailIcon = CCSprite:createWithSpriteFrameName("platWar_readFlag2.png")
        end
        emailIcon:setPosition(ccp(50, (bgHeight - 40) / 2))
        backSprie:addChild(emailIcon)
        
        local titleStr = platWarVoApi:getRoundTitleStr(roundID, battleID)
        
        local titleLabel = GetTTFLabelWrap(titleStr, G_getLS(G_t5, 16), CCSizeMake(bgWidth - 50, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        titleLabel:setAnchorPoint(ccp(0, 0.5))
        titleLabel:setPosition(15, bgHeight - 20)
        titleLabel:setColor(G_orangeBtnColor)
        backSprie:addChild(titleLabel)
        
        local descStr = ""
        local dStr1 = getlocal("world_war_report_desc1", {serverName, enemyName})
        if isEmpty == true then
            dStr1 = getlocal("world_war_battle_empty")
        end
        descStr = getlocal("world_war_report_desc", {dStr1})
        local descLabel = GetTTFLabelWrap(descStr, G_getLS(G_t5, 16), CCSizeMake(bgWidth - 205, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        descLabel:setAnchorPoint(ccp(0, 0.5))
        descLabel:setPosition(100, (bgHeight - 40) / 2)
        backSprie:addChild(descLabel)

        local resultSp
        if isVictory == 1 then
            resultSp = CCSprite:createWithSpriteFrameName("platWar_result1.png")
        else
            resultSp = CCSprite:createWithSpriteFrameName("platWar_result2.png")
        end
        resultSp:setPosition(bgWidth - resultSp:getContentSize().width / 2 - 25, descLabel:getPositionY())
        backSprie:addChild(resultSp, 2)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        
    end
end

--点击了cell或cell上某个按钮
function platWarMemoryReportDialog:cellClick(idx)
    if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        if battleScene.isBattleing == true then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        if self.mailClick == 0 then
            self.mailClick = 1
            if self.reportList == nil then
                do return end
            end
            local reportVo = G_clone(self.reportList[idx + 1])
            if reportVo == nil then
                do return end
            end
            self:showDetailDialog(reportVo)
        end
    end
end

function platWarMemoryReportDialog:showDetailDialog(report)
    if report then
        local tmp, matchId = platWarVoApi:getLastMemoryPlayerList()
        platWarVoApi:showBattleDialog(report, false, self.layerNum + 1, report, "b" .. matchId)
    end
end

function platWarMemoryReportDialog:tick()
    if self.mailClick > 0 then
        self.mailClick = 0
    end
end

function platWarMemoryReportDialog:dispose()
    self.mailClick = nil
    self.normalHeight = nil
    self.tvHeight = nil
    self.noEmailLabel = nil

    self.bgLayer = nil
    self.layerNum = nil
    self.reportNum = nil
    self.reportList = nil

end
