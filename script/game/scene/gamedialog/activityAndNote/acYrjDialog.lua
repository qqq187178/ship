-- 活动 2022年愚人节
acYrjDialog=commonDialog:new()

function acYrjDialog:new()
    local nc={
    }

    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acYrj2022/acYrj2022Images")
    return nc
end

function acYrjDialog:initTableView()
    local curRewardType = acYrjVoApi:getCurRewardType()
    self.curRewardType = curRewardType -- 当前轮选择的奖励类型
    self.selectType = (curRewardType and curRewardType > 0) and curRewardType or acYrjVoApi:getAcCfg("typePool")[1]
    self.verStr = ""
    self.appear = 1
    local acVo = acYrjVoApi:getAcVo()
    if acVo and acVo.appear > 1 then
        self.appear = acVo.appear
        self.verStr = "_v"..acVo.appear
    end

    local function refreshFunc()
        self:initContent()
    end
    acYrjVoApi:requestInitData(refreshFunc)
end

function acYrjDialog:initContent()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    -- 背景
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acYrj2022/ac_yrj_bkg"..self.verStr..".jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})

    -- 累计进度值
    self:initChargeBar()

    -- 小丑图片
    if self.appear ~= 2 then
        local clownStr = "public/acYrj2022/ac_yrj_clownPic.png"
        if self.appear > 1 then
            clownStr = "public/acYrj2022/ac_yrj_clownPic_v"..self.appear..".png"
        end
        G_addSp_noPlist(self.bgLayer, clownStr, ccp(0, G_SH-270), {anchorCcp=ccp(0, 1), childNum=2, scale=1})
    end
    -- 奖池切换部分
    self:initTypeTv()

    -- 奖池奖励展示
    self:initBotContent()

    -- 底部按钮
    self:initBtns()

end

function acYrjDialog:initTypeTv()
    local tvY = 310
    local tvH = G_SH - 320 - tvY
    local tvW = 310
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.typeTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(tvW, tvH), nil)
    self.typeTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.typeTv:setAnchorPoint(ccp(0, 0))
    self.typeTv:setPosition(ccp(G_SW-tvW, tvY))
    self.typeTv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.typeTv, 4)

    -- 上下的箭头
    if G_isIphone5()==true or G_isIphoneX()==true then
    else
        local topArrow = G_addSp(self.bgLayer, ccp(G_SW-(tvW/2), tvY + tvH + 10), "ac_yrj_btnTop.png", {anchorCcp=ccp(0.5, 0), childNum=5})
        local botArrow = G_addSp(self.bgLayer, ccp(G_SW-(tvW/2), tvY), "ac_yrj_btnBottom.png", {anchorCcp=ccp(0.5, 1), childNum=5})
    end
end

function acYrjDialog:eventHandler1(handler,fn,idx,cel)
    local typeTbCfg = acYrjVoApi:getAcCfg("typePool")
    local cellNum = SizeOfTable(typeTbCfg)
    if fn=="numberOfCellsInTableView" then
        return cellNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(310, 130)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local tvW = 310
        local cellH = 130
        local typeTbCfg = acYrjVoApi:getAcCfg("typePool")
        local rewardPoolType = typeTbCfg[idx+1]
        local tvW = 310
        -- 背景
        local function selectPoolType(object,fn,tag)
            self.selectType = rewardPoolType
            self:refreshRewardShow()
        end
        local typeSp = G_addSp(cell, ccp(tvW/2, cellH), "ac_yrj_poolType"..rewardPoolType..".png", {anchorCcp=ccp(0.5, 1), childNum=1, callFun=selectPoolType, touchNum=1, layerNum=self.layerNum})

        -- 名字
        G_addLb(typeSp, ccp(G_getW(typeSp) - 20, 15), getlocal("ac_yrj_lb_poolType"..rewardPoolType), G_getLS(20, 18), {anchorCcp=ccp(1, 0)})
        
        local selectFrame = G_addScale9Sp(typeSp, getCenterPoint(typeSp), "ac_yrj_selectFrame.png", CCRect(47,47,1,1), CCSizeMake(G_getW(typeSp), G_getH(typeSp)), {anchorCcp=ccp(0.5, 0.5), chilNum=1})
        if self.selectType == rewardPoolType then
            selectFrame:setOpacity(255)
        else
            selectFrame:setOpacity(0)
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

function acYrjDialog:selectRewardType()
    -- 一些选择条件的限制（等级、开关等）
    local limitLvCfg = acYrjVoApi:getAcCfg("poolLevel")
    local playerLV = playerVoApi:getPlayerLevel()
    local limitLv = limitLvCfg[self.selectType]
    if limitLv and limitLv > playerLV then
        local tipStr = getlocal("joinNeedLv", {limitLv})
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        do return end
    end

    -- 挑战次数不足
    local leftRoundNum = acYrjVoApi:getCurLeftRoundNum()
    if leftRoundNum <= 0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("medal_fuben_num_not_enough"),30)
        do return end
    end

    -- 是否更换奖励类型并且重新开始的一个提示
    local tipStr = getlocal("ac_yrj_lb_restartTip1")
    if self.curRewardType == self.selectType then -- 目前选中的奖励类型和当前选择的奖励类型一致
        tipStr = getlocal("ac_yrj_lb_restartTip2")
    elseif acYrjVoApi:checkNeedRestart() == true then
        tipStr = ""
    end

    local function onConfirm()
        local function reqCallback()
            -- 抽奖界面
            self:openDrawDialog()
        end
        acYrjVoApi:refreshRewardPool(self.selectType, reqCallback)
    end
    if tipStr ~= "" then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
    else
        onConfirm()
    end
end

function acYrjDialog:initBotContent()
    -- 奖励展示背景
    local rewardShowBg = G_addSp(self.bgLayer, ccp(G_SW/2, 120), "ac_yrj_poolRewardBg"..self.verStr..".png", {anchorCcp=ccp(0.5, 0), childNum=3, touchNum=3, layerNum=self.layerNum})
    -- 概率获得
    local descLb = G_addLb(rewardShowBg, ccp(G_getW(rewardShowBg)/2, G_getH(rewardShowBg) - 10), getlocal("ac_yrj_lb_poolTitle"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 1)})
    local iconSize = 90
    local bgSize = 90
    local spaceW = 10
    local tvH = 135

    local function eventHandler(handler, fn, index, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            local rewards = acYrjVoApi:getRewardPoolCfg(self.selectType)
            local rewardCount = SizeOfTable(rewards)
            local tmpSize = CCSizeMake(rewardCount * (bgSize + spaceW) + 10, tvH)
            return tmpSize
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if self.rewardTv and self.rewardTv:getScrollEnable() == true and self.rewardTv:getIsScrolled() == false then
                    return true
                else
                    return false
                end
            end

            -- 奖励图标
            local rewards = acYrjVoApi:getRewardPoolCfg(self.selectType)
            if rewards then
                for k, item in pairs(rewards) do
                    if item.type == "p" and propCfg["p"..item.id] then
                        local pCfg = propCfg["p"..item.id]
                        if pCfg.useGetHero then
                            iconSize = bgSize - 10
                        end
                    end
                    local icon, iconScale = G_getItemIcon(item, iconSize, true, self.layerNum, checkTvScroll, nil,nil,nil,nil,nil,bgSize)
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                    icon:setAnchorPoint(ccp(0.5, 0.5))
                    icon:setPosition(ccp((k - 1) * (bgSize + spaceW) + bgSize/2, tvH/2))
                    cell:addChild(icon)
                    if item.type == "p" then
                        G_showPropDetail2(item.key,icon,nil,nil,self.layerNum+1,88,-326)
                    end
            
                    local numLabel = GetTTFLabel("x"..FormatNumber(item.num), 20/iconScale)
                    numLabel:setAnchorPoint(ccp(1, 0))
                    numLabel:setPosition(icon:getContentSize().width - 10, 5)
                    icon:addChild(numLabel, 1)
                end
            end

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
    self.rewardTv = LuaCCTableView:createHorizontalWithEventHandler(hd, CCSizeMake(G_getW(rewardShowBg) - 40, tvH), nil)
    self.rewardTv:setPosition(ccp(20, 0))
    self.rewardTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    rewardShowBg:addChild(self.rewardTv, 2)
    self.rewardTv:setMaxDisToBottomOrTop(50)  
end

function acYrjDialog:initBtns()
    if self.btnBkg and tolua.cast(self.btnBkg, "LuaCCScale9Sprite") then
        self.btnBkg:removeFromParentAndCleanup(true)
        self.btnBkg = nil
    end
    local btnBkg=G_addScale9Sp(self.bgLayer, ccp(0,0), "ac_yrj_bottomBkg.png", CCRect(110,52,1,1), CCSizeMake(G_SW,120), {anchorCcp=ccp(0,0), childNum=3} )
    self.btnBkg = btnBkg

    local acVo = acYrjVoApi:getAcVo()

    local leftChallengNum = acVo.challengeTime_left or 0
    -- 剩余挑战次数、加号
    local addNode = CCNode:create()
    addNode:setAnchorPoint(ccp(0.5,0.5))
    addNode:setPosition(G_SW/2, 25)
    btnBkg:addChild(addNode)

    local nodeW = 0
    local descLb1 = G_addLb(addNode, ccp(0, 0), getlocal("ac_yrj_lb_leftChallengeNum", {leftChallengNum}), G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})
    nodeW = nodeW + G_getW(descLb1) + 5

    local function buyGift()
        acYrjVoApi:showGiftBuyDialog(self.layerNum+1)
    end
    local addbtn = G_addBtn(addNode, self.layerNum, ccp(nodeW, 0), "", "newUI_plusBtn.png", "newUI_plusBtn.png", buyGift, {anchorCcp=ccp(0, 0.5), touchNum=4})
    nodeW = nodeW + G_getW(addbtn)
    addNode:setContentSize(CCSizeMake(nodeW,1))

    -- 礼包购买入口
    local giftBtn = G_addBtn(btnBkg, self.layerNum, ccp(G_getW(btnBkg)-10, G_getH(btnBkg)/2), "", "ac_yrj_chargeEnter"..self.verStr..".png", "ac_yrj_chargeEnter"..self.verStr..".png", buyGift, {anchorCcp=ccp(1, 0.5), touchNum=4})
    local showGiftId, rewardBeginIndex = acYrjVoApi:getFirstShowGiftId()
	if rewardBeginIndex > 0 then
		G_addSp(giftBtn, ccp(G_getW(giftBtn)-25,G_getH(giftBtn)-15), "newNumBg.png", {anchorCcp=ccp(0.5,0.5)})
	end

    -- 按钮部分
    local needRestart = acYrjVoApi:checkNeedRestart()

    local btnY = 75
    local function restart()
        self:selectRewardType()
    end

    local function continue()
        self:openDrawDialog()
    end
    if needRestart == true then
        -- 进入挑战
        G_addBtn(btnBkg, self.layerNum, ccp(G_SW/2, btnY), getlocal("ac_yrj_lb_beginChallenge"), "newUI_btn4.png", "newUI_btn4.png", restart, {anchorCcp=ccp(0.5, 0.5), touchNum=4})
    else
        -- 重新开始
        local btnRestart = G_addBtn(btnBkg, self.layerNum, ccp(G_SW/2 - 130, btnY), getlocal("signAgainBtn"), "newUI_btn5.png", "newUI_btn5.png", restart, {anchorCcp=ccp(0.5, 0.5), touchNum=4})
        -- 继续挑战
        local btnContinue = G_addBtn(btnBkg, self.layerNum, ccp(G_SW/2 + 130, btnY), getlocal("ac_xytz_btn_continue"), "newUI_btn4.png", "newUI_btn4.png", continue, {anchorCcp=ccp(0.5, 0.5), touchNum=4})
    end

end

-- 抽奖界面
function acYrjDialog:openDrawDialog()
    local function refreshCallFunc()
        if self:checkCanRefresh() == true then
            self:initBtns()
            self:refreshRewardShow()
        end
    end
    acYrjVoApi:showDrawDialog(self.layerNum, refreshCallFunc)
end

-- 刷新奖池奖励的展示
function acYrjDialog:refreshRewardShow()
    if self and self.rewardTv and tolua.cast(self.rewardTv,"LuaCCTableView") then
        self.rewardTv:reloadData()
    end

    if self.typeTv and tolua.cast(self.typeTv, "LuaCCTableView") then
        local recordPoint=self.typeTv:getRecordPoint()
        self.typeTv:reloadData()
        self.typeTv:recoverToRecordPoint(recordPoint)
    end
end

function acYrjDialog:initChargeBar()
    local barBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-80), "ac_yrj_topBg"..self.verStr..".png", {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=3, layerNum=self.layerNum})
    -- 活动时间、i
    self:addInfoAndTimeLb(barBg)

    local lbX = 15
    local chargeCfg = acYrjVoApi:getAcCfg("charge")
    local fontSize = G_getLS(20, 18)
    local vo = acYrjVoApi:getAcVo()
    local chargeSchedule = vo.chargeSchedule or 0
    -- 一行描述
    local descLb = G_addWrapLb(barBg, ccp(lbX, G_getH(barBg) - 50), getlocal("ac_yrj_lb_desc"), fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0, 1), lbType="left", childNum = 2})

    -- 充值进度
    local schduleLb = G_addWrapLb(barBg, ccp(lbX, descLb:getPositionY()- G_getH(descLb) - 5), getlocal("ac_wnxp_rechargeValue", {chargeSchedule}), fontSize, G_getW(self.bgLayer) - 20, {fColor=G_ColorWhite, anchorCcp=ccp(0, 1), lbType="left", childNum=2})

    -- 进度条
    local proY=schduleLb:getPositionY() - G_getH(schduleLb) - 50

    if self.appear == 2 then
        local lbY = G_getLS(descLb:getPositionY()- G_getH(descLb) - 25, descLb:getPositionY()- G_getH(descLb) - 5)
        schduleLb:setPositionY(lbY)
        schduleLb:setColor(G_subTitleColor)
        proY = schduleLb:getPositionY() - G_getH(schduleLb) - 30
    end

    -- 宝箱
    local stageNum = #chargeCfg

	local maxChargeValue=chargeCfg[stageNum]
	local curChargeValue= math.min(chargeSchedule, maxChargeValue)
    local function gerNexNum(i)
        if i<1 then
            return 0
        end
        return chargeCfg[i]
    end

    local function getPer()
        local pW=100/stageNum
        local per=0
        for i=1,stageNum do
            local preNum=gerNexNum(i-1)
            local curNum=gerNexNum(i)
            
            if curChargeValue>=curNum then
                per=per+pW
            else
                per=per+(curChargeValue-preNum)/(curNum-preNum)*pW
                return per
            end
        end
        return per
    end
    local per = getPer()
    -- 进度条
    local loadingBg = CCSprite:createWithSpriteFrameName("ac_yrj_proBg.png");
    loadingBg:setAnchorPoint(ccp(0.5, 0.5));

    local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("ac_yrj_pro.png"));
    loadingProgress:setType(kCCProgressTimerTypeBar);
    loadingProgress:setMidpoint(ccp(0,0));
    loadingProgress:setBarChangeRate(ccp(1,0));
    loadingProgress:setAnchorPoint(ccp(0.5,0.5));
    loadingProgress:setPercentage(per);

    local proX = G_getW(barBg)/2
    loadingBg:setPosition(proX, proY);
    loadingProgress:setPosition(proX, proY);
    barBg:addChild(loadingBg, 2);
    barBg:addChild(loadingProgress, 3)

    -- 三个进度节点
    local perStageAddChallengeNum = 1 -- 每达到一个节点后可以增减的挑战此时
    local tagY = G_getH(loadingBg)/2
    for i = 1, stageNum, 1 do
        local tagX = G_getW(loadingBg)/stageNum * i
        local tagPic = "ac_yrj_achieveTag1"..self.verStr..".png"
        local fontColor = G_ColorWhite
        if chargeSchedule >= chargeCfg[i] then -- 已经达成的进度标识
            tagPic = "ac_yrj_achieveTag"..self.verStr..".png"
            fontColor = ccc3(254, 246, 206)
        end
        local stagePointSp = G_addSp(loadingProgress, ccp(tagX, tagY), tagPic, {anchorCcp=ccp(0.5, 0.5), childNum=1})
        local addChallengeLb = G_addLb(loadingBg, ccp(tagX, tagY + 30), getlocal("sample_build_des_07_d98", {perStageAddChallengeNum}), 20, {anchorCcp=ccp(0.5, 0.5), fColor=fontColor})
        
        local needLb = G_addLb(loadingBg, ccp(tagX, tagY - 30), chargeCfg[i], 18, {anchorCcp=ccp(0.5, 0.5), fColor=fontColor})
    end
end

function acYrjDialog:addInfoAndTimeLb(parent)
    local sy=G_getH(parent) - 25
    local fontSize = G_getLS(20, 18)
    local timeStr1 = acYrjVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(parent, ccp(G_getW(parent)/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 12})
    
    local costItem = FormatItem(acYrjVoApi:getAcCfg("cardProp"))[1]
    G_addInfoBtn(parent, self.layerNum, ccp(G_getW(parent) - 25, sy), 8, "ac_yrj_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {}, {acYrjVoApi:getAcCfg("freeNum"), costItem.name}}})
end

function acYrjDialog:tick()
    local vo=acYrjVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end
end

function acYrjDialog:update()

end

function acYrjDialog:dispose()
    G_rp("public/acYrj2022/acYrj2022Images")
    G_rj("public/acYrj2022/ac_yrj_bkg"..self.verStr..".jpg")

    if self.appear ~= 2 then
        local clownStr = "public/acYrj2022/ac_yrj_clownPic.png"
        if self.appear > 1 then
            clownStr = "public/acYrj2022/ac_yrj_clownPic_v"..self.appear..".png"
        end
        G_rj(clownStr)    
    end

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end