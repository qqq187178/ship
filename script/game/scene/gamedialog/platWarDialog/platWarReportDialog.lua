platWarReportDialog = commonDialog:new()

function platWarReportDialog:new(dType)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self

    self.normalHeight = 158
    self.writeBtn = nil
    self.deleteBtn = nil
    self.unreadLabel = nil
    self.totalLabel = nil
    self.tvHeight = nil
    self.canClick = false
    self.mailClick = 0
    self.noEmailLabel = nil

    self.bgLayer = nil
    self.layerNum = nil
    self.dType = dType
    self.reportNum = 0

    return nc
end

function platWarReportDialog:updateReportNum()
    local num = platWarVoApi:getMyReportNum(self.dType) or 0
    if self.reportNum ~= num then
        self.reportNum = num
    end
end
function platWarReportDialog:getReportList()
    local list = platWarVoApi:getMyReportList(self.dType)
    if list == nil then
        return {}
    else
        return list
    end
end

--设置对话框里的tableView
function platWarReportDialog:initTableView()
    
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

    if self.dType == 1 then
        local function callback(isSuccess)
            self:updateReportNum()
            self:initTv()
            if self.reportNum == 0 and self.noEmailLabel then
                self.noEmailLabel:setVisible(true)
            end
        end
        platWarVoApi:formatMyReportList(callback)
    else
        self:updateReportNum()
        self:initTv()
        if self.reportNum == 0 and self.noEmailLabel then
            self.noEmailLabel:setVisible(true)
        end
    end
end

function platWarReportDialog:initTv()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvWidth, self.tvHeight), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(0, 10)
    self.tvBg:addChild(self.tv, 2)
    self.tv:setMaxDisToBottomOrTop(50)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function platWarReportDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.reportNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth, self.normalHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local list = self:getReportList()

        local reportVo = list[idx + 1] or {}
        local battleVo = reportVo.battleData or {}
        local selfID = playerVoApi:getUid() .. "-"..base.curZoneID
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
        local platNameStr = ""
        local serverName = ""
        local enemyName = ""
        if selfID == id1 then
            if player2 then
                enemyName = player2.name or ""
                serverName = player2.serverName or ""
                platNameStr = player2.platName or ""
            end
        else
            if player1 then
                enemyName = player1.name or ""
                serverName = player1.serverName or ""
                platNameStr = player1.platName or ""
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
        
        local titleStr = ""
        if self.dType == 1 then
            titleStr = getlocal("world_war_point_report", {roundIndex})
        else
            titleStr = platWarVoApi:getRoundTitleStr(roundID, battleID)
        end
        local titleLabel = GetTTFLabelWrap(titleStr, G_getLS(G_t5, 16), CCSizeMake(bgWidth - 50, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        titleLabel:setAnchorPoint(ccp(0, 0.5))
        titleLabel:setPosition(15, bgHeight - 20)
        titleLabel:setColor(G_orangeBtnColor)
        backSprie:addChild(titleLabel)
        
        local reportPointLb
        if self.dType == 1 then
            local reportPointStr = getlocal("world_war_rank_point")..rankPoint
            local color = G_notOwnedColor
            if rankPoint >= 0 then
                reportPointStr = getlocal("world_war_rank_point") .. "+"..rankPoint
                color = G_ownedColor
                if rankPoint == 0 then
                    color = G_ColorWhite
                end
            end
            reportPointLb = GetTTFLabel(reportPointStr, G_getLS(G_t5, 16))
            reportPointLb:setAnchorPoint(ccp(0, 0.5))
            backSprie:addChild(reportPointLb, 2)
            reportPointLb:setPosition(100, bgHeight / 2 + 15)
            reportPointLb:setColor(color)
        end
        
        -- local shopPointStr = platWarVoApi:getShopProp()["name"] .. "+"..point
        -- local shopPointLb = GetTTFLabel(shopPointStr, G_getLS(G_t5, 16))
        -- shopPointLb:setAnchorPoint(ccp(0, 0.5))
        -- backSprie:addChild(shopPointLb)
        
        -- if reportPointLb then
        --     shopPointLb:setPosition(100 + reportPointLb:getContentSize().width + 20, bgHeight / 2 + 15)
        -- else
        --     shopPointLb:setPosition(100, bgHeight / 2 + 15)
        -- end
        -- if point > 0 then
        --     shopPointLb:setColor(G_ownedColor)
        -- end
        
        local descStr = ""
        local dStr1 = getlocal("world_war_report_desc1", {platNameStr.." "..serverName, enemyName})
        if isEmpty == true then
            dStr1 = getlocal("world_war_battle_empty")
        end
        descStr = getlocal("world_war_report_desc", {dStr1})
        local descLabel = GetTTFLabelWrap(descStr, G_getLS(G_t5, 16), CCSizeMake(bgWidth - 205, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        descLabel:setAnchorPoint(ccp(0, 0.5))
        if reportPointLb then
            descLabel:setPosition(100, bgHeight/2 - 35)
        else
            descLabel:setPosition(100, bgHeight/2 - 15)
        end
        backSprie:addChild(descLabel)

        local resultSp
        if isVictory == 1 then
            resultSp = CCSprite:createWithSpriteFrameName("platWar_result1.png")
        else
            resultSp = CCSprite:createWithSpriteFrameName("platWar_result2.png")
        end
        resultSp:setPosition(bgWidth - resultSp:getContentSize().width / 2 - 25, (bgHeight - 40) / 2)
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
function platWarReportDialog:cellClick(idx)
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
            local reportVoTab = self:getReportList()
            local reportVo = reportVoTab[idx + 1]
            if reportVo == nil then
                do return end
            end
            self:showDetailDialog(reportVo)
        end
    end
end

function platWarReportDialog:showDetailDialog(report)
    if report and report.battleData then
        local isPointMatch
        if self.dType == 1 then
            isPointMatch = true
        else
            isPointMatch = false
        end
        platWarVoApi:showBattleDialog(report.battleData, isPointMatch, self.layerNum + 1, report)
    end
end

function platWarReportDialog:tick()
    if self.mailClick > 0 then
        self.mailClick = 0
    end
end

function platWarReportDialog:refresh()
    if self ~= nil then
        self:updateReportNum()
        if self.noEmailLabel then
            if self.reportNum == 0 then
                self.noEmailLabel:setVisible(true)
            else
                self.noEmailLabel:setVisible(false)
            end
        end
        if self.tv ~= nil then
            self.tv:reloadData()
        end
    end
end

function platWarReportDialog:dispose()
    self.mailClick = nil
    self.canClick = nil
    self.normalHeight = nil
    self.writeBtn = nil
    self.deleteBtn = nil
    self.unreadLabel = nil
    self.totalLabel = nil
    self.tvHeight = nil
    self.noEmailLabel = nil

    self.bgLayer = nil
    self.layerNum = nil
    self.dType = nil
    self.reportNum = 0
end
