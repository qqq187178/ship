acTzjhTab2=commonDialog:new()

function acTzjhTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acTzjhTab2:dispose()
    self.boxTb = nil
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

    G_rj("public/acTzjh/acTzjh_bkg2.png")

end

function acTzjhTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.boxTb = nil
    self.enterTime = base.serverTime
    
    self:initTableView()

    return self.bgLayer
end

function acTzjhTab2:initTableView()
    self.selectedTabIndex = 1
    -- banner
    G_addSp_noPlist(self.bgLayer,"public/acTzjh/acTzjh_bkg2.png",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1)})

    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1,timeStr2 = acTzjhVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel")..":", fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel11 = G_addLb(self.bgLayer, ccp(G_SW/2 + G_getW(timeLabel1)/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 0),childNum=12})
    timeLabel1:setPositionX(G_SW/2 - G_getW(timeLabel11)/2)
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("ac_jtzg_lab4")..":", fontSize, {anchorCcp=ccp(0.5, 1),childNum=12,fColor=ccc3(243, 209, 92)})
    local timeLabel22 = G_addLb(self.bgLayer, ccp(G_SW/2 + G_getW(timeLabel2)/2, sy), timeStr2, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    timeLabel2:setPositionX(G_SW/2 - G_getW(timeLabel22)/2)
    -- i
    local cfg = acTzjhVoApi:getAcCfg()

    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local moneyNum = cfg.chargeNumCN
    if G_checkPlatIsUs()==true then
        moneyNum = cfg.chargeNumNAs
    elseif G_isZhCN() == false then
        moneyNum = cfg.chargeNumGEM
    end

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-20, G_SH-195), 9, "ac_tzjh_info", {touchNum=6,anchorCcp=ccp(1, 0.5), paramTb={{cfg.queTime/3600}, nil, nil, nil, {moneyNum, cfg.queTime1/3600, mType}}, childNum=12, labelCanScroll=true})

    -- 描述
    G_addWrapLb(self.bgLayer, ccp(G_SW/2, 27), getlocal("ac_tzjh_desc"), G_getLS(20,18), G_SW-10, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="bottom", childNum=1, fColor=ccc3(227, 139, 105)})

    local vo = acTzjhVoApi:getAcVo()
    local cfg = acTzjhVoApi:getAcCfg()

    -- 页签按钮
    local tabNum = #cfg.giftList
    local tabTb = {}
    local lbTb = {}
    local btnY = G_SH - 263
    local tabBg = G_addSp(self.bgLayer, ccp(G_SW/2, btnY), "ac_tzjh_tab1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    local function tabTouch(a, b, tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if i == self.selectedTabIndex then
        else
            for i = 1, tabNum, 1 do
                if i == tag then
                    tabTb[i]:setOpacity(255)
                    lbTb[i]:setColor(ccc3(255, 255,255))
                    self.selectedTabIndex = i
                else
                    tabTb[i]:setOpacity(0)
                    lbTb[i]:setColor(ccc3(129,148,162))
                end
            end

            self:updateUI()
        end
    end
    
    for i = 1, tabNum, 1 do
        local btnSp = G_addSp(self.bgLayer, ccp(7+(i-1)*210, btnY), "ac_tzjh_tab2.png", {layerNum=self.layerNum, touchNum=6, callFun=tabTouch, tag=i, anchorCcp=ccp(0,0.5), childNum=1})
        btnSp:setOpacity(i==self.selectedTabIndex and 255 or 0)
        local btnLb = G_addLb(btnSp, getCenterPoint(btnSp), getlocal("ac_tzjh_subtab"..i), G_getLS(22, 18), {anchorCcp=ccp(0.5, 0.5),childNum=1})
        btnLb:setColor(i==self.selectedTabIndex and ccc3(255,255,255) or ccc3(129,148,162))
        tabTb[i] = btnSp
        lbTb[i] = btnLb

        self["rp"..i] = G_addSp(btnSp, ccp(G_getW(btnSp) - 10, G_getH(btnSp) - 10), "newNumBg.png",{scale=1, noTouch=true})
        self["rp"..i]:setVisible(false)
    end

    self:updateUI()
end

function acTzjhTab2:refreshFreeNode()
    if self ~= nil and self.freeNode ~= nil then
        self.freeNode:stopAllActions()
		self.freeNode:removeFromParentAndCleanup(true)
		self.freeNode = nil
	end
    local freeNode = CCNode:create()
    freeNode:setAnchorPoint(ccp(0, 0))
    freeNode:setPosition(ccp(0, G_SH-430))
    freeNode:setContentSize(CCSizeMake(G_SW, 140))
    self.bgLayer:addChild(freeNode, 1)

    local cfg = acTzjhVoApi:getAcCfg()
    local bkgH = 139

    -- 底图
    local backSprite = G_addScale9Sp(freeNode, ccp(G_SW/2, 0), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-20, bkgH), {anchorCcp=ccp(0.5, 0)})
    -- title
    local taskTitleBkg = G_addSp(backSprite, ccp(2, bkgH-3), "newUI_taskTitleBg.png", {anchorCcp=ccp(0, 1), childNum=2})
    G_addLb(taskTitleBkg, ccp(15, G_getH(taskTitleBkg)/2), getlocal("ac_tzjh_freeGift"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5),childNum=1})
    -- 道具
    local rewards = FormatItem(cfg["freeReward"..self.selectedTabIndex], nil, true)
    local iconW, iconY = 80, 50
    for k, v in pairs(rewards) do
        G_addItem(backSprite, self.layerNum, ccp(20 + (k-1)*(iconW+8) + iconW/2, iconY), iconW, v, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3,numSize=17})
    end
    -- 按钮
    local btnPic = "newUI_btn6.png"
    local hasGot = acTzjhVoApi:isGetReward(self.selectedTabIndex)

    local btnStr = getlocal("daily_scene_get")
    if hasGot == true then
        btnStr = getlocal("activity_hadReward")
    end

    local function getReward()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local got = acTzjhVoApi:isGetReward(self.selectedTabIndex)
        if got == false then
            local function callBack()
                self:refreshFreeNode()
                self:refreshRedPoint()
            end
            acTzjhVoApi:getDailyReward(self.selectedTabIndex, callBack)
        end
    end
    local btnR = G_addBtn(backSprite,self.layerNum,ccp(G_getW(backSprite)-107, iconY),btnStr,btnPic,btnPic,getReward,{anchorCcp=ccp(0.5,0.5),touchNum=3})
    if hasGot == true or acTzjhVoApi:isRewardTime() == true then
        btnR:setEnabled(false)
    end
    self.freeNode = freeNode
end

function acTzjhTab2:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        -- 每日馈赠
        self:refreshFreeNode()
        -- tv
        local cfg = acTzjhVoApi:getAcCfg()
        self.giftList = cfg.giftList[self.selectedTabIndex]
        if self.tv == nil then
            local function tvCallBack(...)
                return self:eventHandler(...)
            end
            local hd = LuaEventHandler:createHandler(tvCallBack)
            self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH - 435 - 20),nil)
            self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
            self.tv:setPosition(ccp(0, 20))
            self.bgLayer:addChild(self.tv,5)
        else
            self.tv:reloadData()
        end
        
        self:refreshRedPoint()
    end
end

function acTzjhTab2:eventHandler(handler,fn,idx,cel)
    local cellW, cellH = G_SW, 195
    if fn=="numberOfCellsInTableView" then
        return #self.giftList
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(cellW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local giftCfg = self.giftList[cellIdx]
        -- 底
        local bkg = G_addSp(cell, ccp(cellW/2, cellH), "ac_tzjh_planBg"..cellIdx..".png", {anchorCcp=ccp(0.5, 1), childNum=1})
        -- 收益
        local prop = FormatItem(giftCfg.p, nil, true)[1]  -- 道具
        local iconBg = G_addSp(bkg, ccp(140, 60), "ac_tzjh_iconBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addItem(iconBg, self.layerNum, getCenterPoint(iconBg), 40, prop, {anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3,isNoBg=true})

        local curIncome, maxIncome = acTzjhVoApi:getIncomeInfo(self.selectedTabIndex, cellIdx) -- 当前累计收益, 最大累计收益
        local x1, y1 = 170, G_getH(bkg)-28
        local lb1 = G_addWrapLb(bkg, ccp(x1, y1), getlocal("ac_tzjh_maxIncome", {maxIncome}), G_getLS(18, 16), 195, {anchorCcp=ccp(0, 0.5),lbType="left"})
        local lb2 = G_addWrapLb(bkg, ccp(x1+210, y1), getlocal("ac_tzjh_curIncome", {curIncome}), G_getLS(18, 16), 190, {anchorCcp=ccp(0, 0.5),lbType="left"})

        local function addFunc()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            acTzjhVoApi:showIncomePreview(self.selectedTabIndex, cellIdx, self.layerNum+1)
        end
        G_addBtn(bkg,self.layerNum,ccp(G_getW(bkg)-30, y1),nil,"newUI_plusBtn.png","newUI_plusBtn.png",addFunc,{anchorCcp=ccp(0.5,0.5),touchNum=3})
        -- 立即收益
        local txtBg = G_addSp(bkg, ccp(x1, G_getH(bkg)-79), "ac_tzjh_txtBg1.png", {anchorCcp=ccp(0, 0.5), childNum=1})
        G_addLb(txtBg, ccp(6, G_getH(txtBg)/2), getlocal("ac_tzjh_immeIncome"), G_getLS(18, 16), {anchorCcp=ccp(0, 0.5),childNum=1})
        local rTb = FormatItem(giftCfg.r, nil, true)
        local iconW, iconY = 65, 52
        for k, v in pairs(rTb) do
            G_addItem(bkg, self.layerNum, ccp(x1 + (k-1)*(iconW+10) + iconW/2, iconY), iconW, v, {isShowNum=true,anchorCcp=ccp(0.5,0.5),childNum=2,showFdj=true,touchNum=3,numSize=17})
        end

        -- 按钮
        local buyFlag, incomeRewardFlag = acTzjhVoApi:getGiftFlag(self.selectedTabIndex, cellIdx) -- buyFlag -- 0 没买 1 买了直购奖励没领 2 直购奖励已领取
        local isRewardTime = acTzjhVoApi:isRewardTime()
        local btnStr = ""
        local btnPic = "newUI_btn4.png"
        if buyFlag == 0 then
            local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
            local moneyNum = RMBTb[giftCfg.rechargeCN].rmb
            local payCfg=G_getPayCfg("platCfgStoreCfg")
            local mType=payCfg.moneyType[GetMoneyName()]
            if G_checkPlatIsUs()==true then
                moneyNum=G_getMoneyName(giftCfg.rechargeNA)
            elseif G_isZhCN() == false then
                moneyNum=G_getMoney_new(giftCfg.rechargeGEM)
            end
            btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
        elseif buyFlag == 1 then
            btnPic = "newUI_btn6.png"
            btnStr = getlocal("daily_scene_get")
        elseif buyFlag == 2 then
            if incomeRewardFlag == 1 then
                btnStr = getlocal("activity_hadReward")
            else
                if isRewardTime == false then
                    btnStr = getlocal("ac_tzjh_input")
                else
                    btnPic = "newUI_btn6.png"
                    btnStr = getlocal("daily_scene_get")
                end
            end
        end
        local function buyFunc()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local isRTime = acTzjhVoApi:isRewardTime()

            local cur = acTzjhVoApi:getIncomeInfo(self.selectedTabIndex, cellIdx) -- 当前累计收益, 最大累计收益

            if buyFlag == 1 or ((buyFlag == 1 or buyFlag == 2) and incomeRewardFlag == 0 and cur > 0 and isRTime == true) then
                local function callBack()
                    self:updateUI()
                end
                acTzjhVoApi:getIncome(self.selectedTabIndex, cellIdx, callBack)
            elseif buyFlag == 0 then
                local parStr=(zgmatchCfg.tzjh + giftCfg.rechargeCN - 1).."_"..self.selectedTabIndex.."_"..cellIdx
                if G_checkPlatIsUs()==true then
                    parStr=(zgmatchCfg.tzjh + giftCfg.rechargeNA - 1).."_"..self.selectedTabIndex.."_"..cellIdx
                elseif G_isZhCN() == false then
                    parStr=(zgmatchCfg.tzjh + giftCfg.rechargeGEM - 1).."_"..self.selectedTabIndex.."_"..cellIdx
                end
                if G_curPlatName() == "0" then
                    local function callBack()
                        G_closeAllCommonDialog()
                    end
                    acTzjhVoApi:testCharge(parStr, callBack)
                else
                    if G_checkPlatIsUs()==true then
                        G_goZeroPay(giftCfg.rechargeNA, parStr, self.layerNum)
                    elseif G_isZhCN() == false then
                        G_goZeroPay(giftCfg.rechargeGEM, parStr, self.layerNum)
                    else
                        vipVoApi:gotoRecharge_forZeroPay(giftCfg.rechargeCN, parStr)
                    end
                end
            end
        end
        local btnScale = 0.9
        local btnX, btnY = G_getW(bkg)-80, iconY+20
        local btnBuy = G_addBtn(bkg,self.layerNum,ccp(btnX, btnY),btnStr,btnPic,btnPic,buyFunc,{anchorCcp=ccp(0.5,0.5), touchNum=3, scale=btnScale})
        if (buyFlag == 2 and isRewardTime == false) or (buyFlag == 2 and (incomeRewardFlag == 1 or curIncome <= 0) and isRewardTime == true) then -- 已领奖
            btnBuy:setEnabled(false)
        end

        -- VIP点数
        if buyFlag == 0 and isRewardTime == false then
            local vipY = btnY-35
            local vipPic = G_addSp(bkg, ccp(btnX, vipY), "vipPoint.png",{scale=0.4, anchorCcp=ccp(1, 0.5)})
            if G_checkPlatIsUs()==true then
                G_addLb(bkg, ccp(bbtnX+10, vipY), giftCfg.vipPointNA, 20, {anchorCcp=ccp(0, 0.5)})
            elseif G_isZhCN() == false then
                G_addLb(bkg, ccp(btnX+10, vipY), giftCfg.vipPointGEM, 20, {anchorCcp=ccp(0, 0.5)})
            else
                G_addLb(bkg, ccp(btnX+10, vipY), giftCfg.vipPointCN, 20, {anchorCcp=ccp(0, 0.5)})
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

function acTzjhTab2:refreshRedPoint()
    local cfg = acTzjhVoApi:getAcCfg()
    for i = 1, #cfg.giftList, 1 do
        local hasR = acTzjhVoApi:hasFreeGift(i) or acTzjhVoApi:hasOthterReward(i)
        if self["rp"..i] and G_isNull(self["rp"..i]) == false then
            local rp = tolua.cast(self["rp"..i], "CCSprite")
            rp:setVisible(hasR)
        end
    end
end

function acTzjhTab2:tick()
    -- 刷新页签红点
    if self and G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
        if acTzjhVoApi and acTzjhVoApi:isToday() == false then
            self:refreshRedPoint()
        end
    end
end