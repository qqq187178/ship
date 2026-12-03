acDresshatTab1_v2=commonDialog:new()

function acDresshatTab1_v2:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

    self.gboxSp={}
    self.boxSp={}
    self.boxSign={}
    self.lightSp={}
    self.lightSp1={}
    self.colorLbs={}
    self.award={}
    self.bighat = {}
    self.boomPosMulti={{},{},{},{},{}}

	return nc
end	

function acDresshatTab1_v2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initView()
    return self.bgLayer
end

function acDresshatTab1_v2:initView()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local function touchDialog()
        if(next(self.award)~=nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            self.goBtn:setEnabled(true)
            G_showRewardTip(self.award,true)
            self:updateUI()
            self.award={}
            self.bgLayer:stopAllActions()

            for i=1,3 do
                local sp=tolua.cast(self.bgLayer:getChildByTag(9999+i),"CCSprite")
                if(sp)then
                    sp:removeFromParentAndCleanup(true)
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

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local titleBg = CCSprite:create("public/player/playerPhoto_titleBg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-175))
    self.bgLayer:addChild(titleBg)
    titleBg:setScaleX(600/titleBg:getContentSize().width)
    titleBg:setScaleY((260+yPosOffset/4)/titleBg:getContentSize().height)

    local acVo=acDresshatVoApi:getAcVo()
    if acVo~=nil then
        acVo.rate = (acVo.alldresshat_a1+acVo.alldresshat_a2+acVo.alldresshat_a3)/acVo.supportNeed[4]
        if acVo.rate > 1 then
            acVo.rate = 1
        end
    end
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,G_t5)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-195-yPosOffset/16))
    self.bgLayer:addChild(messageLabel)
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(510,75),getlocal("activity_cjdcj_desc"),G_t4,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60,G_VisibleSizeHeight-285-yPosOffset/16))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={" ",getlocal("activity_cjdcj_notice6")," ",getlocal("activity_cjdcj_notice5",{acVo.getScore[1],acVo.getScore[2],acVo.getScore[3]})," ",getlocal("activity_cjdcj_notice4")," ",getlocal("activity_cjdcj_notice3",{acVo.levelLimit})," ",getlocal("activity_cjdcj_notice2")," ",getlocal("activity_cjdcj_notice1")," "}
        local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-50,G_VisibleSizeHeight-205))
    self.bgLayer:addChild(menuDesc)

    -------------------------------------------------------------------
    AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth/2-10, G_VisibleSizeHeight-365-yPosOffset/4),1101,102,nil,"acDresshat_bar2.png","acDresshat_bar1.png",103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(1101),"CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102),"CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103),"CCProgressTimer")
    timerSprite:setPercentage(acVo.rate*100)
    -- timerSprite:setScaleX(timerSpriteBg:getContentSize().width/timerSprite:getContentSize().width)

    local pointLabel=GetTTFLabel(getlocal("activity_cjdcj_progress",{acVo.rate*100}),G_t5)
    pointLabel:setAnchorPoint(ccp(0.5,0.5))
    pointLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-415-yPosOffset/4))
    self.bgLayer:addChild(pointLabel)
    self.pointLabel=pointLabel

    local function boxClickHandler(object,name,tag)  
        local function getBoxReward()
            local function dresshatRewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"getBoxReward")
                if ret==true then
                    acVo:updateSpecialData(sData.data.dresshat)

                    local award = {}
                    for k,v in pairs(sData.data.dresshat.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    G_showRewardTip(award,true)
                    self:updateUI()
                    self:playFireworks(tag-1000)
                end
            end
            socketHelper:dresshat_gift(tag-1000,dresshatRewardCallback) 
        end
        
        local acVo=acDresshatVoApi:getAcVo()
        if acVo~=nil then
            acVo.rate = (acVo.alldresshat_a1+acVo.alldresshat_a2+acVo.alldresshat_a3)/acVo.supportNeed[4]
            if acVo.rate > 1 then
                acVo.rate = 1
            end
        end
        local allColor = acVo.alldresshat_a1+acVo.alldresshat_a2+acVo.alldresshat_a3
        local idx=tag-1000
        if(allColor>=acVo.supportNeed[idx] and acVo.giftlog[idx]==0)then
            G_showReward(acVo.gift[tag-1000].gift,self.layerNum+1,CCSizeMake(600,550),_,getlocal("activity_cjdcj_all_reward_title"),getlocal("activity_cjdcj_all_reward_sub_title",{25*idx}),getlocal("ac_Gqlh_reward_title"),getBoxReward)
        else
            G_showReward(acVo.gift[tag-1000].gift,self.layerNum+1,CCSizeMake(600,550),_,getlocal("activity_cjdcj_all_reward_title"),getlocal("activity_cjdcj_all_reward_sub_title",{25*idx}))
        end
    end
    local textures={"acDresshat_box1","acDresshat_box1","acDresshat_box1","acDresshat_box2",}
    for i=1,4 do
        local gboxSp =GraySprite:createWithSpriteFrameName(textures[i]..".png")      
        gboxSp:setPosition(ccp(170+(i-1)*130-10,G_VisibleSizeHeight-360-yPosOffset/4))
        self.bgLayer:addChild(gboxSp,2)
        self.gboxSp[i]=gboxSp

        local boxSp =LuaCCSprite:createWithSpriteFrameName(textures[i]..".png",boxClickHandler)        
        boxSp:setTag(1000+i)
        boxSp:setTouchPriority(-(self.layerNum-1)*20-5)
        boxSp:setPosition(ccp(170+(i-1)*130-10,G_VisibleSizeHeight-360-yPosOffset/4))
        self.bgLayer:addChild(boxSp,2)
        self.boxSp[i]=boxSp

        local boxSign=CCSprite:createWithSpriteFrameName("acDresshat_sign.png")
        boxSign:setAnchorPoint(ccp(1,0))
        boxSign:setPosition(ccp(160+50+(i-1)*130-10,G_VisibleSizeHeight-360-30-yPosOffset/4))
        self.bgLayer:addChild(boxSign,2)
        self.boxSign[i]=boxSign

        local numLb=GetTTFLabel(25*i.."%",20)
        numLb:setAnchorPoint(ccp(0.5,1))
        numLb:setPosition(ccp(170+(i-1)*130-10,G_VisibleSizeHeight-300-yPosOffset/4))
        self.bgLayer:addChild(numLb,3)
        numLb:setColor(ccc3(243,209,92))

        --可领取特效
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp:setAnchorPoint(ccp(0.5,0.5))
        lightSp:setPosition(ccp(170+(i-1)*130-10,G_VisibleSizeHeight-360-yPosOffset/4))
        self.bgLayer:addChild(lightSp,1)
        -- 缩放
        local lightScale = (boxSp:getContentSize().width+30)/lightSp:getContentSize().width
        if i==5 then
            lightScale = (boxSp:getContentSize().width+20+30)/lightSp:getContentSize().width
        end
        lightSp:setScale(lightScale)
        local acRotate = CCRotateBy:create(1,90)
        local acForever = CCRepeatForever:create(acRotate)
        lightSp:runAction(acForever)
        self.lightSp[i]=lightSp

        local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        lightSp1:setAnchorPoint(ccp(0.5,0.5))
        lightSp1:setPosition(ccp(170+(i-1)*130-10,G_VisibleSizeHeight-360-yPosOffset/4))
        self.bgLayer:addChild(lightSp1,1)
        lightSp1:setScale(boxSp:getContentSize().width/lightSp1:getContentSize().width)
        local acRotate1 = CCRotateBy:create(1,-90)
        local acForever1 = CCRepeatForever:create(acRotate1)
        lightSp1:runAction(acForever1)
        self.lightSp1[i]=lightSp1
    end

    local midTitle=GetTTFLabel(getlocal("activity_cjdcj_all_server_color"),20)
    midTitle:setAnchorPoint(ccp(0.5,0.5))
    midTitle:setPosition(ccp(100, G_VisibleSizeHeight-480-yPosOffset/2))
    self.bgLayer:addChild(midTitle,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local xxBkg =CCSprite:create("public/acDresshat_bg_v2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    xxBkg:setAnchorPoint(ccp(0.5,1))
    -- xxBkg:setScaleX(640/xxBkg:getContentSize().width)
    -- xxBkg:setScaleY((G_VisibleSizeHeight-85)/xxBkg:getContentSize().height)
    xxBkg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-450-yPosOffset/2))
    self.bgLayer:addChild(xxBkg)

    local alldresshat = {acVo.alldresshat_a1,acVo.alldresshat_a2,acVo.alldresshat_a3,}
    for i=1,3 do
        AddProgramTimer(self.bgLayer,ccp(100, G_VisibleSizeHeight-520-yPosOffset/2-(i-1)*36),(i+1)*100+1,(i+1)*100+2, alldresshat[i].."/"..acVo.singleNeed[i],"acDresshat_progressbg.png","acDresshat_progress".. i ..".png",(i+1)*100+3)
        local timerSprite = tolua.cast(self.bgLayer:getChildByTag((i+1)*100+1),"CCProgressTimer")
        local timerLabel = tolua.cast(timerSprite:getChildByTag((i+1)*100+2),"CCLabelTTF")
        timerSprite:setPercentage(alldresshat[i]/acVo.singleNeed[i]*100)
    end

    local dresshat = {acVo.dresshat_a1,acVo.dresshat_a2,acVo.dresshat_a3,}
    for i=1,3 do
        local function contributeCallback()
            G_showReward(acVo.pool[i],self.layerNum+1,CCSizeMake(600,550),_,getlocal("activity_cjdcj_color_reward_title"),getlocal("activity_cjdcj_color_reward_sub_title"..i))
        end
        local colorSp=LuaCCSprite:createWithSpriteFrameName("acDresshat_color".. i ..".png",contributeCallback)
        colorSp:setTouchPriority(-(self.layerNum-1)*20-5)
        colorSp:setPosition(80+(i-1)*140,80)
        self.bgLayer:addChild(colorSp)
        
        local colorLb=GetTTFLabel(dresshat[i],G_t5)
        colorLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(colorLb)
        colorLb:setPosition(ccp(80+(i-1)*140,38))
        self.colorLbs[i]=colorLb
    end

    local function goBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        local acVo=acDresshatVoApi:getAcVo()
        if acVo~=nil then
            acVo.rate = (acVo.alldresshat_a1+acVo.alldresshat_a2+acVo.alldresshat_a3)/acVo.supportNeed[4]
            if acVo.rate > 1 then
                acVo.rate = 1
            end
        end
        if(acVo.dresshat_a1>0 or acVo.dresshat_a2>0 or acVo.dresshat_a3>0)then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_cjdcj_color_not_enough"),30)
            return 
        end
        self.goBtn:setEnabled(false)
        local function colorRewardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            print_r(sData,"colorRewardCallback")
            if ret==true then
                if(acVo.dresshat_a1>0)then
                    acDresshatVoApi:daDian(1,acVo.dresshat_a1)
                end
                if(acVo.dresshat_a2>0)then
                    acDresshatVoApi:daDian(2,acVo.dresshat_a2)
                end
                if(acVo.dresshat_a3>0)then
                    acDresshatVoApi:daDian(3,acVo.dresshat_a3)
                end
                local num = {acVo.dresshat_a1,acVo.dresshat_a2,acVo.dresshat_a3}

                acVo:updateSpecialData(sData.data.dresshat)
                self.award={}
                for k,v in pairs(sData.data.dresshat.reward) do
                    local obj=FormatItem(v)[1]
                    table.insert(self.award,obj)
                    G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                end

                local function playColorCallback()
                    G_showRewardTip(self.award,true)
                    self:updateUI()
                    self.goBtn:setEnabled(true)
                    self.award={}
                end
                self:playColor(playColorCallback,num)
            end
        end
        socketHelper:dresshat_contribute(colorRewardCallback)
    end
    local goBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",goBtnCallback,6,getlocal("activity_cjdcj_btn"),22,7)
    goBtn:setAnchorPoint(ccp(0.5,0.5))
    self.goBtn = goBtn
    local goMenu=CCMenu:createWithItem(goBtn)
    goMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    goMenu:setPosition(ccp(G_VisibleSizeWidth-120,65))
    self.bgLayer:addChild(goMenu)

    self:updateUI()
end

function acDresshatTab1_v2:playColor(callback,num)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local targetX,targetY = G_VisibleSizeWidth/2+8,G_VisibleSizeHeight-600-yPosOffset/2-12
    local startX,startY={},{}

    for i=1,3 do
        startX[i],startY[i] = 80+(i-1)*140,80

        if(num[i]>0)then
            local flower=CCSprite:createWithSpriteFrameName("acDresshat_color".. i ..".png")
            flower:setAnchorPoint(ccp(0.5,0.5))
            flower:setPosition(ccp(startX[i],startY[i]))
            self.bgLayer:addChild(flower,2)
            flower:setTag(9999+i)

            local function flowerCallback()
                flower:removeFromParentAndCleanup(true)
            end

            local delay=CCDelayTime:create((i-1)*0.3)
            local move=CCMoveTo:create(0.5,ccp(targetX,targetY))
            local fade=CCFadeOut:create(0.5)
            local callFunc2=CCCallFuncN:create(flowerCallback)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(move)
            acArr:addObject(fade)
            acArr:addObject(callFunc2)
            local seq=CCSequence:create(acArr)
            flower:runAction(seq)
        end
    end

    local function playCallback()
        if(callback)then
            callback()
        end
    end
    local delay=CCDelayTime:create(2*0.3+0.5+0.5)
    local callFunc2=CCCallFuncN:create(playCallback)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acDresshatTab1_v2:updateUI()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local acVo = acDresshatVoApi:getAcVo()
    if acVo~=nil then
        acVo.rate = (acVo.alldresshat_a1+acVo.alldresshat_a2+acVo.alldresshat_a3)/acVo.supportNeed[4]
        if acVo.rate > 1 then
            acVo.rate = 1
        end
    end

    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(1101),"CCProgressTimer")
    timerSprite:setPercentage(acVo.rate*100)
    self.pointLabel:setString(getlocal("activity_cjdcj_progress",{acVo.rate*100}))

    local alldresshat = {acVo.alldresshat_a1,acVo.alldresshat_a2,acVo.alldresshat_a3,}
    for i=1,3 do
        local timerSprite = tolua.cast(self.bgLayer:getChildByTag((i+1)*100+1),"CCProgressTimer")
        local timerLabel = tolua.cast(timerSprite:getChildByTag((i+1)*100+2),"CCLabelTTF")
        timerSprite:setPercentage(alldresshat[i]/acVo.singleNeed[i]*100)
        timerLabel:setString(alldresshat[i].."/"..acVo.singleNeed[i])
    end

    local dresshat = {acVo.dresshat_a1,acVo.dresshat_a2,acVo.dresshat_a3,}
    for i=1,3 do
        self.colorLbs[i]:setString(dresshat[i])
    end

    local hatProgress = 1
    if(acVo.rate*100<20)then
        hatProgress = 1
    elseif(acVo.rate*100<40)then
        hatProgress = 2
    elseif(acVo.rate*100<60)then
        hatProgress = 3
    elseif(acVo.rate*100<80)then
        hatProgress = 4
    else
        hatProgress = 5
    end
    for i=1,3 do
        if(self.bighat[i])then
            self.bighat[i]:removeFromParentAndCleanup(true)
        end
    end
    self.bighat={}
    for i=1,3 do
        local hat=CCSprite:createWithSpriteFrameName("acDresshat_type".. i .."_".. hatProgress ..".png")
        hat:setAnchorPoint(ccp(0.5,0.5))
        hat:setPosition(ccp(G_VisibleSizeWidth/2+8,G_VisibleSizeHeight-600-yPosOffset/2-12))
        self.bgLayer:addChild(hat,2)
        self.bighat[i] = hat
    end

    local allColor = acVo.alldresshat_a1+acVo.alldresshat_a2+acVo.alldresshat_a3
    for i=1,4 do
        local gboxSp = self.gboxSp[i]
        local boxSp = self.boxSp[i]
        local boxSign = self.boxSign[i]
        local lightSp = self.lightSp[i]
        local lightSp1 = self.lightSp1[i]

        if(allColor>=acVo.supportNeed[i])then
            gboxSp:setVisible(false)
            boxSp:setVisible(true)
        else
            gboxSp:setVisible(true)
            boxSp:setVisible(false)
        end

        if(acVo.giftlog[i]==1)then
            boxSign:setVisible(true)
        else
            boxSign:setVisible(false)
        end

        if(acVo.giftlog[i]==0 and allColor>=acVo.supportNeed[i])then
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

function acDresshatTab1_v2:playFireworks(idx)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local data = {{1,2,3,4},{1,2,3,4},{1,2,3,4},{1,2,3,4},{1,2,3,4}}
    local uptime=0.5
    idx = idx + 1
    if(idx+1>4)then
        idx = 4
    end

    for i=1,1 do
        local function play()
            for j=1,idx do
                self:playFirework(j,data[i][j],i,j)
            end

            local levelUpParticle = CCParticleSystemQuad:create("public/manping.plist")
            levelUpParticle:setPositionType(kCCPositionTypeGrouped)
            levelUpParticle:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-590))
            levelUpParticle:setAutoRemoveOnFinish(true) -- 自动移除
            self.bgLayer:addChild(levelUpParticle,10)
        end

        for j=1,idx do
            local fireball = CCParticleSystemQuad:create("public/fashe.plist")
            fireball:setPositionType(kCCPositionTypeFree)
            self.bgLayer:addChild(fireball,100)
            fireball:setPosition(ccp(188+(j-1)*90,G_VisibleSizeHeight-788-yPosOffset))
            fireball:setTag(i+j+200)

            local function fplay()
                fireball:removeFromParentAndCleanup(true)
            end

            self.boomPosMulti[i][j]=G_VisibleSizeHeight-510-math.random(630-510+yPosOffset)-30

            local fdelay=CCDelayTime:create(uptime*(i-1))
            local move=CCMoveTo:create(uptime,ccp(188+(j-1)*90,self.boomPosMulti[i][j]))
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
end

function acDresshatTab1_v2:playFirework(idx,color,i,j)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local particles={"lanse","lvse","zise","hongse","huangse"}
    local levelUpParticle = CCParticleSystemQuad:create("public/".. particles[color] ..".plist")
    levelUpParticle:setPositionType(kCCPositionTypeGrouped)
    levelUpParticle:setPosition(ccp(188+(idx-1)*90,self.boomPosMulti[i][j]))
    levelUpParticle:setAutoRemoveOnFinish(true) -- 自动移除
    self.bgLayer:addChild(levelUpParticle,10)
end

function acDresshatTab1_v2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end