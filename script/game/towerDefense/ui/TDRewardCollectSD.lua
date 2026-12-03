-- 塔防 挂机收益展示面板
TDRewardCollectSD=newSmallDialog:new()

function TDRewardCollectSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.rewardRefreshInterval = 60 -- 奖励刷新间隔
    nc.refreshSt = nil -- 最新一次刷新奖励的时间

    G_ap("public/armyFormation/armyFormationImages")

	return nc
end

function TDRewardCollectSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.rewardTb = {}

    local topBg = G_addSp_noPlist(self.bgLayer, "public/armyFormation/armyFormation_bkg4.jpg", ccp(self.bgSize.width*0.5, self.bgSize.height - 50), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.topBg = topBg
    -- 当前收益配置信息
    local curLv = TDSelectChapterVoApi:getTotalPassLevel() -- 当前通关总数量
    self.incomeInfo = TDSelectChapterVoApi:getHookIncomeInfo(curLv)
    local descLb = G_addWrapLb(topBg, ccp(20, G_getH(topBg) - 15), getlocal("towerDefence_lbHook_passStageTotal", {curLv}), G_getLS(20,18), G_getW(topBg) - 40, {anchorCcp=ccp(0, 1), childNum=2, lbType="center"})

    local beginY = descLb:getPositionY() - G_getH(descLb) - 30
    self:addIncomeCfg()

    -- tvBg
    local tvBgY = self.bgSize.height - 230
    local tvBgH = tvBgY - 90
    self.tvBg = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, tvBgY), "newUI_bkg3.png", CCRect(14, 14, 1, 1), CCSizeMake(self.bgSize.width-10, tvBgH), {anchorCcp=ccp(0.5, 1), childNum=1})
    local titleBg = G_addSp(self.tvBg, ccp(G_getW(self.tvBg)*0.5, G_getH(self.tvBg)), "newUI_bkg4.png", {anchorCcp=ccp(0.5,1)})
    local titleStr = getlocal("towerDefence_lbHook_lbCurReward") 
    local titleLb = G_addLb(titleBg, getCenterPoint(titleBg), titleStr, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

    self.callFun = self.dataTb.callback
    -- 领奖按钮
    local btnY = 50
    local function confirmFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:collectReward()
    end
    local confirmBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2, btnY), getlocal("newGiftsReward"), "newUI_btn2.png", "newUI_btn2.png", confirmFunc, {anchorCcp=ccp(0.5, 0.5)})
    self:initRewardShowContent() -- 奖励tv
    base:addNeedRefresh(self)

    self:refreshReward()
end

function TDRewardCollectSD:collectReward()
    -- 采集时间不够
    local totalCollectTime = TDSelectChapterVoApi:getTotalCollectTime() -- 当前总收集时间
    local hookWaitTime = TDSelectChapterVoApi:getConfig("hookWaitTime") -- 单次收集等待时间
    if totalCollectTime < hookWaitTime then
        local tipStr = getlocal("towerDefence_lbHook_tipsTimeNoEnough", {GetTimeForItemStrState(hookWaitTime)})
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28)
        do return end
    end

    local function reqCallBack()
        if self.callFun then
            self.callFun()
        end
        self:close()
    end
    TDSelectChapterVoApi:getHookReward(nil, reqCallBack)
end

-- 刷新奖励数据
function TDRewardCollectSD:refreshReward()
    -- 获取当前奖励数据
    local function reqCallFunc(sData)
        self.rewardTb = {}
        if sData and sData.data and sData.data.rewards then
            self.rewardTb = FormatItem(sData.data.rewards)
        end

        if sData and sData.data and sData.data.pool then
            local poolData = {}
            poolData["tdHook"]=sData.data.pool
            local showData = FormatItem(poolData)
            for k, v in pairs(showData) do
                table.insert(self.rewardTb, v)
            end
        end
        self:refreshUI()
    end

    if self.refreshSt == nil then
        TDSelectChapterVoApi:getHookReward(1, reqCallFunc)
        self.refreshSt = base.serverTime
    else
        if base.serverTime - self.refreshSt >= self.rewardRefreshInterval then
            TDSelectChapterVoApi:getHookReward(1, reqCallFunc)
            self.refreshSt = base.serverTime
        end
    end

end

-- 奖励tv
function TDRewardCollectSD:initRewardShowContent()
    self.noRewardLb = G_addLb(self.tvBg, getCenterPoint(self.tvBg), getlocal("towerDefence_lbHook_noReward"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    self.noRewardLb:setVisible(SizeOfTable(self.rewardTb)<=0)

    local function tvCallBack(...)
        return self:eventHandler_reward(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.rewardTV =LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(self.tvBg), G_getH(self.tvBg)-30),nil)
    self.rewardTV:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.rewardTV:setPosition(ccp(0, 0))
    self.tvBg:addChild(self.rewardTV,2)
    self.rewardTV:setMaxDisToBottomOrTop(80)
end

function TDRewardCollectSD:eventHandler_reward(handler,fn,idx,cel)
    local cellWidth = G_getW(self.tvBg)
    local cellHeight = 95
    local itemCount_oneRow = 5
    local rewardCount = SizeOfTable(self.rewardTb)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(rewardCount/itemCount_oneRow)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(cellWidth, cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconSize = 80
        local iconInterval = 15
        local iconY = cellHeight
        local beginX = (cellWidth - (iconInterval)*(itemCount_oneRow-1) - iconSize*itemCount_oneRow)/2
        for i = 1, itemCount_oneRow, 1 do
            local itemIndex = idx * itemCount_oneRow + i
            local rewardInfo = self.rewardTb[itemIndex]
            if rewardInfo then
                local icon, iconScale = G_getItemIcon(rewardInfo, iconSize, true, self.layerNum)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0, 1))
                icon:setPosition(ccp(beginX + (i-1) * (iconSize + iconInterval), iconY))
                cell:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(rewardInfo.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
                icon:addChild(numLabel, 1)
            end
        end
        
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end


-- 描述tv
function TDRewardCollectSD:addIncomeCfg()
    local tvHeight = 130
    local cellH = self:getDescH()

    local function tvCallBack(...)
        return self:eventHandler_desc(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.descTv =LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_getW(self.topBg),tvHeight),nil)
    self.descTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.descTv:setPosition(ccp(0, G_getH(self.topBg) - 170))
    self.topBg:addChild(self.descTv,2)
    self.descTv:setMaxDisToBottomOrTop(80)
end

function TDRewardCollectSD:eventHandler_desc(handler,fn,idx,cel)
    local cellWidth = G_getW(self.topBg)
    local cellHeight = 35
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.incomeInfo)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(cellWidth, cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local dataIndex = idx + 1
        local incomeInfo = self.incomeInfo[dataIndex]
        
        local iconX = G_getLS(105, 70)
        local iconSize = 30
        local lbX = G_getLS(320, 360)
        local beginY = cellHeight/2

        -- {speedValue=speedValue, itemData=itemData, isPool=isPool, timeUnit=timeUnit}
        local rewardNameStr = ""
        local timeUnit = incomeInfo.timeUnit or 1
        local speedValue = incomeInfo.speedValue * timeUnit
        if incomeInfo.isPool == true or true then
        --     rewardNameStr = getlocal("towerDefence_lbHook_boxName_"..incomeInfo.itemData)
        --     -- 图标
        --     local itemIcon = CCSprite:createWithSpriteFrameName("IconTime.png")
        --     G_getItemIcon(incomeInfo.itemData, iconSize, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        --     itemIcon:setAnchorPoint(ccp(0, 0.5))
        --     itemIcon:setPosition(ccp(iconX, beginY))
        --     cell:addChild(itemIcon, 1)
        -- else
            rewardNameStr = incomeInfo.itemData.name
            -- 图标
            local itemIcon = G_getItemIcon(incomeInfo.itemData, iconSize, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(iconX, beginY))
            cell:addChild(itemIcon, 1)

        end
        -- 名字
        local nameLb = G_addWrapLb(cell, ccp(iconX + iconSize + 5, beginY), rewardNameStr, G_getLS(20,18), G_getLS(180, 260), {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left", fColor=ccc3(195, 165, 120)})

        -- 速度
        local speedStr = speedValue..getlocal("schedule_hours")
        if timeUnit > 1 then
            speedStr = speedValue..getlocal("towerDefence_lbHook_timeUnit", {timeUnit})
        end
        local speedLb = G_addLb(cell, ccp(lbX, beginY), speedStr, G_getLS(20, 18), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorGreenNew})

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function TDRewardCollectSD:getDescH()
    return #self.incomeInfo * 35
end

function TDRewardCollectSD:refreshUI()
    if self.noRewardLb and tolua.cast(self.noRewardLb, "CCLabelTTF") then
        self.noRewardLb:setVisible(SizeOfTable(self.rewardTb)<=0)
    end

    if self.rewardTV then
        self.rewardTV:reloadData()
    end

    if self.descTv then
        self.descTv:reloadData()
    end
end

function TDRewardCollectSD:tick()
    -- 定时刷新以及刷新当前收集时间
    self:refreshReward()
end

function TDRewardCollectSD:dispose()
    G_rp("public/armyFormation/armyFormationImages")
    G_rj("public/armyFormation/armyFormation_bkg4.jpg")
    base:removeFromNeedRefresh(self)
    self.rewardRefreshInterval = nil
    self.refreshSt = nil
    self.noRewardLb = nil
    self.topBg = nil
    self.rewardTV = nil
    self.descTv = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

end