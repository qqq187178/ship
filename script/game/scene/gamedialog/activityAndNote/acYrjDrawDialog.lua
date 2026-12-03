-- 2022年愚人节 抽奖界面
acYrjDrawDialog=commonDialog:new()

function acYrjDrawDialog:new(callFunc)
    local nc={
    }
    nc.callFunc = callFunc
    nc.openClick = false
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acYrjDrawDialog:initTableView()
    self.verStr = ""
    self.appear = 1
    local acVo = acYrjVoApi:getAcVo()
    if acVo and acVo.appear > 1 then
        self.appear = acVo.appear
        self.verStr = "_v"..acVo.appear
    end

    self.curRewardType = acYrjVoApi:getCurRewardType() -- 当前轮选择的奖励类型
    self:initContent()
    local costItem = FormatItem(acYrjVoApi:getAcCfg("cardProp"))[1]

    -- 活动时间、i
    local sy=G_SH - 110
    local fontSize = G_getLS(20, 18)
    local timeStr1 = acYrjVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").." : "..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 12})
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 25, sy), 8, "ac_yrj_info", {anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {}, {acYrjVoApi:getAcCfg("freeNum"), costItem.name}}})

    -- 剩余挑战次数
    local acVo = acYrjVoApi:getAcVo()
    local leftChallengNum = acVo.challengeTime_left or 0
    self.leftNumLb = G_addLb(self.bgLayer, ccp(G_SW/2, 20), getlocal("ac_yrj_lb_leftChallengeNum", {leftChallengNum}), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5), childNum=4})
end

function acYrjDrawDialog:initContent()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    -- 背景
    local contentBkg = G_addSp_noPlist(self.bgLayer, "public/acYrj2022/ac_yrj_bkg2"..self.verStr..".jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1, scale=1})

    -- 奖池奖励展示
    self:initRewardContent()

    -- 底部按钮
    self:initBtns()

end

-- 重新挑战
function acYrjDrawDialog:selectRewardType()
    -- 挑战次数不足
    local leftRoundNum = acYrjVoApi:getCurLeftRoundNum()
    if leftRoundNum <= 0 then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("medal_fuben_num_not_enough"),nil,self.layerNum+1)
        do return end
    end

    -- 刷新当前类型奖励的一个提示
    local tipStr = getlocal("ac_yrj_lb_restartTip2")
    local function onConfirm()
        local function reqCallback()
            local acVo = acYrjVoApi:getAcVo()
            local leftChallengNum = acVo.challengeTime_left or 0
            if self.leftNumLb and tolua.cast(self.leftNumLb, "CCLabelTTF") then
                self.leftNumLb:setString(getlocal("ac_yrj_lb_leftChallengeNum", {leftChallengNum}))
            end
            self.openClick = false
            -- 刷新奖励牌面
            local rewardPool = acYrjVoApi:getCurRPool()
            self.displayReward1 = self:getShowReward(rewardPool) -- 需要乱序展示的奖励
            self:updateUI()
        end
        acYrjVoApi:refreshRewardPool(self.curRewardType, reqCallback)
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
end

function acYrjDrawDialog:initRewardContent()
    local cardBgH = 710
    -- 奖励展示背景
    local rewardShowBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "ac_yrj_cardBkg.png", CCRect(8,8,1,1), CCSizeMake(G_SW-20, cardBgH), {anchorCcp=ccp(0.5, 0), childNum=3})
    G_addSp(self.bgLayer, ccp(G_SW/2, 0), "ac_yrj_cardBkg.png", {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=3, layerNum=self.layerNum})
    -- 卡片TV
    local vo=acYrjVoApi:getAcVo()
    
    local rewardPool = acYrjVoApi:getCurRPool()
    self.displayReward1 = self:getShowReward(rewardPool) -- 需要乱序展示的奖励

    local tvPosY = 110
    self.tvPosY = tvPosY
    self.tvH = 520
    self.tvW = G_getW(rewardShowBg)

    -- 剩余道具数量和道具消耗的提示信息
    self:refreshCostNode()


    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end

    self.tv = G_addTv(rewardShowBg, ccp(0,tvPosY), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, 1, {childNum = 2})
end

function acYrjDrawDialog:refreshCostNode()
    if self.costBg and tolua.cast(self.costBg, "LuaCCScale9Sprite") then
        self.costBg:removeFromParentAndCleanup(true)
        self.costBg = nil
    end

    self.costBg = G_addScale9Sp(self.bgLayer, ccp(0, self.tvPosY + self.tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW,160), {anchorCcp=ccp(0, 0), childNum=3, opacity=0} )
    
    local vo = acYrjVoApi:getAcVo()
    local itemIconSize = 40
    local curGemCount = playerVoApi:getGems()

    local iconX = G_getW(self.costBg) - 110
    local itemNodeY = G_getH(self.costBg) - 25

    -- 剩余钻石数量
    local gemIcon=G_addSp(self.costBg, ccp(iconX, itemNodeY), "IconGold.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
    gemIcon:setScale(itemIconSize/G_getH(gemIcon))
    local gemLb=G_addLb(self.costBg, ccp(iconX + itemIconSize/2 + 5, itemNodeY), "x"..FormatNumber(curGemCount), G_getLS(20, 16), {anchorCcp=ccp(0,0.5), childNum=2})

    -- 剩余活动道具数量
    itemNodeY = itemNodeY - itemIconSize
    local itemCfg = acYrjVoApi:getAcCfg("cardProp")
    local costItemInfo = FormatItem(itemCfg)[1]
    local curAcItemNum = acYrjVoApi:getAcItemNum(costItemInfo.type, costItemInfo.key)
    local itemIcon = G_getItemIcon(costItemInfo,itemIconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    if itemIcon then
        itemIcon:setAnchorPoint(ccp(0.5, 0.5))
        itemIcon:setPosition(gemIcon:getPositionX(), itemNodeY)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-2)
        self.costBg:addChild(itemIcon)
    end
    local itemNumLb = G_addLb(self.costBg, ccp(gemLb:getPositionX(), itemNodeY), "x"..FormatNumber(curAcItemNum), G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})

    -- 奖励消耗提示
    local costInfo, needNum, leftItemNum = acYrjVoApi:getCurCostItemInfo() -- 当前抽奖消耗的是什么
    local costNode = CCNode:create()
    costNode:setAnchorPoint(ccp(0.5,0.5))

    local nodeW = 0
    if costInfo.type == "u" and costInfo.key == "gem" and needNum <= 0 then
        local descLb1 = G_addLb(costNode, ccp(nodeW, 0), getlocal("ac_yrj_lb_costDesc", {getlocal("daily_lotto_tip_2")}), G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})
        nodeW = nodeW + G_getW(descLb1)
    else
        local descLb1 = G_addLb(costNode, ccp(nodeW, 0), getlocal("ac_yrj_lb_costDesc", {needNum}), G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})
        if needNum > leftItemNum then
            descLb1:setColor(G_ColorRed)
        end
        nodeW = nodeW + G_getW(descLb1) + 5
    
        local iconSize = 50
        local icon = G_getItemIcon(costInfo,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        if icon then
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(nodeW, 0)
            costNode:addChild(icon)
            nodeW = nodeW + iconSize + 5
        end
    end

    costNode:setContentSize(CCSizeMake(nodeW,1))
    costNode:setPosition(G_getW(self.costBg)/2, G_getH(self.costBg) - 125)
    self.costBg:addChild(costNode)

    if self.callFunc then
        self.callFunc()
    end
end

function acYrjDrawDialog:getShowReward(rewardTb) -- 乱序奖励
    local tmpTb = {}
    local tbCopy = G_clone(rewardTb)

    local tmp, index
	for i=1, #tbCopy do
		index = math.random(i, #tbCopy)
		if i ~= index then
			tmp = tbCopy[index]
			tbCopy[index] = tbCopy[i]
			tbCopy[i] = tmp
		end
	end

    for i = 1, #tbCopy do
        table.insert(tmpTb, tbCopy[i])
    end
    return tmpTb
end

function acYrjDrawDialog:tvHandler(cell,idx,cellH)
    -- 奖励展示
    local vo=acYrjVoApi:getAcVo()
    local cardW,cardH = 141, 162

    local rowNum,columnNum = 3, 4 -- 3*4
    local sx,sy=30+cardW*0.5, cellH-cardH*0.5
    self.cardList = {}
    self.posTb = {}
    
    local function getPosTb(i,j)
        return ccp(sx+(j-1)*cardW, sy-cardH*(i-1))
    end
    for i=1,rowNum do
        for j=1,columnNum do
            self:getCard(cell, getPosTb(i,j), i, j)
        end
    end
end

-- 每张卡片的信息
function acYrjDrawDialog:getCard(bkg, pos, i, j)
    local columnNum = 4

    local vo=acYrjVoApi:getAcVo()
    local cardIndex = (i - 1) * columnNum + j

    local cardStatus, rewardIdx, cardSide = acYrjVoApi:getCardStatus(cardIndex)
    local function clkCard()
        self:clickCard(cardIndex)
    end

    local isNew = acYrjVoApi:checkIsNewTurn()
    local cardPic

    if cardSide == 1 or (isNew and self.openClick == false) then -- 翻开的
        cardPic="ac_yrj_cardBg2"..self.verStr..".png"
    else
        cardPic="ac_yrj_cardBg1"..self.verStr..".png" -- 没翻过的
    end

    local cardSp = G_addSp(bkg, pos, cardPic, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=clkCard, tag=1000 + cardIndex, childNum = 2})
    local freeBg = G_addSp(cardSp, ccp(G_getW(cardSp)/2, 45), "ac_yrj_freeLbBg.png", {anchorCcp=ccp(0.5, 1), tag=100})
    local freeLb = G_addLb(freeBg, getCenterPoint(freeBg), getlocal("daily_lotto_tip_2"), 16, {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=G_ColorGreenNew})
    if cardSide == 0 and rewardIdx > 0 then -- 之前翻过
        freeBg:setPositionX(G_getW(cardSp)/2)
    else
        freeBg:setPositionX(99999)
    end

    table.insert(self.cardList, cardSp)
    table.insert(self.posTb, pos)
    

    local rewardItem = nil
    if isNew == true and self.openClick == false then
        rewardItem = self.displayReward1[cardIndex]
    elseif cardSide == 1 and rewardIdx > 0 then
        rewardItem = acYrjVoApi:getItemByIndex(rewardIdx)
    else
        cardSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    end
    if ((isNew == true and self.openClick == false) or cardSide == 1) and rewardItem then
        local iconSize = 80
        local bgSize = 80
        if rewardItem.type == "p" and propCfg["p"..rewardItem.id] then
            local pCfg = propCfg["p"..rewardItem.id]
            if pCfg.useGetHero then
                iconSize = bgSize - 10
            end
        end
        local iconSp, iconScale = G_getItemIcon(rewardItem, iconSize, true, self.layerNum + 1, nil, nil,nil,nil,nil,nil,bgSize)
        iconSp:setAnchorPoint(ccp(0.5, 0.5))
        iconSp:setPosition(cardSp:getContentSize().width / 2, cardSp:getContentSize().height / 2)
        iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        iconSp:setTag(11)
        cardSp:addChild(iconSp)
        if rewardItem.type=="p" then
            G_showPropDetail2(rewardItem.key,iconSp,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-9)--宝箱
        end
        local numLabel = G_addLb(iconSp, ccp(G_getW(iconSp) - 5, 5), "x"..FormatNumber(rewardItem.num), 16/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
    end
end

function acYrjDrawDialog:clickCard(cardIndex)
    local vo=acYrjVoApi:getAcVo()
    local itemNum = vo.p
    local cardStatus, rewardIdx = acYrjVoApi:getCardStatus(cardIndex)
    local cardData = acYrjVoApi:getCardData(cardIndex)

    -- 没翻过牌并且没点过开始按钮
    if self.openClick == false and acYrjVoApi:checkIsNewTurn() == true then
        local tipStr = getlocal("ac_yrj_lb_restartTip3")
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,30)
        do return end
    end

    if cardData[3] == 0 then -- 没领过奖励的牌
        local costInfo, needNum, leftItemNum = acYrjVoApi:getCurCostItemInfo() -- 当前抽奖消耗的是什么

        local function turnCard()
            self:turnCardFunc(cardIndex, costInfo, needNum)
        end

        local tipStr = getlocal("ac_yrj_lb_restartTip4",{needNum, costInfo.name})
        local rIndex = math.floor(cardData[1])
        if rIndex and rIndex > 0 then -- 至少翻开过一次的，不需要再次消耗
            turnCard()
        else
            if costInfo.type == "u" and costInfo.key == "gem" then
                if needNum > 0 then
                    -- G_checkGem(leftItemNum, tipStr,self.layerNum,turnCard)
                    acYrjVoApi:showDailyPrompt(needNum, self.layerNum + 2, tipStr, "yrj_lotteryCost1", turnCard)
                else
                    turnCard()
                end
            elseif costInfo.type == "fd" then
                if needNum > leftItemNum then
                    tipStr = getlocal("ac_gpsj_lb8", {costInfo.name})
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+2)
                else
                    -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),turnCard,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
                    turnCard()
                end
            end            
        end
    end
end

-- 找到上次翻开的是哪张牌
function acYrjDrawDialog:getLastOpenCard(cardData)
    local index
    if cardData then
        for k, v in pairs(cardData) do
            if v[2] == 1 and v[3] == 0 then
                index = k
                do break end
            end
        end
    end
    return index
end

-- 翻卡片
function acYrjDrawDialog:turnCardFunc(cardIndex, costInfo, needNum)
    local originPool = acYrjVoApi:getCurRPool_origin()
    local oldCardData = acYrjVoApi:getCardData()
    -- 找到当前翻开的没领奖的另一张牌
    local lastCardIndex = self:getLastOpenCard(oldCardData)

    local function requestCallBack(sData)
        self:refreshCostNode()
        if sData then
            -- if costInfo.type == "u" and costInfo.key == "gem" and needNum > 0 then
            --     playerVoApi:setGems(playerVoApi:getGems()-needNum)
            -- end

            local cardInfo = acYrjVoApi:getCardData(cardIndex)
            local rIndex = math.floor(cardInfo[1])
            local rData = originPool[rIndex] -- 翻到的奖励信息
            local cardSp = self.cardList[cardIndex]
            local lastCardSp = self.cardList[lastCardIndex]

            if cardInfo[3] == 1 then -- 领过奖的状态
                local function endFunc()
                    if cardSp and lastCardSp then
                        self:turnCardEff(cardSp)
                        self:turnCardEff(lastCardSp)
                    end
                    if rData then
                        FormatItem2(rData, true, true)
                    end

                    -- local reward=FormatItem(rData)
                    -- for m,n in pairs(reward) do
                    --     G_addPlayerAward(n.type,n.key,n.id,n.num,nil,true)
                    -- end 
                    -- G_showRewardTip(reward,true,nil,nil,nil,bgLayer)
                end
                self:turnAction(cardSp, true, endFunc)
            else -- 翻牌失败的状态
                -- 翻到正面再刷新
                local function endFunc()
                    if lastCardSp then -- 上次翻开过一张没领奖的牌
                        self:turnAction(cardSp, false)
                        self:turnAction(lastCardSp, false)
                    end
                end
                self:turnAction(cardSp, true, endFunc)
            end

        end
    end

    acYrjVoApi:turnCard(cardIndex, requestCallBack)
end

function acYrjDrawDialog:turnCardEff(cardSp)
    local effSp = G_addOneEff(cardSp, getCenterPoint(cardSp), 9, "ac_yrjEff_", {delay = 0.1, isOne=true, childNum=1, scale=1, startIdx=0})
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
end

function acYrjDrawDialog:updateUI()
    local acVo = acYrjVoApi:getAcVo()
    if acVo ~= nil then
        if self ~= nil and self.tv ~= nil then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end

        -- 刷新按钮
        self:initBtns()

        -- 刷新道具信息
        self:refreshCostNode()
    end
end

function acYrjDrawDialog:initBtns()
    if self.btnBkg and tolua.cast(self.btnBkg, "LuaCCScale9Sprite") then
        self.btnBkg:removeFromParentAndCleanup(true)
        self.btnBkg = nil
    end
    local btnBkg=G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW,110), {anchorCcp=ccp(0,0), childNum=3, opacity=0} )
    self.btnBkg = btnBkg

    -- 按钮部分
    local isNewTurn = acYrjVoApi:checkIsNewTurn()

    local btnY = 60
    local function beginDraw()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self.openClick = true
        -- 牌面全部转到背面的一个动画
        self:showStartEff()
        self:initBtns()
    end

    local function restart()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:selectRewardType()
    end

    if isNewTurn == true and self.openClick == false then
        -- 开始挑战
        G_addBtn(btnBkg, self.layerNum, ccp(G_SW/2, btnY), getlocal("ac_yrj_lb_startChallenge"), "newUI_btn4.png", "newUI_btn4.png", beginDraw, {anchorCcp=ccp(0.5, 0.5), touchNum=4})
    else
        -- 重新挑战
        G_addBtn(btnBkg, self.layerNum, ccp(G_SW/2, btnY), getlocal("ac_yrj_lb_restartChallenge"), "newUI_btn5.png", "newUI_btn5.png", restart, {anchorCcp=ccp(0.5, 0.5), touchNum=4})
    end

    -- 返回按钮
    local function backFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    G_addBtn(btnBkg, self.layerNum, ccp(35, G_getH(btnBkg)/2), "", "ac_yrj_btnBack.png", "ac_yrj_btnBack.png", backFunc, {anchorCcp=ccp(0, 0.5), touchNum=4})
end

-- 打乱牌面的一个动画
function acYrjDrawDialog:showStartEff()
    if self.maskSp == nil then
        self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
        self.maskSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
        self.maskSp:setAnchorPoint(ccp(0, 0))
        self.maskSp:setPosition(0, 0)
        self.maskSp:setTouchPriority(-(self.layerNum - 1) * 20 - 11)
        self.maskSp:setOpacity(0)
        self.bgLayer:addChild(self.maskSp, 3)
    else
        do return end
    end
    
    if self.cardList then
        local totalCardNum = acYrjVoApi:getAcCfg("cardNum")


        local function lastOneFinish()
            -- 移除动画遮罩
            local function removeFunc()
                if self and self.bgLayer then
                    self.maskSp:removeFromParentAndCleanup(true)
                    self.maskSp = nil
                end
            end

            -- 各个位置的牌还原
            local removeCall = CCCallFunc:create(removeFunc)

            local delayTime = 0.01
            for i = 1, SizeOfTable(self.cardList)/2 do
                local delay1 = CCDelayTime:create(i * delayTime)
                for i1 = 1, 2, 1 do
                    local posIndex = (i - 1) * 2 + i1
                    local move2 = CCMoveTo:create(0.2, ccp(self.posTb[posIndex].x, self.posTb[posIndex].y))
                    self.cardList[posIndex]:runAction(G_getActionSequence({delay1, move2, (posIndex == totalCardNum and removeCall or nil)}))
                end
            end
        end
        local callFunc = CCCallFunc:create(lastOneFinish)
        -- 所有牌移到中间
        for k, v in pairs(self.cardList) do
            self:turnAction(v, false)
            local delayTime1 = 0.1
            local delay = CCDelayTime:create(delayTime1)
            local move1 = CCMoveTo:create(0.4, ccp(G_SW / 2, (self.tvH - 200)/2))
            v:runAction(G_getActionSequence({move1, delay, (k == totalCardNum and callFunc or nil)}))
        end 
    end
end

-- 卡片翻转的动画 flag = true 翻到正面 flag = false 翻到反面
function acYrjDrawDialog:turnAction(cardSp, flag, endFunc)
    local cardIndex = cardSp:getTag() - 1000
    -- self:showFreeLb(cardIndex, true)

    if flag == true then
        cardSp:setTouchPriority(0)
    else
        cardSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    end
    local acVo = acYrjVoApi:getAcVo()
    local iconSize = 80
    local bgSize = 80
    
    local function onFlipHandler()
        
        local tmpFlag = (flag == true) and 2 or 1 -- 2 正面 1 反面

        local cardPic = "ac_yrj_cardBg"..tmpFlag..(self.verStr)..".png"
        
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(cardPic)
        cardSp:setDisplayFrame(frame)
        
        local iconSp = tolua.cast(cardSp:getChildByTag(11), "LuaCCSprite")
        if G_checkIsSameNumber(tmpFlag, 2) then -- 翻开，显示奖励
            cardSp:setTouchPriority(0)
            if iconSp == nil then
                local rewardItem = acYrjVoApi:getCardAwardByIndex(cardIndex)
                if rewardItem then
                    if rewardItem.type == "p" and propCfg["p"..rewardItem.id] then
                        local pCfg = propCfg["p"..rewardItem.id]
                        if pCfg.useGetHero then
                            iconSize = bgSize - 10
                        end
                    end
                    local iconSp, iconScale = G_getItemIcon(rewardItem, iconSize, true, self.layerNum + 1, nil, nil,nil,nil,nil,nil,bgSize)
                    iconSp:setAnchorPoint(ccp(0.5, 0.5))
                    iconSp:setPosition(cardSp:getContentSize().width/2, cardSp:getContentSize().height/2)
                    iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
                    iconSp:setTag(11)
                    cardSp:addChild(iconSp)

                    if rewardItem.type=="p" then
                        G_showPropDetail2(rewardItem.key,iconSp,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-9)--宝箱
                    end
                    local numLabel = G_addLb(iconSp, ccp(G_getW(iconSp) - 5, 5), "x"..FormatNumber(rewardItem.num), 16/iconScale, {anchorCcp=ccp(1, 0), childNum=1})
                end
            end
            self:showFreeLb(cardIndex, true)
        else
            cardSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            if iconSp then
                iconSp:removeFromParentAndCleanup(true)
                iconSp = nil
            end
            self:showFreeLb(cardIndex)
        end
        
        local acArr = CCArray:create()
        local acScale = CCScaleTo:create(0.3, 1, 1)
        acArr:addObject(acScale)
        local seq = CCSequence:create(acArr)
        cardSp:runAction(seq)
    end
    
    local callFunc = CCCallFunc:create(onFlipHandler)
    local delay = CCDelayTime:create(0.8)
    local acArr = CCArray:create()
    local acScale = CCScaleTo:create(0.3, 0, 1)
    acArr:addObject(acScale)
    acArr:addObject(callFunc)
    if endFunc then
        local delay1 = CCDelayTime:create(1)
        local endCallBack = CCCallFunc:create(endFunc)
        acArr:addObject(delay1)
        acArr:addObject(endCallBack)
    end
    local seq = CCSequence:create(acArr)
    cardSp:runAction(seq)
end

function acYrjDrawDialog:showFreeLb(cardIndex, forceHide)
    local cardSp = self.cardList[cardIndex]
    -- 免费的标签
    local freeBg = cardSp:getChildByTag(100)
    local cardData = acYrjVoApi:getCardData(cardIndex)
    if freeBg and tolua.cast(freeBg, "LuaCCSprite") then
        if forceHide == true then
            freeBg:setPositionX(99999)
        else
            if cardData then
                local rIndex = math.floor(cardData[1])
                if cardData[2] == 0 and rIndex > 0 then -- 之前翻过
                    freeBg:setPositionX(G_getW(cardSp)/2)
                else
                    freeBg:setPositionX(99999)
                end
            end
        end
    end
end

function acYrjDrawDialog:tick()
    local vo=acYrjVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end
end

function acYrjDrawDialog:update()

end

function acYrjDrawDialog:dispose()
    self.layerNum = nil
    G_rj("public/acYrj2022/ac_yrj_bkg2"..self.verStr..".jpg")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end