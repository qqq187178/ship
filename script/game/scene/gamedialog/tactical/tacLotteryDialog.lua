--战术组件探宝主面板
tacLotteryDialog=commonDialog:new()

function tacLotteryDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.refreshTime = nil--0点刷新时间
    self.updateDataTime = nil--刷新数据时间
    self.helpBg = nil
    self.refreshListener = nil
    G_ap("public/daily_task_image_2016")
    G_ap("public/aliencampsite2", 1)
    G_ap("public/championshipWar/champImages", 1)
    return nc
end

--设置对话框里的tableView
function tacLotteryDialog:initTableView()
    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("aliencampsite_titleBkg_v2.png",CCRect(181,31,1,1), function()end)
    bgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-20,340))
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 450)
    self.bgLayer:addChild(bgSp)

    local helpTitleLb=GetTTFLabelWrap(getlocal("tacLottery_myHelp"),G_t5,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    helpTitleLb:setAnchorPoint(ccp(0.5,1))
    helpTitleLb:setPosition(ccp(bgSp:getContentSize().width * 0.5,bgSp:getContentSize().height-10))
    bgSp:addChild(helpTitleLb)

    local maxH = tacticalVoApi:getHelpTimesEveryDay()
    local curH = maxH - tacticalVoApi:getCanHelpTimesToday()
    local helpTimesLb=GetTTFLabel(getlocal("tacLottery_myHelpTimes",{curH,maxH}),G_t5)
    helpTimesLb:setAnchorPoint(ccp(0.5,0.5))
    helpTimesLb:setPosition(ccp(bgSp:getContentSize().width * 0.5,250))
    bgSp:addChild(helpTimesLb)
    helpTimesLb:setTag(5)

    curH = tacticalVoApi:getHelpLotteryTbSize()
    maxH = tacticalVoApi:getHelpTeamNumOneTime()
    local helpNumTLb=GetTTFLabel(getlocal("tacLottery_myHelpTeamNum"),G_t5)
    helpNumTLb:setAnchorPoint(ccp(0,0.5))
    helpNumTLb:setPosition(ccp(20,helpTimesLb:getPositionY()))
    bgSp:addChild(helpNumTLb)

    local helpNumLb=GetTTFLabel(curH.."/"..maxH,G_t5)
    helpNumLb:setAnchorPoint(ccp(0,0.5))
    helpNumLb:setPosition(ccp(helpNumTLb:getPositionX() + helpNumTLb:getContentSize().width+5,helpTimesLb:getPositionY()))
    bgSp:addChild(helpNumLb)
    helpNumLb:setTag(6)

    local function callBack(...)
       return self:tvEventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgSp:getContentSize().width,200),nil)
    self.tv:setTableViewTouchPriority((-(self.layerNum-1)*20-3))
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,20))
    bgSp:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(0)


    local function helpReCallback( ... )
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        tacticalVoApi:showLotteryHelpRewardSDialog(self.layerNum+1)
    end

    local helpReBtn=LuaCCSprite:createWithSpriteFrameName("champ_giftBox.png",helpReCallback)
    helpReBtn:setAnchorPoint(ccp(0.5,0.5))
    helpReBtn:setPosition(bgSp:getContentSize().width-50,helpTimesLb:getPositionY())
    helpReBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    bgSp:addChild(helpReBtn)
    helpReBtn:setTag(7)
    if tacticalVoApi:getLotteryHelpRewardTbSize() > 0 then
        G_addShake(helpReBtn) --礼包晃动
    end


    self.helpBg = bgSp

    local function refreshListener(event,data)
        self:update()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("tactical.lottery.refresh",refreshListener)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function tacLotteryDialog:tvEventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return tacticalVoApi:getHelpTeamNumOneTime()
   elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth-20,100)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        blackBg:setAnchorPoint(ccp(0,0))
        blackBg:setContentSize(CCSize(G_VisibleSizeWidth-40,96))
        blackBg:setPosition(ccp(10,4))
        cell:addChild(blackBg)

        local sp
        local helpStr = getlocal("tacLottery_team",{idx+1})..":"
        local helpInfo = tacticalVoApi:getHelpLotteryByIndex(idx+1)
        if helpInfo then
            local taskQuality = helpInfo:getTaskQuality()
            sp = CCSprite:createWithSpriteFrameName("tender_cell_head_sign_"..taskQuality..".png")
            helpStr = helpStr.." "..getlocal("tacLottery_helpSb",{helpInfo:getName() or ""})
        else
            sp = CCSprite:createWithSpriteFrameName("tender_cell_head_sign_1.png")
            helpStr = helpStr.." "..getlocal("email_zanwu")
        end
        if sp then
            sp:setAnchorPoint(ccp(0,0.5))
            sp:setPosition(ccp(10,blackBg:getContentSize().height * 0.5))
            blackBg:addChild(sp)
        end
        local helpLb=GetTTFLabelWrap(helpStr,G_t5,CCSizeMake(blackBg:getContentSize().width - 50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        helpLb:setAnchorPoint(ccp(0,0.5))
        helpLb:setPosition(ccp(40,blackBg:getContentSize().height * 0.5))
        blackBg:addChild(helpLb)
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end


function tacLotteryDialog:doUserHandler()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.refreshTime = G_getWeeTs(base.serverTime) + 86400
    
    local btnY = G_VisibleSizeHeight - 85
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/tactical/tacLotteryBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(G_VisibleSizeWidth / 2, btnY)
    self.bgLayer:addChild(topBg)

    local circleSp1 = CCSprite:createWithSpriteFrameName("tacLottery_circle1.png")
    circleSp1:setAnchorPoint(ccp(0.5,0.5))
    circleSp1:setPosition(ccp(topBg:getContentSize().width*0.5, topBg:getContentSize().height*0.5))
    topBg:addChild(circleSp1)
    circleSp1:runAction(CCRepeatForever:create(CCRotateBy:create(5, 360)))
   
    local circleSp2 = CCSprite:createWithSpriteFrameName("tacLottery_circle2.png")
    circleSp2:setAnchorPoint(ccp(0.5,0.5))
    circleSp2:setPosition(ccp(topBg:getContentSize().width*0.5, topBg:getContentSize().height*0.5))
    topBg:addChild(circleSp2)
    circleSp2:runAction(CCRepeatForever:create(CCRotateBy:create(5, -360)))

    btnY = btnY - 35

    local fontSize = G_getLS(24,14)
    
    local sp1=CCSprite:createWithSpriteFrameName("tacLottery_btn2.png")
    local rewardLb1 = GetTTFLabelWrap(getlocal("tacLottery_list"),fontSize,CCSizeMake(sp1:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    sp1:addChild(rewardLb1)
    rewardLb1:setPosition(getCenterPoint(sp1))
    sp1:setFlipX(true)
    local sp2=CCSprite:createWithSpriteFrameName("tacLottery_btn2.png")
    local rewardLb2 = GetTTFLabelWrap(getlocal("tacLottery_list"),fontSize,CCSizeMake(sp1:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    sp2:addChild(rewardLb2)
    rewardLb2:setPosition(getCenterPoint(sp2))
    sp2:setFlipX(true)

    --探宝列表
    local function listHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick) 
        if allianceVoApi:isHasAlliance()==true then
            tacticalVoApi:showLotteryListDialog(self.layerNum+1)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),fontSize)
        end
    end
    local listItem=CCMenuItemSprite:create(sp1,sp2,sp1)
    listItem:registerScriptTapHandler(listHandler)
    local listMenu=CCMenu:createWithItem(listItem)
    listMenu:setPosition(ccp(20+listItem:getContentSize().width*0.5,btnY))
    listMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(listMenu)

    --探宝事件
    local function eventHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick) 
        tacticalVoApi:showLotteryEventDialog(self.layerNum+1)
    end
    local eventItem=GetButtonItem("tacLottery_btn1.png","tacLottery_btn1.png","tacLottery_btn1.png",eventHandler,nil,getlocal("tacLottery_event"),fontSize)
    local eventMenu=CCMenu:createWithItem(eventItem)
    eventMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,btnY))
    eventMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    eventMenu:setTag(12)
    self.bgLayer:addChild(eventMenu)

    --奖励预览
    local function viewReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        tacticalVoApi:showLotteryRewardViewSDialog(self.layerNum+1)
    end
    local reViewBtn=GetButtonItem("tacLottery_btn2.png","tacLottery_btn2.png","tacLottery_btn2.png",viewReward,nil,getlocal("super_weapon_challenge_reward_preview"),fontSize)
    local reViewMenu = CCMenu:createWithItem(reViewBtn)
    reViewMenu:setPosition(G_VisibleSizeWidth- 20-reViewBtn:getContentSize().width*0.5,btnY)
    reViewMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(reViewMenu)


    btnY = btnY - 60
    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("tacLottery_main_1"),
        getlocal("tacLottery_main_2",{tacticalVoApi:getLotteryTimesEveryDay(),tacticalVoApi:getHelpTimesEveryDay()}),
        getlocal("tacLottery_main_3",{tacticalVoApi:getHelpTeamNumOneTime()}),
        getlocal("tacLottery_main_4",{tacticalVoApi:getLotteryTime()/60,tacticalVoApi:getSettleTime()/60}),
        getlocal("tacLottery_main_5"),
        getlocal("tacLottery_main_6")}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(G_VisibleSizeWidth-60,btnY)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(infoMenu)

    
    btnY = btnY - 270
    local cur = tacticalVoApi:getCanLotteryTimesToday()
    local max = tacticalVoApi:getLotteryTimesEveryDay()
    local timesLb=GetTTFLabelWrap(getlocal("tacLottery_timesEveryDay",{cur,max}),G_t5,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    timesLb:setAnchorPoint(ccp(0,0))
    timesLb:setPosition(ccp(20,btnY))
    self.bgLayer:addChild(timesLb)
    timesLb:setTag(9)

    btnY = btnY + 40
    local function rewardCallback( ... )
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        tacticalVoApi:showLotteryRewardSDialog(self.layerNum+1)
    end
    local rewardBtn=GetButtonItem("tacLottery_reward.png","tacLottery_reward.png","tacLottery_reward.png",rewardCallback)
    local rewardMenu = CCMenu:createWithItem(rewardBtn)
    rewardMenu:setPosition(infoMenu:getPositionX(), btnY+25)
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(rewardMenu)

    local awardPoint = CCSprite:createWithSpriteFrameName("newNumBg.png")
    awardPoint:setAnchorPoint(ccp(0.5,0.5))
    awardPoint:setPosition(ccp(rewardMenu:getPositionX()+25,rewardMenu:getPositionY()+20))
    self.bgLayer:addChild(awardPoint)
    awardPoint:setTag(11)
    awardPoint:setVisible(false)

    local awardLb = GetTTFLabel(getlocal("award"),fontSize)
    awardLb:setPosition(rewardMenu:getPositionX(),btnY-15)
    awardLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(awardLb)

    local function showSDialog()
        tacticalVoApi:showLotterySDialog(self.layerNum+1)
    end
    --探宝按钮
    local function lotteryHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick) 
        tacticalVoApi:getLotteryData(showSDialog)
    end
    local lotteryItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",lotteryHandler,101,getlocal("tacLottery_title"),G_t10,102)
    local lotteryMenu=CCMenu:createWithItem(lotteryItem)
    lotteryMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,btnY))
    lotteryMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    lotteryMenu:setTag(10)
    self.bgLayer:addChild(lotteryMenu)

    self:update()
end

--行动点相关ui展示
function tacLotteryDialog:showAcPoint()
    local bgWidth=G_VisibleSizeWidth
    local bgHeight=G_VisibleSizeHeight - 800 - 20

    local nodeNum=tacticalVoApi:getAcPointReNumCfg()

    local extraRewardBg = tolua.cast(self.bgLayer:getChildByTag(20),"CCSprite")
    if extraRewardBg then
        extraRewardBg:removeAllChildrenWithCleanup(true)
        extraRewardBg:removeFromParentAndCleanup(true)
        extraRewardBg = nil
    end
    extraRewardBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    extraRewardBg:setContentSize(CCSize(bgWidth,bgHeight))
    extraRewardBg:setAnchorPoint(ccp(0.5,0))
    extraRewardBg:setPosition(ccp(G_VisibleSizeWidth * 0.5,20))
    self.bgLayer:addChild(extraRewardBg)
    extraRewardBg:setOpacity(0)
    extraRewardBg:setTag(20)
    
    local poy1=bgHeight/2
    local barWidth=530
    if(G_isIphone5() ~= true and G_isIphoneX() ~= true)then
        poy1 = poy1 + 20
    end

    local barBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("daily_active_bar_bg.png",CCRect(),function()end)
    barBgSp:setContentSize(CCSizeMake(barWidth+6,barBgSp:getContentSize().height))
    barBgSp:setPosition(ccp(extraRewardBg:getContentSize().width/2-20,poy1))
    extraRewardBg:addChild(barBgSp)

    local acPoint=tacticalVoApi:getAcPoint()
    local maxPoint=tacticalVoApi:getMaxAcPoint()
    local per=100--tonumber(acPoint)/tonumber(maxPoint) * 100

    if acPoint <= 0 then
        per = 0
    elseif acPoint < maxPoint then
        local len = tacticalVoApi:getAcPointReNumCfg()
        local onePer = 1/len
        for i=1,len do
            local point = tacticalVoApi:getAcPointCfgByIndex(i)
            local perPoint = 0
            if i > 1 then
                perPoint = tacticalVoApi:getAcPointCfgByIndex(i-1)
            end
            if acPoint >= perPoint and acPoint <= point then
                per = (onePer * ((i-1) + (acPoint - perPoint)/(point - perPoint)))*100
                break
            end
        end
    end

    -- print("~~~~~~~per: ", per)
    
    AddProgramTimer(extraRewardBg,ccp(extraRewardBg:getContentSize().width/2-20,poy1),11,12,"","daily_active_bar_bg.png","daily_active_bar.png",13,1,1,nil,nil,1)
    
    local timerSpriteLv=extraRewardBg:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    local timerSpriteBg=extraRewardBg:getChildByTag(13)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")
    timerSpriteBg:setVisible(false)

    local scalex=barWidth/timerSpriteLv:getContentSize().width
    timerSpriteLv:setScaleX(scalex)

    local descLb=GetTTFLabelWrap(getlocal("tacLottery_acPoint_tip"),G_t17,CCSizeMake(extraRewardBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,1))
    descLb:setPosition(ccp(extraRewardBg:getContentSize().width * 0.5,poy1-100))
    extraRewardBg:addChild(descLb)

    local todayAcPointLb=GetTTFLabelWrap(getlocal("tacLottery_acPoint")..": "..acPoint,G_t5,CCSizeMake(extraRewardBg:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    todayAcPointLb:setAnchorPoint(ccp(0.5,0.5))
    todayAcPointLb:setPosition(ccp(extraRewardBg:getContentSize().width * 0.5,poy1+80))
    extraRewardBg:addChild(todayAcPointLb)

    if(G_isIphone5() ~= true and G_isIphoneX() ~= true)then
        descLb:setPosition(ccp(extraRewardBg:getContentSize().width * 0.5,poy1-70))
        todayAcPointLb:setPosition(ccp(extraRewardBg:getContentSize().width * 0.5,poy1+45))
    end

    for i=1,nodeNum do
        local pointNum=tacticalVoApi:getAcPointCfgByIndex(i)
        local px=(extraRewardBg:getContentSize().width - barWidth)/2 + (barWidth/nodeNum) * i --+ (barWidth/maxPoint)*pointNum
        local py=poy1+5
        if i<nodeNum then
            px = px - 15
        end
        local numLb=GetBMLabel(pointNum,G_FontAlliance,25)
        numLb:setPosition(ccp(px,py-55))
        extraRewardBg:addChild(numLb,4)
        numLb:setScale(0.23)

        local function clickBoxHandler(hd,fn,idx)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local rewardCfg = tacticalVoApi:getAcPointRewardCfgByIndex(idx)
            local awardTab=FormatItem(rewardCfg,true)
            local btnStr = getlocal("ok")
            local isReward=tacticalVoApi:acPointIsReward(idx)
            local pointCost=tacticalVoApi:getAcPointCfgByIndex(idx)
            if acPoint>=pointCost and isReward==false then
                btnStr = getlocal("daily_scene_get")
            end
            local sDialog

            local function successCallBack()
                self:showAcPoint()
                if sDialog then
                    sDialog:close()
                    sDialog = nil
                end
            end
            
            local function rewardPointCallback()
                if acPoint>=pointCost and isReward==false then
                    tacticalVoApi:getAcPointReward(idx,successCallBack)
                    do return end
                end
                if sDialog then
                    sDialog:close()
                    sDialog = nil
                end
            end
            sDialog = smallDialog:showRewardDialogNew("TankInforPanel.png",CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("tacLottery_getReward_acPoint",{pointCost})},G_t5,awardTab,nil,btnStr,rewardPointCallback) 
        end
        local boxSp=LuaCCSprite:createWithSpriteFrameName("daily_active_box_"..i..".png",clickBoxHandler)
        boxSp:setTouchPriority(-(self.layerNum-1)*20-6)
        boxSp:setPosition(ccp(px,py))
        extraRewardBg:addChild(boxSp,3)
        boxSp:setTag(i)

        -- 是否已经领取过
        local isReward=tacticalVoApi:acPointIsReward(i)
        -- 已经领取过的对号
        if isReward==true then
            local hasGetSp = CCSprite:createWithSpriteFrameName("daily_active_reward_ok.png")
            hasGetSp:setPosition(ccp(boxSp:getContentSize().width-25,25))
            boxSp:addChild(hasGetSp,1)
        end
        
        if acPoint>=pointNum and isReward==false then
            local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            lightSp:setAnchorPoint(ccp(0.5,0.5))
            lightSp:setPosition(ccp(px+3,py))
            extraRewardBg:addChild(lightSp,2)
            lightSp:setTag(10+i)
            -- 缩放
            local lightScale = boxSp:getContentSize().width/lightSp:getContentSize().width
            if i==nodeNum then
                lightScale = (boxSp:getContentSize().width+20)/lightSp:getContentSize().width
            end
            lightSp:setScale(lightScale)

            local acRotate = CCRotateBy:create(1,90)
            local acForever = CCRepeatForever:create(acRotate)
            lightSp:runAction(acForever)

            local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            lightSp1:setAnchorPoint(ccp(0.5,0.5))
            lightSp1:setPosition(ccp(px+3,py))
            extraRewardBg:addChild(lightSp1,2)
            lightSp1:setScale(boxSp:getContentSize().width/lightSp1:getContentSize().width)

            local acRotate1 = CCRotateBy:create(1,-90)
            local acForever1 = CCRepeatForever:create(acRotate1)
            lightSp1:runAction(acForever1)
            lightSp1:setTag(20+i)

            local time = 0.1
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
            boxSp:runAction(repeatForever)
        end
    end
end

function tacLotteryDialog:update()
    G_showLoginLoading()
    local num = tacticalVoApi:getSettleNum()
    local settleTime = tacticalVoApi:getSettleTime()
    local info = tacticalVoApi:getLotteryInfo()
    --探宝领奖刷新时间
    if info then
        local ts = info:getNextRewardTs() + 10
        if self.updateDataTime == nil or self.updateDataTime > ts then
            self.updateDataTime = ts
        end
    end
    --协助探宝领奖刷新时间
    local helpTb = tacticalVoApi:getHelpLotteryTb()
    if helpTb then
        for k,v in pairs(helpTb) do
            if v then
                local ts = v:getNextRewardTs() + 10--预留10s延迟
                if self.updateDataTime == nil or self.updateDataTime > ts then
                    self.updateDataTime = ts
                end
            end
        end
    end

    --刷新探宝次数显示
    local timesLb = tolua.cast(self.bgLayer:getChildByTag(9),"CCLabelTTF")
    if timesLb then
        local cur = tacticalVoApi:getCanLotteryTimesToday()
        local max = tacticalVoApi:getLotteryTimesEveryDay()
        timesLb:setString(getlocal("tacLottery_timesEveryDay",{cur,max}))
    end

    if self.helpBg then
        local helpTimesLb = tolua.cast(self.helpBg:getChildByTag(5),"CCLabelTTF")
        if helpTimesLb then
            local maxH = tacticalVoApi:getHelpTimesEveryDay()
            local curH = maxH - tacticalVoApi:getCanHelpTimesToday()
            helpTimesLb:setString(getlocal("tacLottery_myHelpTimes",{curH,maxH}))
        end
        local helpNumLb = tolua.cast(self.helpBg:getChildByTag(6),"CCLabelTTF")
        if helpNumLb then
            local curH = tacticalVoApi:getHelpLotteryTbSize()
            local maxH = tacticalVoApi:getHelpTeamNumOneTime()
            helpNumLb:setString(curH.."/"..maxH)
        end
        local helpReBtn = tolua.cast(self.helpBg:getChildByTag(7),"CCSprite")
        if helpReBtn then
            helpReBtn:stopAllActions()
            if tacticalVoApi:getLotteryHelpRewardTbSize() > 0 then
                G_addShake(helpReBtn) --礼包晃动
            end
        end
    end
    
    --刷新探宝按钮
    local lotteryMenu = tolua.cast(self.bgLayer:getChildByTag(10),"CCMenu")
    if lotteryMenu then
        local lotteryItem = tolua.cast(lotteryMenu:getChildByTag(101),"CCMenuItemSprite")
        local lotteryLb = tolua.cast(lotteryItem:getChildByTag(102),"CCLabelTTF")
        
        if lotteryLb then
            local btnStr
            if info then
                btnStr = getlocal("tacLottery_doing")
            else
                if tacticalVoApi:getCanLotteryTimesToday() > 0 then
                    btnStr = getlocal("tacLottery_title")
                else
                    btnStr = getlocal("activity_heartOfIron_over")
                end
            end
            lotteryLb:setString(btnStr)
        end
        if lotteryItem then
            if info then
                lotteryItem:setEnabled(true)
            else
                if tacticalVoApi:getCanLotteryTimesToday() <= 0 then
                    lotteryItem:setEnabled(false)
                else
                    lotteryItem:setEnabled(true)
                end
            end
        end
    end
    local awardPoint = tolua.cast(self.bgLayer:getChildByTag(11),"CCSprite")
    if awardPoint then
        if tacticalVoApi:getLotteryRewardTbSize() > 0 then
            awardPoint:setVisible(true)
        else
            awardPoint:setVisible(false)
        end
    end

    if self.tv then
        self.tv:reloadData()
    end

    self:showAcPoint()

    G_cancleLoginLoading()
end


function tacLotteryDialog:tick()

    if self:checkCanRefresh() == false then
        do return end
    end

    if self.pauseTick == true then
        do return end
    end

    self.pauseTick = true

    if self.refreshTime and base.serverTime > self.refreshTime then
        self.refreshTime = G_getWeeTs(base.serverTime) + 86400
        self:update()
    end

    if self.updateDataTime and base.serverTime > self.updateDataTime then
        base.pauseSync = true
        self.updateDataTime = nil
        local function callback()
            if self:checkCanRefresh() == false then
                do return end
            end
            self:update()
            base.pauseSync = false
        end
        tacticalVoApi:getLotteryData(callback)
    end

    self.pauseTick = nil
end

function tacLotteryDialog:dispose()
    base.pauseSync = false
    if self.refreshListener then
        eventDispatcher:removeEventListener("tactical.lottery.refresh",self.refreshListener)
        self.refreshListener = nil
    end
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/tactical/tacLotteryBg.jpg")

    G_rp("public/daily_task_image_2016")
    G_rp("public/aliencampsite2", 1)
    G_rp("public/championshipWar/champImages", 1)
    self.refreshTime = nil--0点刷新时间
    self.updateDataTime = nil
    self.helpBg = nil
end
