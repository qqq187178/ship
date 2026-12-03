--涂装兑换主面板（202-4服）
acTzdhDialog=commonDialog:new()

function acTzdhDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.initFlag = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
    spriteController:addPlist("public/aliencampsite2.plist")
    spriteController:addTexture("public/aliencampsite2.png")

    G_ap("public/acTzdhImages", 1)
    return nc
end

function acTzdhDialog:initTableView()
    self.panelLineBg:setVisible(false)
    local vo=acTzdhVoApi:getAcVo()

    if vo and vo.version and vo.version == 3 then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local function nilFun( ... )
            -- body
        end
        local topBg = LuaCCScale9Sprite:create("public/ac_tzdh_bigBg_v3.jpg",CCRect( ),CCRect(414,480,10,10),nilFun)
        local middleBg = CCSprite:create("public/ac_tzdh_bg1_v3.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        print("G_VisibleSizeWidth,G_VisibleSizeHeight",G_VisibleSizeWidth,G_VisibleSizeHeight)

        topBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-85))
        topBg:setAnchorPoint(ccp(0.5, 1))
        topBg:setPosition(ccp(G_VisibleSizeWidth/ 2, G_VisibleSizeHeight-85))
        self.bgLayer:addChild(topBg)

        middleBg:setAnchorPoint(ccp(0.5,1))
        if G_isIphoneX()==true or G_isIphone5()==true then
            middleBg:setPosition(ccp(G_VisibleSizeWidth/2 , G_VisibleSizeHeight-390))
        else
            middleBg:setPosition(ccp(G_VisibleSizeWidth/2 , G_VisibleSizeHeight-350))
        end
        self.bgLayer:addChild(middleBg)
        middleBg:setTag(88)
        
    else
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
    end


    local timeLabel = GetTTFLabel(getlocal("activity_timeLabel")..acTzdhVoApi:getTimeStr(), 20)
    timeLabel:setAnchorPoint(ccp(0.5, 0.5))
    timeLabel:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 110))
    self.bgLayer:addChild(timeLabel)

    -- G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_VisibleSizeWidth-40,G_VisibleSizeHeight - 110), 4, "ac_tzdh_info",{touchNum=5, scale=0.8, anchorCcp=ccp(0.5,0.5),paramTb={}})
    
    local function showInfo()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local adjCfg = heroAdjutantVoApi:getAdjutantCfg()
        local tabStr = {
            getlocal("ac_tzdh_info1"),
            getlocal("ac_tzdh_info2"),
            getlocal("ac_tzdh_info3"),
            getlocal("ac_tzdh_info4"),
        }
        
        if vo and vo.version and vo.version>1 then
            tabStr = {
            getlocal("ac_tzdh_info1_v"..vo.version),
            getlocal("ac_tzdh_info2_v"..vo.version),
            getlocal("ac_tzdh_info3_v"..vo.version),
            getlocal("ac_tzdh_info4_v"..vo.version),
            }
        end
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward(acTzdhVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr[3] = getlocal("sh_ac_tzdh_info3",{reward.name,reward.name})
            if vo and vo.version and vo.version>1 then
                tabStr[3] = getlocal("sh_ac_tzdh_info3_v"..vo.version,{reward.name,reward.name})
            end
        end
        local titleStr = getlocal("activity_baseLeveling_ruleTitle")
        require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
        tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, titleStr, tabStr, nil, 25)
    end
    local infoBtn = GetButtonItem("new_info_btn.png", "new_info_btn_down.png", "new_info_btn_down.png", showInfo)
    infoBtn:setScale(0.8)
    local infoMenu = CCMenu:createWithItem(infoBtn)
    infoMenu:setPosition(ccp(G_VisibleSizeWidth-40,G_VisibleSizeHeight - 110))
    infoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(infoMenu)

    local descStr = "ac_tzdh_desc"
    local labelHeight = 70
    if vo and vo.version and vo.version>1 then
        descStr = "ac_tzdh_desc_v"..vo.version
        labelHeight = 75
    end

    G_addLabelView(self.bgLayer, self.layerNum, ccp(50,G_VisibleSizeHeight - 210), CCSizeMake(G_VisibleSizeWidth-100,labelHeight), getlocal(descStr), {fontsize=G_getLS(20,16), lbType="left",fColor=G_weakWarningColor})

    local rechargeBgH = 150
    local rechargeBgY = G_VisibleSizeHeight-250
    -- if G_isIphoneX()==true then
    --     rechargeBgH = 250
    -- elseif G_isIphone5()==true then
    --     rechargeBgH = 200
    -- end
    local titleBgName = "aliencampsite_titleBkg_v2.png"
    local space = CCRect(181,31,1,1)
    local gap = 60
    if vo and vo.version and vo.version>1 then
        titleBgName = "acTzdh_titleBkg_v"..vo.version..".png"
        if vo.version==2 then
            space = CCRect(208,25,1,1)
        elseif vo.version==3 then
            space = CCRect(300,80,1,1)
            gap = 30
            rechargeBgH = 130
            if G_isIphoneX()==true or G_isIphone5()==true then
                rechargeBgY = G_VisibleSizeHeight-260
            else
                rechargeBgY = G_VisibleSizeHeight-220
            end
        end
    end

    self.rechargeBg=LuaCCScale9Sprite:createWithSpriteFrameName(titleBgName,space,function () end)
    self.rechargeBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-gap,rechargeBgH))
    self.rechargeBg:setAnchorPoint(ccp(0.5,1))
    self.rechargeBg:setPosition(ccp(G_VisibleSizeWidth * 0.5,rechargeBgY))
    self.bgLayer:addChild(self.rechargeBg)

    local btnY = self.rechargeBg:getPositionY()-self.rechargeBg:getContentSize().height - 40
    -- 抽奖记录
    local function showDetail()
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then 
                G_cancleLoginLoading()
                if sData.data.report and #sData.data.report==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end

                local record={}
                if sData.data.report then
                    for k,v in pairs(sData.data.report) do
                        local reward={}
                        if v[3] then
                            reward = FormatItem(v[3])
                        end
                        if v[4] then
                            local shenheItem = FormatItem(v[4])[1]
                            if shenheItem then
                                table.insert(reward,1,shenheItem)
                            end
                        end
                        local desc
                        if base.harmonyversion==1 then
                            desc=getlocal("sh_ac_tzdh_designBtn",{v[5]})
                        else
                            if vo and vo.version and vo.version> 1 then
                                desc=getlocal("ac_tzdh_designBtn_v"..vo.version,{v[5]})
                            else
                                desc=getlocal("ac_tzdh_designBtn",{v[5]})
                            end
                        end
                     
                        local colorTb={nil,G_ColorYellowPro,nil}
                        table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                    end
                end
                local function sortFunc(a,b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time)>tonumber(b.time)
                    end
                end
                table.sort(record,sortFunc)
                local recordCount=SizeOfTable(record)
                if recordCount==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("ac_Gqlh_log"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        G_showLoginLoading()
        socketHelper:tzdh_getLog(callback)
    end
    local recodeStr = "ac_tzdh_lotteryRecode"
    if vo and vo.version and vo.version>1 then
        recodeStr = "ac_tzdh_lotteryRecode_v"..vo.version
    end
    local recodeBtn = GetButtonItem6("adj_icon_record.png",showDetail,getlocal(recodeStr),G_getLS(22,16),101,120,1)
    local recodeMenu = CCMenu:createWithItem(recodeBtn)
    recodeMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    recodeMenu:setAnchorPoint(ccp(0.5,0.5))
    recodeMenu:setPosition(70,btnY)
    self.bgLayer:addChild(recodeMenu)

    -- 奖励预览
    local function btnHandler( ... )
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local reward = acTzdhVoApi:getPoolCfg()
        if reward then
            require "luascript/script/game/scene/gamedialog/activityAndNote/showRewardDialog"
            local sd=showRewardDialog:new()
            local str = "ac_tzdh_lotteryView"
            if vo and vo.version and vo.version>1 then
                str = "ac_tzdh_lotteryView_v"..vo.version
            end
            sd:init(self.layerNum+1,reward,getlocal(str))
        end
    end
    local viewStr = "ac_tzdh_lotteryView"
    if vo and vo.version and vo.version>1 then
        viewStr = "ac_tzdh_lotteryView_v"..vo.version
    end
    local viewBtn = GetButtonItem6("ac_tzdh_view.png",btnHandler,getlocal(viewStr),G_getLS(22,18),101,120,1)
    local viewMenu = CCMenu:createWithItem(viewBtn)
    viewMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    viewMenu:setAnchorPoint(ccp(0.5,0.5))
    viewMenu:setPosition(G_VisibleSizeWidth-70,btnY)
    self.bgLayer:addChild(viewMenu)

    if vo and vo.version and vo.version== 3 then
        recodeMenu:setPosition(60,btnY)
        viewMenu:setPosition(recodeMenu:getPositionX(),btnY-recodeBtn:getContentSize().height-50)
    end

    local function refreshBack()
        self.initFlag = true
        local item = acTzdhVoApi:getLotteryCostProp()
        
        local itemSp=CCSprite:createWithSpriteFrameName(item.pic)
        itemSp:setAnchorPoint(ccp(0.5,0.5))
        itemSp:setScale(50/itemSp:getContentSize().width)
        if vo and vo.version and vo.version==3 then
            itemSp:setPosition(ccp(70,G_VisibleSizeHeight - 250))
            if G_isIphoneX()==true or G_isIphone5()==true then
                itemSp:setPosition(ccp(70,G_VisibleSizeHeight - 280))
            end
        else
            itemSp:setPosition(ccp(70,G_VisibleSizeHeight - 235))
        end
        self.bgLayer:addChild(itemSp)

        local pNum = acTzdhVoApi:getPropNum()--图纸拥有数量
        local numLabel=GetTTFLabel("x"..pNum,G_t11)
        numLabel:setAnchorPoint(ccp(0,0.5))
        numLabel:setPosition(100,itemSp:getPositionY())
        self.bgLayer:addChild(numLabel)
        numLabel:setTag(30)

        self:initTotalRecharge()
        if vo and vo.version and vo.version==3 then
            local middleBg = tolua.cast(self.bgLayer:getChildByTag(88),"CCSprite")
            self:initExchangeV3(middleBg:getPositionY()-middleBg:getContentSize().height+80)
            self:initLottery(10)
        else
            self:initExchange(btnY - 330)
            self:initLottery(btnY - 480)
        end
        
    end
    acTzdhVoApi:getAcData(refreshBack)
end

function acTzdhDialog:initTotalRecharge()
    local vo=acTzdhVoApi:getAcVo()
    local totalW,totalH = self.rechargeBg:getContentSize().width,self.rechargeBg:getContentSize().height
    local color = G_subTitleColor
    if vo and vo.version and vo.version>1 then
        if vo.version == 3 then
            totalH = totalH+20
        end
        color = G_ColorYellow
    end
    local totalLb=GetTTFLabelWrap(getlocal("ac_tzdh_totalRecharge"),G_getLS(22,20),CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    totalLb:setAnchorPoint(ccp(0.5,1))
    totalLb:setPosition(ccp(totalW*0.5,totalH - 6))
    self.rechargeBg:addChild(totalLb)
    totalLb:setColor(color)

    local rechargeValue = acTzdhVoApi:getTotalRecharge()
    local minGems,maxGems = acTzdhVoApi:getCurTotalRechargeMinAndMax()
    local percent = 0
    if rechargeValue >= maxGems then
        percent = 1
    elseif rechargeValue > minGems then
        percent = (rechargeValue - minGems)/(maxGems - minGems)
    end

    local barX,barY = totalW*0.5 - 60,totalH*0.5 - 14
    local barScaleX = 1
    local barName1 = "ac_tzdh_barBg.png"
    local barName2 = "ac_tzdh_bar.png"
    if vo and vo.version and vo.version==2 then
        barName1 = "ac_tzdh_barBg_v"..vo.version..".png"
        barName2 = "ac_tzdh_bar_v"..vo.version..".png"
    end
    if vo and vo.version and vo.version==3 then
        barScaleX = 1.1
        barX = totalW*0.5 - 50
    end
    AddProgramTimer(self.rechargeBg,ccp(barX,barY),11,12,nil,barName1,barName2,13,barScaleX,1)
    local rechargeBar = tolua.cast(self.rechargeBg:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(percent*100)

    local minLb = GetTTFLabel(minGems,20)
    minLb:setAnchorPoint(ccp(0.5,0.5))
    minLb:setPosition(barX - 190,barY - 25)
    self.rechargeBg:addChild(minLb)
    minLb:setTag(21)

    local maxLb = GetTTFLabel(maxGems,20)
    maxLb:setAnchorPoint(ccp(0.5,0.5))
    maxLb:setPosition(barX + 190,minLb:getPositionY())
    self.rechargeBg:addChild(maxLb)
    maxLb:setTag(22)

    local rechargeLb = GetTTFLabel(getlocal("ac_tzdh_recharge",{rechargeValue}),G_getLS(20,18))
    rechargeLb:setAnchorPoint(ccp(0.5,0.5))
    rechargeLb:setPosition(ccp(barX,barY+30))
    self.rechargeBg:addChild(rechargeLb)
    rechargeLb:setTag(23)

    local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp:setAnchorPoint(ccp(0, 0.5))
    goldSp:setPosition(ccp(rechargeLb:getPositionX() + rechargeLb:getContentSize().width * 0.5,rechargeLb:getPositionY()))
    self.rechargeBg:addChild(goldSp)
    goldSp:setTag(26)
    
    local function btnCallBack()
        self:updateShow()
    end
    local function btnHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        acTzdhVoApi:showRewardSDialog(self.layerNum+1,btnCallBack)
    end

    local boxItem = GetButtonItem6("ac_tzdh_box.png",btnHandler)
    boxItem:setTag(10)
    local boxMenu = CCMenu:createWithItem(boxItem)
    boxMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    boxMenu:setAnchorPoint(ccp(0.5,0.5))
    boxMenu:setPosition(totalW-65,totalH * 0.5)
    self.rechargeBg:addChild(boxMenu,2)
    boxMenu:setTag(24)


    local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    lightSp:setScale(0.8)
    lightSp:setPosition(ccp(boxMenu:getPositionX(),boxMenu:getPositionY()))
    if vo and vo.version and vo.version == 3 then
        lightSp:setPosition(ccp(boxMenu:getPositionX(),boxMenu:getPositionY()-10))
    end
    self.rechargeBg:addChild(lightSp,1)
    lightSp:setTag(25)
    lightSp:setVisible(false)

    self:updateRecharge()
end

function acTzdhDialog:updateRecharge()
    local rechargeValue = acTzdhVoApi:getTotalRecharge()
    local minGems,maxGems,hadReward = acTzdhVoApi:getCurTotalRechargeMinAndMax()
    local percent = 0
    if rechargeValue >= maxGems then
        percent = 1
    elseif rechargeValue > minGems then
        percent = (rechargeValue - minGems)/(maxGems - minGems)
    end
    local rechargeBar = tolua.cast(self.rechargeBg:getChildByTag(11),"CCProgressTimer")
    rechargeBar:setPercentage(percent*100)

    local minLb = tolua.cast(self.rechargeBg:getChildByTag(21),"CCLabelTTF")
    minLb:setString(tostring(minGems))

    local maxLb = tolua.cast(self.rechargeBg:getChildByTag(22),"CCLabelTTF")
    maxLb:setString(tostring(maxGems))

    local rechargeLb= tolua.cast(self.rechargeBg:getChildByTag(23),"CCLabelTTF")
    rechargeLb:setString(getlocal("ac_tzdh_recharge",{rechargeValue}))

    local goldSp = tolua.cast(self.rechargeBg:getChildByTag(26),"CCSprite")
    goldSp:setPositionX(rechargeLb:getPositionX()+rechargeLb:getContentSize().width*0.5)

    local boxMenu = tolua.cast(self.rechargeBg:getChildByTag(24),"CCMenu")
    local boxItem = tolua.cast(boxMenu:getChildByTag(10),"CCMenuItemSprite")
    if rechargeValue >= maxGems and hadReward == false then
        if self.rechargePlay == nil then 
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
            boxItem:runAction(repeatForever)

            local lightSp = tolua.cast(self.rechargeBg:getChildByTag(25),"CCSprite")
            if lightSp then
                lightSp:setVisible(true)
            end
            local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            starParticleS:setPositionType(kCCPositionTypeFree)
            starParticleS:setPosition(ccp(boxMenu:getPositionX(),boxMenu:getPositionY()))
            self.rechargeBg:addChild(starParticleS,4)
            starParticleS:setTag(27)

            self.rechargePlay = true
        end
    elseif self.rechargePlay == true then
        boxItem:stopAllActions()
        local lightSp = tolua.cast(self.rechargeBg:getChildByTag(25),"CCSprite")
        if lightSp then
            lightSp:setVisible(false)
        end
        local starParticleS = tolua.cast(self.rechargeBg:getChildByTag(27),"CCParticleSystemQuad")
        if starParticleS then
            starParticleS:removeFromParentAndCleanup(true)
        end
    end
end

function acTzdhDialog:initExchangeV3( btnY )
   local vo = acTzdhVoApi:getAcVo()
   local middleBg = tolua.cast(self.bgLayer:getChildByTag(88),"CCSprite")
    local baseSkinIconY = middleBg:getContentSize().height/3*2-30
    local baseSkinIconX = 215
    local baseSkinIconScale = 1.1
    local btnX = baseSkinIconX-5

    local exchangeCfg = acTzdhVoApi:getExchangeCfg()
    local buttonNum = SizeOfTable(exchangeCfg)
    
    self.exchangeBgSpace = 230
    self.exchangeBgTb = {}
    self.curSelectedOrder = 1
    local bgX = G_VisibleSizeWidth * 0.5
    local curSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(self.curSelectedOrder)

    local bg = self:createSkinIconV3(curSelectedCfg.order,curSelectedCfg.sid,baseSkinIconX,baseSkinIconY,baseSkinIconScale)
    self.exchangeBgTb[1] = bg

    -- btnY = middleBg:getPositionY()-middleBg:getContentSize().height+40

    local item = acTzdhVoApi:getExchangeCostProp()

    local itemSp=CCSprite:createWithSpriteFrameName(item.pic)
    itemSp:setAnchorPoint(ccp(0.5,0.5))
    itemSp:setScale(50/itemSp:getContentSize().width)
    itemSp:setPosition(ccp(btnX-40,btnY + 40 ))
    self.bgLayer:addChild(itemSp)

    local numLabel=GetTTFLabel("",G_t11)
    numLabel:setAnchorPoint(ccp(0,0.5))
    numLabel:setPosition(btnX-20,itemSp:getPositionY())
    self.bgLayer:addChild(numLabel)
    numLabel:setTag(50)
    
    local function exchangeBack()
        self:updateShow()
    end

    local function exchangeFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.curSelectedOrder then
            local curSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(self.curSelectedOrder)
            if acTzdhVoApi:getSkinGetNum(self.curSelectedOrder) < curSelectedCfg.limit then
                local item = acTzdhVoApi:getExchangeCostProp()
                local hadNum = bagVoApi:getItemNumId(item.id)
                if hadNum >= curSelectedCfg.cost then
                    local exchangeProp = FormatItem(curSelectedCfg.r)[1]
                    local proid=(tonumber(exchangeProp.key) or tonumber(RemoveFirstChar(exchangeProp.key)))
                    local pNum=bagVoApi:getItemNumId(proid)
                    local function gotoExchange()
                        acTzdhVoApi:exchangeSkin(self.curSelectedOrder,exchangeBack)
                    end
                    -- 拥有
                    if pNum > 0 then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoExchange,getlocal("dialog_title_prompt"),getlocal("ac_tzdh_exchangeTip"),nil,self.layerNum+1)
                    else
                        gotoExchange()
                    end
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage26006"), 30)
            end
        end
    end
    local btnStr = "code_gift"
    local btnScale = 1
    if vo and vo.version and vo.version>1 then
        btnStr = "alienWeapon_compose"
        btnScale = 1.2
    end
    local exchangeItem=GetButtonItem("common_sy_btn.png","common_sy_btnDown.png","common_sy_btnDown.png",exchangeFun,52,getlocal(btnStr),G_getLS(20,14),53)
    exchangeItem:setScale(btnScale)
    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
    exchangeBtn:setPosition(ccp(btnX,btnY))
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(exchangeBtn,2)
    exchangeBtn:setTag(51)
    
    local function nilFun( ... )
        -- body
    end
    local buttonBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_tzdh_btnBg_v3.png",CCRect(22,30,1,1),nilFun)
    buttonBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,155))
    buttonBg:setAnchorPoint(ccp(0.5,1))

    local middleGap = 45
    if G_isIphoneX()==true or G_isIphone5()==true then
        middleGap = 20
    end
    buttonBg:setPosition(ccp(G_VisibleSizeWidth/2,middleBg:getPositionY()-middleBg:getContentSize().height+middleGap))
    self.bgLayer:addChild(buttonBg)
    buttonBg:setTag(89)

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return buttonNum
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(80,100)
            if idx+1 == self.curSelectedOrder then
                tmpSize=CCSizeMake(90,100)
            end
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local curSelectedCfg2 = acTzdhVoApi:getExchangeCfgByOrder(idx+1)
            local buttonName = "ac_tzdh_btnUp_v3.png"
            local buttonScale = 0.9
            local iconScale = 0.7 -- 0.45
            local heightGap = 0
            -- if i == 2 or i == 3 then
            --     heightGap = 10
            -- end
            -- if i==5 or i==6 then
            --     iconScale = 0.6
            -- end

            -- if curSelectedCfg2.sid == 17 or curSelectedCfg2.sid == 16 then
            --     heightGap = 10
            -- end

            if curSelectedCfg2.sid == 1 or curSelectedCfg2.sid == 4 then
                iconScale = 0.85 -- 0.6
            end



            local color = G_ColorGray
            if idx+1==self.curSelectedOrder then
                buttonName = "ac_tzdh_btnDown_v3.png"
                buttonScale = 1.1
                iconScale = 0.95 -- 0.55
                if curSelectedCfg2.sid == 1 or curSelectedCfg2.sid == 4 then
                    iconScale = 1.0 -- 0.65
                end
                color = ccc3(255,255,255)
            end

            local function select()
                PlayEffect(audioCfg.mouseClick)
                self.curSelectedOrder = idx+1
                local recordPoint = self.btnList:getRecordPoint()
                self.btnList:reloadData()
                self.btnList:recoverToRecordPoint(recordPoint)
                -- if self.curSelectedOrder then
                --     local selectOrder = idx
                --     if selectOrder == self.curSelectedOrder then
                --         do return end
                --     end

                --     -- 之前选中的
                --     -- local oldSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(self.curSelectedOrder)
                    
                --     -- --之前选中

                --     -- if oldSelectedCfg.sid == 1 or oldSelectedCfg.sid == 4 then
                --     --     iconScale = 0.85 -- 0.6
                --     -- else
                --     --     iconScale = 0.7 -- 0.45
                --     -- end
                --     -- local btnbg1 = tolua.cast(cell:getChildByTag(self.curSelectedOrder+100),"LuaCCSprite")
                --     -- btnbg1:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_tzdh_btnUp_v3.png"))
                --     -- local showSkinImage1 = tolua.cast(btnbg1:getChildByTag(1),"CCSprite")
                --     -- btnbg1:setScale(0.9)
                --     -- showSkinImage1:setScale(iconScale)
                --     -- showSkinImage1:setColor(G_ColorGray)
                --     --当前选中
                --     local curSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(selectOrder - 100)

                --     if curSelectedCfg.sid == 1 or curSelectedCfg.sid == 4 then
                --         iconScale = 1.0 -- 0.65
                --     else
                --         iconScale = 0.95 -- 0.55
                --     end
                --     local btnbg2 = tolua.cast(cell:getChildByTag(selectOrder),"LuaCCSprite")
                --     btnbg2:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_tzdh_btnDown_v3.png"))
                --     local showSkinImage2 = tolua.cast(btnbg2:getChildByTag(1),"CCSprite")
                --     btnbg2:setScale(1.1)
                --     showSkinImage2:setScale(iconScale)
                --     showSkinImage2:setColor(ccc3(255,255,255))

                --     self.curSelectedOrder = selectOrder-100
                    local bg = tolua.cast(self.bgLayer:getChildByTag(20),"CCSprite")
                    local middleBg = tolua.cast(self.bgLayer:getChildByTag(88),"CCSprite")
                    local skinIcon = tolua.cast(middleBg:getChildByTag(2),"CCSprite")
                    if skinIcon then
                        skinIcon:removeFromParentAndCleanup(true)
                        skinIcon=nil
                    end
                    self:updateExchange()

                    if curSelectedCfg.sid == 1 or curSelectedCfg.sid == 4 then
                        baseSkinIconScale = 1.3
                    else
                        baseSkinIconScale = 1.1
                    end

                    local changeIconY = baseSkinIconY
                    if curSelectedCfg.sid == 17 or curSelectedCfg.sid == 16 then
                        changeIconY = changeIconY + 17
                    elseif curSelectedCfg.sid == 13 then
                        changeIconY = changeIconY+10
                    end
                    skinIcon = self:createSkinIconV3(curSelectedCfg2.order,curSelectedCfg2.sid,baseSkinIconX,changeIconY,baseSkinIconScale)
                    self.exchangeBgTb[1] = skinIcon
                -- end
            end
            
            local iconBtn = LuaCCSprite:createWithSpriteFrameName(buttonName,select)
            iconBtn:setTouchPriority(-(self.layerNum-1)*20-6)
            iconBtn:setAnchorPoint(ccp(0.5,0.5))
            iconBtn:setPosition(ccp(40,50))
            if idx+1 == self.curSelectedOrder then
                iconBtn:setPosition(ccp(45,50))
            end
            cell:addChild(iconBtn,2)
            iconBtn:setTag(curSelectedCfg2.order+100)
            iconBtn:setScale(buttonScale)

            local skinCfg = baseSkinVoApi:getSkinCfgById(curSelectedCfg2.sid)
            local picName,skinCfgId
            picName,skinCfgId = baseSkinVoApi:getSkinPicByCfgId(curSelectedCfg2.sid)
            -- local showSkinImage = CCSprite:createWithSpriteFrameName(picName)
            local showSkinImage = CCSprite:createWithSpriteFrameName(skinCfg.icon)
            if showSkinImage then
                showSkinImage:setAnchorPoint(ccp(0.5,0.5))
                showSkinImage:setScale(iconScale)
                showSkinImage:setPosition(ccp(iconBtn:getContentSize().width/2,iconBtn:getContentSize().height/2+heightGap))
                showSkinImage:setColor(color)
                iconBtn:addChild(showSkinImage)
                showSkinImage:setTag(1)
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

    local hd1 = LuaEventHandler:createHandler(cb1)
    self.btnList = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(G_VisibleSizeWidth-60,130),nil)
    self.btnList:setPosition(30,G_SH-896)
    if G_isIPad(1,2) == 1 then
        self.btnList:setPosition(30,G_SH-840)
    end
    self.btnList:setAnchorPoint(ccp(0,0))
    self.btnList:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.bgLayer:addChild(self.btnList)

    self:updateExchange()
end

function acTzdhDialog:initExchange(btnY)
    local vo = acTzdhVoApi:getAcVo()
    local btnX = G_VisibleSizeWidth * 0.5
    local addY = 0    
    if G_isIphoneX()==true then
        addY = 30
        btnY = btnY - 50
    elseif G_isIphone5()==true then
        addY = 20
        btnY = btnY - 20
    end
    btnY = btnY - addY
    local item = acTzdhVoApi:getExchangeCostProp()

    local itemSp=CCSprite:createWithSpriteFrameName(item.pic)
    itemSp:setAnchorPoint(ccp(0.5,0.5))
    itemSp:setScale(50/itemSp:getContentSize().width)
    itemSp:setPosition(ccp(btnX-40,btnY + 40 + addY*0.5))
    self.bgLayer:addChild(itemSp)

    local numLabel=GetTTFLabel("",G_t11)
    numLabel:setAnchorPoint(ccp(0,0.5))
    numLabel:setPosition(btnX,itemSp:getPositionY())
    self.bgLayer:addChild(numLabel)
    numLabel:setTag(50)
    
    local function exchangeBack()
        self:updateShow()
    end

    local function exchangeFun()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.curSelectedOrder then
            local curSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(self.curSelectedOrder)
            if acTzdhVoApi:getSkinGetNum(self.curSelectedOrder) < curSelectedCfg.limit then
                local item = acTzdhVoApi:getExchangeCostProp()
                local hadNum = bagVoApi:getItemNumId(item.id)
                if hadNum >= curSelectedCfg.cost then
                    local exchangeProp = FormatItem(curSelectedCfg.r)[1]
                    local proid=(tonumber(exchangeProp.key) or tonumber(RemoveFirstChar(exchangeProp.key)))
                    local pNum=bagVoApi:getItemNumId(proid)
                    local function gotoExchange()
                        acTzdhVoApi:exchangeSkin(self.curSelectedOrder,exchangeBack)
                    end
                    -- 拥有
                    if pNum > 0 then
                        if vo and vo.version and vo.version == 5 then
                            gotoExchange()
                            do return end
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoExchange,getlocal("dialog_title_prompt"),getlocal("ac_tzdh_exchangeTip"),nil,self.layerNum+1)
                    else
                        gotoExchange()
                    end
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage26006"), 30)
            end
        end
    end
    local btnStr = "code_gift"
    local btnScale = 1
    if vo and vo.version and vo.version>1 then
        btnStr = "alienWeapon_compose"
        btnScale = 1.2
    end
    local exchangeItem=GetButtonItem("common_sy_btn.png","common_sy_btnDown.png","common_sy_btnDown.png",exchangeFun,52,getlocal(btnStr),G_getLS(20,14),53)
    exchangeItem:setScale(btnScale)
    local exchangeBtn=CCMenu:createWithItem(exchangeItem)
    exchangeBtn:setPosition(ccp(btnX,btnY))
    exchangeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(exchangeBtn,2)
    exchangeBtn:setTag(51)

    local exchangeCfg = acTzdhVoApi:getExchangeCfg()
    self.exchangeBgY = btnY + 195 + addY
    self.exchangeBgSpace = 230
    self.exchangeBgTb = {}
    self.curSelectedOrder = 1
    local curSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(self.curSelectedOrder)

    for k,v in pairs(exchangeCfg) do
        local cfg = v
        if cfg.order == self.curSelectedOrder or cfg.order == curSelectedCfg.right or cfg.order == curSelectedCfg.left then
            local bgX = G_VisibleSizeWidth * 0.5
            local bgIndex = 2--中间
            if cfg.order == curSelectedCfg.right then
                bgX = bgX + self.exchangeBgSpace
                bgIndex = 3--右边
            elseif cfg.order == curSelectedCfg.left then
                bgX = bgX - self.exchangeBgSpace
                bgIndex = 1--左边
            end
            local bg = self:createSkinIcon(cfg.order,cfg.sid,bgX,self.exchangeBgY)
            self.exchangeBgTb[bgIndex] = bg
        end
    end

    self:updateExchange()
end


function acTzdhDialog:updateExchange()
    local vo = acTzdhVoApi:getAcVo()
    if self.curSelectedOrder then
        local curSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(self.curSelectedOrder)
        if curSelectedCfg then
            local item = acTzdhVoApi:getExchangeCostProp()
            local hadNum = bagVoApi:getItemNumId(item.id)
            local numLabel=tolua.cast(self.bgLayer:getChildByTag(50),"CCLabelTTF")
            if numLabel then
                numLabel:setString(hadNum.."/"..curSelectedCfg.cost)
                numLabel:setColor(hadNum >= curSelectedCfg.cost and G_ColorWhite or G_ColorRed)
            end

            local exchangeBtn = tolua.cast(self.bgLayer:getChildByTag(51),"CCMenu")
            if exchangeBtn then
                local exchangeItem = tolua.cast(exchangeBtn:getChildByTag(52),"CCMenuItemSprite")
                if exchangeItem then
                    exchangeItem:setEnabled(hadNum >= curSelectedCfg.cost)
                end
            end
            if vo and vo.version  and vo.version==3 then
                self:addSkinInfoV3(self.curSelectedOrder,self.exchangeBgTb[1])
            else
                self:addSkinInfo(self.curSelectedOrder,self.exchangeBgTb[2])
            end
        end
    end
end

function acTzdhDialog:createSkinIconV3(order,skinId,bgPosX,bgPosY,scale)
    local vo = acTzdhVoApi:getAcVo()
    local bgScale = 1
    if scale then
        bgScale =scale
    end
    local middleBg = tolua.cast(self.bgLayer:getChildByTag(88),"CCSprite")
    if vo and vo.version  and vo.version==3 then
        local picName,skinCfgId
        picName,skinCfgId = baseSkinVoApi:getSkinPicByCfgId(skinId)
        local showSkinImage = CCSprite:createWithSpriteFrameName(picName)
        if showSkinImage then
            showSkinImage:setAnchorPoint(ccp(0.5,0.5))
            showSkinImage:setScale(bgScale)
            showSkinImage:setPosition(ccp(bgPosX,bgPosY))
            middleBg:addChild(showSkinImage,2)
            showSkinImage:setTag(2)
        end
    end

    if order == self.curSelectedOrder then
        self:addSkinInfoV3(order,showSkinImage)
    end
    return showSkinImage     
end

function acTzdhDialog:addSkinInfoV3(order,bgBox,refresh)
    local vo = acTzdhVoApi:getAcVo()
    local exchangeCfg = acTzdhVoApi:getExchangeCfgByOrder(order)
    -- local bg = tolua.cast(bgBox:getChildByTag(2),"CCSprite")
    local middleBg = tolua.cast(self.bgLayer:getChildByTag(88),"CCSprite")
    local bg = tolua.cast(middleBg:getChildByTag(1),"CCSprite")
    if bg then
        bg:removeFromParentAndCleanup(true)
        bg=nil
    end

    local function nilFun( ... )
        -- body
    end
    bg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_tzdh_baseInfoBg_v3.png",CCRect(22,22,1,1),nilFun)
    bg:setContentSize(CCSizeMake(middleBg:getContentSize().width-360,middleBg:getContentSize().height-70))
    bg:setAnchorPoint(ccp(1,1))
    bg:setPosition(ccp(middleBg:getContentSize().width-20,middleBg:getContentSize().height-20))
    middleBg:addChild(bg)
    bg:setTag(1)

    local skinNameLb
    local fontSize = G_getLS(20,15) 
    local skinId = exchangeCfg.sid
    if vo  and vo.version and vo.version==3 then
        local picName,skinCfgId
        picName,skinCfgId = baseSkinVoApi:getSkinPicByCfgId(skinId)
        local fleetBigSp = tolua.cast(middleBg:getChildByTag(2), "CCSprite")
        if fleetBigSp then
            G_getMainBuildAddSkin(skinCfgId,fleetBigSp)
        end


        local skinCfg = baseSkinVoApi:getSkinCfgById(skinId)
        if skinCfg then
            skinName = getlocal(skinCfg.name)
            skinNameLb = GetTTFLabel(skinName,fontSize+2,true)
            skinNameLb:setAnchorPoint(ccp(0,1))
            skinNameLb:setPosition(8,bg:getContentSize().height-8)
            skinNameLb:setColor(G_ColorYellow)
            bg:addChild(skinNameLb)
        end

        local useAtt,useShipType
        local ownAtt,ownShipType,ownAtt2
        local viewFlag = false
        local nameSpace = 10 --150
        local bgW = bg:getContentSize().width-15
        local bgH = skinNameLb:getPositionY()-skinNameLb:getContentSize().height-25
        local valueSpace = 100--加成属性值所在空间

        if skinId then
            useAtt,useShipType = baseSkinVoApi:getUseAtt(skinId,0)
            ownAtt,ownShipType,ownAtt2 = baseSkinVoApi:getOwnAtt(skinId,0)
        end

        local hadLb = tolua.cast(bg:getChildByTag(1),"CCLabelTTF")
        if hadLb == nil then
            local exchangeProp = FormatItem(exchangeCfg.r)[1]
            local pNum=self:getHasNum(exchangeProp.key)
            -- 是否拥有
            if pNum > 0 then
                local hadLb = GetTTFLabel("("..getlocal("alienWeapon_book_had")..")",fontSize)
                hadLb:setAnchorPoint(ccp(0,1))
                hadLb:setPosition(ccp(skinNameLb:getContentSize().width+8, skinNameLb:getPositionY()))
                hadLb:setColor(G_ColorYellowPro)
                bg:addChild(hadLb,3)
                hadLb:setTag(1)
            end
        end
        
        
        -- local fontSize = G_getLS(20,18)

        local nameUseLb=GetTTFLabelWrap(getlocal("baseSkin_att_use")..":",fontSize+2,CCSizeMake(bg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameUseLb:setAnchorPoint(ccp(0,1))
        bg:addChild(nameUseLb)
        nameUseLb:setColor(G_orangeBtnColor)
        nameUseLb:setPosition(ccp(8,bgH))
        bgH = bgH - nameUseLb:getContentSize().height

        local skinCfg = baseSkinVoApi:getSkinCfgById(skinId)
        if skinCfg and skinCfg.cmdCenter then
            local cmdLb=GetTTFLabelWrap(getlocal("baseSkin_changeBuildShow"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            cmdLb:setAnchorPoint(ccp(0,1))
            bg:addChild(cmdLb)
            cmdLb:setColor(G_ColorYellowPro)
            cmdLb:setPosition(ccp(nameSpace,bgH))
            bgH = bgH - cmdLb:getContentSize().height
        end
        

        --使用属性
        if useAtt then
            local showUseAtt = {}
            for k,v in pairs(useAtt) do
                table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
            end
            local len = math.ceil(SizeOfTable(showUseAtt)/2)
            for idx=0,(len-1) do
                local showIndex
                local lineH = 0
                local lineH2 = 0
                local perTb
                for i=1,2 do
                    showIndex = idx * 2 + i
                    if showIndex <= SizeOfTable(showUseAtt) then
                        local buffKey,buffValue = showUseAtt[showIndex][1],showUseAtt[showIndex][2]
                        local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                        if buffStrTb then
                            local useAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                            local useAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                            if i == 1 and showIndex == SizeOfTable(showUseAtt) then
                                if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW then
                                    useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-useAttValueLb:getContentSize().width-5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            else
                                if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW/2 then
                                    useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-useAttValueLb:getContentSize().width-5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            end
                            useAttLb:setAnchorPoint(ccp(0,1))
                            if i == 1 then
                                
                                useAttLb:setPosition(ccp(nameSpace, bgH-lineH-lineH2))
                                lineH = useAttLb:getContentSize().height + 2
                                perTb = {useAttLb,useAttValueLb}
                            else
                                if lineH < useAttLb:getContentSize().height + 2 then
                                    
                                    perTb[1]:setPositionY(bgH)
                                    perTb[2]:setPositionY(bgH)
                                end
                                useAttLb:setPosition(ccp(nameSpace+bgW/2, bgH))
                            end
                            bg:addChild(useAttLb)
                            useAttLb:setColor(G_textColor2)

                            useAttValueLb:setAnchorPoint(ccp(0,1))
                            useAttValueLb:setPosition(useAttLb:getPositionX()+useAttLb:getContentSize().width,useAttLb:getPositionY())
                            bg:addChild(useAttValueLb)
                            useAttValueLb:setColor(G_ownedColor)                        
                        end
                    end
                end
                bgH = bgH - lineH-lineH2
            end

            if useShipType then
                local shipStr = ""
                for i=1,SizeOfTable(useShipType) do
                    local nameStr
                    if(useShipType[i]==1)then
                        nameStr=getlocal("tanke")
                    elseif(useShipType[i]==2)then
                        nameStr=getlocal("jianjiche")
                    elseif(useShipType[i]==3)then
                        nameStr=getlocal("zixinghuopao")
                    else
                        nameStr=getlocal("huojianche")
                    end
                    if shipStr == "" then
                        shipStr = nameStr
                    else
                        shipStr = shipStr..","..nameStr
                    end
                end
                local shipTypeLb=GetTTFLabelWrap(getlocal("baseSkin_effectForShipType",{shipStr}),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                shipTypeLb:setAnchorPoint(ccp(0,1))
                bg:addChild(shipTypeLb)
                shipTypeLb:setColor(G_weakWarningColor)
                bgH = bgH - shipTypeLb:getContentSize().height
                shipTypeLb:setPosition(ccp(nameSpace,bgH))
            end
        else
            local noUseAttLb=GetTTFLabelWrap(getlocal("baseSkin_noAtt"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            noUseAttLb:setAnchorPoint(ccp(0,1))
            bg:addChild(noUseAttLb)
            noUseAttLb:setColor(G_textColor2)
            
            noUseAttLb:setPosition(ccp(nameSpace,bgH))
            bgH = bgH - noUseAttLb:getContentSize().height
        end


        bgH = bgH -20
        local nameOwnLb=GetTTFLabelWrap(getlocal("baseSkin_att_own")..":",fontSize+2,CCSizeMake(bg:getContentSize().width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        nameOwnLb:setAnchorPoint(ccp(0,1))
        bg:addChild(nameOwnLb)
        nameOwnLb:setColor(G_orangeBtnColor)
        nameOwnLb:setPosition(ccp(8,bgH))
        bgH = bgH - nameOwnLb:getContentSize().height
        --拥有属性
        if ownAtt or ownAtt2 then
            local showOwnAtt = {}
            if ownAtt then
                for k,v in pairs(ownAtt) do
                    table.insert(showOwnAtt,{k,v,1})--1标识受shipType影响
                end
            end
            if ownAtt2 then
                for k,v in pairs(ownAtt2) do
                    table.insert(showOwnAtt,{k,v,0})
                end
            end

            local len = math.ceil(SizeOfTable(showOwnAtt)/2)
            for idx=0,(len-1) do
                local showIndex
                local lineH = 0
                local lineH2 = 0--15
                local perTb
                for i=1,2 do
                    showIndex = idx * 2 + i
                    if showIndex <= SizeOfTable(showOwnAtt) then
                        local buffKey,buffValue = showOwnAtt[showIndex][1],showOwnAtt[showIndex][2]
                        local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                        if buffStrTb and SizeOfTable(buffStrTb) > 0 then
                            local ownAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                            local ownAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                            if i == 1 and showIndex == SizeOfTable(showOwnAtt) then
                                if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW then
                                    ownAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-ownAttValueLb:getContentSize().width-5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            else
                                if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW/2 then
                                    ownAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-ownAttValueLb:getContentSize().width-5,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            end
                            ownAttLb:setAnchorPoint(ccp(0,1))
                            if i == 1 then
                                
                                ownAttLb:setPosition(ccp(nameSpace, bgH-lineH-lineH2))
                                lineH = ownAttLb:getContentSize().height + 2
                                perTb = {ownAttLb,ownAttValueLb}
                            else
                                if lineH < ownAttLb:getContentSize().height + 2 then
                                    lineH = ownAttLb:getContentSize().height + 2
                                    perTb[1]:setPositionY(bgH)
                                    perTb[2]:setPositionY(bgH)
                                end
                                ownAttLb:setPosition(ccp(nameSpace + bgW/2, bgH))
                            end
                            bg:addChild(ownAttLb)
                            ownAttLb:setColor(G_textColor2)

                            ownAttValueLb:setAnchorPoint(ccp(0,1))
                            ownAttValueLb:setPosition(ownAttLb:getPositionX()+ownAttLb:getContentSize().width,ownAttLb:getPositionY())
                            bg:addChild(ownAttValueLb)
                            ownAttValueLb:setColor(G_ownedColor)
                        end
                    end
                end
                bgH = bgH - lineH-lineH2
            end
        else
            local noOwnAttLb=GetTTFLabelWrap(getlocal("baseSkin_noAtt"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            noOwnAttLb:setAnchorPoint(ccp(0,1))
            bg:addChild(noOwnAttLb)
            noOwnAttLb:setColor(G_textColor2)
            
            noOwnAttLb:setPosition(ccp(nameSpace,bgH))
            bgH = bgH - noOwnAttLb:getContentSize().height
        end
   
    end

end


function acTzdhDialog:createSkinIcon(order,skinId,bgPosX,bgPosY,select)
    local vo = acTzdhVoApi:getAcVo()
    local bgPic
    local bgScale
    if order == self.curSelectedOrder then
        bgPic = "ac_tzdh_bg1.png"
        if vo and vo.version and vo.version>1 then
            bgPic = "ac_tzdh_bg1_v"..vo.version..".png"
        end
        bgScale = 1
    else
        bgPic = "ac_tzdh_bg2.png"
        if vo and vo.version and vo.version>1 then
            bgPic = "ac_tzdh_bg2_v"..vo.version..".png"
        end
        bgScale = 0.5
    end
    local function select(hd,fn,idx)
        PlayEffect(audioCfg.mouseClick)
        if self.curSelectedOrder then
            local selectOrder = idx - 100
            if selectOrder == self.curSelectedOrder then
                do return end
            end
            if self.exchangePlay == nil then
                self:playSelect(selectOrder)
            end
        end
    end
    local bg = LuaCCSprite:createWithSpriteFrameName(bgPic,select)
    bg:setTouchPriority(-(self.layerNum-1)*20-6)

    if vo and vo.version  and vo.version==2 then
        local alienWeapon = CCSprite:createWithSpriteFrameName(alienWeaponVoApi:getWeaponPicById(skinId))
        alienWeapon:setAnchorPoint(ccp(0.5,0.5))
        alienWeapon:setPosition(getCenterPoint(bg))
        bg:addChild(alienWeapon)
        alienWeapon:setTag(1)

        local weaponCfg = alienWeaponVoApi:getWeaponCfgById(skinId)

        local nameLb = GetTTFLabelWrap(getlocal(alienWeaponVoApi:getWeaponName(skinId)),G_getLS(20,16),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0.5,0))
        nameLb:setPosition(bg:getContentSize().width*0.5,bg:getContentSize().height-30)
        nameLb:setColor(alienWeaponVoApi:getWeaponLbColorByCfg(weaponCfg.color)) 
        bg:addChild(nameLb)
    elseif vo.version==4 then -- 将领
        -- 图标
        local heroCfg = heroListCfg[skinId]
        local heroSp = CCSprite:createWithSpriteFrameName(heroCfg.heroIcon)
        heroSp:setAnchorPoint(ccp(0.5,0.5))
        heroSp:setPosition(getCenterPoint(bg))
        bg:addChild(heroSp)
        heroSp:setTag(1)

        -- 名字
        local fontSize = G_getLS(20,16) 
        local nameStr = getlocal("heroSoul",{heroVoApi:getHeroName(skinId)})
        G_addWrapLb(bg, ccp(bg:getContentSize().width*0.5,bg:getContentSize().height-30), nameStr, fontSize, 180, {anchorCcp=ccp(0.5,0), lbType="center"})
    elseif vo.version==5 then -- 组件
        local componentSp = tacticalVoApi:getChipFragmentIconById(skinId)
        componentSp:setAnchorPoint(ccp(0.5,0.5))
        componentSp:setPosition(ccp(getCenterPoint(bg).x, getCenterPoint(bg).y + 5))
        bg:addChild(componentSp)
        componentSp:setTag(1)
        
        local nameStr = tacticalVoApi:getChipFragmentNameById(skinId)
        G_addWrapLb(bg, ccp(bg:getContentSize().width*0.5,bg:getContentSize().height - 40), nameStr, G_getLS(20,16), 180, {anchorCcp=ccp(0.5, 0), lbType="center"})
    else
        local skinCfg = boatSkinVoApi:getSkinCfg(skinId)
        -- print("~~~~~~~~~skinId: ", skinId)
        -- G_dayin(skinCfg)
        if self.plistTb == nil then
            self.plistTb = {}
        end
        self.plistTb[skinCfg.shipId] = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
        local skinPic = boatSkinVoApi:getFleetPicWithSkin(3,skinCfg.shipId,skinId,true)
        local fleetBigSp = CCSprite:createWithSpriteFrameName(skinPic)
        if fleetBigSp then
            fleetBigSp:setAnchorPoint(ccp(0.5,0.5))
            fleetBigSp:setScale(0.6)
            fleetBigSp:setPosition(getCenterPoint(bg))
            bg:addChild(fleetBigSp)
            fleetBigSp:setTag(1)
        end
    end

    if order == self.curSelectedOrder then
        self:addSkinInfo(order,bg)
    end

    bg:setAnchorPoint(ccp(0.5,0.5))
    bg:setScale(bgScale)
    bg:setPosition(bgPosX,bgPosY)
    self.bgLayer:addChild(bg,2)
    bg:setTag(100+order)
    return bg     
end

function acTzdhDialog:addSkinInfo(order,bgBox,refresh)
    local vo = acTzdhVoApi:getAcVo()
    local exchangeCfg = acTzdhVoApi:getExchangeCfgByOrder(order)
    local bg = tolua.cast(bgBox:getChildByTag(2),"CCSprite")
    if bg then
        bg:removeFromParentAndCleanup(true)
        bg=nil
    end
    local bgPic = "ac_tzdh_bg1.png"
    if vo and vo.version and vo.version>1 then
        bgPic = "ac_tzdh_bg1_v"..vo.version..".png"
    end
    bg = CCSprite:createWithSpriteFrameName(bgPic)
    bg:setAnchorPoint(ccp(0.5,0.5))
    bg:setPosition(getCenterPoint(bgBox))
    bgBox:addChild(bg)
    bg:setOpacity(0)
    bg:setTag(2)
    local fontSize = G_getLS(20,16) 
    local skinId = exchangeCfg.sid
    if vo  and vo.version and vo.version==2 then
        local function oneHandler( ... )
            local weaponVo = {id=skinId,lv=0,sLv=0}
            smallDialog:showAlienWeaponInfoDialog(CCSizeMake(600,700),true,self.layerNum+1,weaponVo)
        end
        local alienWeaponItem=GetButtonItem(alienWeaponVoApi:getWeaponPicById(skinId),alienWeaponVoApi:getWeaponPicById(skinId),alienWeaponVoApi:getWeaponPicById(skinId),oneHandler)
        alienWeaponItem:setAnchorPoint(ccp(0.5,0.5))
        local alienWeaponMenu=CCMenu:createWithItem(alienWeaponItem)
        alienWeaponMenu:setTouchPriority(-(self.layerNum-1)*20-9)
        alienWeaponMenu:setPosition(getCenterPoint(bgBox))
        bg:addChild(alienWeaponMenu)
        alienWeaponMenu:setTag(1)

        local fID = "af"..RemoveFirstChar(RemoveFirstChar(skinId))
        local str2 = getlocal("ac_tzdh_desInfo_v"..vo.version,{alienWeaponVoApi:getWeaponFragmentNumById(fID)})

        local nameLb2 = GetTTFLabel(str2,fontSize)
        nameLb2:setAnchorPoint(ccp(0.5,0))
        nameLb2:setPosition(bgBox:getContentSize().width*0.5,10)
        bg:addChild(nameLb2)
    elseif vo.version==4 then -- 将领
        local heroSoulTb=heroVoApi:getShowSoul()
        local heroCfg = heroListCfg[skinId]
        local soulNum = heroVoApi:getSoulNumListBySid(heroCfg.fusionId)
        local function heroIconClick()
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"
            local td = acHuoxianmingjiangHeroInfoDialog:new(skinId, 4)
            local dialog = td:init("PanelHeaderPopup.png",self.layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(600,800),getlocal("report_hero_message"))
            sceneGame:addChild(dialog, self.layerNum + 1)
        end

        -- 数量
        local curSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(self.curSelectedOrder)
        local exchangeProp = FormatItem(curSelectedCfg.r)[1]
        G_addWrapLb(bg, ccp(bg:getContentSize().width - 10, bg:getContentSize().height - 40), "x"..exchangeProp.num, fontSize, G_getW(bg) - 10, {anchorCcp=ccp(1, 1), lbType="right"})

        G_addBtn(bg, self.layerNum, getCenterPoint(bgBox), "", heroCfg.heroIcon, heroCfg.heroIcon, heroIconClick, {touchNum=9, anchorCcp=ccp(0.5,0.5)})
        G_addWrapLb(bg, ccp(bgBox:getContentSize().width*0.5,30), getlocal("soulNum",{soulNum}), fontSize, G_getW(bg) - 10, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    elseif vo.version==5 then -- 组件
        -- 可获得数量
        local curSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(self.curSelectedOrder)
        local exchangeProp = FormatItem(curSelectedCfg.r)[1]
        G_addWrapLb(bg, ccp(bg:getContentSize().width - 10, bg:getContentSize().height - 40), "x"..exchangeProp.num, fontSize, G_getW(bg) - 10, {anchorCcp=ccp(1, 1), lbType="right"})
        
        -- 拥有碎片数量
        local fNum = self:getHasNum(exchangeProp.key)

        G_addWrapLb(bg, ccp(bgBox:getContentSize().width*0.5,30), getlocal("ownedGem",{fNum}), fontSize, G_getW(bg) - 10, {anchorCcp=ccp(0.5,0.5), lbType="center"})

        -- 点击
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage2.plist")
        local function iconClick(idx)
            PlayEffect(audioCfg.mouseClick)
            tacticalVoApi:showFragmentSDialog(self.layerNum+1,skinId,nil,getlocal("confirm"))
        end

        local icon = tacticalVoApi:getChipFragmentIconById(skinId,iconClick)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setTouchPriority(-(self.layerNum-1)*20-9)
        icon:setPosition(ccp(getCenterPoint(bgBox).x, getCenterPoint(bgBox).y + 5))
        bg:addChild(icon)

    else
        local fleetBigSp = tolua.cast(bgBox:getChildByTag(1), "CCSprite")
        if fleetBigSp then
            if self.effectPlist == nil then
                self.effectPlist = {}
            end
            local effNode = tolua.cast(fleetBigSp:getChildByTag(78), "CCNode")
            if G_isNull(effNode) == false then
                effNode:removeFromParentAndCleanup(true)
                effNode = nil
            end
            effNode = CCNode:create()
            effNode:setAnchorPoint(ccp(0.5,0.5))
            effNode:setPosition(getCenterPoint(fleetBigSp))
            effNode:setTag(78)
            fleetBigSp:addChild(effNode)
            self.effectPlist[skinId] = boatSkinVoApi:addSkinEffect(nil,3,effNode,nil,nil,skinId)
        end

        local nameLb = GetTTFLabelWrap(boatSkinVoApi:getSkinName(skinId),fontSize,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        nameLb:setAnchorPoint(ccp(0.5,1))
        nameLb:setPosition(bgBox:getContentSize().width*0.5,bgBox:getContentSize().height-2)
        bg:addChild(nameLb)
        local nameStr = ""
        local skinCfg = boatSkinVoApi:getSkinCfg(skinId)
        if skinCfg and skinCfg.shipId then
            nameStr = getlocal(tankCfg[tonumber(RemoveFirstChar(skinCfg.shipId))].name)
        end
        local nameLb2 = GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(bg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        nameLb2:setAnchorPoint(ccp(0.5,1))
        nameLb2:setPosition(bg:getContentSize().width*0.5,nameLb:getPositionY()-nameLb:getContentSize().height-5)
        bg:addChild(nameLb2)

        local skinAddAtt=boatSkinVoApi:getSkinAddAtt(skinId)
        if (#skinAddAtt)>0 then
            local attPosY = 80
            for k,v in pairs(skinAddAtt) do
                local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,14))
                if attNameLb:getContentSize().width > 105 then
                    attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,14),CCSizeMake(105,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                end
                attNameLb:setAnchorPoint(ccp(0,1))
                bg:addChild(attNameLb)

                local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,14))
                attValueLb:setAnchorPoint(ccp(0,0.5))
                bg:addChild(attValueLb)

                if k==1 or k==3 or k==5 then
                    attNameLb:setPosition(8,attPosY)
                elseif k==2 or k==4 or k==6 then
                    attNameLb:setPosition(8+152 - 5,attPosY)
                end
                attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width,attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
                if k==2 or k==4 then
                    attPosY = attPosY - attNameLb:getContentSize().height - 4
                end
            end
        end
    end
    local hadLb = tolua.cast(bg:getChildByTag(1),"CCLabelTTF")
    if hadLb == nil then
        local exchangeProp = FormatItem(exchangeCfg.r)[1]
        local pNum=self:getHasNum(exchangeProp.key)
        -- 是否拥有
        if pNum > 0 then
            local hadLb = GetTTFLabel(getlocal("alienWeapon_book_had"),G_t11)
            hadLb:setAnchorPoint(ccp(0.5,0))
            hadLb:setPosition(ccp(bg:getContentSize().width*0.5, 66))
            bg:addChild(hadLb,3)
            hadLb:setTag(1)
            if vo.version and vo.version > 1 and vo.version == 5 then
                -- hadLb:setPositionY(55)
                hadLb:setVisible(false)
            end
        end
    end
end

function acTzdhDialog:removeSkinInfo(bgBox)
    local bg = tolua.cast(bgBox:getChildByTag(2),"CCSprite")
    if bg then
        -- bg:setVisible(false)
        bg:removeFromParentAndCleanup(true)
        bg = nil
    end
end

function acTzdhDialog:getHasNum(fId)
    return tacticalVoApi:getChipFragmentNumById(fId)
end

function acTzdhDialog:playSelect(selectOrder)
    local vo = acTzdhVoApi:getAcVo()
    local curSelectedCfg = acTzdhVoApi:getExchangeCfgByOrder(self.curSelectedOrder)
    local selectCfg = acTzdhVoApi:getExchangeCfgByOrder(selectOrder)
    local newOrder
    local bgX = G_VisibleSizeWidth * 0.5
    if selectOrder == curSelectedCfg.left then
        newOrder = selectCfg.left
        local cfg = acTzdhVoApi:getExchangeCfgByOrder(newOrder)
        self.curSelectedOrder = selectOrder
        local bg = self:createSkinIcon(newOrder,cfg.sid,bgX - self.exchangeBgSpace * 2,self.exchangeBgY)
        local leftBg,selectBg,rightBg = self.exchangeBgTb[1],self.exchangeBgTb[2],self.exchangeBgTb[3]
        local function removeFun()
            if rightBg then
                rightBg:removeFromParentAndCleanup(true)
                rightBg = nil
            end
            self.exchangePlay = nil
        end
        local function updateCenterBg()
            local bgPic = "ac_tzdh_bg1.png"
            if vo and vo.version and vo.version>1 then
                bgPic = "ac_tzdh_bg1_v"..vo.version..".png"
            end
            leftBg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(bgPic))
            -- self:addSkinInfo(leftBg:getTag() - 100,leftBg)
        end

        local function updateRightBg()
            local bgPic = "ac_tzdh_bg2.png"
            if vo and vo.version and vo.version>1 then
                bgPic = "ac_tzdh_bg2_v"..vo.version..".png"
            end
            selectBg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(bgPic))
            self:removeSkinInfo(selectBg)
        end
        local spa1 = CCSpawn:createWithTwoActions(CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth * 0.5,self.exchangeBgY)),CCScaleTo:create(0.2,1))
        local spa2 = CCSpawn:createWithTwoActions(CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth * 0.5+self.exchangeBgSpace,self.exchangeBgY)),CCScaleTo:create(0.2,0.5))
        
        self.exchangePlay = true
        leftBg:runAction(CCSequence:createWithTwoActions(spa1,CCCallFunc:create(updateCenterBg)))
        selectBg:runAction(CCSequence:createWithTwoActions(spa2,CCCallFunc:create(updateRightBg)))
        rightBg:runAction(CCSequence:createWithTwoActions(CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth * 0.5+self.exchangeBgSpace*2,self.exchangeBgY)),CCCallFunc:create(removeFun)))
        bg:runAction(CCMoveTo:create(0.2,ccp(bgX - self.exchangeBgSpace,self.exchangeBgY)))

        self.exchangeBgTb[3] = selectBg
        self.exchangeBgTb[2] = leftBg
        self.exchangeBgTb[1] = bg

        self:updateExchange()
    elseif selectOrder == curSelectedCfg.right then
        newOrder = selectCfg.right
        local cfg = acTzdhVoApi:getExchangeCfgByOrder(newOrder)
        self.curSelectedOrder = selectOrder
        local bg = self:createSkinIcon(newOrder,cfg.sid,bgX + self.exchangeBgSpace * 2,self.exchangeBgY)
        local leftBg,selectBg,rightBg = self.exchangeBgTb[1],self.exchangeBgTb[2],self.exchangeBgTb[3]
        local function removeFun()
            if leftBg then
                leftBg:removeFromParentAndCleanup(true)
                leftBg = nil
            end
            self.exchangePlay = nil
        end
        local function updateCenterBg()
            local bgPic = "ac_tzdh_bg1.png"
            if vo and vo.version and vo.version>1 then
                bgPic = "ac_tzdh_bg1_v"..vo.version..".png"
            end
            rightBg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(bgPic))
            -- self:addSkinInfo(rightBg:getTag() - 100,rightBg)
        end

        local function updateLeftBg()
            local bgPic = "ac_tzdh_bg2.png"
            if vo and vo.version and vo.version>1 then
                bgPic = "ac_tzdh_bg2_v"..vo.version..".png"
            end
            selectBg:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(bgPic))
            self:removeSkinInfo(selectBg)
        end
        local spa1 = CCSpawn:createWithTwoActions(CCMoveTo:create(0.2,ccp(G_VisibleSize.width*0.5-self.exchangeBgSpace,self.exchangeBgY)),CCScaleTo:create(0.2,0.5))
        local spa2 = CCSpawn:createWithTwoActions(CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth * 0.5,self.exchangeBgY)),CCScaleTo:create(0.2,1))
       
        self.exchangePlay = true
        leftBg:runAction(CCSequence:createWithTwoActions(CCMoveTo:create(0.2,ccp(G_VisibleSizeWidth * 0.5-self.exchangeBgSpace*2,self.exchangeBgY)),CCCallFunc:create(removeFun)))
        selectBg:runAction(CCSequence:createWithTwoActions(spa1,CCCallFunc:create(updateLeftBg)))
        rightBg:runAction(CCSequence:createWithTwoActions(spa2,CCCallFunc:create(updateCenterBg)))
        bg:runAction(CCMoveTo:create(0.2,ccp(bgX + self.exchangeBgSpace,self.exchangeBgY)))

        self.exchangeBgTb[1] = selectBg
        self.exchangeBgTb[2] = rightBg
        self.exchangeBgTb[3] = bg
        self:updateExchange()
    end
end

function acTzdhDialog:initLottery(btnY)
    local vo = acTzdhVoApi:getAcVo()
    local addY = 0 

    if vo and vo.version and vo.version==3 then
        if G_isIphoneX()==true or G_isIphone5()==true then
            btnY = btnY +40
        end
    else
        if G_isIphoneX()==true then
            btnY = btnY - 150
            addY = 40
        elseif G_isIphone5()==true then
            btnY = btnY - 100
            addY = 20
        end
    end


    local fontSize = G_getLS(20,18)
    local lotteryNum = acTzdhVoApi:getLotteryNum()
    local bigNums = acTzdhVoApi:getLotteryNumsForBigReward()
    local bigReward = acTzdhVoApi:getLotteryBigReward()
    local str1 = "ac_tzdh_designTip"
    if vo and vo.version and vo.version>1 then
        str1 = "ac_tzdh_designTip_v"..vo.version
    end
    local tipStr = getlocal(str1,{bigNums,bigReward.num})
    local tipLb=GetTTFLabel(tipStr,fontSize)
    local limit = 400
    if vo and vo.version and vo.version==3 then
        limit = G_VisibleSizeWidth-120
    end
    if tipLb:getContentSize().width > limit then
        tipLb = GetTTFLabelWrap(tipStr,fontSize,CCSizeMake(limit,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    end
    tipLb:setAnchorPoint(ccp(0.5,0.5))
    tipLb:setPosition(ccp(G_VisibleSizeWidth*0.5,btnY + 100 + addY))
    self.bgLayer:addChild(tipLb)
    tipLb:setColor(G_weakWarningColor)

    local lotteryNumLb = GetTTFLabel(getlocal("super_weapon_challenge_troops_schedule",{lotteryNum % bigNums,bigNums}),fontSize)
    lotteryNumLb:setAnchorPoint(ccp(0,0.5))
    lotteryNumLb:setPosition(ccp(tipLb:getPositionX() + tipLb:getContentSize().width*0.5 + 10, tipLb:getPositionY()))
    self.bgLayer:addChild(lotteryNumLb)
    lotteryNumLb:setTag(40)

    local function oneHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:designHandler(1)
    end
    local oneBtn=GetButtonItem("common_bb_btn.png","common_bb_btnDown.png","common_bb_btnDown.png",oneHandler,10,"",G_getLS(20,18),11)
    oneBtn:setAnchorPoint(ccp(0.5,0))
    local oneMenu=CCMenu:createWithItem(oneBtn)
    oneMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneMenu:setPosition(ccp(G_VisibleSizeWidth*0.25,btnY))
    self.bgLayer:addChild(oneMenu,2)

    local oneCostLb=GetTTFLabel("",G_getLS(20,18))
    -- oneCostLb:setColor(G_ColorYellowPro)
    oneCostLb:setTag(12)

    local oneCostSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneCostSp:setTag(13)
    
    local lbWidth=oneCostLb:getContentSize().width+oneCostSp:getContentSize().width

    oneCostSp:setScale(40/oneCostSp:getContentSize().width)
    oneCostSp:setAnchorPoint(ccp(1,0.5))
    oneCostSp:setPosition(ccp(oneMenu:getPositionX(),btnY+oneBtn:getContentSize().height + 20))
    self.bgLayer:addChild(oneCostSp,3)

    oneCostLb:setAnchorPoint(ccp(0,0.5))
    oneCostLb:setPosition(ccp(oneMenu:getPositionX(),btnY+oneBtn:getContentSize().height + 20))
    self.bgLayer:addChild(oneCostLb,3)

    self.oneMenu=oneMenu

    local function moreHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:designHandler(2)
    end
    local moreBtn=GetButtonItem("common_by_btn.png","common_by_btnDown.png","common_by_btnDown.png",moreHandler,20,"",G_getLS(20,18),21)
    moreBtn:setAnchorPoint(ccp(0.5,0))
    local moreMenu=CCMenu:createWithItem(moreBtn)
    moreMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    moreMenu:setPosition(ccp(G_VisibleSizeWidth*0.75,btnY))
    self.bgLayer:addChild(moreMenu,2)

    local moreCostLb=GetTTFLabel("",G_getLS(20,18))
    -- moreCostLb:setColor(G_ColorYellowPro)
    moreCostLb:setTag(22)

    local moreCostSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    moreCostSp:setScale(40/oneCostSp:getContentSize().width)
    moreCostSp:setTag(23)
    
    local lbWidth=moreCostLb:getContentSize().width+moreCostSp:getContentSize().width

    moreCostSp:setAnchorPoint(ccp(1,0.5))
    moreCostSp:setPosition(ccp(moreMenu:getPositionX(),btnY+moreBtn:getContentSize().height + 20))
    self.bgLayer:addChild(moreCostSp,3)

    moreCostLb:setAnchorPoint(ccp(0,0.5))
    moreCostLb:setPosition(ccp(moreMenu:getPositionX(),btnY+moreBtn:getContentSize().height + 20))
    self.bgLayer:addChild(moreCostLb,3)

    self.moreMenu=moreMenu

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acTzdhVoApi.name)
        local reward = FormatItem(rewardData)[1]
        local shenheStr = "sh_ac_tzdh_tip"
        if vo and vo.version and vo.version>1 then
            shenheStr = "sh_ac_tzdh_tip_v"..vo.version
        end
        local shenHeLb = GetTTFLabel(getlocal(shenheStr, {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        self.bgLayer:addChild(shenHeLb,2)

        shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, btnY - 15 - addY))
        if vo and vo.version and vo.version==3 then
            shenHeLb:setAnchorPoint(ccp(0.5,0))
            shenHeLb:setPosition(ccp(G_VisibleSizeWidth / 2, moreCostLb:getPositionY()+moreCostLb:getContentSize().height/2+20))
            shenHeLb:setColor(G_ColorYellowPro)
        end
    end

    if vo and vo.version and vo.version==3 then
        tipLb:setAnchorPoint(ccp(0,0))
        local buttonBg = tolua.cast(self.bgLayer:getChildByTag(89),"LuaCCScale9Sprite")
        tipLb:setPosition(ccp(40,buttonBg:getPositionY()-buttonBg:getContentSize().height-10))

        lotteryNumLb:setAnchorPoint(ccp(0,0))
        lotteryNumLb:setPosition(ccp(tipLb:getPositionX() + tipLb:getContentSize().width + 10, tipLb:getPositionY()))
    end

    self:updateLottery()
end

function acTzdhDialog:updateLottery()
    local vo = acTzdhVoApi:getAcVo()
    local lotteryNum = acTzdhVoApi:getLotteryNum()
    local bigNums = acTzdhVoApi:getLotteryNumsForBigReward()
    local lotteryNumLb = tolua.cast(self.bgLayer:getChildByTag(40),"CCLabelTTF")
    lotteryNumLb:setString(getlocal("super_weapon_challenge_troops_schedule",{lotteryNum % bigNums,bigNums}))

    local item = acTzdhVoApi:getLotteryCostProp()
    local pNum = acTzdhVoApi:getPropNum()--图纸拥有数量
    local haveGems = playerVoApi:getGems()--钻石数量

    local oneNum,oneCost = acTzdhVoApi:getLotteryTimesAndCost(1)
    local isFree = (oneCost == 0) 
    local moreNum,moreCost = acTzdhVoApi:getLotteryTimesAndCost(2)

    local oneBtnStr,moreBtnStr = getlocal("ac_tzdh_designBtn",{oneNum}),getlocal("ac_tzdh_designBtn",{moreNum})
    if vo and vo.version and vo.version>1 then
        oneBtnStr = getlocal("ac_tzdh_designBtn_v"..vo.version,{oneNum})
        moreBtnStr = getlocal("ac_tzdh_designBtn_v"..vo.version,{moreNum})
    end
    if base.harmonyversion==1 then
        oneBtnStr = getlocal("sh_ac_tzdh_designBtn",{oneNum})
        moreBtnStr = getlocal("sh_ac_tzdh_designBtn",{moreNum})
    end
    local onePic,morePic
    local oneCostEnought,moreCostEnought
    if pNum >= oneNum then
        onePic = item.pic
        oneCost = oneNum * item.num
        oneCostEnought = true
    else
        onePic = "IconGold.png"
        oneCostEnought = haveGems>=oneCost
    end
    if pNum >= moreNum then
        morePic = item.pic
        moreCost = moreNum * item.num
        moreCostEnought = true
    else
        morePic = "IconGold.png"
        moreCostEnought = haveGems>=moreCost
    end

    local oneBtn = tolua.cast(self.oneMenu:getChildByTag(10),"CCMenuItemSprite")
    local oneBtnLb = tolua.cast(oneBtn:getChildByTag(11),"CCLabelTTF")
    local oneCostLb = tolua.cast(self.bgLayer:getChildByTag(12),"CCLabelTTF")
    local oneCostSp = tolua.cast(self.bgLayer:getChildByTag(13),"CCSprite")

    local moreBtn = tolua.cast(self.moreMenu:getChildByTag(20),"CCMenuItemSprite")
    local moreBtnLb = tolua.cast(moreBtn:getChildByTag(21),"CCLabelTTF")
    local moreCostLb = tolua.cast(self.bgLayer:getChildByTag(22),"CCLabelTTF")
    local moreCostSp = tolua.cast(self.bgLayer:getChildByTag(23),"CCSprite")
    
    moreBtnLb:setString(moreBtnStr)
    moreCostLb:setString(tostring(moreCost))
    moreCostSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(morePic))
    moreCostSp:setScale(40/moreCostSp:getContentSize().width)
    if isFree == true then
        oneBtnLb:setString(getlocal("daily_lotto_tip_2"))
        oneCostLb:setVisible(false)
        oneCostSp:setVisible(false)

        moreBtn:setEnabled(false)
    else
        oneBtnLb:setString(oneBtnStr)
        oneCostLb:setString(tostring(oneCost))
        oneCostSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(onePic))
        oneCostSp:setScale(40/oneCostSp:getContentSize().width)
        oneCostLb:setVisible(true)
        oneCostSp:setVisible(true)

        oneBtn:setEnabled(oneCostEnought)
        moreBtn:setEnabled(moreCostEnought)
    end
end


function acTzdhDialog:designHandler(designType)
    local oneNum,oneCost = acTzdhVoApi:getLotteryTimesAndCost(1)
    local vo = acTzdhVoApi:getAcVo()
    local isFree = (oneCost == 0)
    if isFree == true and designType == 2 then
        do return end
    end
    local haveGems = playerVoApi:getGems()--钻石数量
    local pNum = acTzdhVoApi:getPropNum()--图纸拥有数量
    local item = acTzdhVoApi:getLotteryCostProp()
    local moreNum,moreCost = acTzdhVoApi:getLotteryTimesAndCost(2)
    local costType,cost,costEnought
    local lotteryNum
    if designType == 1 then
        lotteryNum = oneNum
        if pNum >= oneNum then
            costType = 1--使用道具
            cost = oneNum * item.num
            costEnought = true
        else
            costType = 2--花费钻石
            cost = oneCost
            costEnought = haveGems >= oneCost
        end
    elseif designType == 2 then
        lotteryNum = moreNum
        if pNum >= moreNum then
            costType = 1--使用道具
            cost = moreNum * item.num
            costEnought = true
        else
            costType = 2--花费钻石
            cost = moreCost
            costEnought = haveGems >= moreCost
        end
    end
    if isFree == true then
        costType = 0
        cost = 0
    end
    if costEnought == false then
        GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
        return
    end
    local function callback(data)
        local content={}
        local msgContent={}

        if isFree==false and costType == 2 then
            local playerGem=playerVoApi:getGems()
            playerGem=playerGem - cost
            playerVoApi:setGems(playerGem)
        end

        if base.harmonyversion==1 and data.hReward then
            local rd=FormatItem(data.hReward[1])[1]
            table.insert(content,{award=rd})
            local showStr=getlocal("congratulationsGet",{rd.name .. "*" .. rd.num})
            table.insert(msgContent,{showStr,G_ColorWhite})
            G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
        end

        local rewardTb=data.reward
        if rewardTb then
            local existStr=""
            local showStr=""
            local color=G_ColorWhite
            local bigReward = acTzdhVoApi:getLotteryBigReward()
            local msgKey = "ac_tzdh_getSkinTip"
            if vo.version and vo.version > 1 then
                msgKey = "ac_tzdh_getSkinTip_v"..vo.version
            end

            rewardTb = FormatItem(rewardTb,nil,true)
            for k,v in pairs(rewardTb) do
                local reward=v
                if reward.type == bigReward.type and reward.key == bigReward.key and reward.id == bigReward.id and reward.num == bigReward.num then
                    local nameData={key=bigReward.name,param={}}
                    local message={key=msgKey,param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),nameData}}
                    chatVoApi:sendSystemMessage(message)
                    acTzdhVoApi:daDian("big", 1)
                end
                -- if reward.type == "aw" or reward.type == "af" then
                --     alienWeaponVoApi:addWeaponOrFragment(reward.id,reward.num)
                -- end
                color=G_ColorWhite
                local rewardNum = reward.num
                if v.type == "h" and v.eType == "h" then
                    rewardNum = 1
                end
                showStr=getlocal("congratulationsGet",{reward.name .. "*" .. rewardNum})
                table.insert(content,{award=reward})
                table.insert(msgContent,{showStr,color})
                if v.type == "h" and v.eType == "s" then
                    heroVoApi:addSoul(v.key, v.num)
                else
                    G_addPlayerAward(v.type, v.key, v.id, tonumber(v.num), nil, true)
                end
                -- G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
            end

            if content and SizeOfTable(content)>0 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),content,nil,true,self.layerNum+1,nil,true,true,nil,true,nil,msgContent,nil,nil,nil,nil,nil,nil,nil,"")
            end
        end
        self:updateShow()
    end

    local function lotteryConfirm()
        acTzdhVoApi:lottery(lotteryNum,costType,cost,callback)
    end


    if costType==2 and cost > 0 then -- 花费钻石
        local tipStr = getlocal("championshipWar_second_tip_des", {cost})
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),lotteryConfirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
    else
        lotteryConfirm()
    end
end


function acTzdhDialog:update()
    --不走这里为了减少刷新次数
end

function acTzdhDialog:updateShow()
    local vo = acTzdhVoApi:getAcVo()
    if self.initFlag == true then
        local pNum = acTzdhVoApi:getPropNum()--图纸拥有数量
        local numLabel=tolua.cast(self.bgLayer:getChildByTag(30),"CCLabelTTF")
        numLabel:setString("x"..pNum)
        self:updateRecharge()
        self:updateExchange()
        self:updateLottery()
    end
end

function acTzdhDialog:tick()
    local vo=acTzdhVoApi:getAcVo()
    if vo and activityVoApi:isStart(vo) == true then
        if self.initFlag == true and acTzdhVoApi:checkIfNeedRefreshAcData() == true then
            acTzdhVoApi:setRefreshTs()
            local function refreshBack( ... )
                self:updateShow()
            end
            acTzdhVoApi:getAcData(refreshBack)
        end
    else
        self:close()
    end
end

function acTzdhDialog:dispose()
    G_rp("public/acTzdhImages", 1)
    spriteController:removePlist("public/aliencampsite2.plist")
    spriteController:removeTexture("public/aliencampsite2.png")
    if self.plistTb then
        for k,v in pairs(self.plistTb) do
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
        self.plistTb = nil
    end
    if self.effectPlist then
        for k,v in pairs(self.effectPlist) do
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
        self.effectPlist = nil
    end
    self.initFlag = nil
    self.rechargeBg = nil
    self.rechargePlay = nil--播放可领奖动画
    self.curSelectedOrder = nil
    self.exchangeBgY = nil
    self.exchangeBgSpace = nil
    self.exchangeBgTb = nil
    self.exchangePlay = nil--播放左右翻页动画
    self.oneMenu = nil
    self.moreMenu = nil
    self = nil
end
