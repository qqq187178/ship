
-- 将领副官 招募副官

heroAdjutantGetDialog ={}


heroAdjutantGetDialog=commonDialog:new()

function heroAdjutantGetDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.initTime = base.serverTime


    return nc
end

function heroAdjutantGetDialog:dispose()

    base:removeFromNeedRefresh(self)

    -- G_displayAllCommonDialog()

    self.bgLayer = nil
    self = nil
end

function heroAdjutantGetDialog:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function heroAdjutantGetDialog:initTableView()

    -- self.topBg=G_addSp_noPlist(self.bgLayer, "public/hero/heroAdjutant/adj_lottery_bg.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0, opacity=0})
    -- self.topBg:setVisible(true)
    self.topH=626

    local midSp=G_addSp(self.bgLayer, ccp(G_SW*0.5, G_SH-80-self.topH), "hero_get_titleBkg_blue.png", {anchorCcp=ccp(0.5,1)})

    local bottomSp=G_addScale9Sp(self.bgLayer, ccp(0, 0), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(G_SW, G_is5x(200,G_SH-80-self.topH-G_getH(midSp))), {anchorCcp=ccp(0, 0), childNum=0})

    local function btnHandler(tag)
        if tag==102 then -- 宝箱奖励
            local schedule,complete = heroAdjutantVoApi:getLotteryBoxTimes()
            if schedule<complete then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("adjutant_openBox_prompt"),28)
                do return end
            end
            local function lotteryCallBack(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    local rewardData = sData.data.reward 
                    if rewardData then
                        self:refreshTimesLb()
                        local rewardTb = FormatItem(rewardData)
                        G_showRewardTip(rewardTb, true)
                    end
                end
            end
            socketHelper:adjLotteryOpenBox(lotteryCallBack, 1)
        elseif tag==104 then -- 奖励预览
            heroAdjutantVoApi:showRewardDisplaySmallDialog(self.layerNum+1,self)
        elseif tag==105 or tag==106 then -- 抽
            local tmp1,tmp2,isFree = heroAdjutantVoApi:getLotteryFreeStr()
            local lotteryNum = 1
            if tag==106 then
                isFree = 0
                lotteryNum = 10
            end
            local gemCostNum = heroAdjutantVoApi:getLotteryCost(lotteryNum)
            local propCostNum = 0
            local function lotteryHandler()
                local function lotteryCallBack(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        local rewardData = sData.data.report 
                        if rewardData then
                            self:refreshTimesLb()
                            local rewardTb = {}
                            for k,v in pairs(rewardData) do
                                local tmp = FormatItem(v)
                                for kk,vv in pairs(tmp) do
                                    table.insert(rewardTb,vv)
                                end
                            end
                            self:displayRewardLayer(rewardTb)
                            if isFree~=1 and gemCostNum>0 then
                                playerVoApi:setGems(playerVoApi:getGems()-gemCostNum)
                            end
                        end
                        if base.playIntegrateSwitch == 1 then
                            eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
                        end
                    end
                end
                socketHelper:adjLottery(lotteryCallBack, isFree, lotteryNum, gemCostNum,propCostNum)
            end
            if isFree==1 then
                lotteryHandler()
            elseif heroAdjutantVoApi:getLotteryPropNum()>=lotteryNum then
                propCostNum = lotteryNum
                gemCostNum = 0
                lotteryHandler()
            else
                propCostNum = heroAdjutantVoApi:getLotteryPropNum()
                gemCostNum = heroAdjutantVoApi:getLotteryCost(lotteryNum - propCostNum)
                local promptStr = getlocal("adjutant_get_prompt"..(propCostNum>0 and 2 or 1),{gemCostNum,lotteryNum})
                if base.harmonyversion==1 then
                    promptStr = getlocal("sh_adjutant_get_prompt"..(propCostNum>0 and 2 or 1),{gemCostNum,lotteryNum,lotteryNum})
                end
                if gemCostNum>playerVoApi:getGems() then
                    GemsNotEnoughDialog(nil,nil,gemCostNum-playerVoApi:getGems(),self.layerNum+2,gemCostNum)
                else
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),lotteryHandler,getlocal("dialog_title_prompt"),promptStr,nil,self.layerNum+1)
                end
            end
        end
    end

    local params = {}
    params.btnPic = "adj_icon_probability.png"
    params.btnScale = 1
    params.descStr=""
    params.descFontSize = G_getLS(22,16)

    G_addHistoryBtn(11,self.bgLayer,self.layerNum,G_SW-50,G_getPy(midSp)+35,"adj_icon_record.png","")
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-120,G_getPy(midSp)+5), "", "adj_icon_book.png", "adj_icon_book.png", btnHandler, {tag=104, touchNum=5, anchorCcp=ccp(0.5,0), childNum=6})
    G_addRateBtn(self.bgLayer,"heroAdj",self.layerNum,G_SW-235,G_getPy(midSp)+35,params)

    local bottomContentBkg=G_addScale9Sp(bottomSp, ccp(0, G_getH(bottomSp)*0.65), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(G_SW, G_is5x(200,160)), {anchorCcp=ccp(0, 0.5), childNum=0})

    self.lotteryBoxItem=G_addBtn(midSp, self.layerNum, ccp(G_SW-100,G_getH(midSp)*0.5+10), "", "adj_lottery_box.png", "adj_lottery_box.png", btnHandler, {tag=102, touchNum=5, anchorCcp=ccp(0.5,0.5), childNum=6})
    self.leftBoxNumLb=G_addLb(midSp, ccp(G_SW-100, 5), "", G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
    self.lotteryPromptLb=G_addWrapLb(midSp, ccp(10, G_getH(midSp)*0.5), "", G_getLS(20,16), 460, {anchorCcp=ccp(0,0.5)})
    
    local btnMenu = CCMenu:create()
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    bottomContentBkg:addChild(btnMenu,6)
    
    local sy=G_getH(bottomContentBkg)*0.5-20
    -- 招募1次
    self.lotteryOneItem = GetButtonItem("newUI_btn8.png","newUI_btn8.png","newUI_btn8.png",btnHandler)
    self.lotteryOneItem:setAnchorPoint(ccp(0.5,0.5))
    self.lotteryOneItem:setPosition(G_VisibleSizeWidth/4,sy)
    btnMenu:addChild(self.lotteryOneItem)
    self.lotteryOneItem:setTag(105)

    self.oneBtnStr = GetTTFLabelWrap("",G_getLS(22,16),CCSizeMake(self.lotteryOneItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.oneBtnStr:setAnchorPoint(ccp(0.5,0.5))
    self.oneBtnStr:setPosition(self.lotteryOneItem:getContentSize().width/2,self.lotteryOneItem:getContentSize().height/2)
    self.lotteryOneItem:addChild(self.oneBtnStr)

    self.cdTimeLb = GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.cdTimeLb:setAnchorPoint(ccp(0.5,0))
    self.cdTimeLb:setPosition(self.lotteryOneItem:getContentSize().width/2,self.lotteryOneItem:getContentSize().height+5)
    self.lotteryOneItem:addChild(self.cdTimeLb)

    -- 招募10次
    local lotteryTenItem = GetButtonItem("newUI_btn8.png","newUI_btn8.png","newUI_btn8.png",btnHandler,106,getlocal("adjutant_get_btnLb",{10}),G_getLS(22,16))
    lotteryTenItem:setAnchorPoint(ccp(0.5,0.5))
    lotteryTenItem:setPosition(G_VisibleSizeWidth/4*3,self.lotteryOneItem:getPositionY())
    btnMenu:addChild(lotteryTenItem)
    lotteryTenItem:setTag(106)

    self.propNumLb = GetTTFLabelWrap("",G_getLS(22,18),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.propNumLb:setAnchorPoint(ccp(0.5,0))
    self.propNumLb:setPosition(lotteryTenItem:getContentSize().width/2,lotteryTenItem:getContentSize().height+5)
    lotteryTenItem:addChild(self.propNumLb)

    self.bottomDescLb = GetTTFLabelWrap("",G_t15,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bottomDescLb:setAnchorPoint(ccp(0.5,0.5))
    self.bottomDescLb:setPosition(G_VisibleSizeWidth/2,G_is5x(5, G_SH-200))
    bottomContentBkg:addChild(self.bottomDescLb,6)

    self:refreshTimesLb()

    base:addNeedRefresh(self)
end

function heroAdjutantGetDialog:refreshTimesLb(isTick)

    if G_isToday(self.initTime)==false then
        heroAdjutantVoApi:resetLotteryNum()
        self.initTime = base.serverTime
    end

    local str,btnStr = heroAdjutantVoApi:getLotteryFreeStr()
    if self.cdTimeLb then
        self.cdTimeLb:setString(str)
    end
    if self.oneBtnStr then
        self.oneBtnStr:setString(btnStr)
    end

    if self.bottomDescLb then
        self.bottomDescLb:setString(getlocal("adjutant_get_bottomDesc",{heroAdjutantVoApi:getLotteryDayTimes(),heroAdjutantVoApi:getLotteryDayMaxTimes()}))
    end

    if self.lotteryPromptLb then
        local adjCfg = heroAdjutantVoApi:getAdjutantCfg()
        self.lotteryPromptLb:setString(getlocal("adjutant_get_topDesc",{adjCfg.needNum1+1-heroAdjutantVoApi:getLotteryTenTimes(),adjCfg.needNum2}))
    end

    if isTick==true then
        do return end
    end

    if self.propNumLb then
        self.propNumLb:setString(getlocal("adjutant_get_propLeft",{heroAdjutantVoApi:getLotteryPropNum()}))
    end

    if self.leftBoxNumLb then
        local schedule,complete = heroAdjutantVoApi:getLotteryBoxTimes()
        self.leftBoxNumLb:setString(schedule.."/"..complete)

        if schedule>=complete then
            if self.boxActionFlag~=true then
                self.boxActionFlag = true
                local time = 0.11
                local rotate1=CCRotateTo:create(time, 15)
                local rotate2=CCRotateTo:create(time, -15)
                local rotate3=CCRotateTo:create(time, 10)
                local rotate4=CCRotateTo:create(time, -10)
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
                self.lotteryBoxItem:runAction(repeatForever)
            end
        else
            if self.boxActionFlag==true then
                self.lotteryBoxItem:stopAllActions()
                self.boxActionFlag = false
            end
        end
    end
end

function heroAdjutantGetDialog:displayRewardLayer(reward)

    if self.effectLayer then
        do return end
    end

    local lotteryNum = SizeOfTable(reward)

    self.effectLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.effectLayer:setContentSize(CCSizeMake(G_SW, self.topH))
    self.effectLayer:setAnchorPoint(ccp(0.5,1))
    self.effectLayer:setPosition(G_SW*0.5, G_SH-80)
    self.effectLayer:setOpacity(0)
    self.effectLayer:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.effectLayer,3)

    local effectSp = CCSprite:createWithSpriteFrameName("adj_effect_zhaomu1.png")
    effectSp:setAnchorPoint(ccp(0.5,0))
    effectSp:setPosition(self.effectLayer:getContentSize().width/2,0)
    self.effectLayer:addChild(effectSp)
    effectSp:setScale(2)
    G_setBlendFunc(effectSp)

    local animate = G_getImageSequenceAnimate("adj_effect_zhaomu",1,15,0.07)
    local function effectEndHandler()
        self.effectLayer:removeFromParentAndCleanup(true)
        self.effectLayer = nil
    end
    local effectEndFunc = CCCallFunc:create(effectEndHandler)
    local fadeOut = CCFadeOut:create(0.1)
    local seq = G_getActionSequence({animate,effectEndFunc,fadeOut})
    effectSp:runAction(seq)

    local function clickRewardLayer()
        if self.showRewardEndFlag==true and self.rewardLayer then
            self.rewardLayer:removeFromParentAndCleanup(true)
            self.rewardLayer = nil
        end
    end
    self.showRewardEndFlag = false
    self.rewardLayer = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),clickRewardLayer)
    self.rewardLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.rewardLayer:setAnchorPoint(ccp(0.5,0.5))
    self.rewardLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.rewardLayer:setOpacity(0)
    self.rewardLayer:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.rewardLayer,21)

    local heiseSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(9,9,2,2),function()end)
    heiseSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    heiseSp:setAnchorPoint(ccp(0.5,0.5))
    heiseSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    heiseSp:setOpacity(0)
    self.rewardLayer:addChild(heiseSp,1)

    local oneRowNum = 5
    local cellWidth = (G_VisibleSizeWidth-40)/oneRowNum
    local iconSpList = {}
    local lightSpList = {}
    for k,v in pairs(reward) do
        local iconSp = nil 
        if v.type=="adj" then
            local function clickAdjIcon()
                heroAdjutantVoApi:showInfoSmallDialog(self.layerNum + 1, {v.key})
            end
            iconSp = heroAdjutantVoApi:getAdjutantIcon(v.key,nil,nil,clickAdjIcon)
        else
            iconSp = G_getItemIcon(v,100,true,self.layerNum+1,nil)
        end
        iconSp:setAnchorPoint(ccp(0.5,0.5))
        iconSp:setTouchPriority(-(self.layerNum-1)*20-6)
        self.rewardLayer:addChild(iconSp,2)
        iconSp:setScale(0)
        if lotteryNum==1 then
            iconSp:setPosition(getCenterPoint(self.rewardLayer))
        else
            iconSp:setPosition(20 + cellWidth/2 + ((k-1)%oneRowNum)*cellWidth,G_VisibleSizeHeight/2 + math.pow(-1,math.floor(k/(oneRowNum+1)))*100)
        end
        table.insert(iconSpList,iconSp)

        local adjCfgData = heroAdjutantVoApi:getAdjutantCfgData(v.key)
        if adjCfgData and adjCfgData.quality then
            local lightSp = CCSprite:createWithSpriteFrameName("adj_effect_light"..adjCfgData.quality..".png")
            lightSp:setAnchorPoint(ccp(0.5,0.5))
            lightSp:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
            lightSp:setVisible(false)
            self.rewardLayer:addChild(lightSp,4)
            G_setBlendFunc(lightSp,GL_SRC_ALPHA, GL_ONE)
            lightSpList[k] = lightSp
            iconSp.childList = {}

            if adjCfgData.quality==5 then
                local kuangSp = CCSprite:createWithSpriteFrameName("adj_effect_kuang.png")
                kuangSp:setAnchorPoint(ccp(0.5,0.5))
                kuangSp:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
                kuangSp:setVisible(false)
                self.rewardLayer:addChild(kuangSp,3)
                table.insert(iconSp.childList,kuangSp)

                local kuangFadeOut = CCFadeOut:create(0.5)
                local kuangFadeIn = CCFadeIn:create(0.5)
                local kuangSeq = G_getActionSequence({kuangFadeOut,kuangFadeIn})
                local kuangRepeat = CCRepeatForever:create(kuangSeq)
                kuangSp:runAction(kuangRepeat)

                local xuanzhuan1Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan1.png")
                xuanzhuan1Sp:setAnchorPoint(ccp(0.5,0.5))
                xuanzhuan1Sp:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
                xuanzhuan1Sp:setVisible(false)
                self.rewardLayer:addChild(xuanzhuan1Sp,1)
                table.insert(iconSp.childList,xuanzhuan1Sp)

                local xuanzhuan1Rotate = CCRotateBy:create(1,90)
                local xuanzhuan1Repeat = CCRepeatForever:create(xuanzhuan1Rotate)
                xuanzhuan1Sp:runAction(xuanzhuan1Repeat)

                local xuanzhuan2Sp = CCSprite:createWithSpriteFrameName("adj_effect_xuanzhuan2.png")
                xuanzhuan2Sp:setAnchorPoint(ccp(0.5,0.5))
                xuanzhuan2Sp:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
                xuanzhuan2Sp:setVisible(false)
                self.rewardLayer:addChild(xuanzhuan2Sp,1)
                table.insert(iconSp.childList,xuanzhuan2Sp)

                local xuanzhuan2Rotate = CCRotateBy:create(1,-90)
                local xuanzhuan2Repeat = CCRepeatForever:create(xuanzhuan2Rotate)
                xuanzhuan2Sp:runAction(xuanzhuan2Repeat)
            end
        end
    end

    local heiDelayTime = CCDelayTime:create(0.73)
    local heiFadeIn = CCFadeIn:create(0.2)
    local heiSeq = G_getActionSequence({heiDelayTime,heiFadeIn})
    heiseSp:runAction(heiSeq)

    local rwdDelayTime1 = CCDelayTime:create(0.93)
    local function rwdHandler1()
        local yuan1Sp = CCSprite:createWithSpriteFrameName("adj_effect_yuan1.png")
        yuan1Sp:setAnchorPoint(ccp(0.5,0.5))
        yuan1Sp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
        yuan1Sp:setScale(3.8)
        self.rewardLayer:addChild(yuan1Sp,5)
        G_setBlendFunc(yuan1Sp)
        
        local yuan1DelayTime3 = CCDelayTime:create(0.27)
        local yuan1Scale1 = CCScaleTo:create(0.27,1.05,1.05)
        local yuan1Scale2 = CCScaleTo:create(0.06,1.6,1.6)
        local yuan1Seq1 = G_getActionSequence({yuan1Scale1,yuan1Scale2})
        local yuan1Rotate = CCRotateTo:create(0.47,-60)
        local yuan1Spawn = CCSpawn:createWithTwoActions(yuan1Seq1,yuan1Rotate)
        local yuan1FadeOut = CCFadeOut:create(0.47)
        local yuan1Seq3 = G_getActionSequence({yuan1DelayTime3,yuan1FadeOut})
        yuan1Sp:runAction(yuan1Spawn)
        yuan1Sp:runAction(yuan1Seq3)
    end
    local rwdFunc1 = CCCallFunc:create(rwdHandler1)
    local rwdDelayTime2 = CCDelayTime:create(0.07)
    local function rwdHandler2()
        local yuandaSp = CCSprite:createWithSpriteFrameName("adj_effect_yuanda.png")
        yuandaSp:setAnchorPoint(ccp(0.5,0.5))
        yuandaSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
        self.rewardLayer:addChild(yuandaSp,5)
        G_setBlendFunc(yuandaSp)
        yuandaSp:setScale(4.1)

        local yuandaScale = CCScaleTo:create(0.2,17.1,17.1)
        local yuandaFadeOut = CCFadeOut:create(0.05)
        local yuandaSeq3 = G_getActionSequence({yuandaScale,yuandaFadeOut})
        yuandaSp:runAction(yuandaSeq3)

        local yuanshunSp = CCSprite:createWithSpriteFrameName("adj_effect_yuanshun.png")
        yuanshunSp:setAnchorPoint(ccp(0.5,0.5))
        yuanshunSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
        self.rewardLayer:addChild(yuanshunSp,5)
        G_setBlendFunc(yuanshunSp)
        yuanshunSp:setScale(1.94)

        local yuanshunDelayTime2 = CCDelayTime:create(0.13)
        local yuanshunScale = CCScaleTo:create(0.53,2,2)
        local yuanshunRotate = CCRotateTo:create(0.53,90)
        local yuanshunSpawn = CCSpawn:createWithTwoActions(yuanshunScale,yuanshunRotate)
        local yuanshunFadeOut = CCFadeOut:create(0.4)
        local yuanshunSeq2 = G_getActionSequence({yuanshunDelayTime2,yuanshunFadeOut})
        yuanshunSp:runAction(yuanshunSpawn)
        yuanshunSp:runAction(yuanshunSeq2)

        local yuanniSp = CCSprite:createWithSpriteFrameName("adj_effect_yuanni.png")
        yuanniSp:setAnchorPoint(ccp(0.5,0.5))
        yuanniSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
        self.rewardLayer:addChild(yuanniSp,5)
        G_setBlendFunc(yuanniSp)
        yuanniSp:setScale(2)

        local yuanniDelayTime2 = CCDelayTime:create(0.13)
        local yuanniScale = CCScaleTo:create(0.4,2.1,2.1)
        local yuanniRotate = CCRotateTo:create(0.4,-90)
        local yuanniSpawn = CCSpawn:createWithTwoActions(yuanniScale,yuanniRotate)
        local yuanniFadeOut = CCFadeOut:create(0.27)
        local yuanniSeq2 = G_getActionSequence({yuanniDelayTime2,yuanniFadeOut})
        yuanniSp:runAction(yuanniSpawn)
        yuanniSp:runAction(yuanniSeq2)
    end
    local rwdFunc2 = CCCallFunc:create(rwdHandler2)
    local rwdDelayTime3 = CCDelayTime:create(0.2)
    local function rwdHandler3()
        local delayTmp = 0
        local time1,time2 = 0.13,0.14
        local scale1,scale2,scale3,scale4 = 0.6,0.5,1.2,1
        if lotteryNum==1 then
            scale1,scale2,scale3,scale4 = 1.2,1,2.4,2
        end
        for k,v in pairs(iconSpList) do
            local iconDelayTime = CCDelayTime:create(delayTmp)
            local iconScale1 = CCScaleTo:create(time1,scale1,scale1)
            local iconScale2 = CCScaleTo:create(time2,scale2,scale2)
            local acList = {iconDelayTime,iconScale1,iconScale2}
            if k==lotteryNum then
                local function iconShowHandler()
                    self.showRewardEndFlag = true
                end
                local iconShowFunc = CCCallFunc:create(iconShowHandler)
                table.insert(acList,iconShowFunc)
            end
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
                        for kk,vv in pairs(v.childList) do
                            vv:setScale(scale4)
                            vv:setVisible(true)
                        end
                    end
                end
                local lightShowFunc = CCCallFunc:create(lightShowHandler)
                local lightScale2 = CCScaleTo:create(time2,scale4,scale4)
                local lightFade2 = CCFadeTo:create(time2,0)
                local lightSpawn2 = CCSpawn:createWithTwoActions(lightScale2,lightFade2)
                local lightShowSeq = G_getActionSequence({lightDelayTime,lightShowFunc,lightSpawn2})
                lightSpList[k]:runAction(lightShowSeq)
            end
        end
    end
    local rwdFunc3 = CCCallFunc:create(rwdHandler3)
    local rwdSeq = G_getActionSequence({rwdDelayTime1,rwdFunc1,rwdDelayTime2,rwdFunc2,rwdDelayTime3,rwdFunc3})
    self.rewardLayer:runAction(rwdSeq)
end

function heroAdjutantGetDialog:tick()
    self:refreshTimesLb(true)
end

-- function heroAdjutantGetDialog:showCompleted()
--     G_hideAllCommonDialog(self)
-- end


