-- 幸运骰子
acXytzDialog=commonDialog:new()

function acXytzDialog:new()
    local nc={
    
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acXytz/acXytzImages")
    G_ap("public/acXytz/acXytzEffImages")
    G_ap("public/acXytz/acXytzEffImages2")
    G_ap("public/vipShop2Images")

    return nc
end

function acXytzDialog:dispose()
    G_rp("public/acXytz/acXytzImages")
    G_rp("public/acXytz/acXytzEffImages")
    G_rp("public/acXytz/acXytzEffImages2")
    G_rp("public/vipShop2Images")
    G_rj("public/acXytz/ac_xytz_bkg.jpg")
    G_rj("public/acXytz/ac_xytz_win.png")
    self.layerNum = nil
    self.dice1Num = nil
    self.dice2Num = nil
    self.rereshNode = nil
    self.resultArrow = nil
    self.resultLb = nil
    self.stageW = nil
    self.stageInterval = nil
    self.arrowBeginPos = nil
    self.resultContainer = nil
    self.diceY = nil
    self.lightMaskTb = nil
    self.refreshTime = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acXytzDialog:initTableView()
    self.refreshTime=base.serverTime

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local function refreshFunc()
        if self:checkCanRefresh() == true then
            self:initContent()
        end
    end
    -- 活动数据初始化
    acXytzVoApi:requestInitData(refreshFunc)

end

function acXytzDialog:initContent()
    if self.bgLayer == nil then
        do return end
    end
    local sy=G_SH-115
    local fontSize = G_getLS(20, 18)
    self:initBanner()

    -- 活动时间
    local timeStr1 = acXytzVoApi:getTimeStr()
    local timeLabel1 = G_addWrapLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2, sy), getlocal("activity_timeLabel").."\n"..timeStr1, fontSize, G_getW(self.bgLayer) - 20, {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum = 12})
    
    local vo = acXytzVoApi:getAcVo()
    -- i
    local strKey = "ac_xytz_info"
    if base.harmonyversion == 1 then
        strKey = "sh_ac_xytz_info"
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 25, sy), 6, strKey, {childNum=12, btnPic="new_info_btn.png", btnPicDown="new_info_btn_down.png", anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {}, {}, {acXytzVoApi:getAcCfg("turns")}}})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.deviation = G_is5x(0, 80) -- 低分辨率的高度上的适配


    -- 活动主体内容
    self:initMainContent()

    -- 两个骰子
    local acVo = acXytzVoApi:getAcVo()
    local diceValueTb = acXytzVoApi:getCurDiceValueTb() -- 两个骰子的值
    self.diceY = G_SH - 800 + self.deviation

    if self.dice1Num==nil and self.dice2Num==nil then
        self.dice1Num,self.dice2Num = diceValueTb[1], diceValueTb[2]
    end
    local dice1Pic, dice2Pic
    if self.dice1Num == 0 and self.dice2Num == 0 then
        dice1Pic, dice2Pic = "ac_xytz_dice2.png", "ac_xytz_dice4.png"
    else
        dice1Pic = "ac_xytz_dice"..self.dice1Num..".png"
        dice2Pic = "ac_xytz_dice"..self.dice2Num..".png"
    end

    self.dice1Sp=CCSprite:createWithSpriteFrameName(dice1Pic)
    self.dice1Sp:setAnchorPoint(ccp(0.5,0.5))
    self.dice1Sp:setPosition(ccp(G_SW/2 - 150, self.diceY))
    self.bgLayer:addChild(self.dice1Sp,2)
    self.dice2Sp=CCSprite:createWithSpriteFrameName(dice2Pic)
    self.dice2Sp:setAnchorPoint(ccp(0.5,0.5))
    self.dice2Sp:setPosition(ccp(G_SW/2 + 150, self.diceY))
    self.bgLayer:addChild(self.dice2Sp,2)


    -- 审核文字提示
    if base.harmonyversion == 1 then
        local rewardData = G_getShenHeAward("default")
        local rewardName = FormatItem(rewardData)[1].name
        G_addWrapLb(self.bgLayer, ccp(G_SW/2, self.diceY - 140), getlocal("sh_ac_xytz_prompt1", {rewardName}), G_getLS(20, 16), G_SW - 10, {anchorCcp=ccp(0.5, 0), lbType="center", childNum = 2})    
    end

end

-- banner
function acXytzDialog:initBanner()
    local bannerBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5,G_SH - 150), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 70), {anchorCcp=ccp(0.5, 0), childNum=2})
    bannerBkg:setOpacity(0)
end

-- 主体内容
function acXytzDialog:initMainContent()
    local tvY = 5
    local cellH = G_SH - 80
    self.stageW = 32
    self.stageInterval = 3
    self.lightMaskTb ={} -- 渐入渐出的小提示块
    
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, tvY), nil, CCSizeMake(G_SW, cellH), callFun, callFun2, cellH, len)
    self:initRefreshNode() -- 刷新奖励部分
    self:initResultNode() -- 结果展示

    -- 胜利||失败的结果展示
    local function playDelayEnd()
        self:playResult()
    end
    playDelayEnd()

    -- 奖励预览按钮
    local function showPreviewHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acXytzVoApi:showRewardPreviewSD(self.layerNum, self, getlocal("acjbtb_view_title"))
    end

    local preBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW - 70, G_SH - 360 + self.deviation), "", "ac_xytz_btnRefresh.png", "ac_xytz_btnRefresh.png", showPreviewHandler, {anchorCcp=ccp(1, 0.5), touchNum = 2, childNum = 2})

    -- 按钮
    self:initBtns()
end

-- 刷新奖励的节点
function acXytzDialog:initRefreshNode()
    local acVo = acXytzVoApi:getAcVo()
    local refreshCost = acXytzVoApi:getAcCfg("refreshCost")
    local hasFreeRefreshTime = acVo.freeRefreshNum >= 1
    local refreshCostGem = (hasFreeRefreshTime == true) and 0 or refreshCost
    local leftRefreshTime = acVo.leftRefreshTime -- 本日已经刷新的次数
    local hasFreeThrowTime = acXytzVoApi:checkHasFreeThrowTime()
    local refreshLimit = acXytzVoApi:getAcCfg("refreshNums") -- 刷新次数上限

    if self.rereshNode ~= nil and tolua.cast(self.rereshNode, "CCNode") then
        self.rereshNode:removeFromParentAndCleanup(true)
        self.rereshNode = nil
    end

    local preBtnY = G_SH - 360 + self.deviation
    -- 奖励刷新部分
    local rereshNode = CCNode:create()
    rereshNode:setAnchorPoint(ccp(0.5, 0.5))
    rereshNode:setPosition(ccp(G_SW / 2, preBtnY))
    self.bgLayer:addChild(rereshNode, 2)
    self.rereshNode = rereshNode
    
    local nodeWidth = 0

    -- 说明按钮（问号）
    local descBtn = G_addInfoBtn(rereshNode, self.layerNum, ccp(0, 0), 1, "ac_xytz_questionMark_info", {childNum=1, btnPic="ac_xytz_questionMark.png", btnPicDown="ac_xytz_questionMark.png", anchorCcp=ccp(0, 0.5), paramTb={{acXytzVoApi:getAcCfg("refreshNums")}}, touchNum=2})
    nodeWidth = nodeWidth + G_getW(descBtn)

    -- 本日剩余刷新次数
    local leftTimeb = G_addLb(rereshNode, ccp(G_getW(descBtn), 0), getlocal("ac_xytz_lb_leftRefreshTime", {leftRefreshTime, refreshLimit}), G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})
    nodeWidth = nodeWidth + G_getW(leftTimeb) + 10
    if hasFreeThrowTime == true then -- 当前轮还没投过骰子
        -- 按钮
        local function refreshHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:refreshRewardPool(refreshCostGem)
        end
        local refreshBtn, refreshMenu = G_addBtn(rereshNode, self.layerNum, ccp(nodeWidth, 0), "", "vipshop2_btn.png", "vipshop2_btn.png", refreshHandler, {anchorCcp=ccp(0, 0.5), touchNum=2})
        if leftRefreshTime <= 0 then
            refreshBtn:setEnabled(false)
        end
        -- 钻石消耗数量展示

        if refreshCostGem > 0 then -- 要花钻石
            local costLb = G_addLb(refreshBtn, getCenterPoint(refreshBtn), refreshCostGem, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})
            local gemSp = G_addSp(refreshBtn, getCenterPoint(refreshBtn), "IconGold.png", {anchorCcp=ccp(1, 0.5)})
        else -- 免费
            G_addLb(refreshBtn, getCenterPoint(refreshBtn), getlocal("daily_lotto_tip_2"), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5)})
        end
        nodeWidth = nodeWidth + G_getW(refreshBtn)
    end
    
    rereshNode:setContentSize(CCSizeMake(nodeWidth, 1))
end

-- 更新结果箭头对应的位置（移动的那个箭头和文字）
function acXytzDialog:initResultNode()
    if self.resultContainer ~= nil and tolua.cast(self.resultContainer, "LuaCCScale9Sprite") then
        self.resultContainer:removeFromParentAndCleanup(true)
        self.resultContainer = nil
    end

    local resultContainer = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH - 545 + self.deviation), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 70), {anchorCcp=ccp(0.5, 0), childNum=2, opacity=0})
    self.resultContainer = resultContainer

    local arrowY = 0
    -- 当前扔出来的值
    local diceValueTb, curValue = acXytzVoApi:getCurDiceValueTb()
    local winFlag = acXytzVoApi:checkCurStageIsWin()

    local arrowBeginX = 112
    self.arrowBeginPos = ccp(arrowBeginX, arrowY) -- 指针移动的起始点
    local posIndex
    local lbStr = ""
    if curValue == 0 or winFlag == 0 then -- 本轮还没投过或者失败了
        lbStr = "0"
        posIndex = 0
    else
        lbStr = tostring(curValue)
        posIndex = curValue
    end

    local nodeX = posIndex == 0 and arrowBeginX or (arrowBeginX + (curValue-1) * (self.stageW + self.stageInterval) + self.stageW/2)
    -- 投掷的结果值、胜利||失败的体现
    local arrowSp = G_addSp(resultContainer, ccp(nodeX, arrowY), "ac_xytz_arrow1.png", {anchorCcp=ccp(0.5, 0)})
    local resultLb = G_addLb(arrowSp, ccp(G_getW(arrowSp)/2, G_getH(arrowSp)), lbStr, G_getLS(20, 16), {anchorCcp=ccp(0.5, 0)})

    self.resultLb = resultLb
    self.resultArrow = arrowSp
end

function acXytzDialog:tvHandler(cell,idx,cellH)
    -- 数据
    local acVo = acXytzVoApi:getAcVo()
    local rewardLen = acXytzVoApi:getMaxRewardSize()
    local spRewardIndex = acXytzVoApi:getSpecialShowRewardIndex()

    local cellW = G_SW

    local rewardRange = acXytzVoApi:getCurValueRange() -- 可领奖的区间
    local roundLimit = acXytzVoApi:getAcCfg("turns") -- 当日轮数上限
    local leftTurns = acVo.turnsNum -- 已经投掷的轮数

    -- 背景图
    local sy = 70 + self.deviation
    local bgStr = "public/acXytz/ac_xytz_bkg.jpg"
    if acVo.acCfg.version == 2 then
        bgStr = "public/acXytz/ac_xytz_bkg_v2.jpg"
    end
    local cellBg = G_addSp_noPlist(cell, bgStr, ccp(cellW*0.5, cellH + sy), {anchorCcp=ccp(0.5, 1), childNum=1})
    local bkgH = G_getH(cellBg)

    -- 顶部奖励以及对应的个奖励状态
    local iconInterval = 10
    local iconSize = 80
    local iconY = bkgH - 275
    local startX = (G_SW - (rewardLen * iconSize + (rewardLen - 1) * iconInterval))/2

    for i = 1, rewardLen, 1 do
        local rewardInfo = acXytzVoApi:getRewardInfoByIndex(i)
        if rewardInfo then
            local reward = rewardInfo.reward
            local status = rewardInfo.status
            local containerSp = G_addScale9Sp(cellBg, ccp(startX, iconY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconSize, iconSize), {anchorCcp=ccp(0, 0.5), childNum=1})
            local icon, iconScale = G_getItemIcon(reward,iconSize,true,self.layerNum,nil,nil,nil,nil,nil,true)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setPosition(getCenterPoint(containerSp))
            containerSp:addChild(icon, 1)
            containerSp:setOpacity(0)

            if status == -1 then -- 放弃的奖励的特殊展示
                local maskSp = G_addSp(containerSp, getCenterPoint(containerSp), "ac_xytz_giveUpBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
                local giveUpLb = G_addLb(maskSp, getCenterPoint(maskSp), getlocal("ac_xytz_lb_abandon"), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5)})
                giveUpLb:setRotation(-15)
            end

            if i == spRewardIndex then -- 突出展示
                local newPosY = G_getH(containerSp)/2 + 20
                icon:setPositionY(newPosY)
                local posx, posy = icon:getPosition()
                local delay = CCDelayTime:create(math.random() * 2)
                local moveto = CCMoveTo:create(0.5, ccp(posx, newPosY - 9))
                local moveback = CCMoveTo:create(0.5, ccp(posx, newPosY))
                local moveArr = CCArray:create()
                moveArr:addObject(moveto)
                moveArr:addObject(moveback)
                local moveSeq = CCSequence:create(moveArr)
                icon:runAction(CCRepeatForever:create(moveSeq))

                -- 小三角
                local trangleSp = G_addSp(containerSp, ccp(G_getW(containerSp)/2, 0), "ac_xytz_arrow.png", {anchorCcp=ccp(0.5, 0)})

                -- 道具图标上的转圈
                local flickerSp = G_addOneEff(icon, ccp(G_getW(icon)/2, G_getH(icon)/2 + 5), 10, "ac_xytz_icon_flicker_",{delay=0.1, isblend=false, childNum=2, startIdx=0})
                flickerSp:setScale(1/iconScale)
            end

            startX = startX + (iconInterval + iconSize)
        end

    end

    -- 奖励正确范围的表现
    local lineY = bkgH - 350 - 188
    local lineBeginX = (G_SW - (self.stageW*12 + self.stageInterval*11))/2

    G_addSp(cellBg, ccp(cellW/2, lineY), "ac_xytz_proBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    for i = 1, 12 do
        local lineX = lineBeginX + (i-1) * (self.stageW + self.stageInterval)
        if i >= rewardRange[1] and i <= rewardRange[2] then
            local linePic = "ac_xytz_pro.png"
            local lineSp = G_addSp(cellBg, ccp(lineX, lineY), linePic, {anchorCcp=ccp(0, 0.5), childNum=2})
            lineSp:setScaleX(self.stageW/G_getW(lineSp))
            local numX = (i == rewardRange[1]) and lineX-(self.stageW/2) or lineX+(self.stageW)+(self.stageW/2)
            if i == rewardRange[1] or i == rewardRange[2] then
                G_addLb(cellBg, ccp(numX, lineY), i, G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5)})
            end
        end

        local maskSp = G_addSp(cellBg, ccp(lineX, lineY), "ac_xytz_pro_mask.png", {anchorCcp=ccp(0, 0.5), childNum=3})
        maskSp:setOpacity(0)
        maskSp:setScaleX(self.stageW/G_getW(maskSp))
        self.lightMaskTb[i] = maskSp
    end
end

-- 奖励刷新
function acXytzDialog:refreshRewardPool(refreshCostGem)

    -- 最后一轮并且挑战过
    local acVo = acXytzVoApi:getAcVo()
    local leftTurns = acVo.turnsNum -- 已经投掷的轮数
    local curStage = acXytzVoApi:getSpecialShowRewardIndex()
    local challengeFlag = acXytzVoApi:getRewardInfoByIndex(1).hasChallenged
    if leftTurns <= 0 and acVo.status == 0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_xytz_lb_refreshGetLimit"),30)
        do return end
    end

    local function realRefresh()
        local function requestCallBack()
            if self:checkCanRefresh() == true then
                -- 钻石数量刷新
                playerVoApi:setGems(playerVoApi:getGems()-refreshCostGem)

                -- 刷新节点
                self:initRefreshNode()

                -- 界面刷新
                self:updateUI()
            end
        end
        local useGemFlag = refreshCostGem > 0 and 1 or 0
        acXytzVoApi:resetReward(requestCallBack, useGemFlag)
    end
    if refreshCostGem <= 0 then
        realRefresh()
    else
        G_checkGem(refreshCostGem,getlocal("ac_xytz_lb_refreshConfirm",{refreshCostGem}),self.layerNum,realRefresh)
    end
end

-- 按钮部分
function acXytzDialog:initBtns()
    if self.btnPanel and tolua.cast(self.btnPanel, "") then
        self.btnPanel:removeFromParentAndCleanup(true)
        self.btnPanel = nil
    end

    local btnY = 65

    local acVo = acXytzVoApi:getAcVo()
    local rewardRange = acXytzVoApi:getCurValueRange() -- 可领奖的区间
    local roundLimit = acXytzVoApi:getAcCfg("turns") -- 当日轮数上限
    local leftTurns = acVo.turnsNum -- 已经投掷的轮数
    local centerX = G_SW/2
    local throwCost = acXytzVoApi:getAcCfg("gem")
    local totalStageNums = acXytzVoApi:getAcCfg("stageNums")
    local winFlag = acXytzVoApi:checkCurStageIsWin()

    self.btnPanel = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 90), {anchorCcp=ccp(0.5, 0), childNum=2, opacity=0})

    -- 当日剩余投掷轮数
    local leftRoundLb = G_addLb(self.btnPanel, ccp(G_SW/2, btnY - 50), getlocal("ac_xytz_lb_leftRound", {leftTurns, roundLimit}), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0)})

    -- 按钮
    local hasFreeThrowTime = acXytzVoApi:checkHasFreeThrowTime() -- 当前阶段是不是有免费投掷次数

    if leftTurns <= 0 and acVo.status == 0 then -- 轮数达到上限
        G_addLb(self.btnPanel, ccp(G_SW/2, btnY), getlocal("upperTen"), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5)})
    else
        -- 扔骰子
        local function throwHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function throwDice()
                local function throwCallBack()
                    -- 更新扔出来的两个骰子的值
                    local diceValueTb = acXytzVoApi:getCurDiceValueTb()
                    self.dice1Num, self.dice2Num = diceValueTb[1], diceValueTb[2]
                    
                    -- 更新钻石数量
                    if hasFreeThrowTime == false then
                        playerVoApi:setGems(playerVoApi:getGems()-throwCost)
                    end
                    
                    -- 刷新节点
                    self:initRefreshNode()

                    -- 动画
                    if self.resultPanel ~= nil then
                        self.resultPanel:removeFromParentAndCleanup(true)
                        self.resultPanel = nil
                    end

                    -- 按钮
                    self:setBtnStates(false)

                    -- 动画
                    self:dicePlayTick()

                end

                acXytzVoApi:throwDice(throwCallBack, hasFreeThrowTime)
            end

            if hasFreeThrowTime == true then
                throwDice()
            else
                local tipStr = getlocal("ac_xytz_lb_throwCostConfirm", {throwCost})
                if base.harmonyversion == 1 then
                    tipStr = getlocal("sh_ac_xytz_lb_throwCostConfirm", {throwCost, 1, 1})
                end
                acXytzVoApi:showDailyPrompt(throwCost, self.layerNum, tipStr, "xytz_lotteryCost", throwDice)
            end
        end

        -- 领奖励
        local function getRewardHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function getCallBack()

                if self:checkCanRefresh() == true then
                    self:initRefreshNode()

                    self:updateUI()
    
                    if self.resultPanel ~= nil then
                        self.resultPanel:removeFromParentAndCleanup(true)
                        self.resultPanel = nil
                    end
                    self:initResultNode()
                end
            end

            acXytzVoApi:getReward(getCallBack)
        end

        -- 继续挑战
        local function continueHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function continueCallBack()
                if self.resultPanel ~= nil then
                    self.resultPanel:removeFromParentAndCleanup(true)
                    self.resultPanel = nil
                end
                self:initResultNode()
                self:updateUI()
            end
            acXytzVoApi:continueChallenge(continueCallBack)
        end


        -- 重新开始一轮
        local function restartHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if leftTurns <= 0 and acVo.status == 0 then -- 轮数达到上限
                if self.resultPanel ~= nil then
                    self.resultPanel:removeFromParentAndCleanup(true)
                    self.resultPanel = nil
                end
                self:initResultNode()
                self:updateUI()

                do return end
            end

            local function restartCallBack()
                self:initRefreshNode()
                if self.resultPanel ~= nil then
                    self.resultPanel:removeFromParentAndCleanup(true)
                    self.resultPanel = nil
                end
                self:initResultNode()
                self:updateUI()
            end


            local function giveUpConfirm()
                acXytzVoApi:restartChallenge(restartCallBack)
            end
            -- 放弃挑战二次确认
            smallDialog:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),giveUpConfirm,getlocal("dialog_title_prompt"),getlocal("ac_xytz_lb_giveUpConfirm"),nil,self.layerNum + 1)
        end

        local function addCostNode(parent)
            local throwCost = acXytzVoApi:getAcCfg("gem")
            local costNodeY = G_getH(parent) + 15
            local gemSp = G_addSp(parent, ccp(40, costNodeY), "IconGold.png", {anchorCcp=ccp(0, 0.5)})
            local costLb = G_addLb(parent, ccp(gemSp:getPositionX() + G_getW(gemSp) + 5, costNodeY), throwCost, G_getLS(20, 16), {anchorCcp=ccp(0, 0.5)})
        end

        local sx = 150
        if hasFreeThrowTime == true then -- 首次免费
            self.btn1 = G_addBtn(self.btnPanel, self.layerNum, ccp(centerX, btnY), getlocal("daily_lotto_tip_2"), "newUI_btn2.png", "newUI_btn2.png", throwHandler, {anchorCcp=ccp(0.5, 0.5), touchNum = 2})
        elseif winFlag == 0 then -- 没扔中
            -- 放弃挑战（重新开始一轮）
            self.btn2= G_addBtn(self.btnPanel, self.layerNum, ccp(centerX - sx, btnY), getlocal("ac_xytz_btn_giveUp"), "newUI_btn2.png", "newUI_btn2.png", restartHandler, {anchorCcp=ccp(0.5, 0.5), touchNum = 2})
            -- 再次投掷
            local throwBtnStr = getlocal("ac_xytz_btn_throwAgain")
            if base.harmonyversion == 1 then
                throwBtnStr = getlocal("sh_alienArms__getBtn", {1})
            end
            self.btn3 = G_addBtn(self.btnPanel, self.layerNum, ccp(centerX + sx, btnY), throwBtnStr, "newUI_btn1.png", "newUI_btn1.png", throwHandler, {anchorCcp=ccp(0.5, 0.5), touchNum = 2})
            addCostNode(self.btn3)
        elseif winFlag == 1 then -- 扔中了
            local curStage = acXytzVoApi:getSpecialShowRewardIndex()
            if curStage >= totalStageNums then -- 最后一个阶段的奖励
                -- 领取奖励
                self.btn4 = G_addBtn(self.btnPanel, self.layerNum, ccp(centerX, btnY), getlocal("newGiftsReward"), "newUI_btn3.png", "newUI_btn3.png", getRewardHandler, {anchorCcp=ccp(0.5, 0.5), touchNum = 2})
            else
                -- 领取奖励
                self.btn5 = G_addBtn(self.btnPanel, self.layerNum, ccp(centerX - sx, btnY), getlocal("newGiftsReward"), "newUI_btn3.png", "newUI_btn3.png", getRewardHandler, {anchorCcp=ccp(0.5, 0.5), touchNum = 2})
                -- 继续挑战
                self.btn6 = G_addBtn(self.btnPanel, self.layerNum, ccp(centerX + sx, btnY), getlocal("ac_xytz_btn_continue"), "newUI_btn1.png", "newUI_btn1.png", continueHandler, {anchorCcp=ccp(0.5, 0.5), touchNum = 2})
            end

        end
    end
end

function acXytzDialog:dicePlayTick()
	local vo=acXytzVoApi:getAcVo()
    local valueTb = acXytzVoApi:getCurDiceValueTb()
    local dice1Pic, dice2Pic
    if self.dice1Num == 0 and self.dice2Num == 0 then
        dice1Pic, dice2Pic = "ac_xytz_dice2.png", "ac_xytz_dice4.png"
    else
        dice1Pic = "ac_xytz_dice"..self.dice1Num..".png"
        dice2Pic = "ac_xytz_dice"..self.dice2Num..".png"
    end
    local beginPosX = self.arrowBeginPos.x
    local beginPosY = self.arrowBeginPos.y
    local newRange = acXytzVoApi:getCurValueRange()
    local oldRange = vo.oldRange

    local endPosIndex1 = valueTb[1]
    local endPosIndex2 = valueTb[1] + valueTb[2]
    local endPos1 = ccp(beginPosX + (endPosIndex1 - 1) * (self.stageW + self.stageInterval) + self.stageW/2, beginPosY)
    local endPos2 = ccp(beginPosX + (endPosIndex2 - 1) * (self.stageW + self.stageInterval) + self.stageW/2, beginPosY)
    local winFlag = acXytzVoApi:checkCurStageIsWin()

    local function dice2EndFunction()
        -- 第二个骰子转完之后指针再走一下，播完投中对应范围的提示之后，播放胜利||失败的动画

        self.dice2Sp:removeFromParentAndCleanup(true)
        self.dice2Sp=CCSprite:createWithSpriteFrameName(dice2Pic)
        self.dice2Sp:setAnchorPoint(ccp(0.5,0.5))
        self.dice2Sp:setPosition(ccp(G_SW/2 + 150, self.diceY))
        self.bgLayer:addChild(self.dice2Sp, 2)

        -- 指针走第二次
        local function moveEndFun2()
            self.resultArrow:setPosition(endPos2)
            self.resultLb:setString(endPosIndex2)

            -- 范围提示
            for i = 1, 12, 1 do
                if self.lightMaskTb[i] and tolua.cast(self.lightMaskTb[i], "LuaCCSprite") then

                    local showFlag = false -- 是不是需要渐入动画
                    if winFlag == 1 then
                        showFlag = (i >= newRange[1] and i <= newRange[2])
                    else
                        showFlag = (i < oldRange[1] or i > oldRange[2])
                    end
                    if showFlag == true then
                        local fadeIn = CCFadeIn:create(1)
                        local fadeOut = CCFadeOut:create(1)
                        local showActionArr = CCArray:create()
                        showActionArr:addObject(fadeIn)
                        showActionArr:addObject(fadeOut)
                        local showSeq=CCSequence:create(showActionArr)
                        self.lightMaskTb[i]:runAction(showSeq)
                    end

                end
            end
        end

        local function moveEndFun3()
            -- 胜利||失败的动画
            self:playResult()

            self:updateUI()
        end
        local mvTo=CCMoveTo:create(0.5, endPos2)
        local callFunc2=CCCallFunc:create(moveEndFun2)
        local delay=CCDelayTime:create(1)
        local callFunc3=CCCallFunc:create(moveEndFun3)
        local seq=G_getActionSequence({mvTo, callFunc2, delay, callFunc3})
        self.resultArrow:runAction(seq)

        
        -- 滑动的那个火星
        local scaleValue2 = valueTb[2]/3 -- 火星特效缩放比例
        local fireSp2 = CCSprite:createWithSpriteFrameName("ac_xytz_arrow_move_1.png")
        fireSp2:setPosition(endPos1)
        fireSp2:setScaleX(scaleValue2)
        self.resultContainer:addChild(fireSp2)

        local function fire1EndFunc()
            fireSp2:stopAllActions()
            fireSp2:removeFromParentAndCleanup(true)
        end

        local fireArr2=CCArray:create()
        for kk=1,16 do
            local nameStr="ac_xytz_arrow_move_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            fireArr2:addObject(frame)
        end
        local fireAnimation2=CCAnimation:createWithSpriteFrames(fireArr2)
        fireAnimation2:setDelayPerUnit(0.03)
        local fireActionArr2 = CCArray:create()
        fireActionArr2:addObject(CCAnimate:create(fireAnimation2))
        fireActionArr2:addObject(CCCallFunc:create(fire1EndFunc))
        local fire2Seq=CCSequence:create(fireActionArr2)
        fireSp2:runAction(fire2Seq)

    end

    -- 第二个骰子
    local function dice2Play()
        local pzArr2=CCArray:create()
        for kk=1,10 do
            local nameStr="ac_xytz_dicePlay_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr2:addObject(frame)
        end
        local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
        animation2:setDelayPerUnit(0.1)
        local actionArr2 = CCArray:create()
        actionArr2:addObject(CCAnimate:create(animation2))
        actionArr2:addObject(CCCallFunc:create(dice2EndFunction))
    
        local dice2Seq=CCSequence:create(actionArr2)
        self.dice2Sp:runAction(dice2Seq)

    end


    local function dice1EndFunction()

        self.dice1Sp:removeFromParentAndCleanup(true)
        self.dice1Sp=CCSprite:createWithSpriteFrameName(dice1Pic)
        self.dice1Sp:setAnchorPoint(ccp(0.5,0.5))
        self.dice1Sp:setPosition(ccp(G_SW/2 - 150, self.diceY))
        self.bgLayer:addChild(self.dice1Sp, 2)

        -- 指针走一下之后第二个骰子转
        self.resultArrow:setPosition(ccp(beginPosX, beginPosY)) 

        local function moveEndFun()
            self.resultArrow:setPosition(endPos1)
            self.resultLb:setString(endPosIndex1)
            dice2Play()
        end
        local mvTo=CCMoveTo:create(0.5, endPos1)
        local callFunc=CCCallFunc:create(moveEndFun)
        local seq=G_getActionSequence({mvTo, callFunc})
        self.resultArrow:runAction(seq)

        -- 滑动的那个火星
        local scaleValue = endPosIndex1/3 -- 火星特效缩放比例
        local fireSp1 = CCSprite:createWithSpriteFrameName("ac_xytz_arrow_move_1.png")
        fireSp1:setPosition(ccp(beginPosX, beginPosY))
        fireSp1:setScaleX(scaleValue)
        self.resultContainer:addChild(fireSp1)

        local function fire1EndFunc()
            fireSp1:stopAllActions()
            fireSp1:removeFromParentAndCleanup(true)
        end

        local fireArr1=CCArray:create()
        for kk=1,16 do
            local nameStr="ac_xytz_arrow_move_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            fireArr1:addObject(frame)
        end
        local fireAnimation1=CCAnimation:createWithSpriteFrames(fireArr1)
        fireAnimation1:setDelayPerUnit(0.03)
        local fireActionArr1 = CCArray:create()
        fireActionArr1:addObject(CCAnimate:create(fireAnimation1))
        fireActionArr1:addObject(CCCallFunc:create(fire1EndFunc))
        local fire1Seq=CCSequence:create(fireActionArr1)
        fireSp1:runAction(fire1Seq)
    end

    -- 第一个骰子
    local pzArr1=CCArray:create()
    for kk=1,4 do
        local nameStr="ac_xytz_dicePlay_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr1:addObject(frame)
    end
    local animation1=CCAnimation:createWithSpriteFrames(pzArr1)
    animation1:setDelayPerUnit(0.1)
    local actionArr1 = CCArray:create()
    actionArr1:addObject(CCAnimate:create(animation1))
    actionArr1:addObject(CCCallFunc:create(dice1EndFunction))
    local dice1Seq=CCSequence:create(actionArr1)
    self.dice1Sp:runAction(dice1Seq)
end

function acXytzDialog:playResult()
    local winFlag = acXytzVoApi:checkCurStageIsWin()
    local curStage = acXytzVoApi:getSpecialShowRewardIndex()
    local curReward = acXytzVoApi:getCurStageReward().reward
    local sy = 0
    local posTbCfg = {}
    local rewardLen = 6

    local iconInterval = 10
    local iconSize = 80
    local posY = 510 + self.deviation
    local startX = (G_SW - (rewardLen * iconSize + (rewardLen - 1) * iconInterval))/2

    for i = 1, 6, 1 do
        local posX = startX + (i-1)*(iconInterval + iconSize) + iconSize/2
        table.insert(posTbCfg, ccp(posX, posY - sy))
    end

    self.resultPanel = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-540+self.deviation), "BlackAlphaBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, opacity=0})
    if winFlag == 1 then -- 成功的
        local winSp = G_addSp_noPlist(self.resultPanel, "public/acXytz/ac_xytz_win.png", getCenterPoint(self.resultPanel), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addOneEff(winSp, ccp(G_getW(winSp)/2, G_getH(winSp)/2 - 50), 11, "ac_xytz_result_win1_",{delay=0.1, isblend=false, childNum=1, isOne=true, scale=2.0})
        G_addOneEff(winSp, ccp(G_getW(winSp)/2, G_getH(winSp)/2 + 40), 10, "ac_xytz_result_win2_",{delay=0.1, isblend=false, childNum=2, scale=2.0})
        G_addLb(winSp, ccp(G_getW(winSp)/2, 300), getlocal("fight_content_result_win"), G_getLS(40, 32), {anchorCcp=ccp(0.5, 0), childNum=3})
        -- 道具移动的动画

        local beginPos = posTbCfg[curStage]
        local endPos = ccp(G_getW(winSp)/2, 210)

        local itemIcon = G_getItemIcon(curReward,iconSize,nil,nil,nil,nil,nil,nil,nil,true)
        itemIcon:setPosition(beginPos)
        winSp:addChild(itemIcon, 3)

        local function moveEnd()
            
        end
        local mvTo=CCMoveTo:create(1, endPos)
        local callFunc=CCCallFunc:create(moveEnd)
        local seq=G_getActionSequence({mvTo, callFunc})
        itemIcon:runAction(seq)
    elseif winFlag == 0 then -- 失败的
        self:initResultNode()
        G_addOneEff(self.resultPanel, getCenterPoint(self.resultPanel), 10, "ac_xytz_result_lose_",{delay=0.1, isblend=false, childNum=1, startIdx=0, scale=2.0})
        G_addLb(self.resultPanel, getCenterPoint(self.resultPanel), getlocal("ac_xytz_btn_tryAgain"), G_getLS(40, 32), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    end
end

function acXytzDialog:tick()
    -- 跨天
	if acXytzVoApi:isToday()==false then
        if self.refreshTime - base.serverTime < 60 then
        else
            self.refreshTime = base.serverTime
            local function refreshFunc()
                if self:checkCanRefresh() == true then
                    self:initRefreshNode()
                    if self.resultPanel ~= nil then
                        self.resultPanel:removeFromParentAndCleanup(true)
                        self.resultPanel = nil
                    end
                    self:initResultNode()
                    self:updateUI()
                end
            end
            -- 活动数据跨天刷新
            acXytzVoApi:requestInitData(refreshFunc)
        end

	end
end

-- 更新按钮状态
function acXytzDialog:setBtnStates(enabled)
    for i = 1, 6, 1 do
        if self["btn"..i] and tolua.cast(self["btn"..i], "CCMenuItemSprite") then
            self["btn"..i]:setEnabled(false)
        end
    end
end

function acXytzDialog:updateUI()
    if self.tv then
        self.tv:reloadData()
    end
    self:initBtns()
end

function acXytzDialog:hideMainUI()

end

