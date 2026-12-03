-- 抽奖记录
acGdxyLogSD=newSmallDialog:new()

function acGdxyLogSD:new(log)
	local nc = {
    }
    setmetatable(nc, self)

    nc.log = log

	self.__index=self
	return nc
end

function acGdxyLogSD:initContent()
    local tvY = 60
    local tvH = self.dialogHeight - 50 - tvY

    self.tvNum = #self.log
    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv)

    if self.tvNum <= 0 then
        G_addLb(self.bgLayer, ccp(self.dialogWidth/2, tvY + tvH/2), getlocal("serverWarLocal_noData"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})
    end

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 30), getlocal("allianceWar2_limitNumLog", {20}), G_getLS(20,18), self.dialogWidth - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = ccc3(244, 135, 57)})

    -- 防止点穿
    G_addScale9Sp(self.bgLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(240, 60, 1, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp = ccp(0, 0),layerNum=self.layerNum,touchNum=6,opacity=0})
    G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp = ccp(0, 1),layerNum=self.layerNum,touchNum=6,opacity=0})
end


function acGdxyLogSD:eventHandler(handler, fn, idx, cel)
    local cellHeight = 140
    local cellW = self.dialogWidth
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(cellW, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local data = self.log[idx + 1]
        local fontSize = G_getLS(20, 18)

        -- 背景
        local logBg = G_addScale9Sp(cell, ccp(cellW/2, cellHeight/2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(cellW-20, cellHeight-5), {anchorCcp=ccp(0.5,0.5), childNum=0})
        -- 标题
        local titleBg = G_addSp(logBg, ccp(2, G_getH(logBg)), data[1] > 1 and "newUI_titleBkg4.png" or "newUI_titleBkg5.png", {anchorCcp=ccp(0,1), childNum=0})

        -- 抽奖次数
        local lb1 = G_addLb(titleBg, ccp(10, G_getH(titleBg)/2), getlocal("ac_gdxy_lb_draw", {data[1]}), fontSize, {anchorCcp=ccp(0, 0.5),childNum=1})
        -- 时间
        local lb2 = G_addLb(titleBg, ccp(510, G_getH(titleBg)/2), G_getDataTimeStr(data[3]), fontSize, {anchorCcp=ccp(1, 0.5),childNum=1})
        -- 奖励
        local iconSize = 80
        local rewardIconY = 10 + iconSize/2
        local iconBeginX = 15

            local rewards = data[2]
            local rewardCount = SizeOfTable(rewards)
            
            local rewardTv
            local function initRewards(parent, rewardPanelH)
                if rewards then
                    local spaceW = 10
                    for k, v in pairs(rewards) do
                        local item = FormatItem(v)[1]
                        if item then
                            -- 检查tableview是否滑动
                            local function clickIcon()
                                if rewardTv and rewardTv:getScrollEnable() == true and rewardTv:getIsScrolled() == false then
                                    armyUniformVoApi:showUniformInfoSD(self.layerNum + 1, self, item, {showType = 0})
                                end
                            end
                            local icon = G_addItem(parent, self.layerNum, ccp(iconBeginX + iconSize/2 + (k - 1) * (iconSize + spaceW), rewardIconY), iconSize, item, {anchorCcp=ccp(0.5,0.5),touchNum=3,childNum=2,isShowNum=true})
                        end
                    end
                end
            end
            if rewardCount > 5 then
                local function eventHandler(handler, fn, index, cel)
                    if fn == "numberOfCellsInTableView" then
                        return 1
                    elseif fn == "tableCellSizeForIndex" then
                        local tmpSize
                        tmpSize = CCSizeMake(rewardCount * 90 + 15, cellHeight - 35)
                        return tmpSize
                    elseif fn == "tableCellAtIndex" then
                        local cell = CCTableViewCell:new()
                        cell:autorelease()
                        initRewards(cell, cellHeight - 35)
                        return cell
                    elseif fn == "ccTouchBegan" then
                        return true
                    elseif fn == "ccTouchMoved" then
                    elseif fn == "ccTouchEnded" then
                    end
                end
                local function callback(...)
                    return eventHandler(...)
                end
                local hd = LuaEventHandler:createHandler(callback)
                rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(logBg:getContentSize().width, cellHeight - 35), nil)
                rewardTv:setPosition(ccp(0, 0))
                rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
                logBg:addChild(rewardTv, 2)
                rewardTv:setMaxDisToBottomOrTop(50)
            else
                initRewards(logBg, cellHeight - 35)
            end
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function acGdxyLogSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end
