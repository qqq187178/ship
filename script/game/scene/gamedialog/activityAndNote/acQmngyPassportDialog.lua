
-- 活动 奇妙南瓜夜 通行证
acQmngyPassportDialog=commonDialog:new()

function acQmngyPassportDialog:new(cb)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.verString = acQmngyVoApi:getVersion(true)
    nc.rwdFlag = nil
    nc.closeCallBack = cb

    return nc
end

function acQmngyPassportDialog:dispose()

    eventDispatcher:removeEventListener("user.pay.push",self.pushListener)

    if self.timeBgType == "noPlist" and self.timeBgStr then
        G_rj(self.timeBgStr)
    end

    if self.rwdFlag == true and self.closeCallBack then
        self.closeCallBack()
    end

    self = nil
end

function acQmngyPassportDialog:resetTab()
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
    end
    self.panelLineBg:setVisible(false)
    
    if G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    end

    self:initInfo() -- 时间、1

    self:initGetBtn() -- 直购、领取按钮

    self:initContent() -- 任务数据

    self.pushListener= handler(self, self.payPushFunc)
    eventDispatcher:addEventListener("user.pay.push",self.pushListener) 
end

function acQmngyPassportDialog:initInfo()
    -- 活动时间
    local version = tonumber(self.verString)
    local timebg = nil
    self.timeBgType = "plist"
    self.timeBgStr = nil
    if version == 2 then
        self.timeBgType = "noPlist"
        self.timeBgStr = "public/acFhjtb/ac_fhjtb_bannerBkg_v6.png"
        timebg = G_addSp_noPlist(self.bgLayer, self.timeBgStr, ccp(G_SW/2, G_SH-85), {anchorCcp=ccp(0.5,1), childNum=0})
    elseif version == 3 then
        self.timeBgType = "noPlist"
        self.timeBgStr = "public/acFhjtb/ac_fhjtb_bannerBkg_v4.png"
        timebg = G_addSp_noPlist(self.bgLayer, self.timeBgStr, ccp(G_SW/2, G_SH-85), {anchorCcp=ccp(0.5,1), childNum=0})
    else
	    timebg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-85), "acQmngy_banner1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=0})
    end
    -- 防止点穿
    local topTouchBlock = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-160), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_getH(timebg)-80), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=6, layerNum=self.layerNum, opacity=0})
    
    -- 活动时间
    local fontSize = G_getLS(20, 18)
    local timeStr = getlocal("activity_timeLabel") .. " " .. acQmngyVoApi:getTimeStr()
    local timeLb1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH-120), timeStr, fontSize, G_SW-130, {anchorCcp=ccp(0.5, 0.5) , lbType="center", lbTypeV="center", childNum=10})

    local infoStrKeyTb = {}
    for i = 1, 3, 1 do
        infoStrKeyTb[i] = acQmngyVoApi:getVersionLocalKey("ac_qmngy_tab2_info"..i)
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-15, G_getPy(timeLb1)), 3, "ac_qmngy_tab2_info",{touchNum=7,anchorCcp=ccp(1,0.5), childNum=10, labelCanScroll=true, strKeyTb=infoStrKeyTb})

    self.bannerH = G_getH(timebg)
    self.bannerY = timebg:getPositionY()
end

function acQmngyPassportDialog:initContent()
    local vo=acQmngyVoApi:getAcVo()
    self.loginReward = acQmngyVoApi:getLogintaskCfg()
    local btnH = 100

    local tvH = self.bannerY - self.bannerH - btnH

    -- tv
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_SW, tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(0, btnH))
    self.tv:setMaxDisToBottomOrTop(50)
    self.bgLayer:addChild(self.tv, 2)

    local forbidSp1 = G_addScale9Sp(self.bgLayer, ccp(0, btnH+tvH), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(G_SW, G_SH), {layerNum=self.layerNum, touchNum=6, anchorCcp=ccp(0, 0), childNum=111})
    forbidSp1:setVisible(false)

    local forbidSp2 = G_addScale9Sp(self.bgLayer, ccp(0, btnH), "BlackAlphaBg.png", CCRect(9,9,2,2), CCSizeMake(G_SW, G_SH), {layerNum=self.layerNum, touchNum=6, anchorCcp=ccp(0, 1), childNum=111})
    forbidSp2:setVisible(false)

end

function acQmngyPassportDialog:initGetBtn()
    self.btnBuy = nil
    self.btnStr = nil
    local btnH = 100
    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    self.btnBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, btnH), {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=6, layerNum=self.layerNum, callFun=getReward, opacity=0})

    local acVo = acQmngyVoApi:getAcVo()
    local isUnlock = (acVo.record and acVo.record ~= 0) -- 是否解锁

    if isUnlock == false then -- 没充值
        -- 档位
        local price = acQmngyVoApi:getAcCfg("rechargeCN")
        local getPointNum = acQmngyVoApi:getAcCfg("getVipPointCN")   
        if G_isGermony() == true then
            price = acQmngyVoApi:getAcCfg("rechargeGEM")
            getPointNum = acQmngyVoApi:getAcCfg("getVipPointGEM")   
        end
        local isUS = (kingBattleVoApi:getPlatId() == "ship_us")
        local giftId = G_isGermony() == true and 2 or 1
        if isUS == true then
            giftId = 3
        end
        local function chargeFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local product_name = (zgmatchCfg.qmngy+price-1).."_"..giftId
            if G_curPlatName() == "0" then
                ------- 直购测试接口 --------
                local function callBack()
                    G_closeAllCommonDialog()
                end
                acQmngyVoApi:chargeTest(price, callBack)
                ----- 直购测试接口 --------
            else
                G_gotoPay(price,product_name,3)
            end
        end

        -- 钻石
        local moneyNum, mType = G_getMoneyName(price)
        if isUS == true then
            moneyNum = G_getMoneyName(price)
        end
        self.btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        self.btnBuy=G_addBtn(self.btnBg, self.layerNum, ccp(G_getW(self.btnBg)/2, btnH/2), self.btnStr, "newUI_btn18.png", "newUI_btn18.png", chargeFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=7})

        -- vip点数
        local iconX = G_getW(self.btnBg)/2 + G_getW(self.btnBuy)/2 + 30
        local iconY = btnH/2
        local vipSp=G_addSp(self.btnBg , ccp(iconX, iconY), "vipPoint.png" , {anchorCcp=ccp(0.5,0.5), scale=0.5})
        local addVipLb=G_addLb(self.btnBg, ccp(iconX + 30, iconY), getPointNum, 20, {anchorCcp=ccp(0,0.5)})
    else -- 领奖按钮
        local canGetLoginReward = acQmngyVoApi:canLoginReward() -- 是否有可以领取的奖励
    
        local function batchGetReward()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:getLoginReward(nil, 1)
            self.rwdFlag = true
        end
        local scale = 1
        local rBtn = G_addBtn(self.btnBg, self.layerNum, ccp(G_getW(self.btnBg)/2, btnH/2), getlocal("activity_continueRecharge_reward"), "newUI_btn18.png", "newUI_btn18.png", batchGetReward, { scale = scale, lbTag = 99, anchorCcp=ccp(0.5,0.5), touchNum=7})
        local btnLb =  tolua.cast(rBtn:getChildByTag(99), "CCLabelTTF")
        btnLb:setScale(1/scale)

        if canGetLoginReward == false then
            rBtn:setEnabled(false)
        end
    end

    return btnH
end

function acQmngyPassportDialog:getLoginReward(taskIndex, getAll)
    local function refreshCallFunc()
        self:updateUI()
    end
    acQmngyVoApi:getTaskReward(taskIndex, refreshCallFunc, getAll)
end

function acQmngyPassportDialog:eventHandler(handler,fn,idx,cel)
    local cellHeight = 143
    if fn=="numberOfCellsInTableView" then
        return #self.loginReward
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local taskIndex = idx+1
        local acVo = acQmngyVoApi:getAcVo()
        local taskData = acVo.loginReward[taskIndex] or {}
        local taskCfg = self.loginReward[taskIndex]
        local curNum = taskData[1] or 0 -- 当前进度 1已经达成条件
        local needNum = taskCfg.days -- 目标值
        local getRewardFlag = taskData[2] or 0 -- 领奖状态

        local canReward = acQmngyVoApi:canLoginReward(taskIndex)
        local isUnlock = (acVo.record and acVo.record ~= 0)

        local function getReward()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if canReward == true then -- 奖励可领取
                self:getLoginReward(taskIndex)
                return false
            else
                return true
            end
        end

        -- 任务背景
        local bgTouchNum = 4
        if canReward == false then
            bgTouchNum = 1
        end
        local bgStr = isUnlock == true and "acQmngy_passCellBg2.png" or "acQmngy_passCellBg1.png"
        local taskBg = G_addSp(cell, ccp(G_SW/2, 0), bgStr, {anchorCcp=ccp(0.5,0), childNum=1, touchNum=bgTouchNum, layerNum=self.layerNum, callFun=getReward})

        local bgW = G_getW(taskBg)
        local bgH = G_getH(taskBg)

        -- 任务标题
        local taskName = acQmngyVoApi:getVersionLocal("ac_qmngy_lb_loginTask", {needNum})
        local titleLb = G_addLb(taskBg, ccp(20, bgH - 17 ), taskName, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})
        -- 任务奖励
        local rewardTb = FormatItem(taskCfg.r, nil, true)
        local rewardIconY = 50
        local rewardCount = SizeOfTable(rewardTb)
        local iconSize = 80
        local iconInterval = 10
        local iconBeginX = titleLb:getPositionX()
        for k, v in pairs(rewardTb) do
            local iconX = iconBeginX + (k-1)*(iconSize + iconInterval)
            local itemIcon = G_addItem(taskBg, self.layerNum, ccp(iconX, rewardIconY), iconSize, v, {anchorCcp=ccp(0,0.5),touchNum=2,childNum=1,isShowNum=true})

            if curNum == 0 then --没有达成
                G_addScale9Sp(taskBg, ccp(iconX+iconSize/2, rewardIconY), "BlackBg.png", CCRect(3, 3, 1, 1), CCSizeMake(iconSize, iconSize), {anchorCcp=ccp(0.5, 0.5), opacity = 180, childNum=2})
            end

            -- 解锁图标
            if isUnlock == false then
                G_addSp(taskBg, ccp(iconX+iconSize, rewardIconY+iconSize/2), "tender_lock_icon.png", {anchorCcp=ccp(1, 1), childNum=3, scale=0.5})
            end

            -- 领取标志
            if getRewardFlag == 1 then
                G_addSp(itemIcon, ccp(0, 0), "newUI_checkFlag_2.png", {anchorCcp=ccp(0, 0), childNum=3, scale=1/itemIcon:getScale()})
            end
            
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acQmngyPassportDialog:updateUI()
    if self:checkCanRefresh() == true then
        if self and self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    
        self:initGetBtn()
    end
end

function acQmngyPassportDialog:payPushFunc()
    local function refreshCallFunc()
        self:updateUI()
    end
    acQmngyVoApi:requestInitData(refreshCallFunc)

    --直购解锁情况 
    G_dadian2("ac_qmngy_buyrecord", 1)    
end

function acQmngyPassportDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

end

function acQmngyPassportDialog:initTableView() 
end
