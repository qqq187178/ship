-- 活动复活节探宝 页签2（登录任务）
acFhjtbTab2=commonDialog:new()

function acFhjtbTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end

function acFhjtbTab2:dispose()
    -- G_rj("public/acFhjtb/ac_fhjtb_bannerBkg.png")
    G_rj(self.timeBgStr)
    self.layerNum = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acFhjtbTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.pIsG=G_isGermony()

    self:initInfo() -- 时间、1

    self:initGetBtn() -- 直购、领取按钮

    self:initTableView() -- 任务数据
    return self.bgLayer
end

function acFhjtbTab2:initInfo()
    -- 活动时间
    local vo = acFhjtbVoApi:getAcVo()
    self.timeBgStr = "public/acFhjtb/ac_fhjtb_bannerBkg.png"
    if vo and vo.acCfg.version >= 2 then
        self.timeBgStr = "public/acFhjtb/ac_fhjtb_bannerBkg_v"..vo.acCfg.version..".png"
    end
	local timebg=G_addSp_noPlist(self.bgLayer, self.timeBgStr, ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1)})
    -- 防止点穿
    local topTouchBlock = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-160), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_getH(timebg)-80), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=6, layerNum=self.layerNum, opacity=0})
    
    local infoKey = "ac_fhjtb_tab2_info"
    local infoCount = 3
    local paramTb = {}
    local fontSize = G_getLS(20, 18)
    local timeLb1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, G_SH - 160), getlocal("activity_timeLabel"), fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 1), lbType="center", childNum=2})
    local timeLb2 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, timeLb1:getPositionY() - G_getH(timeLb1) - 5), acFhjtbVoApi:getTimeStr(), fontSize, G_SW - 20, {anchorCcp=ccp(0.5, 1), lbType="center", childNum=2})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 32, timeLb2:getPositionY() + 3), infoCount, infoKey, {childNum=5, anchorCcp=ccp(1, 0.5), paramTb=paramTb, touchNum=7})
    self.bannerH = G_getH(timebg)
    self.bannerY = timebg:getPositionY()
end

function acFhjtbTab2:initTableView()
    local vo=acFhjtbVoApi:getAcVo()
    self.loginReward = acFhjtbVoApi:getLogintaskCfg()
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
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv, 2)

    -- 一行描述
    -- G_addWrapLb(self.bgLayer, ccp(G_SW*0.5, 5), getlocal("ac_aliencampsite_tab2_desc"), G_getLS(20,16), G_SW - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
end

function acFhjtbTab2:initGetBtn()
    local btnH = 100
    if self.btnBg and tolua.cast(self.btnBg, "LuaCCScale9Sprite") then
        self.btnBg:removeFromParentAndCleanup(true)
        self.btnBg = nil
    end
    self.btnBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, btnH), {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=6, layerNum=self.layerNum, callFun=getReward, opacity=0})

    local acVo = acFhjtbVoApi:getAcVo()
    local isUnlock = (acVo.record and acVo.record ~= 0) -- 是否解锁

    if isUnlock == false then -- 没充值
        -- 档位
        local price = acFhjtbVoApi:getAcCfg("rechargeCN")
        local getPointNum = acFhjtbVoApi:getAcCfg("getVipPointCN")   
        if G_isGermony() == true then
            price = acFhjtbVoApi:getAcCfg("rechargeGEM")
            getPointNum = acFhjtbVoApi:getAcCfg("getVipPointGEM")   
        end
        local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        local function chargeFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local parStr=(zgmatchCfg.fhjtb+price-1)
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                    G_closeAllCommonDialog()
                end

                acFhjtbVoApi:chargeTest(price, callBack)
                ----- 直购测试接口 --------
            else
                if self.pIsG == true then
                    G_goZeroPay(price,parStr,self.layerNum)
                else
                    vipVoApi:gotoRecharge_forZeroPay(price, parStr)
                end
                G_closeAllCommonDialog()
            end
        end

        -- 价格
        local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
        local moneyNum=RMBTb[price].rmb
        if self.pIsG == true then
            moneyNum=G_getMoney_new(price)
        end

        -- 钻石
        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg.moneyType[GetMoneyName()]
        local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        local btnBuy = G_addBtn(self.btnBg, self.layerNum, ccp(G_getW(self.btnBg)/2, btnH/2), btnStr, "newUI_btn2.png", "newUI_btn2.png", chargeFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=7})

        -- vip点数
        local iconX = G_SW - 110
        local iconY = btnH/2
        local vipSp=G_addSp(self.btnBg , ccp(iconX, iconY), "vipPoint.png" , {anchorCcp=ccp(0.5,0.5), scale=0.5})
        local addVipLb=G_addLb(self.btnBg, ccp(iconX + 30, iconY), getPointNum, 20, {anchorCcp=ccp(0,0.5)})
        
        -- iconY = iconY - 35
        -- if getGoldNum and tonumber(getGoldNum)>0 then
        --     local gemSp=G_addSp(self.btnBg, ccp(iconX, iconY), "IconGold.png" , {anchorCcp=ccp(0.5,0.5)})
        --     local gemLb=G_addLb(self.btnBg, ccp(iconX + 30, iconY), getGoldNum, 20, {anchorCcp=ccp(0,0.5)})
        -- end
    else -- 领奖按钮
        local canGetLoginReward = acFhjtbVoApi:canLoginReward() -- 是否有可以领取的奖励
    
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
        end
        local rBtn = G_addBtn(self.btnBg, self.layerNum, ccp(G_getW(self.btnBg)/2, btnH/2), getlocal("activity_continueRecharge_reward"), "newUI_btn3.png", "newUI_btn3.png", batchGetReward, {anchorCcp=ccp(0.5,0.5), touchNum=7})
        if canGetLoginReward == false then
            rBtn:setEnabled(false)
        end
    end

    return btnH
end

function acFhjtbTab2:getLoginReward(taskIndex, getAll)
    local function refreshCallFunc()
        self:updateUI()
    end
    acFhjtbVoApi:getTaskReward(taskIndex, refreshCallFunc, getAll)
end

function acFhjtbTab2:eventHandler(handler,fn,idx,cel)
    local cellHeight = 150
    if fn=="numberOfCellsInTableView" then
        return #self.loginReward
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local taskIndex = idx+1
        local acVo = acFhjtbVoApi:getAcVo()
        local taskData = acVo.loginReward[taskIndex] or {}
        local taskCfg = self.loginReward[taskIndex]
        local curNum = taskData[1] or 0 -- 当前进度 1已经达成条件
        local needNum = taskCfg.days -- 目标值
        local getRewardFlag = taskData[2] or 0 -- 领奖状态

        local canReward = acFhjtbVoApi:canLoginReward(taskIndex)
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
        local bgStr = "ac_fhgtb_taskBg1.png"
        if curNum == 1 then
            bgStr = "ac_fhgtb_taskBg2.png"
        end
        if acVo and acVo.acCfg.version >= 2 then
            bgStr = "ac_fhgtb_taskBg1_v"..acVo.acCfg.version..".png"
            if curNum == 1 then
                bgStr = "ac_fhgtb_taskBg2_v"..acVo.acCfg.version..".png"
            end
        end
        local taskBg = G_addScale9Sp(cell, ccp(G_SW/2, 0), bgStr, CCRect(10,10,1,1), CCSizeMake(G_SW - 20, cellHeight - 5), {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=bgTouchNum, layerNum=self.layerNum, callFun=getReward})
        local bgW = G_getW(taskBg)
        local bgH = G_getH(taskBg)

        -- 任务标题
        local taskName = getlocal("ac_fhjtb_lb_loginTask", {needNum})
        local titleLb = G_addLb(taskBg, ccp(20, G_getH(taskBg)-16), taskName, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
        -- 任务奖励
        local rewardTb = FormatItem(taskCfg.r, nil, true)
        local rewardIconY = 50
        local rewardCount = SizeOfTable(rewardTb)
        local iconSize = 80
        local iconInterval = 10
        local iconBeginX = titleLb:getPositionX()
        for k, v in pairs(rewardTb) do
            local iconX = iconBeginX + (k-1)*(iconSize + iconInterval)
            local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
            itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
            itemIcon:setAnchorPoint(ccp(0, 0.5))
            itemIcon:setPosition(ccp(iconX, rewardIconY))
            taskBg:addChild(itemIcon, 1)

            if v.type == "p" then
                G_showPropDetail2(v.key,itemIcon,nil,nil,self.layerNum,88,-326,nil,-(self.layerNum-1)*20-3)
            end

            local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(itemIcon:getContentSize().width-5,5)
            itemIcon:addChild(numLb)

            -- 解锁图标
            if isUnlock == false then
                G_addSp(taskBg, ccp(iconX+iconSize/2, rewardIconY), "ac_fhjtb_lockFlag.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
            end

            -- 领取标志
            if getRewardFlag == 1 then
                G_addSp(taskBg, ccp(iconX, rewardIconY-iconSize/2), "ac_fhgtb_hasGotFlag.png", {anchorCcp=ccp(0, 0), childNum=2})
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

function acFhjtbTab2:updateUI()
    if self:checkCanRefresh() == true then
        if self and self.tv then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    
        self:initGetBtn()
    end
end