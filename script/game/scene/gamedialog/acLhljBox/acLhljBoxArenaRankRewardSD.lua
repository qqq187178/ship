-- 联合利剑 竞技场排行榜奖励展示弹板
acLhljBoxArenaRankRewardSD=newSmallDialog:new()

function acLhljBoxArenaRankRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acLhljBoxArenaRankRewardSD:disposeOther()
    G_rj("public/acLhlj/PVP/ac_lhlj_pvpRewardBg.png")
    base:removeFromNeedRefresh(self)
end

function acLhljBoxArenaRankRewardSD:initOtherParams(params)
    if params.rankType then
        self.rankType = params.rankType
    end
    if params.callBack then
        self.callBack = params.callBack
    end
end

function acLhljBoxArenaRankRewardSD:initContent()
    
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    -- 底图
    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/PVP/ac_lhlj_pvpRewardBg.png", ccp(G_SW /2,G_SH/2), {anchorCcp=ccp(0.5,0.5)})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg

    -- 标题、关闭按钮
    local titleBg = G_addSp(bg,ccp(bgW/2+2,G_getH(bg) + 22),"ac_lhlj_detail_tbg2.png",{anchorCcp=ccp(0.5,1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("activity_dlbz_ver4_see"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})
   
    -- 奖励展示部分
    self.cfg = acLhljBoxVoApi:getCfg()

    local isRewardTime, rewardBeginTime, acEt = acLhljBoxVoApi:checkIsRewardTime()
    
    local timeStr = ""

    if self.rankType == 1 then
        local rankrewardEt = crazytankVoApi:getArenaDailyrewardAvailableTime()
        timeStr = G_getCountdownTimeStr(rankrewardEt - base.serverTime)
    else
        if rewardBeginTime and rewardBeginTime > base.serverTime then
            timeStr = G_getCountdownTimeStr(rewardBeginTime - base.serverTime)
        elseif acEt and acEt > 0 then
            timeStr = G_getCountdownTimeStr(acEt - base.serverTime)
        end    
    end

    local lbY = bgH-52
    local rankrewardCountdownLb = G_addLb(self.panelBg, ccp(bgW/2, lbY), timeStr, 22, {childNum=2, anchorCcp = Anchor.MiddleCenter,fColor=ccc3(37, 57, 64)})
    self.rankrewardCountdownLb = rankrewardCountdownLb

    local countdownSp = G_addSp(self.panelBg, ccp(G_getPx(rankrewardCountdownLb), G_getPy(rankrewardCountdownLb)), "ac_lhljPVP_timeBg.png", {childNum=1, anchorCcp = Anchor.MiddleCenter})
    
    -- 奖励标题
    local tvTitleBg = G_addSp(self.panelBg, ccp(self.bgW/2, lbY-43), "ac_lhljPVP_rTitleBg.png", {anchorCcp = Anchor.MiddleCenter})
    local rankTitleLb = G_addWrapLb(tvTitleBg, ccp(23, G_getH(tvTitleBg)/2) , getlocal("rank"), G_getLS(20, 18), 70, { fColor = ccc3(37, 57, 64), anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})
    local rewardTitleLb = G_addWrapLb(tvTitleBg, ccp(140, G_getH(tvTitleBg)/2), getlocal("award"), G_getLS(20, 18), 450, {fColor = ccc3(37, 57, 64), anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    local rankRewardCfg = {}
    if self.rankType == 1 then
        rankRewardCfg = self.cfg.dfsp1
    else
        rankRewardCfg = self.cfg.dfsp2
    end

    local cellNum = #rankRewardCfg
    local tvY = 25
    local tvHeight =  tvTitleBg:getPositionY() - 20 - tvY
    local tvWidth, cellHeight = self.bgW-50, 90
    self.rewardListTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), cellNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local rcfg = rankRewardCfg[idx + 1]

        local itemBg = G_addSp(cell, ccp(tvWidth * 0.5, cellHeight), "ac_lhljPVP_rCell.png", {anchorCcp = Anchor.UpperCenter})

        -- 排名
        local rangestr = ""
        if not rcfg.rank[2] then
            rangestr = rcfg.rank[1]
        elseif ((idx + 1) ==  cellNum) then
            rangestr = (rcfg.rank[1] - 1).."+"
        else
            rangestr = string.format("%d-%d", rcfg.rank[1], rcfg.rank[2])
        end

        local rankRangeLb = G_addLb(itemBg, ccp(23, G_getH(itemBg) * 0.5), rangestr, 20, {anchorCcp = Anchor.MiddleLeft, fColor=ccc3(37,57,64)})

        -- 奖励
        local rewards = FormatItem(rcfg.re, nil, true)
        local rewardCount = #rewards
        local rewardTv

        local function initRewards(parent, beginX)
            if rewards then
                local iconSize = 60
                local spaceW = 8
                for k, item in pairs(rewards) do
                    local px, py = beginX + (k - 1) * (iconSize + spaceW) + iconSize/2, G_getH(itemBg) * 0.5
                    G_addItem(parent,self.layerNum,ccp(px, py),iconSize,item,{anchorCcp=ccp(0.5,0.5), touchNum=3,childNum=3, islhlj=true})
                end
            end
        end
        if rewardCount >= 5 then
            local function eventHandler(handler, fn, index, cel)
                if fn == "numberOfCellsInTableView" then
                    return 1
                elseif fn == "tableCellSizeForIndex" then
                    local tmpSize
                    tmpSize = CCSizeMake(490, G_getH(itemBg))
                    return tmpSize
                elseif fn == "tableCellAtIndex" then
                    local cell = CCTableViewCell:new()
                    cell:autorelease()
                    initRewards(cell, 0)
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
            rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_getW(itemBg), G_getH(itemBg)), nil)
            rewardTv:setPosition(ccp(90, 0))
            rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
            itemBg:addChild(rewardTv, 2)
            rewardTv:setMaxDisToBottomOrTop(50)
        else
            initRewards(itemBg, 90)
        end

    end)
    self.rewardListTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.rewardListTv:setPosition(ccp((self.bgW - tvWidth) * 0.5, tvY))
    self.rewardListTv:setMaxDisToBottomOrTop(80)
    self.panelBg:addChild(self.rewardListTv, 2)

end

function acLhljBoxArenaRankRewardSD:tick()
    if self.rankType == 1 then
        local rankrewardEt = crazytankVoApi:getArenaDailyrewardAvailableTime()
        self.rankrewardCountdownLb:setString(G_getCountdownTimeStr(rankrewardEt - base.serverTime))
        do return end
    end
    local isRewardTime, rewardBeginTime, acEt = acLhljBoxVoApi:checkIsRewardTime()

    if rewardBeginTime and rewardBeginTime > base.serverTime then
        self.rankrewardCountdownLb:setString(G_getCountdownTimeStr(rewardBeginTime - base.serverTime))
    elseif acEt and acEt > 0 then
        self.rankrewardCountdownLb:setString(G_getCountdownTimeStr(acEt - base.serverTime))
    end
end