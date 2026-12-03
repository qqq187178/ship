acNszbTab1 = commonDialog:new()
function acNszbTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acNszbTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initTableView()
    return self.bgLayer
end

function acNszbTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 0))
    bottomBg:setPosition(ccp(G_VisibleSizeWidth/ 2, 12))
    self.bgLayer:addChild(bottomBg)
    if G_isIphoneX()==true then
        bottomBg:setScaleY(2)
    elseif G_isIphone5()==true then
        bottomBg:setScaleY(1.5)
    end
    
    local hadNumLb = GetTTFLabel("",G_getLS(20,18))
    hadNumLb:setAnchorPoint(ccp(0,0.5))
    hadNumLb:setPosition(ccp(240,G_VisibleSizeHeight-380 + 25))
    self.bgLayer:addChild(hadNumLb)
    hadNumLb:setTag(51)
    
    local costIcon = CCSprite:createWithSpriteFrameName("acNszb_pointIcon.png")
    costIcon:setScale(50/math.max(costIcon:getContentSize().width,costIcon:getContentSize().height))
    costIcon:setAnchorPoint(ccp(0.5,0.5))
    costIcon:setPosition(ccp(hadNumLb:getPositionX() +  hadNumLb:getContentSize().width + 30, hadNumLb:getPositionY()))
    self.bgLayer:addChild(costIcon)
    costIcon:setTag(52)
    local rechargeY,rewardY = G_VisibleSizeHeight-380,G_VisibleSizeHeight-540
    if G_isIphone5() == true or G_isIphoneX() == true then
        rechargeY = G_VisibleSizeHeight-400
        rewardY = G_VisibleSizeHeight-580
    end
    self:initRecharge(rechargeY)
    self:initReward(rewardY)
end

function acNszbTab1:initRecharge(posY)
    local fontSize = G_getLS(20,16)

    local infoBg =LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96),function()end)
    infoBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40,160))
    infoBg:setAnchorPoint(ccp(0.5,1))
    infoBg:setPosition(G_VisibleSizeWidth*0.5,posY)
    self.bgLayer:addChild(infoBg)

    local tipLb = GetTTFLabelWrap(getlocal("ac_nszb_recharge_tip"), fontSize, CCSizeMake(G_VisibleSizeWidth-40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    tipLb:setAnchorPoint(ccp(0.5,1))
    tipLb:setPosition(ccp(G_VisibleSizeWidth * 0.5,posY - 10))
    self.bgLayer:addChild(tipLb)
    tipLb:setColor(G_subTitleColor)

    local function goCharge( ... )
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        G_goToDialog("gb", self.layerNum + 1, true)
    end
    local goChargeBtn=GetButtonItem("dailyTask3_btn.png","dailyTask3_btnDown.png","dailyTask3_btnDown.png",goCharge,12,getlocal("ac_anniversary2_btn_gocharge"),fontSize,13)
    goChargeBtn:setAnchorPoint(ccp(0.5,0.5))
    local goChargeMenu=CCMenu:createWithItem(goChargeBtn)
    goChargeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    goChargeMenu:setPosition(ccp(G_VisibleSizeWidth-100,posY-80))
    self.bgLayer:addChild(goChargeMenu)

    local rechargeLb = GetTTFLabelWrap("", fontSize, CCSizeMake(180, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentCenter)
    rechargeLb:setAnchorPoint(ccp(1,0.5))
    rechargeLb:setPosition(ccp(G_VisibleSizeWidth-55,goChargeMenu:getPositionY() - goChargeBtn:getContentSize().height * 0.5 - 40))
    self.bgLayer:addChild(rechargeLb)
    rechargeLb:setTag(11)

    local rechargeIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    rechargeIcon:setAnchorPoint(ccp(0,0.5))
    rechargeIcon:setPosition(ccp(G_VisibleSizeWidth-55,rechargeLb:getPositionY()))
    self.bgLayer:addChild(rechargeIcon)

    local barW = 380
    local barX,barY = G_VisibleSizeWidth*0.5 - 90,posY-100
    AddProgramTimer(self.bgLayer,ccp(barX,barY),14,15,"","acNszb_barBg.png","acNszb_bar.png",16,1,1)

    local chargeCfg = acNszbVoApi:getNeedCharge()
    local len = SizeOfTable(chargeCfg)
    local spaceW = barW/len
    local score--积分倍率
    local scoreLb,chargeLb--,gemIcon
    local lbX,scoreLbY,chargeLbY = barX - barW * 0.5, barY + 50,barY - 30

    chargeLb = GetTTFLabel("0",fontSize)
    chargeLb:setAnchorPoint(ccp(0.5,0.5))
    chargeLb:setPosition(ccp(lbX,chargeLbY))
    self.bgLayer:addChild(chargeLb)

    lbX = lbX + spaceW

    local trangleIcon
    for i=1,len do
        score =  acNszbVoApi:getScoreUpByIndex(i)
        scoreLb = GetTTFLabel(getlocal("ac_nszb_rebate",{score}),fontSize)
        scoreLb:setAnchorPoint(ccp(0.5,0.5))
        scoreLb:setPosition(ccp(lbX,scoreLbY))
        self.bgLayer:addChild(scoreLb)

        trangleIcon = CCSprite:createWithSpriteFrameName("acNszb_trangle.png")
        trangleIcon:setAnchorPoint(ccp(0.5,0))
        trangleIcon:setPosition(ccp(lbX,scoreLbY - 40))
        self.bgLayer:addChild(trangleIcon)

        chargeLb = GetTTFLabel(chargeCfg[i],fontSize)
        -- gemIcon = CCSprite:createWithSpriteFrameName("IconGold.png")

        chargeLb:setAnchorPoint(ccp(0.5,0.5))
        chargeLb:setPosition(ccp(lbX,chargeLbY))
        self.bgLayer:addChild(chargeLb)

        -- gemIcon:setAnchorPoint(ccp(0,0.5))
        -- gemIcon:setPosition(ccp(chargeLb:getPositionX()+chargeLb:getContentSize().width,chargeLb:getPositionY()))
        -- self.bgLayer:addChild(gemIcon)

        lbX = lbX + spaceW
    end
    self:updateRecharge()
end

function acNszbTab1:updateRecharge()
    local chargeValue = acNszbVoApi:getTotalRecharge()
    local rechargeLb = tolua.cast(self.bgLayer:getChildByTag(11), "CCLabelTTF")
    rechargeLb:setString(getlocal("ac_nszb_recharge_num",{chargeValue}))

    local timerSpriteLv=tolua.cast(self.bgLayer:getChildByTag(14),"CCProgressTimer")
    timerSpriteLv:setPercentage(acNszbVoApi:getChargePercent())
end

function acNszbTab1:initReward(posY)
    local rCfg = acNszbVoApi:getRewardListCfgForShow()
    local len = SizeOfTable(rCfg)
    local spaceW = (G_VisibleSizeWidth - 40)/len
    local itemCfg
    local reward
    local boxBg,lightSp
    local boxIcon,scoreLb,scoreIcon
    local boxScale = 1
    local iconX,iconY = 20,posY - 60
    local scoreLbY
    local vo = acNszbVoApi:getAcVo()

    local function backFun()
        self:updateUI()
    end

    local function showDetail(hd,fn,idx)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local rIndex = rCfg[idx-20]
        local itemCfg = acNszbVoApi:getRewardCfgByIndex(rIndex)
        if itemCfg then
            local reward = FormatItem(itemCfg.r,nil,true)[1]
            if reward.type=="se" or reward.type=="se2" then
                require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
                local smallDialog=superEquipInfoDialog:new()
                smallDialog:init(self.layerNum+1,reward.key,4)
            else
                acNszbVoApi:showRewardSDialog(rIndex,self.layerNum+1,backFun)
            end
        end
    end
    for i=1,len do
        if rCfg[i] then
            itemCfg = acNszbVoApi:getRewardCfgByIndex(rCfg[i])
            if itemCfg then
                local bgStr = "acNszb_boxBg"..itemCfg.order..".png"
                if itemCfg.order == 5 and (vo.cfgIndex == 2 or vo.cfgIndex == 4)then
                    bgStr = "acNszb_boxBg_v2_"..itemCfg.order..".png"
                end
                if itemCfg.color == 6 then
                    bgStr = "acNszb_boxBg_v2_5.png"
                end
                boxBg = LuaCCSprite:createWithSpriteFrameName(bgStr,showDetail)
                reward = FormatItem(itemCfg.r,nil,true)[1]
                boxIcon = nil
                -- if reward.type=="se" or reward.type=="se2" then
                if itemCfg.order == 5 then
                    iconX = G_VisibleSizeWidth * 0.5
                    iconY = posY - 235
                    scoreLbY = iconY - 100
                    local menuY = scoreLbY - 45
                    if G_isIphone5() == true or G_isIphoneX() == true then
                        iconY = posY - 280
                        scoreLbY = iconY - 120
                        menuY = scoreLbY - 55
                    end
                    boxIcon= CCSprite:createWithSpriteFrameName(reward.pic)
                    boxScale = 0.9
                    if vo.cfgIndex == 2 then
                        boxScale = 1.4
                    end
                    local function rewardHandler(tag,object)
                        PlayEffect(audioCfg.mouseClick)
                        local rIndex = rCfg[tag - 20]
                        acNszbVoApi:getPointReward(rIndex,backFun)
                    end
                    self.rewardBtn=GetButtonItem("common_by_btn.png","common_by_btnDown.png","common_by_btnDown.png",rewardHandler,20+len,"",G_getLS(20,18),20)
                    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
                    rewardMenu:setPosition(ccp(G_VisibleSizeWidth * 0.5,menuY))
                    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-5)
                    self.bgLayer:addChild(rewardMenu)
                else
                    boxIcon= CCSprite:createWithSpriteFrameName("acNszb_box"..itemCfg.order..".png")
                    boxScale = 1
                    iconX = iconX + spaceW
                    scoreLbY = iconY - 70
                end

                if boxBg then
                    boxBg:setTouchPriority(-(self.layerNum-1)*20-5)
                    boxBg:setAnchorPoint(ccp(0.5,0.5))
                    boxBg:setPosition(ccp(iconX,iconY))
                    self.bgLayer:addChild(boxBg)
                    boxBg:setTag(20+i)
                end

                lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                lightSp:setAnchorPoint(ccp(0.5,0.5))
                lightSp:setScale(0.75)
                lightSp:setPosition(getCenterPoint(boxBg))
                boxBg:addChild(lightSp,1)
                lightSp:setTag(1)
                lightSp:setVisible(false)


                if boxIcon then
                    boxIcon:setAnchorPoint(ccp(0.5,0.5))
                    boxIcon:setPosition(getCenterPoint(boxBg))
                    boxBg:addChild(boxIcon,2)
                    boxIcon:setTag(2)
                    boxIcon:setScale(boxScale)
                end

                scoreIcon = CCSprite:createWithSpriteFrameName("acNszb_pointIcon.png")
                scoreIcon:setScale(0.4)
                scoreIcon:setTag(30+i)
                scoreLb = GetTTFLabel(itemCfg.needScore,G_getLS(20,18))
                scoreLb:setAnchorPoint(ccp(0,0.5))
                scoreLb:setTag(40+i)
                scoreIcon:setAnchorPoint(ccp(0,0.5))
                scoreIcon:setPosition(ccp(iconX - (scoreIcon:getContentSize().width * scoreIcon:getScaleX()+scoreLb:getContentSize().width)*0.5,scoreLbY))
                self.bgLayer:addChild(scoreIcon)
                scoreLb:setPosition(scoreIcon:getPositionX()+scoreIcon:getContentSize().width * scoreIcon:getScaleX(),scoreLbY)
                self.bgLayer:addChild(scoreLb)
            end
        end
    end

    self:updateReward()
end

function acNszbTab1:updateReward()
    if self.rewardBtn then
        local pNum=acNszbVoApi:getPointNum()
        local rCfg = acNszbVoApi:getRewardListCfgForShow()
        local len = SizeOfTable(rCfg)
        for i=1,len do
            local boxBg = tolua.cast(self.bgLayer:getChildByTag(20+i),"CCSprite")
            local scoreIcon = tolua.cast(self.bgLayer:getChildByTag(30+i),"CCSprite")
            local scoreLb = tolua.cast(self.bgLayer:getChildByTag(40+i),"CCLabelTTF")
            if boxBg then
                local lightSp = tolua.cast(boxBg:getChildByTag(1),"CCSprite")
                local boxIcon = tolua.cast(boxBg:getChildByTag(2),"CCSprite")
                if lightSp then
                    local itemCfg = acNszbVoApi:getRewardCfgByIndex(rCfg[i])
                    if itemCfg then
                        local isHad = acNszbVoApi:isHadPointRewardByIndex(rCfg[i])
                        if isHad == true then
                            scoreIcon:setVisible(false)
                            scoreLb:setString(getlocal("activity_hadReward"))
                            scoreLb:setPositionX(boxBg:getPositionX()-scoreLb:getContentSize().width * 0.5)
                        else
                            scoreIcon:setVisible(true)
                            scoreLb:setString(tostring(itemCfg.needScore))
                            scoreLb:setPositionX(scoreIcon:getPositionX()+scoreIcon:getContentSize().width * scoreIcon:getScaleX())
                        end
                        if pNum >= itemCfg.needScore and isHad == false then
                            if lightSp:isVisible() == false then
                                lightSp:setVisible(true)
                                if boxIcon then
                                    local time = 0.14
                                    local rotate1=CCRotateTo:create(time, 30)
                                    local rotate2=CCRotateTo:create(time, -30)
                                    local rotate3=CCRotateTo:create(time, 20)
                                    local rotate4=CCRotateTo:create(time, -20)
                                    local rotate5=CCRotateTo:create(time, 0)

                                    local delay=CCDelayTime:create(1)
                                    local acArr=CCArray:create()
                                    acArr:addObject(rotate1)
                                    acArr:addObject(rotate2)
                                    acArr:addObject(rotate3)
                                    acArr:addObject(rotate4)
                                    acArr:addObject(rotate5)
                                    acArr:addObject(delay)
                                    local seq=CCSequence:create(acArr)
                                    local repeatForever=CCRepeatForever:create(seq)
                                    boxIcon:runAction(repeatForever)
                                end
                            end
                        else
                            if lightSp:isVisible() == true then
                                lightSp:setVisible(false)
                                boxIcon:stopAllActions()
                                boxIcon:setRotation(0)
                            end
                        end
                    end
                end
            end
        end
        local itemCfg = acNszbVoApi:getRewardCfgByIndex(rCfg[len])
        local btnStr
        if acNszbVoApi:isHadPointRewardByIndex(rCfg[len]) == true then
            self.rewardBtn:setEnabled(false)
            btnStr = getlocal("activity_hadReward")
        else
            btnStr = getlocal("daily_scene_get")
            if acNszbVoApi:getPointNum() >= itemCfg.needScore then 
                self.rewardBtn:setEnabled(true)
            else
                self.rewardBtn:setEnabled(false)
            end
        end
        local btnLb = tolua.cast(self.rewardBtn:getChildByTag(20),"CCLabelTTF")
        if btnLb then
            btnLb:setString(btnStr)
        end
    end
end

function acNszbTab1:updateUI()
    if self and self.bgLayer then
        local hadNumLb = tolua.cast(self.bgLayer:getChildByTag(51),"CCLabelTTF")
        if hadNumLb then
            local pNum=acNszbVoApi:getPointNum()
            hadNumLb:setString(getlocal("ac_nszb_point",{pNum}))
            local costIcon = tolua.cast(self.bgLayer:getChildByTag(52),"CCSprite")
            if costIcon then
                costIcon:setPositionX(hadNumLb:getPositionX() + hadNumLb:getContentSize().width + 30)
            end
        end
        self:updateRecharge()
        self:updateReward()
    end
end

function acNszbTab1:dispose()
    self.rewardBtn = nil
    self.parent = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end
