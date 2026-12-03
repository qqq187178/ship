-- 活动 幸运密码 主界面
acXymmDialog=commonDialog:new()

function acXymmDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.cardInfoOld = {}

    G_ap("public/acXymm/acXymmImage")
    G_ap("public/acXymm/acXymmEffImage")
    return nc
end

function acXymmDialog:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    G_addSp_noPlist(self.bgLayer, "public/acXymm/acXymm_bkg1.jpg", ccp(G_SW/2, G_SH-75), {anchorCcp=ccp(0.5, 1), childNum=1})

    G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-105), getlocal("activity_timeLabel"), 20, {anchorCcp=ccp(0.5, 0.5),fColor=G_newColorBlue1})
    local vo=acXymmVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(G_SW*0.5,G_SH-130),timeStr,22,{anchorCcp=ccp(0.5,0.5)})

    local paramTb={nil,nil,nil,{acXymmVoApi:getCfg("refGem")}}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-120), 4, "acXymm_info",{anchorCcp=ccp(0.5,0.5), paramTb=paramTb})

    local function clickBtnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if tag == 11 then
            acXymmVoApi:showRwdDisplaySD(self.layerNum+1,self)
        elseif tag == 12 then
            acXymmVoApi:showLogSD(self.layerNum+1,self)
        elseif tag == 13 then
            if acXymmVoApi:getUnUseCardNum() >= acXymmVoApi:getCfg("cardNum") then
                G_showTipsDialog(getlocal("acXymm_prompt3"))
                do return end
            end
            local costGems = acXymmVoApi:getCfg("refGem")
            local function confirm()
                if costGems > playerVoApi:getGems() then
                    GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+2,costGems)
                else
                    local function rCallBack()
                        playerVoApi:setGems(playerVoApi:getGems()-costGems)
                        self:resetAllUseCard()
                    end
                    acXymmVoApi:requestRefresh(rCallBack)
                end
            end
            G_showSureAndCancle2(self.layerNum+1,getlocal("acXymm_prompt1",{costGems}),confirm)
        elseif tag == 14 then
            if acXymmVoApi:checkHasFree() == true then
                G_showTipsDialog(getlocal("acXymm_prompt4"))
                do return end
            end
            if acXymmVoApi:getUnUseCardNum() < 1 then
                G_showTipsDialog(getlocal("acXymm_prompt2"))
                do return end
            end
            local costGems = acXymmVoApi:oneKeyNeedGemNum()
            local function confirm()
                if costGems > playerVoApi:getGems() then
                    GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+2,costGems)
                else
                    local leftNum = acXymmVoApi:getCfg("cardNum") - SizeOfTable(self.cardInfoOld)
                    local function rCallBack(rewardTb)
                        local function actionCallBack()
                            playerVoApi:setGems(playerVoApi:getGems()-costGems)
                            FormatItem2(rewardTb, true, true)
                            self:initCard()
                            self:cancelForbidTouch()
                            self:checkAllOpen()
                        end
                        local function skipHandler()
                            self:initCard()
                            actionCallBack()
                        end
                        self:startForbidTouch(skipHandler)
                        local sum = 0
                        for i = 1, acXymmVoApi:getCfg("cardNum"), 1 do
                            local oldInfo = self.cardInfoOld[i]
                            local cardInfo = acXymmVoApi:getCardInfo(i)
                            if oldInfo == nil or oldInfo.status == 2 and cardInfo.status == 1 then
                                sum = sum + 1
                                if sum >= leftNum then
                                    self:cardAction(i,actionCallBack)
                                else
                                    self:cardAction(i)
                                end
                            end
                        end
                    end
                    acXymmVoApi:requestLottery(rCallBack)
                end
            end
            G_showSureAndCancle2(self.layerNum+1,getlocal("acXymm_prompt5",{costGems}),confirm)
        end
    end

    local btnItem1, btnMene = G_addBtn(self.bgLayer, self.layerNum, ccp(0, 0), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickBtnHandler, {useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), touchNum=8, childNum=8})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(G_SW-55, G_SH-G_is5x(200,180))

    local btnItem2 = GetButtonItem6("adj_icon_record.png",clickBtnHandler)
    btnMene:addChild(btnItem2)
    btnItem2:setTag(12)
    btnItem2:setPosition(G_SW-55, G_SH-G_is5x(975,905))

    local btnItem3 = GetButtonItem6("acXymm_refreshBtn.png",clickBtnHandler)
    btnMene:addChild(btnItem3)
    btnItem3:setTag(13)
    btnItem3:setPosition(55, G_SH-G_is5x(975,905))

    local btnItem4 = GetButtonItem6("newUI_btn4.png",clickBtnHandler,getlocal("acXymm_oneKey"),G_getLS(20,16))
    btnMene:addChild(btnItem4)
    btnItem4:setTag(14)
    btnItem4:setPosition(G_SW/2, G_SH-G_is5x(1000,930))

    self:initCard(true)
end

function acXymmDialog:initLuckyNumber()
    if self:checkCanRefresh() == false then
        do return end
    end

    local initFlag = true
    if G_isNull(self.luckyLayer) == false then
        initFlag = false
        self.luckyLayer:removeFromParentAndCleanup(true)
        self.luckyLayer = nil
    end

    self.luckyLayer = CCLayer:create()
    self.luckyLayer:setPosition(0,0)
    self.bgLayer:addChild(self.luckyLayer, 1)

    local luckyNumLb = G_addLb(self.luckyLayer, ccp(30, G_SH-G_is5x(200,180)), getlocal("acXymm_luckyNumber"), 20, {anchorCcp=ccp(0, 0.5)})
    local luckyNumTb = acXymmVoApi:getNumberTb(acXymmVoApi:getLuckyNumber())
    local lbPosX = G_getPx(luckyNumLb) + G_getW(luckyNumLb) + 5
    for i = 1, 2, 1 do
        local initNum = math.random(0, 9)
        local targetNum = luckyNumTb[i]
        if initFlag == true then
            initNum = targetNum or 0
        end
        local numSp = G_addSp(self.luckyLayer, ccp(lbPosX, G_getPy(luckyNumLb)), "acXymm_num2_"..initNum..".png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
        lbPosX = lbPosX + G_getW(numSp)
        if initFlag == true then
            if targetNum == nil then
                numSp:setVisible(false)
            end
        else
            self:showNumberAction(numSp, initNum, targetNum, i)
        end
    end
end

function acXymmDialog:initCard(refreshLucky)
    if G_isNull(self.cardLayer) == false then
        self.cardLayer:removeFromParentAndCleanup(true)
        self.cardLayer = nil
    end

    self.cardLayer = CCLayer:create()
    self.cardLayer:setPosition(0,0)
    self.bgLayer:addChild(self.cardLayer, 1)

    if refreshLucky == true then
        self:initLuckyNumber()
    end

    local function clickCardHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cardIdx = tag - 100

        if acXymmVoApi:getCardStatus(cardIdx) == 1 then
            do return end
        end

        local freeFlag = acXymmVoApi:checkHasFree()
        local gemsCost = freeFlag == true and 0 or acXymmVoApi:getCfg("costGem")

        local function lotteryHandler()
            local function rCallBack(rewardTb)
                local function actionCb()
                    if gemsCost then
                        playerVoApi:setGems(playerVoApi:getGems()-gemsCost)
                    end
                    if rewardTb then
                        FormatItem2(rewardTb, true, true)
                    end
                    local cardInfo = acXymmVoApi:getCardInfo(cardIdx)
                    if freeFlag == true or (cardInfo ~= nil and cardInfo.flag == 1) then
                        self:initCard()
                    else
                        self:refreshOneKeyGems()
                    end
                    self:cancelForbidTouch()
                    self:checkAllOpen()
                end

                self:startForbidTouch()
                self:cardAction(cardIdx, actionCb)
            end
            acXymmVoApi:requestLottery(rCallBack,cardIdx)
        end

        if freeFlag == true then
            lotteryHandler()
        elseif gemsCost <= playerVoApi:getGems() then
            lotteryHandler()
        else
            GemsNotEnoughDialog(nil,nil,gemsCost-playerVoApi:getGems(),self.layerNum+2,gemsCost)
        end
    end

    self.cardInfoOld = {}
    local rowNum = 4 -- 一行4个
    local posXTb = G_getIconSequencePosx(2, (G_SW-120)/rowNum, G_SW/2, rowNum)
    local posY = G_SH - G_is5x(260,210)
    for i = 1, acXymmVoApi:getCfg("cardNum"), 1 do
        local cardInfo = acXymmVoApi:getCardInfo(i)
        
        local cardSp = G_addSp(self.cardLayer, ccp(posXTb[(i-1) % rowNum + 1], posY - math.floor((i-1) / rowNum) * 165), "acXymm_cardBg"..cardInfo.status..".png", {tag=10+i, noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
        local touchSp = G_addSp(self.cardLayer, ccp(G_getPx(cardSp), G_getPy(cardSp)), "acXymm_cardBg"..cardInfo.status..".png", {layerNum=self.layerNum, tag=100+i, anchorCcp=ccp(0.5,1), childNum=1, touchNum=6, callFun=clickCardHandler})
        touchSp:setVisible(false)

        if cardInfo.status == 1 then
            self:addCardInfo(cardInfo, cardSp, i)

            G_addOneEff(cardSp, ccp(G_getW(cardSp)/2, G_getH(cardSp)/2), 10, "acXymm_color"..cardInfo.flag.."_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=10, scale=2, tag=999})
        else
            if acXymmVoApi:checkHasFree() == true then
                G_addWrapLb(cardSp, ccp(G_getW(cardSp)/2, 22), getlocal("daily_lotto_tip_2"), G_getLS(20,16), G_getW(cardSp)-20, {anchorCcp=ccp(0.5, 0.5),fColor=G_ColorEquipGreen,lbType="center",lbTypeV="center"})
            else
                G_addSp(cardSp, ccp(G_getW(cardSp)/2-2, 22), "IconGold.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1})
                G_addLb(cardSp, ccp(G_getW(cardSp)/2+2, 22), acXymmVoApi:getCfg("costGem"), 20, {anchorCcp=ccp(0, 0.5)})
            end
        end
    end

    local costGems = acXymmVoApi:oneKeyNeedGemNum()
    if costGems > 0 then
        local goldSp = G_addSp(self.cardLayer, ccp(G_SW/2-5, G_SH-G_is5x(1000,930)+30), "IconGold.png", {noTouch=true, anchorCcp=ccp(1,0), childNum=1})
        local goldNumLb = G_addLb(self.cardLayer, ccp(G_SW/2+5, G_getPy(goldSp)+G_getH(goldSp)/2), costGems, 20, {anchorCcp=ccp(0, 0.5), tag=555})
        if costGems > playerVoApi:getGems() then
            goldNumLb:setColor(G_ColorRedFlower)
        end
    end

    self:refreshOneKeyGems()
end

function acXymmDialog:refreshOneKeyGems()
    if G_isNull(self.cardLayer) == true then
        do return end
    end
    local costGems = acXymmVoApi:oneKeyNeedGemNum()
    if costGems > 0 then
        local goldNumLb = tolua.cast(self.cardLayer:getChildByTag(555), "CCLabelTTF")
        if goldNumLb then
            goldNumLb:setString(costGems)
            if costGems > playerVoApi:getGems() then
                goldNumLb:setColor(G_ColorRedFlower)
            else
                goldNumLb:setColor(G_ColorWhite)
            end
        end
    end
end

function acXymmDialog:addCardInfo(cardInfo, cardSp, cardIdx)
    if cardInfo.status == 1 then

        self.cardInfoOld[cardIdx] = cardInfo

        local numPicHead = "acXymm_num1_"
        if cardInfo.flag == 1 then
            numPicHead = "acXymm_num2_"
        end

        local numberTb = acXymmVoApi:getNumberTb(cardInfo.num)

        local lbPosX1, lbPosX2 = 15, G_getW(cardSp) - 3 - (15 * #numberTb)
        for k, v in pairs(numberTb) do
            local numSp = G_addSp(cardSp, ccp(lbPosX1, G_getH(cardSp)-20), "acXymm_num2_"..v..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.65})
            lbPosX1 = lbPosX1 + G_getW(numSp) * 0.65

            local numSp = G_addSp(cardSp, ccp(lbPosX2, 22), "acXymm_num2_"..v..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.65})
            lbPosX2 = lbPosX2 + G_getW(numSp) * 0.65
        end

        if cardInfo.rwd then
            local iconW = 80
            local iconSp = G_addItem(cardSp, self.layerNum, ccp(G_getW(cardSp)/2, G_getH(cardSp)/2), iconW, cardInfo.rwd, {anchorCcp=ccp(0.5,0.5),childNum=10,touchNum=6,showFdj=true,isShowNum=false})
            G_addWrapLb(cardSp, ccp(G_getPx(iconSp)+iconW/2-3,G_getPy(iconSp)-iconW/2), "x"..cardInfo.rwd.num, 20, iconW, {anchorCcp=ccp(1,0), childNum=11, lbType="right", lbTypeV="bottom"})
        end

        if cardInfo.flag > 0 then
            G_addSp(cardSp, ccp(G_getW(cardSp)-20, G_getH(cardSp)-20), "acXymm_flag"..cardInfo.flag..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=15})
        end 
    end
end

-- 翻牌动画
function acXymmDialog:cardAction(cardIdx, callback)

    if G_isNull(self.cardLayer) == true then
        do return end
    end

    local cardSp = tolua.cast(self.cardLayer:getChildByTag(10+cardIdx), "CCSprite")

    local function showFunc()
        
        if G_isNull(self.cardLayer) == true then
            do return end
        end

        if G_isNull(cardSp) == true then
            do return end
        end

        cardSp:removeAllChildrenWithCleanup(true)

        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acXymm_cardBg1.png")
        cardSp:setDisplayFrame(frame)

        local cardInfo = acXymmVoApi:getCardInfo(cardIdx)
        self:addCardInfo(cardInfo, cardSp, cardIdx)

        G_addOneEff(cardSp, ccp(G_getW(cardSp)/2, G_getH(cardSp)/2), 10, "acXymm_color"..cardInfo.flag.."_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=5, scale=2, tag=999})

        if callback then
            callback()
        end
    end

    local time = 0
    local delayTime1 = CCDelayTime:create(time)
    local acScale1 = CCScaleTo:create(0.35, 0, 1)
    local acScale2 = CCScaleTo:create(0.1, 1, 1)
    local acFunc = CCCallFunc:create(showFunc)
    local seq = G_getActionSequence({delayTime1,acScale1,acFunc,acScale2})
    cardSp:runAction(seq)

    G_addOneEff(cardSp, ccp(G_getW(cardSp)/2, G_getH(cardSp)/2), 10, "acXymm_cardEff_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=20, isOne=true, tag=777})
end

function acXymmDialog:resetAllUseCard(list)
    self:startForbidTouch()
    local function cb()
        self:initCard(true)
        self:cancelForbidTouch()
    end
    if list == nil then
        for i = 1, acXymmVoApi:getCfg("cardNum"), 1 do
            if i >= acXymmVoApi:getCfg("cardNum") then
                self:cardResetAction(i,cb)
            else
                self:cardResetAction(i)
            end
        end
    else
        for k, v in pairs(list) do
            if k >= #list then
                self:cardResetAction(v,cb)
            else
                self:cardResetAction(v)
            end
        end
    end
end

function acXymmDialog:cardResetAction(cardIdx, callback)
    if G_isNull(self.cardLayer) == true then
        do return end
    end

    local cardSp = tolua.cast(self.cardLayer:getChildByTag(10+cardIdx), "CCSprite")
    

    local function showFunc()
        
        if G_isNull(self.cardLayer) == true then
            do return end
        end

        if G_isNull(cardSp) == true then
            do return end
        end

        cardSp:removeAllChildrenWithCleanup(true)

        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acXymm_cardBg2.png")
        cardSp:setDisplayFrame(frame)

        if callback then
            callback()
        end
    end

    local time = 0
    local delayTime1 = CCDelayTime:create(time)
    local acScale1 = CCScaleTo:create(0.35, 0, 1)
    local acScale2 = CCScaleTo:create(0.1, 1, 1)
    local acFunc = CCCallFunc:create(showFunc)
    local seq = G_getActionSequence({delayTime1,acScale1,acFunc,acScale2})
    cardSp:runAction(seq)

    G_addOneEff(cardSp, ccp(G_getW(cardSp)/2, G_getH(cardSp)/2), 10, "acXymm_cardEff_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5, 0.5), delay=0.1, childNum=20, isOne=true, tag=777})
end

function acXymmDialog:showNumberAction(numSp, initNum, num, idx)
    
    if self.tmpNumTb == nil then
        self.tmpNumTb = {}
    end

    local acArray = {}

    local times = 50 -- 至少转10轮
    local targetNum = num
    local numVisible = true
    if num == nil then
        targetNum = 0
        numVisible = false
    end
    if initNum < targetNum then
        times = times + (targetNum - initNum)
    elseif initNum > targetNum then
        times = times + (targetNum - initNum) + 10
    end

    self.tmpNumTb[idx] = initNum
    for i = 1, times, 1 do
        local function setFrame()
            if G_isNull(numSp) == false then
                self.tmpNumTb[idx] = self.tmpNumTb[idx] + 1
                if self.tmpNumTb[idx] > 9 then
                    self.tmpNumTb[idx] = 0
                end
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("acXymm_num2_"..self.tmpNumTb[idx]..".png")
                if frame then
                    numSp:setDisplayFrame(frame)
                end
                if i >= times then
                    numSp:setVisible(numVisible) 
                end
            end
        end
        local func1 = CCCallFunc:create(setFrame)
        table.insert(acArray, func1)
        table.insert(acArray, CCDelayTime:create(0.01))
    end
    local seq = G_getActionSequence(acArray)
    numSp:runAction(seq)
end

function acXymmDialog:initTableView()

    if G_isNull(self.panelLineBg) == false then
        self.panelLineBg:setVisible(false)
    end

    local function rCallBack()
        self:initContent()
    end
    acXymmVoApi:requestGet(rCallBack)
end

function acXymmDialog:checkAllOpen()
    if self:checkCanRefresh() == true then
        if acXymmVoApi:getUnUseCardNum() < 1 then
            local function cb()
                self.allOpenTime = nil
                acXymmVoApi:resetCardData()
                self:cancelForbidTouch()
                self:resetAllUseCard()
            end
            self:startForbidTouch(cb)
            self.allOpenTime = base.serverTime
        end
    end
end

function acXymmDialog:tick()
    if self:checkCanRefresh() == true then
        if acXymmVoApi:getUnUseCardNum() < 1 then
            if self.allOpenTime ~= nil and base.serverTime - self.allOpenTime > 3 then -- 全翻过了，清除数据，把所有牌扣下
                self.allOpenTime = nil
                acXymmVoApi:resetCardData()
                self:resetAllUseCard()
            end
        else
            self.allOpenTime = nil
        end
    end
end

function acXymmDialog:dispose()

    G_rj("public/acXymm/acXymm_bkg1.jpg")
    G_rp("public/acXymm/acXymmImage")
    G_rp("public/acXymm/acXymmEffImage")
end