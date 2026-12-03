
-- 船坞改造厂 抽奖
dockRefitShopDialogTab2={}

function dockRefitShopDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/warAirShip/warAirShip_store", 1, true)
    G_ap("public/armyUniform/armyUniformImage3")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    return nc
end

function dockRefitShopDialogTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
    G_rj("public/dockRefit/dockRefit_bkg5.jpg")
    G_rp("public/warAirShip/warAirShip_store", 1)
    G_rp("public/armyUniform/armyUniformImage3")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
end

function dockRefitShopDialogTab2:init(layerNum,parent)

    self.layerNum = layerNum
    self.parent = parent

    self.bgLayer = CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:setPosition(0,0)

    G_addSp_noPlist(self.bgLayer, "public/dockRefit/dockRefit_bkg5.jpg", ccp(G_SW/2,G_SH-79), {anchorCcp=ccp(0.5,1), childNum=0})

    local paramTb = {nil,{dockRefitVoApi:getCfg("bdLimit")},nil}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-210), 3, "dockRefit_shopInfo", {touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=1})

    self:initContent()
    
    return self.bgLayer
end

function dockRefitShopDialogTab2:initContent()

    if G_isNull(self.bgLayer) == true then
        do return end
    end
    
    local boxBgSp = G_addSp(self.bgLayer, ccp(G_SW/2,155), "warAirShip_store_titleBkg.png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=1})

    local function clickDisplayHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local rewardTb = FormatItem(dockRefitVoApi:getCfg("drawPool"),nil,true)
        G_showRewardSmallDialog2(self.layerNum+1, rewardTb, nil, getlocal("ac_ryml_tab1"), nil, nil, nil, {showName=true})
    end
    self.displayBtnSp = G_addBtn(boxBgSp, self.layerNum, ccp(57, G_getH(boxBgSp)), nil, "adj_icon_rewardPreview.png","adj_icon_rewardPreview.png", clickDisplayHandler, {useBtn6=true, anchorCcp=ccp(0.5,0), childNum=2, touchNum=6})

    local function clickBoxHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if dockRefitVoApi:getLotteryBoxNum() < 1 then
            local rewardTb = FormatItem(dockRefitVoApi:getCfg("bdPool"),nil,true)
            G_showRewardSmallDialog2(self.layerNum+1, rewardTb, nil, getlocal("ac_ryml_tab1"), nil, nil, nil, {showName=true})
        else
            local function rewardCallBack(rewardData)
                local function actionCallBack()
                    if G_isNull(self.bgLayer) == true then
                        do return end
                    end
                    if rewardData then
                        FormatItem2(rewardData,true,true)
                    end
                    self.boxBtnSp:initWithSpriteFrameName("warAirShip_store_box.png")
                    self:refreshInfo()
                end
                self:showBoxEff(actionCallBack)
            end
            dockRefitVoApi:requestLotteryBox(rewardCallBack,dockRefitVoApi:getLotteryBoxNum())
        end
    end
    self.boxBtnSp=G_addSp(boxBgSp, ccp(G_SW-72,G_getH(boxBgSp)*0.5-12), "warAirShip_store_box.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=6, callFun=clickBoxHandler})
    self.boxNumLb = G_addWrapLb(boxBgSp, ccp(G_getPx(self.boxBtnSp),15), getlocal("ac_beerfestival_lab3",{dockRefitVoApi:getLotteryBoxNum()}), 20, 140, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    self.boxTipLb1 = G_addWrapLb(boxBgSp, ccp(30,92), getlocal("dockRefit_shopBoxTip1",{dockRefitVoApi:getLotteryNumTotal(), dockRefitVoApi:getCfg("bdLimit")}), G_getLS(20,16), 430, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top",fColor=ccc3(122,188,220)})

    self.boxTipLb2 = G_addWrapLb(boxBgSp, ccp(G_getPx(self.boxTipLb1),8), getlocal("dockRefit_shopBoxTip2",{dockRefitVoApi:getTodayLeftLotterNum()}), G_getLS(20,16), 430, {anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom", fColor=G_weakWarningColor})

    self:refreshLotteryBtn()
end

function dockRefitShopDialogTab2:showBoxEff(callBack)
    self.boxBtnSp:initWithSpriteFrameName("warAirShip_store_box.png")
    local function callFun1()
        G_addOneEff(self.boxBtnSp, ccp(G_getW(self.boxBtnSp)*0.5, G_getH(self.boxBtnSp)*0.5), 10, "warAirShip_store_eff_b", {childNum = 12, delay = 0.1, isOne = true})
    end
    local function callFun2()
        self.boxBtnSp:initWithSpriteFrameName("warAirShip_store_box_open.png")
        G_addOneEff(self.boxBtnSp, ccp(G_getW(self.boxBtnSp)*0.5, G_getH(self.boxBtnSp)*0.5), 10, "warAirShip_store_eff_a", {childNum = 12, delay = 0.1, isOne = true})
    end
    local function callFun3()
        if callBack then
            callBack()
        end
    end
    
    local acArr=CCArray:create()
    local acDelay1 = CCDelayTime:create(1)
    local acDelay2 = CCDelayTime:create(1)
    local callFunc1=CCCallFunc:create(callFun1)
    local callFunc2=CCCallFunc:create(callFun2)
    local callFunc3=CCCallFunc:create(callFun3)
    acArr:addObject(callFunc1)
    acArr:addObject(acDelay1)
    acArr:addObject(callFunc2)
    acArr:addObject(acDelay2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    self.displayBtnSp:runAction(seq)
end

function dockRefitShopDialogTab2:refreshLotteryBtn()
    if G_isNull(self.bgLayer) == true then
        do return end
    end

    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end

    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.btnLayer:setPosition(0,0)
    self.bgLayer:addChild(self.btnLayer)

    local posY = 115

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:lotteryHandler(tag)
    end

    local btnPic1 = "newUI_btn5.png"
    if dockRefitVoApi:getLotteryFreeLeftNum() > 0 then
        btnPic1 = "newUI_btn6.png"
    end
    G_addBtn(self.btnLayer, self.layerNum, ccp(G_SW/4, 70), getlocal("dockRefit_shopBtn",{1}), btnPic1, btnPic1, clickHandler, {useBtn6=true, tag=11, anchorCcp=ccp(0.5,0.5), childNum=2, touchNum=6})

    local lotteryPropItem = FormatItem(dockRefitVoApi:getCfg("drawProp"), nil, true)[1]
    local lotteryPropNum = dockRefitVoApi:getPropNum(lotteryPropItem.key)

    if dockRefitVoApi:getLotteryFreeLeftNum() > 0 then
        G_addWrapLb(self.btnLayer, ccp(G_SW/4,posY), getlocal("daily_lotto_tip_2"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_ColorEquipGreen})
    elseif lotteryPropNum > 0 then
        local itemSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_SW/4-10,posY), 40, lotteryPropItem, {touchNum=6, anchorCcp=ccp(1,0.5), isShowNum=false, isHideInfoPanelNum=true, isNoBg=true})
        G_addLb(self.btnLayer, ccp(G_getPx(itemSp)+5,G_getPy(itemSp)), "x"..lotteryPropItem.num, 20, {anchorCcp=ccp(0,0.5)})
    else
        local itemSp = G_addSp(self.btnLayer, ccp(G_SW/4-10,posY), "IconGold.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1})
        G_addLb(self.btnLayer, ccp(G_getPx(itemSp)+5,G_getPy(itemSp)), "x"..dockRefitVoApi:getCfg("cost"), 20, {anchorCcp=ccp(0,0.5)})
    end

    G_addBtn(self.btnLayer, self.layerNum, ccp(G_SW*3/4, 70), getlocal("dockRefit_shopBtn",{dockRefitVoApi:getCfg("mul")}), "newUI_btn5.png","newUI_btn5.png", clickHandler, {useBtn6=true, tag=12, anchorCcp=ccp(0.5,0.5), childNum=2, touchNum=6})

    if lotteryPropNum >= dockRefitVoApi:getCfg("mul") then
        local itemSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_SW*3/4-10,posY), 40, lotteryPropItem, {touchNum=6, anchorCcp=ccp(1,0.5), isShowNum=false, isHideInfoPanelNum=true, isNoBg=true})
        G_addLb(self.btnLayer, ccp(G_getPx(itemSp)+5,G_getPy(itemSp)), "x"..dockRefitVoApi:getCfg("mul"), 20, {anchorCcp=ccp(0,0.5)})
    else
        local itemSp = G_addSp(self.btnLayer, ccp(G_SW*3/4-10,posY), "IconGold.png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1})
        G_addLb(self.btnLayer, ccp(G_getPx(itemSp)+5,G_getPy(itemSp)), "x"..(dockRefitVoApi:getCfg("cost")*dockRefitVoApi:getCfg("mul")), 20, {anchorCcp=ccp(0,0.5)})
    end

end

function dockRefitShopDialogTab2:lotteryHandler(tag)

    local lotteryNum = tag == 12 and dockRefitVoApi:getCfg("mul") or 1 -- 是否十连抽
    local usegem, free = nil, nil
    local lotteryPropItem = FormatItem(dockRefitVoApi:getCfg("drawProp"), nil, true)[1]
    local lotteryPropNum = dockRefitVoApi:getPropNum(lotteryPropItem.key)
    if lotteryNum > 1 then
        if lotteryPropNum < lotteryNum then
            usegem = true
        end
    else
        if dockRefitVoApi:getLotteryFreeLeftNum() > 0 then
            free = true
        elseif lotteryPropNum < 1 then
            usegem = true
        end
    end

    if dockRefitVoApi:getTodayLeftLotterNum() < lotteryNum then
        if lotteryNum == 1 and free == true then
        else
            G_showTipsDialog(getlocal("dockRefit_shopBoxTip3"))
            do return end
        end
    end

    local costGems = 0
    if usegem == true then
        costGems = dockRefitVoApi:getCfg("cost")*lotteryNum
        local needGem=costGems-playerVoApi:getGems()
        if needGem>0 then
            GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,costGems)
            do return end
        end
    end

    local function lotteryCallBack(rewardData)
        self:displayRewardLayer(rewardData)
        if usegem == true then
            playerVoApi:setGems(playerVoApi:getGems()-costGems)
        end
        self:refreshInfo()
    end
    local function confirm()
        dockRefitVoApi:requestLottery(lotteryCallBack, usegem, free, lotteryNum)
    end
    if usegem == true then
        local item={}
        item["u"]={}
        item["u"]["gems"]=costGems
        item=FormatItem(item)[1]
        warAirShipVoApi:showUseDialog(self.layerNum+1, item, confirm, lotteryNum)
    else
        confirm()
    end
end


function dockRefitShopDialogTab2:displayRewardLayer(reward)
    
    if self.effectLayer then
        do return end
    end
    
    self.effectLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.effectLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.effectLayer:setAnchorPoint(ccp(0.5, 0))
    self.effectLayer:setPosition(G_VisibleSizeWidth / 2, 0)
    self.effectLayer:setOpacity(0)
    self.effectLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.bgLayer:addChild(self.effectLayer, 3)
    
    local effectSp = CCSprite:createWithSpriteFrameName("aum_lotteryAc_1_1.png")
    effectSp:setAnchorPoint(ccp(0.5, 0.5))
    effectSp:setPosition(self.effectLayer:getContentSize().width / 2, G_VisibleSizeHeight/2)
    self.effectLayer:addChild(effectSp)
    effectSp:setScale(2)
    G_setBlendFunc(effectSp, GL_SRC_ALPHA, GL_ONE)
    
    local animate = G_getImageSequenceAnimate("aum_lotteryAc_1_", 1, 15, 1 / 15)
    local function effectEndHandler()
        self.effectLayer:removeFromParentAndCleanup(true)
        self.effectLayer = nil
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
    end
    self.showRewardEndFlag = false
    self.rewardLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), clickRewardLayer)
    self.rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    self.rewardLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.rewardLayer:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2)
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
        local iconSp = G_addItem(self.rewardLayer, self.layerNum, ccp(0, 0), 30, propItem, {touchNum=8, anchorCcp=ccp(0.5,0.5), isShowNum=true, childNum=1, numSize=20, numTag=137})
        iconSp:setScale(0)

        local numLb = tolua.cast(iconSp:getChildByTag(137), "CCLabelTTF")
        if numLb then
            numLb:setScale(0.35)
        end

        if lotteryNum == 1 then
            iconSp:setPosition(getCenterPoint(self.rewardLayer))
        else
            iconSp:setPosition(k==lotteryNum and G_SW/2 or posXTb[((k-1)%3)+1], G_VisibleSizeHeight / 2 + 200 - (math.floor((k - 1) / oneRowNum) * 150))
        end
        table.insert(iconSpList, iconSp)
        
        local propQulity = dockRefitVoApi:getPropQuality(propItem.key)
        if propQulity then
            local lightSp = CCSprite:createWithSpriteFrameName("adj_effect_light" .. propQulity .. ".png")
            lightSp:setAnchorPoint(ccp(0.5, 0.5))
            lightSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY())
            lightSp:setVisible(false)
            self.rewardLayer:addChild(lightSp, 4)
            G_setBlendFunc(lightSp,GL_SRC_ALPHA, GL_ONE)
            lightSpList[k] = lightSp
            iconSp.childList = {}
            
            if propQulity >= 3 then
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

function dockRefitShopDialogTab2:refreshInfo()
    if G_isNull(self.bgLayer) == true then
        do return end
    end
    if G_isNull(self.boxTipLb1) == false then
        self.boxTipLb1:setString(getlocal("dockRefit_shopBoxTip1",{dockRefitVoApi:getLotteryNumTotal(), dockRefitVoApi:getCfg("bdLimit")}))
    end
    if G_isNull(self.boxTipLb2) == false then
        self.boxTipLb2:setString(getlocal("dockRefit_shopBoxTip2",{dockRefitVoApi:getTodayLeftLotterNum()}))
    end
    if G_isNull(self.boxNumLb) == false then
        self.boxNumLb:setString(getlocal("ac_beerfestival_lab3",{dockRefitVoApi:getLotteryBoxNum()}))
    end
    G_showLoginLoading()
    self:refreshLotteryBtn()
    G_cancleLoginLoading()
end

function dockRefitShopDialogTab2:tick()
    if G_isNull(self.bgLayer) == true then
        do return end
    end
    -- 跨天重置
    if G_isToday(dockRefitVoApi:getLotteryLastTime()) == false then
        dockRefitVoApi:resetLotteryData()
    end
    self:refreshInfo()
end

