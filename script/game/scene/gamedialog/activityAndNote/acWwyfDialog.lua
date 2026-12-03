-- 活动 心路历程 主界面
acWwyfDialog=commonDialog:new()

function acWwyfDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew
    nc.imgList = {}
    nc.pageShowFlag = {}
    nc.commonDelay = 1

    require "luascript/script/componet/pageDialog"
    G_ap("public/acWwyf/acWwyfImage")
    G_ap("public/acWwyf/acWwyfActionImage")
    return nc
end

function acWwyfDialog:initTableView()

    G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-80), "acWwyf_timeBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=10})

    local str = getlocal("activity_timeLabel") .. '\n' .. acWwyfVoApi:getTimeStr()
    G_addWrapLb(self.bgLayer, ccp(G_SW/2,G_SH-90), str, G_getLS(22,18), 450, {anchorCcp=ccp(0.5,1), childNum=11, lbType="center", lbTypeV="top"})

    if G_commonStringCheck("acWwyfActionFlag") == true then
        G_commonStringSave("acWwyfActionFlag")
        self.showActionFlag = true
    end

    self:initPageList()
    self:showAction()
end

function acWwyfDialog:showAction()
    if self.showActionFlag ~= true then
        do return end
    end

    local actionNode = CCLayer:create()
    actionNode:setPosition(0, 0)
    self.bgLayer:addChild(actionNode, 10)

    local bgSp = G_addScale9Sp(actionNode, ccp(0, 0), "acWwyf_whiteBg.png", CCRect(0, 0, 80, 142), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), layerNum=self.layerNum, touchNum=9, childNum=1})

    local bgDelay = CCDelayTime:create(self.commonDelay+3)
    local bgFade = CCFadeOut:create(1)
    bgSp:runAction(CCSequence:createWithTwoActions(bgDelay, bgFade))

    local function callBack()
        if G_isNull(actionNode) == false then
            actionNode:removeFromParentAndCleanup(true)
            actionNode = nil
        end
    end

    G_addOneEff(actionNode, ccp(G_SW/2, G_SH/2), 40, "acWwyf_acFrame_", {delay = 0.1, scale = 2, anchorCcp=ccp(0.5, 0.5), childNum=1, isblend=false, delayTime1=self.commonDelay, isOne=true, callBack=callBack, tag=101})

    self:showPageAction(1)
end

function acWwyfDialog:initPageList()

    local pageNum = 9
    local pointPosXTb = G_getIconSequencePosx(2,35,G_SW/2,pageNum)
    self.layerList = {}
    local pagePointTb = {}
    self.wordParamTb = {}
    self.selectGradeIdx = 1
    for i = 1, pageNum, 1 do

        self.wordParamTb[i] = acWwyfVoApi:getWordParam(i)
                
        local layer = self:getPageLayer(i)
        layer:setPosition(0, 0)
        self.bgLayer:addChild(layer, 1)
        self.layerList[i] = layer

        local pointBgSp = G_addSp(self.bgLayer, ccp(pointPosXTb[i], G_SH-935), "acWwyf_point1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=10})
        pagePointTb[i] = G_addSp(pointBgSp, getCenterPoint(pointBgSp), "acWwyf_point2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        pagePointTb[i]:setVisible(i == self.selectGradeIdx)
    end

    G_dayin(self.wordParamTb)

    local pageTd = pageDialog:new()
    local function onPage(topage)
        self.selectGradeIdx = topage
        self:showPageAction(topage)
        if pagePointTb then
            for k, v in pairs(pagePointTb) do
                if G_isNull(v) == false then
                    v:setVisible(k == topage)
                end
            end
        end
    end
    pageTd:create("panelItemBg.png", CCSizeMake(G_SW, G_SH-100), CCRect(20, 20, 10, 10), self.bgLayer, ccp(0, 0), self.layerNum, self.selectGradeIdx, self.layerList, false, true, onPage, ccp(40, G_SH/2), ccp(G_SW - 40, G_SH/2), nil, -(self.layerNum-1)*20-3, CCRectMake(G_SW/2, 0, G_SW, G_SH-100), "acWwyf_arrowLeft.png")
end

function acWwyfDialog:getPageLayer(pageIdx)
    local layer = CCLayer:create()

    local jpgIdx = pageIdx > 7 and 8 or pageIdx

    G_addSp_noPlist(layer, "public/acWwyf/acWwyf_bkg_"..jpgIdx..".jpg", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=0})
    table.insert(self.imgList, "public/acWwyf/acWwyf_bkg_"..jpgIdx..".jpg")

    if pageIdx < 8 then

        local lineOpacity = 255
        local linePos = ccp(315,G_SH-646)
        local roleOpacity = 255
        local wordBgScale = 1
        local wordOpacity = 255
        if self.showActionFlag == true then
            lineOpacity = 0
            linePos = ccp(-335, G_SH-280)
            roleOpacity = 0
            wordBgScale = 0.1
            wordOpacity = 0
        end

        local lineSp = G_addSp(layer, linePos, "acWwyf_line.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=3, tag=11, opacity=lineOpacity})
        lineSp:setRotation(30)

        local roleSp = G_addSp_noPlist(layer, "public/acWwyf/acWwyf_role_"..jpgIdx..".png", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=5, tag=12})
        roleSp:setOpacity(roleOpacity)
        table.insert(self.imgList, "public/acWwyf/acWwyf_role_"..jpgIdx..".png")

        -- local upWordBgSp = G_addSp(layer, ccp(G_SW-55-128.5, G_SH-193-28), "acWwyf_wordBg.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=6, tag=13, scale=wordBgScale, opacity=wordOpacity})

        local fontWidth = 180
        local tmpLb = GetTTFLabelWrap(getlocal("acWwyf_word_up_"..pageIdx, self.wordParamTb[pageIdx] or {}),G_getLS(18,16),CCSizeMake(fontWidth,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")

        local bgHeight1 = (G_getH(tmpLb) + 10) < 56 and 56 or G_getH(tmpLb) + 10

        local upWordBgSp = G_addScale9Sp(layer, ccp(G_SW-30, G_SH-193-28), "acWwyf_wordBg.png", CCRect(0, 0, 257, 56), CCSizeMake(257, bgHeight1), {anchorCcp=ccp(1, 0.5), childNum=6, tag=13, scale=wordBgScale, opacity=wordOpacity})
        print("upWordBgSp ==== ",G_getW(upWordBgSp),G_getH(upWordBgSp))

        G_addWrapLb(upWordBgSp, ccp(G_getW(upWordBgSp)-30, G_getH(upWordBgSp)/2), getlocal("acWwyf_word_up_"..pageIdx, self.wordParamTb[pageIdx] or {}), G_getLS(18,16), fontWidth, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center", isBold=true, tag=37, opacity=wordOpacity})

        if pageIdx < 7 then
            local tmpLb2 = GetTTFLabelWrap(getlocal("acWwyf_word_down_"..pageIdx),G_getLS(18,16),CCSizeMake(fontWidth,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")

            local bgHeight2 = (G_getH(tmpLb2) + 10) < 56 and 56 or G_getH(tmpLb2) + 10
            local downWordBgSp = G_addScale9Sp(layer, ccp(G_SW-315, G_SH-823-28.5), "acWwyf_wordBg.png", CCRect(0, 0, 257, 56), CCSizeMake(257, bgHeight2), {anchorCcp=ccp(1, 0.5), childNum=6, tag=14, scale=wordBgScale, opacity=wordOpacity})
            --G_addSp(layer, ccp(G_SW-340, G_SH-823-28.5), "acWwyf_wordBg.png", {noTouch=true, anchorCcp=ccp(1, 0.5), childNum=6, tag=14, scale=wordBgScale, opacity=wordOpacity})
            print("downWordBgSp ==== ",G_getW(downWordBgSp),G_getH(downWordBgSp))
            G_addWrapLb(downWordBgSp, ccp(G_getW(downWordBgSp)-30, G_getH(downWordBgSp)/2), getlocal("acWwyf_word_down_"..pageIdx), G_getLS(18,16), fontWidth, {anchorCcp=ccp(1,0.5), childNum=1, lbType="right", lbTypeV="center", isBold=true, tag=37, opacity=wordOpacity})
        end

        if pageIdx == 5 or pageIdx == 7 then
            local lightSp = G_addSp_noPlist(layer, "public/acWwyf/acWwyf_light_"..jpgIdx..".png", ccp(0,G_SH-80), {noTouch=true,anchorCcp=ccp(0,1), childNum=2, tag=15})
            lightSp:setOpacity(roleOpacity)
            table.insert(self.imgList, "public/acWwyf/acWwyf_light_"..jpgIdx..".png")
        end
    else
        local rwdBgSp = G_addSp(layer, ccp(G_SW/2, G_SH-605), "acWwyf_rwdBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=5})
        G_addWrapLb(rwdBgSp, ccp(G_getW(rwdBgSp)/2, G_getH(rwdBgSp)-20), getlocal("activity_wheelFortune4_reward"), G_getLS(20,16), 290, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

        local btnPic, btnStr, rewardTb, buyRewardStatus, btnClick = nil, nil, nil, nil, nil
        if pageIdx == 8 then
            btnPic = "newUI_btn10.png"
            btnStr = acWwyfVoApi:checkHasFreeReward() == true and getlocal("daily_scene_get") or getlocal("activity_hadReward")
            btnClick = acWwyfVoApi:checkHasFreeReward() == true and true or false
            rewardTb = acWwyfVoApi:getFreeReward()
        elseif pageIdx == 9 then
            buyRewardStatus = acWwyfVoApi:getBuyRewardStatus()
            btnPic = buyRewardStatus == 0 and "newUI_btn8.png" or "newUI_btn10.png"
            btnStr = getlocal("activity_hadReward")
            btnClick = false
            if buyRewardStatus == 0 then
                local rCharge, vipPoint = acWwyfVoApi:getBuyCfg()
                local moneyNum = G_getMoneyName2(rCharge)
                btnStr = moneyNum
                btnClick = true
            elseif buyRewardStatus == 1 then
                btnStr = getlocal("daily_scene_get")
                btnClick = true
            end
            rewardTb = acWwyfVoApi:getBuyReward()
        end

        local rewardNum = SizeOfTable(rewardTb)
        local posXTb = G_getIconSequencePosx(2,130,G_getW(rwdBgSp)/2,rewardNum)
        for k, v in pairs(rewardTb) do
            G_addItem(rwdBgSp, self.layerNum, ccp(posXTb[k],100), 100, v, {anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=true})
        end

        local btnItem
        local function btnHandler(tag)
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function rCallBack()
                if G_isNull(btnItem) == false then
                    btnItem:setEnabled(false)
                end
            end
            if tag == 11 then
                if acWwyfVoApi:checkHasFreeReward() == false then
                    do return end
                end
                acWwyfVoApi:requestReward(rCallBack,1)
            elseif tag == 12 then
                if acWwyfVoApi:checkHasFreeReward() == true then
                    G_showTipsDialog(getlocal("acWwyf_rewardTips"))
                    do return end
                end
                if buyRewardStatus == 0 then
                    -- 未购买，执行直购流程
                    local rCharge, vipPoint = acWwyfVoApi:getBuyCfg()
                    local parStr=(zgmatchCfg.wwyf  + rCharge - 1).."_1"
                    if G_curPlatName()=="0" then
                    else
                        if G_isZhCN() == false then
                            parStr=(zgmatchCfg.wwyf + rCharge - 1).."_1"
                            G_goZeroPay(rCharge, parStr, self.layerNum)
                        else
                            vipVoApi:gotoRecharge_forZeroPay(rCharge, parStr)
                        end
                        G_closeAllCommonDialog()
                    end
                elseif buyRewardStatus == 1 then
                    acWwyfVoApi:requestReward(rCallBack,2)
                end
            end
        end

        btnItem = G_addBtn(layer, self.layerNum, ccp(0,0), btnStr, btnPic, btnPic, btnHandler, {useBtn6=true, touchNum=9, childNum=1, anchorCcp=ccp(0.5,0.5), fsize=G_getLS(22,18)/0.85, tag=pageIdx+3, scale=0.85})
        btnItem:setAnchorPoint(ccp(0.5,0.5))
        btnItem:setPosition(G_SW/2, G_SH-858)
        btnItem:setEnabled(btnClick)
    end

    return layer
end

function acWwyfDialog:showPageAction(pageIdx)

    if self.showActionFlag ~= true then
        do return end
    end
    
    if self.pageShowFlag[pageIdx] == true then
        do return end
    end

    self.pageShowFlag[pageIdx] = true

    local layer = self.layerList[pageIdx]
    
    if G_isNull(layer) == true then
        do return end
    end

    if pageIdx > 1 then
        self.commonDelay = 0.5
    end

    local lineSp = tolua.cast(layer:getChildByTag(11), "CCSprite")
    if lineSp then
        local acDelay = CCDelayTime:create(self.commonDelay+(pageIdx==1 and 3.39 or 0))
        local acFadeIn = CCFadeIn:create(0.01)
        local acMove = CCMoveTo:create(0.2, ccp(315,G_SH-646))
        lineSp:runAction(G_getActionSequence({acDelay, acFadeIn, acMove}))
    end

    local roleSp = tolua.cast(layer:getChildByTag(12), "CCSprite")
    if roleSp then
        local acDelay = CCDelayTime:create(self.commonDelay+(pageIdx==1 and 3.5 or 0))
        local acFade = CCFadeIn:create(0.5)
        roleSp:runAction(CCSequence:createWithTwoActions(acDelay, acFade))
    end

    local upWordBgSp = tolua.cast(layer:getChildByTag(13), "CCSprite")
    if upWordBgSp then
        local acDelay = CCDelayTime:create(self.commonDelay+(pageIdx==1 and 4 or 0))
        local acScale = CCScaleTo:create(0.5, 1)
        local acFade = CCFadeIn:create(0.5)
        local acSpawn = CCSpawn:createWithTwoActions(acScale, acFade)
        upWordBgSp:runAction(CCSequence:createWithTwoActions(acDelay, acSpawn))

        local lb = tolua.cast(upWordBgSp:getChildByTag(37), "CCLabelTTF")
        if lb then
            local acDelay1 = CCDelayTime:create(self.commonDelay+(pageIdx==1 and 4 or 0))
            local acFade1 = CCFadeIn:create(0.5)
            lb:runAction(CCSequence:createWithTwoActions(acDelay1, acFade1))
        end
    end

    local downWordBgSp = tolua.cast(layer:getChildByTag(14), "CCSprite")
    if downWordBgSp then
        local acDelay = CCDelayTime:create(self.commonDelay+(pageIdx==1 and 4 or 0))
        local acScale = CCScaleTo:create(0.5, 1)
        local acFade = CCFadeIn:create(0.5)
        local acSpawn = CCSpawn:createWithTwoActions(acScale, acFade)
        downWordBgSp:runAction(CCSequence:createWithTwoActions(acDelay, acSpawn))

        local lb = tolua.cast(downWordBgSp:getChildByTag(37), "CCLabelTTF")
        if lb then
            local acDelay1 = CCDelayTime:create(self.commonDelay+(pageIdx==1 and 4 or 0))
            local acFade1 = CCFadeIn:create(0.5)
            lb:runAction(CCSequence:createWithTwoActions(acDelay1, acFade1))
        end
    end

    local lightSp = tolua.cast(layer:getChildByTag(15), "CCSprite")
    if lightSp then
        local acDelay = CCDelayTime:create(self.commonDelay+(pageIdx==1 and 3.5 or 0))
        local acFade = CCFadeIn:create(0.5)
        lightSp:runAction(CCSequence:createWithTwoActions(acDelay, acFade))
    end
end

function acWwyfDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    
end

function acWwyfDialog:dispose()

    if self.imgList then
        for k, v in pairs(self.imgList) do
            G_rj(v)
        end
    end

    self = nil

    -- G_rp("public/acWwyf/acWwyfImage")
    -- G_rp("public/acWwyf/acWwyfActionImage")
end