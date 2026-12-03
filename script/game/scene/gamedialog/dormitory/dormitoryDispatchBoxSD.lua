
-- 军旅宿舍 回收派遣宝箱小界面
dormitoryDispatchBoxSD=newSmallDialog:new()

function dormitoryDispatchBoxSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.selectBoxIdx = 1

    G_ap("public/armyUniform/armyUniformImage3")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end

function dormitoryDispatchBoxSD:dispose()
    G_rj("public/dormitory/dormitory_bkg44.jpg")
    G_rp("public/armyUniform/armyUniformImage3")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
end

function dormitoryDispatchBoxSD:initOtherParams(params)
    
end

function dormitoryDispatchBoxSD:initContent()

    self.contentBg:removeAllChildrenWithCleanup(true)
    self.contentBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth / 2, self.dialogHeight - 49), "newUI_bkg9.png", CCRect(14, 14, 2, 2), CCSizeMake(self.conW,self.conH-80), {anchorCcp=ccp(0.5,1),childNum=0})
    self.conH = G_getH(self.contentBg)
    
    G_addSp_noPlist(self.contentBg, "public/dormitory/dormitory_bkg44.jpg", ccp(self.conW/2,self.conH-100), {anchorCcp=ccp(0.5,1), childNum=0})

    self:initBar()

    self:initBoxList()

    -- 军营箱子活动相关处理
    self:refreshJyxzContent()
end

function dormitoryDispatchBoxSD:refreshJyxzContent()
    if self.jyxzNode and G_isNull(self.jyxzNode) == false then
        self.jyxzNode:removeFromParentAndCleanup(true)
        self.jyxzNode = nil
    end

    local acVo = activityVoApi:getActivityVo("jyxz")
    if activityVoApi:isStart(acVo) == true and acJyxzVoApi:isRewardTime() == false then
        local nodeW = 150
        local nodeH = 150

        self.jyxzNode = CCNode:create()
        self.jyxzNode:setAnchorPoint(ccp(0.5,0.5))
        self.jyxzNode:setContentSize(CCSizeMake(nodeW, nodeH))
        self.jyxzNode:setPosition(ccp(self.dialogWidth-48, 265))
        self.bgLayer:addChild(self.jyxzNode, 1)

        -- 选择家具的标志
        local function clickIcon()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local vo = activityVoApi:getActivityVo("jyxz")
            local buffOverTime = vo.et-86400
            if base.serverTime >= buffOverTime then
                G_showTipsDialog(getlocal("acOver"))
                if G_isNull(self.jyxzNode) == false then
                    self.jyxzNode:removeFromParentAndCleanup(true)
                    self.jyxzNode = nil
                end
            else
                -- 选择概率up目标的弹板
                local function selectCallBack()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        self:refreshJyxzContent()
                    end
                end

                acJyxzVoApi:showSelectFurnSD(self.layerNum+1, selectCallBack)
            end
        end
        local iconBgSp = G_addSp(self.jyxzNode, ccp(nodeW/2, nodeH/2), "ac_jyxz_furnIconBg.png", {layerNum=self.layerNum, touchNum=3, callFun=clickIcon, anchorCcp=ccp(0.5,0.5), childNum=0, scale=0.75})
        local iconImg = "ac_jyxz_unknow.png"
        if acVo.cid and acVo.cid > 0 then
            iconImg = "ac_jyxz_furn"..acVo.cid..".png"
        end
        G_addSp(iconBgSp, getCenterPoint(iconBgSp), iconImg, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    end
end

function dormitoryDispatchBoxSD:initBar(actionBoxKey)

    if G_isNull(self.dialogLayer) == true then
        do return end
    end
    
    if G_isNull(self.barNode) == true then
        self.barNode = CCNode:create()
        self.barNode:setPosition(0,0)
        self.contentBg:addChild(self.barNode,10)

        AddProgramTimer(self.barNode,ccp(self.conW/2,self.conH-47),11,12,"","dormitory_dis_barBg.png","dormitory_dis_bar.png",13)

        local scoreItem = dormitoryVoApi:getDispatchItem(dormitoryVoApi:getDispatchBoxScoreKey(), dormitoryVoApi:getDispatchBoxScoreNum())
        G_addItem(self.barNode, self.layerNum, ccp(40,self.conH-47), 65, scoreItem, {childNum=3, isNoBg=true, anchorCcp=ccp(0.5,0.5), touchNum=3})
        
        local scoreLb = G_addLb(self.barNode, ccp(55,self.conH-77), " ", 20, {isNoBg=true, anchorCcp=ccp(0,0.5), childNum=3, tag=14})
    end

    if actionBoxKey ~= nil then
        local actionItem = dormitoryVoApi:getDispatchItem(actionBoxKey, 1)
        if actionItem then
            local actionSp = G_addSp(self.barNode, ccp(self.conW-47,self.conH-47), actionItem.pic, {noTouch=true, anchorCcp=ccp(0.42,0.4), childNum=10})
            actionSp:setScale(100/G_getW(self.getBoxSp))

            local boxNum = 5
            local boxIdx = tonumber(RemoveFirstChar(actionBoxKey))
            local posX = G_getIconSequencePosx(2, self.conW/boxNum, self.conW/2, boxNum)[boxIdx]
            local scale1 = CCScaleTo:create(0.2, 120/G_getW(self.getBoxSp))
            local move1 = CCMoveTo:create(0.5, ccp(posX,self.conH-380))
            local scale2 = CCScaleTo:create(0.3, 0.1)
            local fadeOut = CCFadeOut:create(0.3)
            local spawn1 = CCSpawn:createWithTwoActions(scale2,fadeOut)
            local seq = G_getActionSequence({scale1,move1,spawn1,CCCallFunc:create(function()
                actionSp:removeFromParentAndCleanup(true)
                actionSp = nil

                self:initBoxList(boxIdx)
            end)})
            actionSp:runAction(seq)
        end
    end

    local boxKey, boxNeedScore = dormitoryVoApi:getDispatchCurBox()
    local boxItem = dormitoryVoApi:getDispatchItem(boxKey, 1)
    local showScoreNum = dormitoryVoApi:getDispatchBoxScoreNum()
    if showScoreNum > boxNeedScore then
        showScoreNum = boxNeedScore
    end

    local barSp = tolua.cast(self.barNode:getChildByTag(11),"CCProgressTimer")
    if barSp then
        barSp:setPercentage(showScoreNum/boxNeedScore*100)
    end

    local scoreLb = tolua.cast(self.barNode:getChildByTag(14),"CCLabelTTF")
    if scoreLb then
        scoreLb:setString(getlocal("lldj_task_point",{getlocal("ac_redbagback_lb3",{showScoreNum,boxNeedScore})}))
    end
    
    if self.getBoxSp then
        self.getBoxSp:removeFromParentAndCleanup(true)
        self.getBoxSp = nil
    end
    
    if showScoreNum >= boxNeedScore then -- 可以领取
        local function boxGetHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function reqCallFunc(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.dormitory then
                    dormitoryVoApi:onRefreshData(sData.data.dormitory)
                    G_showLoginLoading()
                    self:initBar(boxItem.key)
                    G_cancleLoginLoading()
                end
            end
            socketHelper:dormitory_dispatchBoxGet(reqCallFunc,boxNeedScore)
        end
        self.getBoxSp = G_addSp(self.barNode, ccp(self.conW-47,self.conH-47), boxItem.pic, {layerNum=self.layerNum, touchNum=4, callFun=boxGetHandler, anchorCcp=ccp(0.5,0.5), childNum=3})
        G_addShake(self.getBoxSp)
        self.getBoxSp:setScale(100/G_getW(self.getBoxSp))
    else
        self.getBoxSp = G_addItem(self.barNode, self.layerNum, ccp(self.conW-47,self.conH-47), 100, boxItem, {isNoBg=true, anchorCcp=ccp(0.5,0.5), touchNum=4, childNum=3})
    end
end

function dormitoryDispatchBoxSD:addShowItem(idx,showOpenPic)
    if G_isNull(self.boxNode) == true then
        do return end
    end

    if self.showItemSp then
        self.showItemSp:removeFromParentAndCleanup(true)
        self.showItemSp = nil
    end

    local selectKey = "b" .. idx

    local boxPicStr = "ac_elslpd_box"..idx..".png"
    local showItem = dormitoryVoApi:getDispatchItem(selectKey,dormitoryVoApi:getPropNum(selectKey))
    if showOpenPic == true then
        boxPicStr = "ac_elslpd_box_"..showItem.id..".png"
    end
    self.showItemSp = G_addSp(self.boxNode, ccp(self.conW/2,self.conH-220), boxPicStr, {anchorCcp=ccp(0.42,0.4), childNum=3, noTouch=true})

    local touchIcon = G_addItem(self.showItemSp, self.layerNum, ccp(0, 0), 184, showItem, {isNoBg=true, anchorCcp=ccp(0, 0), touchNum=3})
    touchIcon:setOpacity(0)
end

function dormitoryDispatchBoxSD:initBoxList(targetIdx)

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.boxNode) == true then
        self.boxNode = CCNode:create()
        self.boxNode:setPosition(0,0)
        self.contentBg:addChild(self.boxNode,1)

        self:addShowItem(self.selectBoxIdx)

        local posY = self.conH-385

        local function clickBoxSp(p1,p2,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local idx = tag - 10
            if self.selectBoxIdx == idx then
                do return end
            end
            G_showLoginLoading()
            local oldSp = tolua.cast(self.boxNode:getChildByTag(10+self.selectBoxIdx),"CCSprite")
            if oldSp then
                oldSp:setPositionY(posY)
            end
            self.selectBoxIdx = idx
            local newSp = tolua.cast(self.boxNode:getChildByTag(10+self.selectBoxIdx),"CCSprite")
            if newSp then
                newSp:setPositionY(posY+7)
            end
            self:addShowItem(self.selectBoxIdx)
            self:initOpenBtn()
            G_cancleLoginLoading()
        end

        local boxNum = 5
        local posXTb = G_getIconSequencePosx(2, self.conW/boxNum, self.conW/2, boxNum)
        for i = 1, boxNum, 1 do
            local boxKey = "b" .. i
            local boxItem = dormitoryVoApi:getDispatchItem(boxKey,dormitoryVoApi:getPropNum(boxKey))

            local boxSp = G_addSp(self.boxNode, ccp(posXTb[i], posY), boxItem.pic, {layerNum=self.layerNum, touchNum=4, callFun=clickBoxSp, anchorCcp=ccp(0.42,0.4), childNum=1, tag=10+i, scale=0.8})

            local numBgSp = G_addScale9Sp(self.boxNode, ccp(posXTb[i],G_getPy(boxSp)-35), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(80,28), {anchorCcp=ccp(0.5,0.5),childNum=2})
            
            G_addWrapLb(self.boxNode, ccp(G_getPx(numBgSp), G_getPy(numBgSp)), boxItem.num, 20, 100,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=3,tag=100+i})

            if self.selectBoxIdx == i then
                boxSp:setPositionY(posY+7)
            end
        end

        self:initOpenBtn()
    else
        local targetBoxIdx = targetIdx or self.selectBoxIdx
        local numLb = tolua.cast(self.boxNode:getChildByTag(100+targetBoxIdx),"CCLabelTTF")
        if numLb then
            local boxKey = "b" .. targetBoxIdx
            numLb:setString(dormitoryVoApi:getPropNum(boxKey))
        end
        self:initOpenBtn()
    end
end

function dormitoryDispatchBoxSD:initOpenBtn()

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.boxNode) == true then
        do return end
    end

    if G_isNull(self.openBtn) == true then

        local function clickOpenHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local boxKey = "b" .. self.selectBoxIdx
            local boxOwnNum = dormitoryVoApi:getPropNum(boxKey)
            local openNum = 0
            if boxOwnNum > 10 then
                openNum = 10
            elseif boxOwnNum > 0 then
                openNum = boxOwnNum
            end
            if boxOwnNum > 0 then
                local function reqCallFunc(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.dormitory then
                        dormitoryVoApi:onRefreshData(sData.data.dormitory)
                        self:addShowItem(self.selectBoxIdx, true)
                        if sData.data and sData.data.reward then
                            local function acCallBack()
                                self:addShowItem(self.selectBoxIdx)
                            end
                            self:displayRewardLayer(sData.data.reward,acCallBack)
                        end
                        self:initBar()
                        self:initBoxList(self.selectBoxIdx)
                        self:initOpenBtn()
                    end
                end
                socketHelper:dormitory_dispatchBoxOpen(reqCallFunc,boxKey,openNum)
            end
        end
        self.openBtnItem, self.openBtn = G_addBtn(self.boxNode, self.layerNum, ccp(self.conW/2, -40), "", "newUI_btn4.png","newUI_btn4.png", clickOpenHandler, {useBtn6=true, lbTag=37, anchorCcp=ccp(0.5,0.5), touchNum=4})
    end

    if G_isNull(self.openBtnItem) == false then
        local btnLb = tolua.cast(self.openBtnItem:getChildByTag(37),"CCLabelTTF")
        if btnLb then
            local boxKey = "b" .. self.selectBoxIdx
            local boxOwnNum = dormitoryVoApi:getPropNum(boxKey)

            self.openBtnItem:setEnabled(true)

            local btnStr = getlocal("ac_hyhx_lab6")
            if boxOwnNum > 10 then
                btnStr = getlocal("dormitory_boxOpenBtn",{10})
            elseif boxOwnNum > 0 then
                btnStr = getlocal("dormitory_boxOpenBtn",{boxOwnNum})
            else
                self.openBtnItem:setEnabled(false)
            end
            btnLb:setString(btnStr)
        end
    end
end

function dormitoryDispatchBoxSD:displayRewardLayer(reward, acCallBack)

    if G_isNull(self.dialogLayer) == true then
        do return end
    end
    
    if self.effectLayer then
        do return end
    end
    
    self.effectLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.effectLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.effectLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.effectLayer:setPosition(self.dialogWidth / 2, self.dialogHeight/2)
    self.effectLayer:setOpacity(0)
    self.effectLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(self.effectLayer, 3)
    
    local effectSp = CCSprite:createWithSpriteFrameName("aum_lotteryAc_1_1.png")
    effectSp:setAnchorPoint(ccp(0.5, 0.5))
    effectSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight/2)
    self.effectLayer:addChild(effectSp)
    effectSp:setScale(2)
    G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
    
    local animate = G_getImageSequenceAnimate("aum_lotteryAc_1_", 1, 15, 1 / 15)
    local function effectEndHandler()
        if G_isNull(self.dialogLayer) == true then
            do return end
        end
        if self.effectLayer then
            self.effectLayer:removeFromParentAndCleanup(true)
            self.effectLayer = nil
        end
    end
    local effectEndFunc = CCCallFunc:create(effectEndHandler)
    local fadeOut = CCFadeOut:create(0.1)
    local seq = G_getActionSequence({animate, effectEndFunc, fadeOut})
    effectSp:runAction(seq)
    
    local function clickRewardLayer()
        if self.showRewardEndFlag == true and self.rewardLayer then
            self.rewardLayer:removeFromParentAndCleanup(true)
            self.rewardLayer = nil
        end
        if acCallBack then
            acCallBack()
        end
    end
    self.showRewardEndFlag = false
    self.rewardLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    self.rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.rewardLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.rewardLayer:setPosition(self.dialogWidth / 2, self.dialogHeight / 2)
    self.rewardLayer:setOpacity(0)
    self.rewardLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.bgLayer:addChild(self.rewardLayer, 21)
    
    local heiseSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(9, 9, 2, 2), function()end)
    heiseSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    heiseSp:setAnchorPoint(ccp(0.5, 0.5))
    heiseSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
    heiseSp:setOpacity(0)
    self.rewardLayer:addChild(heiseSp, 1)
    
    local oneRowNum = 3
    local cellWidth = (G_VisibleSizeWidth - 40) / oneRowNum
    local posXTb = G_getIconSequencePosx(2,cellWidth,G_SW/2,oneRowNum)
    local iconSpList = {}
    local lightSpList = {}
    local borderSpList = {}
    local lotteryNum = SizeOfTable(reward)
    for k, v in pairs(reward) do
        local propItem = FormatItem(v, nil, true)[1]
        if propItem.type == "u" then
            propItem.iconbg = "blueBg.png"
        end
        local iconSp = G_addItem(self.rewardLayer, self.layerNum, ccp(0, 0), 30, propItem, {touchNum=8, anchorCcp=ccp(0.5,0.5), isShowNum=true, childNum=1, numSize=20, numTag=137})
        iconSp:setScale(0)

        local numLb = tolua.cast(iconSp:getChildByTag(137), "CCLabelTTF")
        if numLb then
            numLb:setScale(0.35)
        end

        if lotteryNum == 1 then
            iconSp:setPosition(getCenterPoint(self.rewardLayer))
        else
            iconSp:setPosition(k==10 and G_SW/2 or posXTb[((k-1)%3)+1], G_VisibleSizeHeight / 2 + 200 - (math.floor((k - 1) / oneRowNum) * 150))
        end
        table.insert(iconSpList, iconSp)
        
        local propQulity = 1
        if propItem.type == "p" then
            local cfg = propCfg[propItem.key]
            if cfg and cfg.effectColor then
                propQulity = cfg.effectColor
            end
        elseif propItem.type == "dmt" then
            if propItem.key == "p22" then
                propQulity = 2
            end
        elseif propItem.type == "u" then
            propQulity = 3
        end
        if propQulity then
            local lightSp = CCSprite:createWithSpriteFrameName("adj_effect_light" .. propQulity .. ".png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
            lightSp:setVisible(false)
            self.rewardLayer:addChild(lightSp, 4)
            G_setBlendFunc(lightSp,GL_SRC_ALPHA, GL_ONE)
            lightSpList[k] = lightSp
            iconSp.childList = {}
            
            if propQulity >= 6 then
                borderSpList[k] = G_addRectFlicker3(self.rewardLayer,propQulity,100,100,ccp(G_getPx(iconSp),G_getPy(iconSp)),5)
                borderSpList[k]:setVisible(false)
            end
        end
    end
    
    local heiDelayTime = CCDelayTime:create(0.73)
    local heiFadeIn = CCFadeIn:create(0.2)
    local heiSeq = G_getActionSequence({heiDelayTime, heiFadeIn})
    heiseSp:runAction(heiSeq)
    
    local function rwdHandler3()
        local delayTmp = 0
        local time1, time2 = 0.13, 0.14
        local scale1, scale2, scale3, scale4 = 1.2, 1, 2.4, 2
        for k, v in pairs(iconSpList) do
            local iconDelayTime = CCDelayTime:create(delayTmp)
            local iconScale1 = CCScaleTo:create(time1, scale1, scale1)
            local iconScale2 = CCScaleTo:create(time2, scale2, scale2)
            local acList = {iconDelayTime, iconScale1, iconScale2}
            local function iconShowHandler()
                if borderSpList[k] then
                    borderSpList[k]:setVisible(true)
                end
                if k == lotteryNum then
                    self.showRewardEndFlag = true
                end
            end
            local iconShowFunc = CCCallFunc:create(iconShowHandler)
            table.insert(acList, iconShowFunc)
            local iconSeq = G_getActionSequence(acList)
            v:runAction(iconSeq)
            delayTmp = delayTmp + 0.13
            
            if lightSpList and lightSpList[k] then
                local lightDelayTime = CCDelayTime:create(delayTmp)
                local function lightShowHandler()
                    if lightSpList and lightSpList[k] then
                        lightSpList[k]:setScale(scale3)
                        lightSpList[k]:setVisible(true)
                    end
                    if v.childList then
                        for kk, vv in pairs(v.childList) do
                            vv:setScale(scale4)
                            vv:setVisible(true)
                        end
                    end
                end
                local lightShowFunc = CCCallFunc:create(lightShowHandler)
                local lightScale2 = CCScaleTo:create(time2, scale4, scale4)
                local lightFade2 = CCFadeTo:create(time2, 0)
                local lightSpawn2 = CCSpawn:createWithTwoActions(lightScale2, lightFade2)
                local lightShowSeq = G_getActionSequence({lightDelayTime, lightShowFunc, lightSpawn2})
                lightSpList[k]:runAction(lightShowSeq)
            end
        end
    end
    local rwdFunc3 = CCCallFunc:create(rwdHandler3)
    local rwdSeq = G_getActionSequence({CCDelayTime:create(1), rwdFunc3})
    self.rewardLayer:runAction(rwdSeq)
end