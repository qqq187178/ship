-- 幸运采购 第一个页签
acXycgTab1=commonDialog:new()

function acXycgTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    nc.curGiftType = 1
    nc.showBoxTb = {}
    self.centerIndex = 2

    G_ap("boatImage/newUI2/newUI_build")
    G_ap("public/acXycg/acXycgEff")

    return nc
end

function acXycgTab1:dispose()
    G_rp("boatImage/newUI2/newUI_build")
    G_rp("public/acXycg/acXycgEff")

    G_rj("public/acXycg/ac_xycg_tab1Bg.jpg")
    G_rj("public/acXycg/ac_xycg_topBg.png")
    G_rj("public/acXycg/ac_xycg_itemBg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acXycgTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.typeNum = acXycgVoApi:getGiftTypeNum() -- 总种类

    local hasR, curGiftType = acXycgVoApi:checkHasTab1R()
    self.curGiftType = curGiftType

    self:initTableView()
    return self.bgLayer
end

function acXycgTab1:initTableView()
    -- 背景
    local bkg = G_addSp_noPlist(self.bgLayer,"public/acXycg/ac_xycg_tab1Bg.jpg",ccp(G_SW/2,G_SH-80),{anchorCcp=ccp(0.5,1),childNum=0})
    G_addSp_noPlist(self.bgLayer,"public/acXycg/ac_xycg_topBg.png",ccp(G_SW/2,bkg:getPositionY()),{anchorCcp=ccp(0.5,1),childNum=1})
    G_addSp(self.bgLayer, ccp(G_SW/2, bkg:getPositionY()), "ac_xycg_light.png", {anchorCcp=ccp(0.5,1), childNum=2})
    
    -- 活动时间
    local timeBg = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-190), "ac_xycg_timeBg.png", {anchorCcp=ccp(0.5,0.5), childNum=6})
    local timeLbY = G_SH-190
    local timeStr = acXycgVoApi:getTimeStr()
    G_addLb(timeBg, getCenterPoint(timeBg), timeStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-52, timeBg:getPositionY()), 4, "ac_xycg_info",{touchNum=6, childNum=4, paramTb={{}, {}}})

    self.boxDisplayTb = {
        {0, -245, 0.65, -350},
        {G_SW/2, -240, 1, -400},
        {G_SW, -245, 0.65, -350},
        {G_SW+G_SW/2, -240, 1, -400},
        {G_SW+G_SW, -245, 0.65, -350},
    }
    if G_is5x(1, 2) == 2 then
        self.boxDisplayTb = {
            {0, -195, 0.65, -300},
            {G_SW/2, -190, 1, -350},
            {G_SW, -195, 0.65, -300},
            {G_SW+G_SW/2, -190, 1, -350},
            {G_SW+G_SW, -195, 0.65, -300},
        }
    end

    self:refreshTopGift()

    self:refreshRewardContent()

    -- 左右切换按钮
    local function refreshRedSp()
        if self.rpL then
            local lIdx = self.curGiftType - 1 < 1 and self.typeNum or (self.curGiftType - 1)
            local lFlag = acXycgVoApi:checkHasGiftR(lIdx)
            self.rpL:setVisible(lFlag)
        end
        if self.rpR then
            local rIdx = self.curGiftType + 1 > self.typeNum and 1 or (self.curGiftType + 1)
            local rFlag = acXycgVoApi:checkHasGiftR(rIdx)
            self.rpR:setVisible(rFlag)
        end
    end
    local btnY = G_is5x(G_SH-645, G_SH-485) 
    local function switchBox(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:boxMove(tag)

        -- self:refreshTopGift()
        self:refreshRewardContent()
        refreshRedSp()
    end
    local btnL = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2-225, btnY), "", "ac_xycg_arrowLeft.png", "ac_xycg_arrowLeft.png", switchBox, {anchorCcp=ccp(0.5, 0.5),childNum=6,touchNum=5,tag=11})
    self.rpL = G_addSp(btnL,ccp(10, G_getH(btnL)-25),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    local btnR = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2+225, btnY), "", "ac_xycg_arrowRight.png", "ac_xycg_arrowRight.png", switchBox, {anchorCcp=ccp(0.5, 0.5),childNum=6,touchNum=5,tag=22})
    self.rpR = G_addSp(btnR,ccp(G_getW(btnR)-10, G_getH(btnR)-25),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    refreshRedSp()
end

-- 礼包展示部分
function acXycgTab1:refreshTopGift()
    if self and self.boxContainer then
        self.showBoxTb = {}
        self.boxContainer:removeFromParentAndCleanup(true)
        self.boxContainer = nil
    end

    local containerY = 445
    local containerH = G_SH - containerY - 210
    self.containerH = containerH
    local boxContainer = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,containerY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, containerH), {anchorCcp=ccp(0.5,0), childNum=5, opacity=0})
    self.boxContainer = boxContainer

    for i = 1, self.typeNum, 1 do
        local posIndex = i + (self.centerIndex - self.curGiftType)
        if posIndex > self.typeNum then
            posIndex = 1
        elseif posIndex < 1 then
            posIndex = self.typeNum
        end
        local boxDisplayInfo = self.boxDisplayTb[posIndex]

        local giftInfo = acXycgVoApi:getGiftDataById(i)
        local subIdx = giftInfo[1]
        local boxPos = ccp(boxDisplayInfo[1], containerH + boxDisplayInfo[2])
        local boxScale = boxDisplayInfo[3]

        local boxSp = G_addSp(self.boxContainer, boxPos, "ac_xycg_box"..i.."_"..subIdx..".png" , {anchorCcp=ccp(0.5, 0.5), childNum=1})
        boxSp:setScale(boxScale)
        self.showBoxTb[i] = boxSp

        local boxSeatPic = i == 2 and "ac_xycg_boxSeat.png" or "ac_xycg_boxSeatSmall.png"
        G_addSp(self.boxContainer, ccp(self.boxDisplayTb[i][1], containerH + self.boxDisplayTb[i][4]), boxSeatPic , {anchorCcp=ccp(0.5, 0.5), childNum=0})

        -- 百分比
        local giftCfg = acXycgVoApi:getAcCfg("giftList")[i][subIdx]
        local bubbleY = G_is5x(G_getH(boxSp)-20, G_getH(boxSp)-50)
        local perBg = G_addSp(boxSp, ccp(G_getW(boxSp)/2+20, bubbleY), "ac_xycg_chatBox.png" , {anchorCcp=ccp(0.5, 0), childNum=2, tag=222})
        local showPercent = giftCfg.showRate*100
        local spY = 50
        local plusSp = G_addSp(perBg, ccp(50, spY), "ac_xycg_btnPlus.png" , {anchorCcp=ccp(0, 0.5), childNum=1})
        local numBeginX = plusSp:getPositionX() + G_getW(plusSp)+20
        local numLen = string.len(showPercent)
        for i = 1, numLen, 1 do
            local picStr="ac_xycg_num"..string.sub(showPercent, i, i)..".png"
            local sp2=G_addSp(perBg, ccp(numBeginX,spY), picStr, {anchorCcp=ccp(0.5,0.5), scale=0.5})
            numBeginX = numBeginX + 30
        end
        G_addSp(perBg, ccp(numBeginX, spY-5), "ac_xycg_per.png" , {anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.5})

        if i == self.curGiftType then
            perBg:setVisible(true)
        else
            perBg:setVisible(false)
        end

    end
end

-- 箱子的移动
function acXycgTab1:boxMove(moveBtnTag)

    local oldShowType = self.curGiftType

    if moveBtnTag == 11 then
        self.curGiftType = self.curGiftType - 1 < 1 and self.typeNum or (self.curGiftType - 1)
    elseif moveBtnTag == 22 then
        self.curGiftType = self.curGiftType + 1 > self.typeNum and 1 or (self.curGiftType + 1)
    end

    for i = 1, self.typeNum, 1 do
        local oldPosIndex = i + (self.centerIndex - oldShowType)
        if oldPosIndex > self.typeNum then
            oldPosIndex = 1
        elseif oldPosIndex < 1 then
            oldPosIndex = self.typeNum
        end

        local perBg = self.showBoxTb[i]:getChildByTag(222)
        if perBg then
            perBg:setVisible(false)
        end

        local newPosIndex = i + (self.centerIndex - self.curGiftType)
        if newPosIndex > self.typeNum then
            newPosIndex = 1
        elseif newPosIndex < 1 then
            newPosIndex = self.typeNum+(i + (self.centerIndex - self.curGiftType))
        end
        local boxDisplayInfo2 = self.boxDisplayTb[newPosIndex]
        local newPos = ccp(boxDisplayInfo2[1], self.containerH + boxDisplayInfo2[2])
        local newScale = boxDisplayInfo2[3]
        
        local mvTo=CCMoveTo:create(0.3, newPos)
        local fadeIn=CCScaleTo:create(0.3, newScale)
        local carray=CCArray:create()
        carray:addObject(mvTo)
        carray:addObject(fadeIn)
        local spawn=CCSpawn:create(carray)

        local function resetPos()
            if math.abs(oldPosIndex - newPosIndex) >=2 then
                if oldPosIndex < self.centerIndex and newPosIndex > self.centerIndex then -- 1 --> 3
                    self.showBoxTb[i]:setPositionX(G_SW + 188)
                elseif oldPosIndex > self.centerIndex and newPosIndex < self.centerIndex then -- 3 --> 1
                    self.showBoxTb[i]:setPositionX(-188)
                end
            end
        end
        local function showBubble()
            local perBg = self.showBoxTb[i]:getChildByTag(222)
            if perBg then
                if i == self.curGiftType then
                    perBg:setVisible(true)
                else
                    perBg:setVisible(false)
                end
            end
        end
        self.showBoxTb[i]:runAction(G_getActionSequence({CCCallFunc:create(resetPos) ,spawn, CCCallFunc:create(showBubble)}))

        local function showLight()
            G_addOneEff(self.boxContainer, ccp(self.boxDisplayTb[self.centerIndex][1], self.containerH + self.boxDisplayTb[self.centerIndex][2] + 50), 9, "ac_xycg_boxEff_", {startIdx = 0,isOne = true,delay = 0.1, childNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end
        self.bgLayer:runAction(G_getActionSequence({CCDelayTime:create(0.3), CCCallFunc:create(showLight)}))
    end
end

-- 奖励展示部分
function acXycgTab1:refreshRewardContent()
    if self and self.rewardBg then
        self.rewardBg:removeFromParentAndCleanup(true)
        self.rewardBg = nil
    end
    local rewardBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 445), {anchorCcp=ccp(0.5,0), childNum=5, opacity=0})
    self.rewardBg = rewardBg

    local btnBg = G_addScale9Sp(rewardBg, ccp(G_SW/2, 0), "new_build_bkg1.png", CCRect(110, 91, 1, 1), CCSizeMake(G_SW, 145), {anchorCcp=ccp(0.5,0)})
    -- 当前分类礼包下可以购买的是哪个档位的礼包
    local buyData = acXycgVoApi:getGiftDataById(self.curGiftType)
    local subGiftIndex = buyData[1]
    local curBuyNum = buyData[2]
    local showGiftCfg = acXycgVoApi:getAcCfg("giftList")[self.curGiftType][subGiftIndex]

    -- 道具展示
    local itemBkg = G_addSp_noPlist(self.rewardBg,"public/acXycg/ac_xycg_itemBg.png",ccp(G_SW/2,btnBg:getPositionY()+G_getH(btnBg)+5),{anchorCcp=ccp(0.5, 0),childNum=2})
    -- 固定奖励
    local fixR = showGiftCfg.r
    local randomR = acXycgVoApi:getAcCfg("p"..(self.curGiftType*100+subGiftIndex))
    local lBg = G_addSp(itemBkg, ccp(110, G_getH(itemBkg)), "ac_xycg_itemBg.png" , {anchorCcp=ccp(0.5, 1)})
    local titleBg = G_addSp(lBg, ccp(G_getW(lBg)*0.5, G_getH(lBg)-9), "ac_xycg_tilteBg1.png" , {anchorCcp=ccp(0.5, 1)})
    local titleLb = G_addLb(titleBg, getCenterPoint(titleBg), getlocal("ac_qhpd_lb1"), G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5)})
    
    local function addRewardIcon(parent, itemInfo, iconSize, pos)
        local itemIcon, iconScale = G_getItemIcon(itemInfo, iconSize, true, self.layerNum)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        itemIcon:setAnchorPoint(ccp(0.5, 0.5))
        itemIcon:setPosition(pos)
        parent:addChild(itemIcon, 1)
    
        if itemInfo.type == "p" then
            G_showPropDetail2(itemInfo.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
        end
    
        local numLb=GetTTFLabel("x"..FormatNumber(itemInfo.num),20/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(itemIcon:getContentSize().width-5,5)
        itemIcon:addChild(numLb, 3)

        local numBg = G_addSp(itemIcon, ccp(G_getW(itemIcon), 0), "item_numBg.png", {anchorCcp=ccp(1, 0),childNum=2})
    end
    addRewardIcon(lBg, FormatItem(showGiftCfg.r)[1], 100, ccp(G_getW(lBg)/2, G_getH(lBg)-135))
    -- 随机奖励
    local rBg = G_addScale9Sp(itemBkg, ccp(220, 13), "ac_xycg_iconBg.png", CCRect(16, 19, 1, 1), CCSizeMake(395, 230), {anchorCcp=ccp(0, 0), childNum=1})
    local titleLb2 = G_addWrapLb(rBg, ccp(G_getW(rBg)/2, G_getH(rBg)+20), getlocal("ac_xycg_lb_rDesc"), G_getLS(20,18), G_getW(rBg)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=1})
    local randomRInfo = FormatItem(randomR, nil, true)
    for i = 1, #randomRInfo, 1 do
        local rPosX = 77+((i-1)%3)*120
        local rPosY = G_getH(rBg) - 57 - math.floor((i-1)/3)*110
        addRewardIcon(rBg, randomRInfo[i], 80, ccp(rPosX, rPosY))
    end

    -- 购买的一行描述
    G_addWrapLb(btnBg, ccp(G_getW(btnBg)/2, 25), getlocal("ac_xycg_lb_buyDesc"), G_getLS(20,18), G_getW(btnBg)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=1})

    -- 购买 || 领取
    local price = showGiftCfg.charge
    local moneyNum,mType = G_getMoneyName(price)
    local vipPointN = showGiftCfg.vipPoint
    local btnStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
    local btnPic = "newUI_btn8.png"
    local hasR = acXycgVoApi:checkHasGiftR(self.curGiftType)
    if hasR == true then
        btnStr = getlocal("daily_scene_get")
        btnPic = "newUI_btn10.png"
    end

    local function buyGift(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local hasR = acXycgVoApi:checkHasGiftR(tag)
        if hasR == true then -- 领奖
            local function socketCallback(fn, data)
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == true then
                    -- 领奖特效
                    G_addOneEff(self.boxContainer, ccp(self.boxDisplayTb[self.centerIndex][1], self.containerH + self.boxDisplayTb[self.centerIndex][2] + 50), 9, "ac_xycg_boxEff_", {startIdx = 0,isOne = true,delay = 0.1, childNum=3,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    local function refreshFunc()
                        self:updateUI()
                    end
                    self.bgLayer:runAction(G_getActionSequence({CCDelayTime:create(1), CCCallFunc:create(refreshFunc)}))
                end
            end
            local buyData = acXycgVoApi:getGiftDataById(self.curGiftType)
            acXycgVoApi:getGiftR(tag, socketCallback, buyData[1])
        else
            local giftData = acXycgVoApi:getGiftDataById(tag)
            local gIndex = giftData[1]
            local gCfg = acXycgVoApi:getAcCfg("giftList")[tag][gIndex]
            local buyPrice = gCfg.charge
            local parStr=tostring(zgmatchCfg.xycg+buyPrice-1).."_"..tag
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                    self:close()
                    G_closeAllCommonDialog()
                end
    
                G_testPay(parStr, callBack)
                ----- 直购测试接口 --------
            else
                G_gotoPay(buyPrice,parStr,self.layerNum)
                G_closeAllCommonDialog()
            end
        end
    end
    local btnY = 73
    local btnBuy = G_addBtn(btnBg, self.layerNum, ccp(G_getW(btnBg)/2, btnY), btnStr, btnPic, btnPic, buyGift, {anchorCcp=ccp(0.5, 0.5),childNum=1,touchNum=5,tag=self.curGiftType})
    if curBuyNum >= showGiftCfg.limit and hasR == false then
        btnBuy:setEnabled(false)
    end

    -- vip点数
    if (hasR == false) then
        local vipSp=G_addSp(btnBg, ccp(G_SW/2, btnY+47), "vipPoint.png" , {anchorCcp=ccp(1, 0.5), scale=0.4})
        local addVipLb=G_addLb(btnBg, ccp(G_getPx(vipSp)+5, vipSp:getPositionY()), vipPointN, 20, {anchorCcp=ccp(0,0.5)})
    end
end

-- 刷新界面
function acXycgTab1:updateUI()
    if self then
        self:refreshTopGift()
        self:refreshRewardContent()
    end
end