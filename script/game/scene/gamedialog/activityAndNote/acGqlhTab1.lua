acGqlhTab1=commonDialog:new()

function acGqlhTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

    self.gboxSp={}
    self.boxSp={}
    self.boxSign={}
    self.boomPos={}
    self.boomPosMulti={{},{},{},{},{}}
    self.lightSp={}
    self.lightSp1={}
    self.award={}

	return nc
end	

function acGqlhTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.appear = acGqlhVoApi:getAppear()

    self:initView()
    return self.bgLayer
end

function acGqlhTab1:initView()
    local acVo=acGqlhVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local topBgH = 125
    local xxBkg,bkgY
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if self.appear > 1 then
        yPosOffset = G_VisibleSizeHeight - 960
        if base.harmonyversion==1 then
            yPosOffset = yPosOffset - 10
        end
        xxBkg =LuaCCScale9Sprite:create("public/acGqlh_bigBg_v"..self.appear..".jpg",CCRect(0, 0, 591, 674),CCRect(295, 524, 1, 1),function()end)
        if(G_isIphone5()==true or G_isIphoneX() == true)then
            bkgY = G_VisibleSizeHeight-160-topBgH
        else
            bkgY = G_VisibleSizeHeight-160
        end
        xxBkg:setContentSize(CCSizeMake(xxBkg:getContentSize().width,bkgY-30))
    else
        xxBkg =CCSprite:create("public/acGqlh_bigBg.jpg")
        bkgY = G_VisibleSizeHeight-160
        xxBkg:setScaleY((bkgY - 30)/xxBkg:getContentSize().height)
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, bkgY))
    self.bgLayer:addChild(xxBkg,-2)

    local function bgClick( ... )
        -- body
    end
    local backSprite
    if self.appear > 1 then
        backSprite = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(46, 39, 1, 1),bgClick)
    else
        backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),bgClick)
    end
    backSprite:setContentSize(CCSizeMake(590,topBgH))
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-162))
    self.bgLayer:addChild(backSprite)

    -- local acLabel=GetTTFLabel(getlocal("activity_timeLabel"),25)
    -- acLabel:setAnchorPoint(ccp(0.5,1))
    -- acLabel:setPosition(ccp(G_VisibleSizeWidth/2, backSprite:getPositionY()-10))
    -- self.bgLayer:addChild(acLabel)
    -- acLabel:setColor(G_ColorGreen)

    local function touchDialog()
        if(next(self.award)~=nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            self.bgLayer:stopAllActions()
            local function btnEnableDelay()
                self.multiCostBtn:setEnabled(true)
                self.oneCostBtn:setEnabled(true)
            end
            local delay=CCDelayTime:create(1.5)
            local callFunc2=CCCallFuncN:create(btnEnableDelay)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc2)
            local seq=CCSequence:create(acArr)
            self.bgLayer:runAction(seq)
            
            G_showRewardTip(self.award,true)
            self:updateUI()
            self.award={}

            for i=1,5 do
                for j=1,4 do
                    local particle=tolua.cast(self.bgLayer:getChildByTag(i+j+200),"CCParticleSystemQuad")
                    if(particle)then
                        particle:removeFromParentAndCleanup(true)
                    end
                end
            end
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 点击事件透下去
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,10)

    local acVo=acGqlhVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,22)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-182))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(G_ColorYellow2)
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-90-50,50),getlocal("ac_Gqlh_desc"),20,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(90/2,G_VisibleSizeHeight-268))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    if self.appear > 1 then
        desLabel:setColor(G_ColorBlue)
    else
        desLabel:setColor(ccc3(254,246,206))
    end

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward(acGqlhVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tabStr={" ",getlocal("sh_ac_Gqlh_notice7")," ",getlocal("sh_ac_Gqlh_notice6")," ",getlocal("sh_ac_Gqlh_notice5")," ",getlocal("sh_ac_Gqlh_notice44"),getlocal("sh_ac_Gqlh_notice43"),getlocal("sh_ac_Gqlh_notice42"),getlocal("sh_ac_Gqlh_notice41"),getlocal("sh_ac_Gqlh_notice4")," ",getlocal("sh_ac_Gqlh_notice3",{5,reward.name})," ",getlocal("sh_ac_Gqlh_notice2",{reward.name})," ",getlocal("sh_ac_Gqlh_notice1",{reward.name})," "}
        else
            tabStr={" ",getlocal("ac_Gqlh_notice6")," ",getlocal("ac_Gqlh_notice5")," ",getlocal("ac_Gqlh_notice44"),getlocal("ac_Gqlh_notice43"),getlocal("ac_Gqlh_notice42"),getlocal("ac_Gqlh_notice41"),getlocal("ac_Gqlh_notice4")," ",getlocal("ac_Gqlh_notice3")," ",getlocal("ac_Gqlh_notice2")," ",getlocal("ac_Gqlh_notice1")," "}
        end
        local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc
    if self.appear > 1 then
        menuItemDesc=GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",touch,nil,nil,0)
    else
        menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    end
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-60,G_VisibleSizeHeight-195))
    self.bgLayer:addChild(menuDesc)

    local function nilFunc()
    end
    local textBg
    if self.appear > 1 then
        textBg = LuaCCScale9Sprite:createWithSpriteFrameName("acGqlh_textBg_v"..self.appear..".png",CCRect(23, 15, 2, 1),nilFunc)
    else
        textBg = LuaCCScale9Sprite:createWithSpriteFrameName("acGqlh_textBg.png",CCRect(15, 5, 14, 26),nilFunc)
    end
    textBg:setContentSize(CCSizeMake(260+30+40+40,35))
    textBg:setAnchorPoint(ccp(0.5,0.5))
    textBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-315))
    self.bgLayer:addChild(textBg)

    local timesDescLabel=GetTTFLabel(getlocal("ac_Gqlh_times_desc"),20)
    timesDescLabel:setAnchorPoint(ccp(0.5,0.5))
    timesDescLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-315))
    self.bgLayer:addChild(timesDescLabel)

    local timesLabel=GetTTFLabel(getlocal("ac_Gqlh_times",{acVo.goldballs}),20)
    timesLabel:setAnchorPoint(ccp(0.5--[[1]],0.5))
    timesLabel:setPosition(ccp(G_VisibleSizeWidth/2--[[-45]], G_VisibleSizeHeight-315-30))
    self.bgLayer:addChild(timesLabel)
    self.timesLabel=timesLabel

    if self.appear > 1 then
        timesDescLabel:setColor(G_ColorYellow2)
    else
        timesLabel:setColor(ccc3(135,151,176))
    end

    AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth/2-10, G_VisibleSizeHeight-378-30),101,102,nil,"acGqlh_bar2.png","acGqlh_bar1.png",103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101),"CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102),"CCLabelTTF")
    -- timerLabel:setFontSize(12)
    -- timerLabel:setColor(G_ColorWhite)
    timerSprite:setPercentage(acGqlhVoApi:getProgressValue())
    -- timerSprite:setScaleX(570/timerSprite:getContentSize().width)

    local function boxClickHandler(object,name,tag)  
        local function getBoxReward()
            local function gqlhRewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"getBoxReward")
                if ret==true then
                    -- local reward = FormatItem(sData.data.reward, true)
                    local award={}
                    for k,v in pairs(sData.data.allreward) do
                        local obj=FormatItem(v)[1]
                        table.insert(award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    G_showRewardTip(award,true)
                    -- for k,v in pairs(reward) do
                    --     G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                    -- end
                    -- G_showRewardTip(reward,true)
                    acVo:updateSpecialData(sData.data.gqlh)
                    self:updateUI()
                end
            end
            socketHelper:gqlh_reward(tag-1000,gqlhRewardCallback) 
        end
        
        local idx=tag-1000
        if(acVo.goldballs>=acVo.reward[idx].goldNum and acVo.grlist[idx]==0)then
            G_showReward(acVo.reward[tag-1000].gift,self.layerNum+1,CCSizeMake(600,550),_,getlocal("ac_Gqlh_reward_title"),getlocal("ac_Gqlh_reward_desc",{acVo.reward[idx].goldNum}),getlocal("ac_Gqlh_reward_title"),getBoxReward)
        else
            G_showReward(acVo.reward[tag-1000].gift,self.layerNum+1,CCSizeMake(600,550),_,getlocal("ac_Gqlh_award"),getlocal("ac_Gqlh_reward_desc",{acVo.reward[idx].goldNum}))
        end
    end
    local scale={1,0.9,0.88,0.85,1}
    for i=1,5 do
        local gboxSp =GraySprite:createWithSpriteFrameName("daily_active_box_"..i..".png")      
        gboxSp:setPosition(ccp(120+(i-1)*112-10,G_VisibleSizeHeight-370-30))
        self.bgLayer:addChild(gboxSp,2)
        self.gboxSp[i]=gboxSp
        gboxSp:setScale(scale[i])

        local boxSp =LuaCCSprite:createWithSpriteFrameName("daily_active_box_"..i..".png",boxClickHandler)        
        boxSp:setTag(1000+i)
        boxSp:setTouchPriority(-(self.layerNum-1)*20-5)
        boxSp:setPosition(ccp(120+(i-1)*112-10,G_VisibleSizeHeight-370-30))
        self.bgLayer:addChild(boxSp,2)
        self.boxSp[i]=boxSp
        boxSp:setScale(scale[i])

        local boxSign=CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
        boxSign:setAnchorPoint(ccp(1,0))
        boxSign:setPosition(ccp(160+(i-1)*112-10,G_VisibleSizeHeight-401-30))
        self.bgLayer:addChild(boxSign,2)
        boxSign:setVisible(false)
        self.boxSign[i]=boxSign

        local numBg
        if self.appear > 1 then
            numBg=CCSprite:createWithSpriteFrameName("acGqlh_numBg_v"..self.appear..".png")
        else
            numBg=CCSprite:createWithSpriteFrameName("acGqlh_numBg.png")
        end
        numBg:setAnchorPoint(ccp(0.5,1))
        numBg:setPosition(ccp(120+(i-1)*112-10,G_VisibleSizeHeight-399-30))
        self.bgLayer:addChild(numBg,2)

        local numLb=GetTTFLabel(acVo.reward[i].goldNum,18)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(ccp(120+(i-1)*112-10,G_VisibleSizeHeight-405-30))
        self.bgLayer:addChild(numLb,3)
        if self.appear == 1 then
            numLb:setColor(ccc3(243,209,92))
        end

        --可领取特效
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp:setAnchorPoint(ccp(0.5,0.5))
        lightSp:setPosition(ccp(120+(i-1)*112-10,G_VisibleSizeHeight-370-30))
        self.bgLayer:addChild(lightSp,1)
        -- 缩放
        local lightScale = boxSp:getContentSize().width/lightSp:getContentSize().width
        if i==5 then
            lightScale = (boxSp:getContentSize().width+20)/lightSp:getContentSize().width
        end
        lightSp:setScale(lightScale)
        local acRotate = CCRotateBy:create(1,90)
        local acForever = CCRepeatForever:create(acRotate)
        lightSp:runAction(acForever)
        lightSp:setVisible(false)
        self.lightSp[i]=lightSp

        local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp1:setAnchorPoint(ccp(0.5,0.5))
        lightSp1:setPosition(ccp(120+(i-1)*112-10,G_VisibleSizeHeight-370-30))
        self.bgLayer:addChild(lightSp1,1)
        lightSp1:setScale(boxSp:getContentSize().width/lightSp1:getContentSize().width)
        local acRotate1 = CCRotateBy:create(1,-90)
        local acForever1 = CCRepeatForever:create(acRotate1)
        lightSp1:runAction(acForever1)
        lightSp1:setVisible(false)
        self.lightSp1[i]=lightSp1
    end

    local pointBg=LuaCCScale9Sprite:createWithSpriteFrameName("acGqlh_pointBg.png",CCRect(2, 3, 26, 26),bgClick)
    pointBg:setContentSize(CCSizeMake(140,33))
    -- local pointBg=CCSprite:createWithSpriteFrameName("acGqlh_pointBg.png")
    pointBg:setAnchorPoint(ccp(0.5,0.5))
    pointBg:setPosition(ccp(G_VisibleSizeWidth-105, G_VisibleSizeHeight-457-30))
    self.bgLayer:addChild(pointBg)
    -- pointBg:setScaleX(150/pointBg:getContentSize().width)
    -- pointBg:setScaleY(33/pointBg:getContentSize().height)

    local pointLabel=GetTTFLabel(getlocal("ac_Gqlh_need",{acVo.s}),20)
    pointLabel:setAnchorPoint(ccp(0.5,0.5))
    pointLabel:setPosition(ccp(G_VisibleSizeWidth-105, G_VisibleSizeHeight-457-30))
    self.bgLayer:addChild(pointLabel)
    self.pointLabel=pointLabel

    -- local moon=CCSprite:createWithSpriteFrameName("acGqlh_moon.png")
    -- moon:setAnchorPoint(ccp(0.5,0.5))
    -- moon:setPosition(ccp(175,G_VisibleSizeHeight-525-20))
    -- self.bgLayer:addChild(moon,2)
    if self.appear > 1 then
        pointBg:setOpacity(0)
        pointLabel:setColor(G_orangeBtnColor)
        for i=1,2 do
            local fireworks=CCSprite:createWithSpriteFrameName("acGqlh_fireworks_v"..self.appear..".png")
            fireworks:setAnchorPoint(ccp(0.5,1))
            fireworks:setPosition(ccp(233+(i-1)*(180+10), G_VisibleSizeHeight-760+3-yPosOffset))
            self.bgLayer:addChild(fireworks)
            if i > 1 then
                fireworks:setFlipX(true)
            end
        end
    else
        pointLabel:setColor(ccc3(103,237,113))
        for i=1,4 do
            local fireworks=CCSprite:createWithSpriteFrameName("acGqlh_fireworks.png")
            fireworks:setAnchorPoint(ccp(0.5,1))
            fireworks:setPosition(ccp(188+(i-1)*90, G_VisibleSizeHeight-760+5-yPosOffset))
            self.bgLayer:addChild(fireworks)
        end
    end

    local oneGemsBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
    oneGemsBg:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(oneGemsBg)
    oneGemsBg:setPosition(ccp(238,G_VisibleSizeHeight-832-yPosOffset))
    oneGemsBg:setScaleX(112/oneGemsBg:getContentSize().width)
    oneGemsBg:setScaleY(30/oneGemsBg:getContentSize().height)

    local tenGemsBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
    tenGemsBg:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(tenGemsBg)
    tenGemsBg:setPosition(ccp(420,G_VisibleSizeHeight-832-yPosOffset))
    tenGemsBg:setScaleX(112/tenGemsBg:getContentSize().width)
    tenGemsBg:setScaleY(30/tenGemsBg:getContentSize().height)

    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(200,G_VisibleSizeHeight-832-yPosOffset))
    
    local oneCostLb=GetTTFLabel(tostring(acVo.cost1),22)
    oneCostLb:setAnchorPoint(ccp(0,0.5))
    oneCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(230,G_VisibleSizeHeight-832-yPosOffset))
    self.oneCostLb=oneCostLb

    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(380,G_VisibleSizeHeight-832-yPosOffset))
    
    local tenCostLb=GetTTFLabel(tostring(acVo.cost2),22)
    tenCostLb:setAnchorPoint(ccp(0,0.5))
    tenCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(415,G_VisibleSizeHeight-832-yPosOffset))
    self.tenCostLb=tenCostLb

    local function oneCost()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function gqlhFireworks()
            local free = 0
            if(acGqlhVoApi:isFree()==true)then
                free = 1
            end
            local function gqlhFireworksCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"gqlhFireworksCallback")
                if ret==true then
                    acVo:updateSpecialData(sData.data.gqlh)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.gqlh.hReward then
                        local rd=FormatItem(sData.data.gqlh.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.gqlh.allreward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    local function playCallback()
                        local function btnEnableDelay()
                            self.multiCostBtn:setEnabled(true)
                            self.oneCostBtn:setEnabled(true)
                        end
                        local delay=CCDelayTime:create(1.5)
                        local callFunc2=CCCallFuncN:create(btnEnableDelay)
                        local acArr=CCArray:create()
                        acArr:addObject(delay)
                        acArr:addObject(callFunc2)
                        local seq=CCSequence:create(acArr)
                        self.bgLayer:runAction(seq)
                        
                        G_showRewardTip(self.award,true)
                        self:updateUI()
                        self.award={}
                    end

                    if(free==0)then
                        playerVoApi:setGems(playerVoApi:getGems()-acVo.cost1)
                    end
                    self:playFireworks(sData.data.gqlh.allfirework,playCallback)
                end
            end
            socketHelper:gqlh_fireworks(1,free,gqlhFireworksCallback)
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local function touchBuy()
            gqlhFireworks()
        end

        if playerVo.gems<tonumber(acVo.cost1) and acGqlhVoApi:isFree()==false then
            local num=tonumber(acVo.cost1)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost1),playerVo.gems,num}),nil,self.layerNum+1)
        -- elseif tonumber(acVo.cost1) > 0 then
        --     local smallD=smallDialog:new()
        --     smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_slotMachine_getTip",{tonumber(acVo.cost1)}),nil,self.layerNum+1)
        else--[[if tonumber(acVo.cost1) == 0 then]]
            touchBuy()
        end
    end
    local oneCostBtn
    if self.appear > 1 then
        oneCostBtn=GetButtonItem("common_ly_btn.png","common_ly_btnDown.png","common_ly_btnDown.png",oneCost,6,getlocal("ac_Gqlh_one"),22,7)
        oneCostBtn:setScale(0.8)
    else
        oneCostBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",oneCost,6,getlocal("ac_Gqlh_one"),22,7)
    end
    oneCostBtn:setAnchorPoint(ccp(0.5,0.5))
    self.oneCostBtn=oneCostBtn
    local oneCostMenu=CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneCostMenu:setPosition(ccp(238,G_VisibleSizeHeight-882-yPosOffset))
    self.bgLayer:addChild(oneCostMenu)

    local function multiCost()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function gqlhFireworks()
            local function gqlhFireworksCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"gqlhFireworksCallback")
                if ret==true then
                    acVo:updateSpecialData(sData.data.gqlh)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.gqlh.hReward then
                        local rd=FormatItem(sData.data.gqlh.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.gqlh.allreward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    local function playCallback()
                        local function btnEnableDelay()
                            self.multiCostBtn:setEnabled(true)
                            self.oneCostBtn:setEnabled(true)
                        end
                        local delay=CCDelayTime:create(1.5)
                        local callFunc2=CCCallFuncN:create(btnEnableDelay)
                        local acArr=CCArray:create()
                        acArr:addObject(delay)
                        acArr:addObject(callFunc2)
                        local seq=CCSequence:create(acArr)
                        self.bgLayer:runAction(seq)

                        G_showRewardTip(self.award,true)
                        self:updateUI()
                        self.award={}
                    end

                    playerVoApi:setGems(playerVoApi:getGems()-acVo.cost2)
                    self:playFireworks(sData.data.gqlh.allfirework,playCallback)
                end
            end
            local free = 0
            if(acGqlhVoApi:isFree()==true)then
                free = 1
            end
            socketHelper:gqlh_fireworks(5,free,gqlhFireworksCallback)
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local function touchBuy()
            gqlhFireworks()
        end

        local acVo=acGqlhVoApi:getAcVo()
        if acGqlhVoApi:isFree()==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_Gqlh_has_free"),30)
            do return end
        end

        if playerVo.gems<tonumber(acVo.cost2) then
            local num=tonumber(acVo.cost2)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost2),playerVo.gems,num}),nil,self.layerNum+1)
        -- elseif tonumber(acVo.cost2) > 0 then
        --     local smallD=smallDialog:new()
        --     smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),touchBuy,getlocal("dialog_title_prompt"),getlocal("activity_slotMachine_getTip",{tonumber(acVo.cost2)}),nil,self.layerNum+1)
        else--[[if tonumber(acVo.cost2) == 0 then]]
            touchBuy()
        end
    end
    local multiCostBtn
    if self.appear > 1 then
        multiCostBtn=GetButtonItem("common_ly_btn.png","common_ly_btnDown.png","common_ly_btnDown.png",multiCost,8,getlocal("ac_Gqlh_multi"),22,9)
        multiCostBtn:setScale(0.8)
    else
        multiCostBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",multiCost,8,getlocal("ac_Gqlh_multi"),22,9)
    end
    multiCostBtn:setAnchorPoint(ccp(0.5,0.5))
    self.multiCostBtn=multiCostBtn
    local multiCostMenu=CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    multiCostMenu:setPosition(ccp(420,G_VisibleSizeHeight-882-yPosOffset))
    self.bgLayer:addChild(multiCostMenu)

    local function clickBoxHandler()
        G_showReward(acVo.showList,self.layerNum+1,CCSizeMake(600,850),_,getlocal("ac_Gqlh_box_title"))
    end
    local boxSp
    if self.appear > 1 then
        boxSp=LuaCCSprite:createWithSpriteFrameName("tacLottery_reward.png",clickBoxHandler)
    else
        boxSp=LuaCCSprite:createWithSpriteFrameName("giftBox.png",clickBoxHandler)
        boxSp:setScale(0.6)
    end
    boxSp:setTouchPriority(-(self.layerNum-1)*20-2)
    boxSp:setPosition(95-10,G_VisibleSizeHeight-835-yPosOffset-10)
    self.bgLayer:addChild(boxSp)
    
    local awardLb=GetTTFLabel(getlocal("ac_Gqlh_award"),22)
    awardLb:setAnchorPoint(ccp(0.5,1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb)
    awardLb:setPosition(ccp(95-10,G_VisibleSizeHeight-870-yPosOffset-10))

    local function clickLogHandler()
        local function getReportLogCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then 
                if sData.data.report ==nil or #sData.data.report ==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end

                local record={}
                if sData.data.report then
                    for k,v in pairs(sData.data.report) do
                      if v[3] and v[3]==1 then
                        if(base.harmonyversion==1)then
                            desc=getlocal("sh_ac_Gqlh_one").."("..getlocal("ac_Gqlh_need",{v[5]})..")"
                        else
                            desc=getlocal("ac_Gqlh_one").."("..getlocal("ac_Gqlh_need",{v[5]})..")"
                        end
                      else
                        if(base.harmonyversion==1)then
                            desc=getlocal("sh_ac_Gqlh_multi").."("..getlocal("ac_Gqlh_need",{v[5]})..")"
                        else
                            desc=getlocal("ac_Gqlh_multi").."("..getlocal("ac_Gqlh_need",{v[5]})..")"
                        end
                      end
                      reward={}
                      if v[4] then
                        table.insert(reward,FormatItem(v[4][1])[1])
                    end
                      for m,n in pairs(v[2]) do
                          if n.se then
                            n.se2=n.se
                            n.se=nil
                          end
                          table.insert(reward,FormatItem(n)[1])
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
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:gqlh_getReportLog(getReportLogCallback)
    end
    local logSp
    if self.appear > 1 then
        logSp=LuaCCSprite:createWithSpriteFrameName("ac_common_log2.png",clickLogHandler)
    else
        logSp=LuaCCSprite:createWithSpriteFrameName("ac_common_log.png",clickLogHandler)
    end
    logSp:setTouchPriority(-(self.layerNum-1)*20-2)
    logSp:setPosition(560+10,G_VisibleSizeHeight-835-yPosOffset-10)
    self.bgLayer:addChild(logSp)
    
    local logLb=GetTTFLabel(getlocal("ac_Gqlh_log"),22)
    logLb:setAnchorPoint(ccp(0.5,1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb)
    logLb:setPosition(ccp(560+10,G_VisibleSizeHeight-870-yPosOffset-10))

    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acGqlhVoApi.name)
        local reward = FormatItem(rewardData)[1]

        local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(shenHeBg)
        shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)

        local shenHeLb=GetTTFLabel(getlocal("sh_ac_Gqlh_shenHeDesc",{reward.name}),18)
        shenHeLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        shenHeLb:setColor(ccc3(243,209,92))

        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7),"CCLabelTTF")
        btnLbOne:setString(getlocal("sh_ac_Gqlh_one"))

        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9),"CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_ac_Gqlh_multi"))
    end

    self:updateUI()
end

function acGqlhTab1:updateUI()
    local acVo=acGqlhVoApi:getAcVo()

    self.timesLabel:setString(getlocal("ac_Gqlh_times",{acVo.goldballs}))
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101),"CCProgressTimer")
    timerSprite:setPercentage(acGqlhVoApi:getProgressValue())
    self.pointLabel:setString(getlocal("ac_Gqlh_need",{acVo.s}))
    if(acGqlhVoApi:isFree()==true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end

    for i=1,5 do
        local gboxSp = self.gboxSp[i]
        local boxSp = self.boxSp[i]
        local boxSign = self.boxSign[i]
        local lightSp = self.lightSp[i]
        local lightSp1 = self.lightSp1[i]

        if(acVo.goldballs>=acVo.reward[i].goldNum)then
            gboxSp:setVisible(false)
            boxSp:setVisible(true)
        else
            gboxSp:setVisible(true)
            boxSp:setVisible(false)
        end

        if(acVo.grlist[i]==1)then
            boxSign:setVisible(true)
        end

        if(acVo.grlist[i]==0 and acVo.goldballs>=acVo.reward[i].goldNum)then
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

            lightSp:setVisible(true)
            lightSp1:setVisible(true)
        else
            boxSp:stopAllActions()
            lightSp:setVisible(false)
            lightSp1:setVisible(false)
            boxSp:setRotation(0)
        end
    end
end

function acGqlhTab1:playFireworks(data,callback)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    if self.appear > 1 then
        yPosOffset = G_VisibleSizeHeight - 960
        if base.harmonyversion==1 then
            yPosOffset = yPosOffset - 10
        end
        yPosOffset = yPosOffset + 5
    end

    self.multiCostBtn:setEnabled(false)
    self.oneCostBtn:setEnabled(false)

    local uptime=0.5
    local fireX
    if(#data==1)then
        for i=1,4 do
            local function play()
                self:playFirework(i,data[1][i])
            end
            if self.appear > 1 then
                fireX = 233+(math.ceil(i/2)-1)*(180+10)
                if i % 2 == 0 then
                    fireX = fireX + 37
                else
                    fireX = fireX - 32
                end
            else
                fireX = 188+(i-1)*90
            end
            local fireball = CCParticleSystemQuad:create("public/fashe.plist")
            fireball:setPositionType(kCCPositionTypeFree)
            self.bgLayer:addChild(fireball,-1)
            fireball:setPosition(ccp(fireX,G_VisibleSizeHeight-788-yPosOffset))
            fireball:setTag(i+200)
            
            local function fplay()
                fireball:removeFromParentAndCleanup(true)
            end

            self.boomPos[i]=G_VisibleSizeHeight-510-math.random(630-510+yPosOffset)-30

            local fdelay=CCDelayTime:create(uptime*(i-1))
            local move=CCMoveTo:create(uptime,ccp(fireX,self.boomPos[i]))
            local fcallFunc=CCCallFuncN:create(fplay)
            local facArr=CCArray:create()
            facArr:addObject(fdelay)
            facArr:addObject(move)
            facArr:addObject(fcallFunc)
            local fseq=CCSequence:create(facArr)
            fireball:runAction(fseq)

            local delay=CCDelayTime:create(uptime*i)
            local callFunc=CCCallFuncN:create(play)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            self.bgLayer:runAction(seq)
        end

        local delay=CCDelayTime:create(uptime*4)
        local callFunc2=CCCallFuncN:create(callback)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    else
        for i=1,5 do
            local function play()
                for j=1,4 do
                    self:playFirework(j,data[i][j],i,j)
                end

                local levelUpParticle = CCParticleSystemQuad:create("public/manping.plist")
                levelUpParticle:setPositionType(kCCPositionTypeGrouped)
                levelUpParticle:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-590))
                levelUpParticle:setAutoRemoveOnFinish(true) -- 自动移除
                self.bgLayer:addChild(levelUpParticle,10)
            end

            for j=1,4 do
                if self.appear > 1 then
                    fireX = 233+(math.ceil(j/2)-1)*(180+10)
                    if j % 2 == 0 then
                        fireX = fireX + 37
                    else
                        fireX = fireX - 32
                    end
                else
                    fireX = 188+(j-1)*90
                end
                local fireball = CCParticleSystemQuad:create("public/fashe.plist")
                fireball:setPositionType(kCCPositionTypeFree)
                self.bgLayer:addChild(fireball,-1)
                fireball:setPosition(ccp(fireX,G_VisibleSizeHeight-788-yPosOffset))
                fireball:setTag(i+j+200)

                local function fplay()
                    fireball:removeFromParentAndCleanup(true)
                end

                self.boomPosMulti[i][j]=G_VisibleSizeHeight-510-math.random(630-510+yPosOffset)-30

                local fdelay=CCDelayTime:create(uptime*(i-1))
                local move=CCMoveTo:create(uptime,ccp(fireX,self.boomPosMulti[i][j]))
                local fcallFunc=CCCallFuncN:create(fplay)
                local facArr=CCArray:create()
                facArr:addObject(fdelay)
                facArr:addObject(move)
                facArr:addObject(fcallFunc)
                local fseq=CCSequence:create(facArr)
                fireball:runAction(fseq)
            end

            local delay=CCDelayTime:create(uptime*i)
            local callFunc=CCCallFuncN:create(play)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            self.bgLayer:runAction(seq)
        end

        local delay=CCDelayTime:create(uptime*5)
        local callFunc2=CCCallFuncN:create(callback)
        local acArr=CCArray:create()
        acArr:addObject(delay)
        acArr:addObject(callFunc2)
        local seq=CCSequence:create(acArr)
        self.bgLayer:runAction(seq)
    end
end

function acGqlhTab1:playFirework(idx,color,i,j)
    local particles={"lanse","lvse","zise","hongse","huangse"}
    local levelUpParticle = CCParticleSystemQuad:create("public/".. particles[color] ..".plist")
    levelUpParticle:setPositionType(kCCPositionTypeGrouped)
    if(i and j)then
        levelUpParticle:setPosition(ccp(188+(idx-1)*90,self.boomPosMulti[i][j]))
    else
        levelUpParticle:setPosition(ccp(188+(idx-1)*90,self.boomPos[idx]))
    end
    levelUpParticle:setAutoRemoveOnFinish(true) -- 自动移除
    self.bgLayer:addChild(levelUpParticle,10)
end

function acGqlhTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.appear = nil
    self.gboxSp={}
    self.boxSp={}
    self.boxSign={}
    self.boomPos={}
    self.boomPosMulti={{},{},{},{},{}}
    self.lightSp={}
    self.lightSp1={}
    self.award={}
end