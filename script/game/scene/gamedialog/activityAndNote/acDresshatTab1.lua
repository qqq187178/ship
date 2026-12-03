acDresshatTab1=commonDialog:new()

function acDresshatTab1:new()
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

function acDresshatTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initView()
    return self.bgLayer
end

function acDresshatTab1:initView()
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

            local sp=tolua.cast(self.bgLayer:getChildByTag(9999),"CCSprite")
            if(sp)then
                sp:stopAllActions()
                sp:removeFromParentAndCleanup(true)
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

    local function bgClick( ... )
        -- body
    end
    local backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("acDresshat_listbg.png",CCRect(17,17,80,80),bgClick)
    backSprite:setContentSize(CCSizeMake(600,126))
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-170))
    self.bgLayer:addChild(backSprite)

    local acVo=acDresshatVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,G_t5)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-195))
    self.bgLayer:addChild(messageLabel)
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(520,75),getlocal("activity_dresshat_desc"),G_t4,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(60,G_VisibleSizeHeight-285))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={" ",getlocal("activity_dresshat_notice6")," ",getlocal("activity_dresshat_notice5",{acVo.getScore[1],acVo.getScore[2],acVo.getScore[3]})," ",getlocal("activity_dresshat_notice4")," ",getlocal("activity_dresshat_notice3",{acVo.levelLimit})," ",getlocal("activity_dresshat_notice2")," ",getlocal("activity_dresshat_notice1")," "}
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
    AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth/2-10, G_VisibleSizeHeight-365-yPosOffset/4),101,102,nil,"acGqlh_bar2.png","daily_active_bar.png",103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101),"CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102),"CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103),"CCProgressTimer")
    timerSprite:setPercentage(acVo.rate*100)
    timerSprite:setScaleX(timerSpriteBg:getContentSize().width/timerSprite:getContentSize().width)

    local pointLabel=GetTTFLabel(getlocal("activity_dresshat_progress",{acVo.rate*100}),G_t5)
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
        local allColor = acVo.alldresshat_a1+acVo.alldresshat_a2+acVo.alldresshat_a3
        local idx=tag-1000
        if(allColor>=acVo.supportNeed[idx] and acVo.giftlog[idx]==0)then
            G_showReward(acVo.gift[tag-1000].gift,self.layerNum+1,CCSizeMake(600,550),_,getlocal("activity_dresshat_all_reward_title"),getlocal("activity_dresshat_all_reward_sub_title",{25*idx}),getlocal("ac_Gqlh_reward_title"),getBoxReward)
        else
            G_showReward(acVo.gift[tag-1000].gift,self.layerNum+1,CCSizeMake(600,550),_,getlocal("activity_dresshat_all_reward_title"),getlocal("activity_dresshat_all_reward_sub_title",{25*idx}))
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

    local midTitle=GetTTFLabel(getlocal("activity_dresshat_all_server_color"),G_getLS(20,16))
    midTitle:setAnchorPoint(ccp(0.5,0.5))
    midTitle:setPosition(ccp(100, G_VisibleSizeHeight-480-yPosOffset/2))
    self.bgLayer:addChild(midTitle)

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
            G_showReward(acVo.pool[i],self.layerNum+1,CCSizeMake(600,550),_,getlocal("activity_dresshat_color_reward_title"),getlocal("activity_dresshat_color_reward_sub_title"..i))
        end
        local colorSp=LuaCCSprite:createWithSpriteFrameName("acDresshat_color".. i ..".png",contributeCallback)
        colorSp:setTouchPriority(-(self.layerNum-1)*20-5)
        colorSp:setPosition(170+(i-1)*140,160+20)
        self.bgLayer:addChild(colorSp)
        
        local colorLb=GetTTFLabel(dresshat[i],G_t5)
        colorLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(colorLb)
        colorLb:setPosition(ccp(170+(i-1)*140,100+20))
        self.colorLbs[i]=colorLb
    end

    local function goBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        local acVo=acDresshatVoApi:getAcVo()
        if(acVo.dresshat_a1>0 or acVo.dresshat_a2>0 or acVo.dresshat_a3>0)then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_dresshat_color_not_enough"),30)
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
                self:playColor(playColorCallback)
            end
        end
        socketHelper:dresshat_contribute(colorRewardCallback)
    end
    local goBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",goBtnCallback,6,getlocal("activity_dresshat_btn"),22,7)
    goBtn:setAnchorPoint(ccp(0.5,0.5))
    self.goBtn = goBtn
    local goMenu=CCMenu:createWithItem(goBtn)
    goMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    goMenu:setPosition(ccp(G_VisibleSizeWidth/2,47+20))
    self.bgLayer:addChild(goMenu)

    local function feedClkHandler(tag,object)
        local function sendFeedCallback()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.dresshat then
                    local acVo=acDresshatVoApi:getAcVo() 
                    acVo:updateSpecialData(sData.data.dresshat)
                    self:updateUI()

                    local rewardTb=sData.data.reward
                    local rdTb={}
                    for k,v in pairs(rewardTb) do
                        local rd=FormatItem(v)[1]
                        table.insert(rdTb,rd)
                        G_addPlayerAward(rd.type, rd.key, rd.id,tonumber(rd.num),nil,true)
                    end
                    G_showRewardTip(rdTb,true)
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("shareSuccess"),30)
            end
            if self.isFeed==0 then
                socketHelper:dresshat_fbreward(realSwitchSubTab)
            end            
        end
        
        local function feedFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                self.isFeed=sData.data.fb or 0
                local url=sData.data.url
                
                local function goFeed()
                    if  FBSdkHelper~=nil and url then
                        local title=platFormCfg.feedTitle
                        if type(title)==type(table) then
                             title=title[G_getCurChoseLanguage()]
                        end
                        local content=""
                        local gameUrl=url
                        local picUrl=serverCfg.feedPicUrl.."feed1.png?tt="..math.random(1,10000)
                        FBSdkHelper:postFeed(title,content,G_getIsMustHttps(gameUrl),G_getIsMustHttps(picUrl),sendFeedCallback)
                    end
                end
                if self.isFeed==1 then
                    goFeed()
                else
                    local vo=acDresshatVoApi:getAcVo()
                    local awardStr=""
                    local atb=FormatItem(vo.fbreward,true,true)
                    for k,v in pairs(atb) do
                        awardStr=awardStr..v.name.." x"..v.num.."  "
                    end
                    local feedStr=getlocal("ac_beerfestival_lab15",{awardStr})
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),goFeed,getlocal("dialog_title_prompt"),feedStr,nil,self.layerNum+1,nil,nil,nil,getlocal("activity_heartOfIron_goto"),getlocal("cancel"))
                end
            end
        end
        socketHelper:dresshat_fbURL(feedFun)
    end
    local feedBtn=GetButtonItem("acAnniversary_fbBtn.png","acAnniversary_fbBtn.png","acAnniversary_fbBtn.png",feedClkHandler)
    feedBtn:setAnchorPoint(ccp(0,0))
    local feedMenu=CCMenu:createWithItem(feedBtn)
    feedMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    feedMenu:setPosition(ccp(520, G_VisibleSizeHeight-525-yPosOffset/2 ))
    self.bgLayer:addChild(feedMenu)

    self:updateUI()
end

function acDresshatTab1:playColor(callback)
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local actionSp=CCSprite:createWithSpriteFrameName("acDresshat_action1.png")
    actionSp:setAnchorPoint(ccp(0.5,0.5))
    actionSp:setPosition(G_VisibleSizeWidth/2-20,G_VisibleSizeHeight-600-yPosOffset/2+50)
    self.bgLayer:addChild(actionSp,3)
    actionSp:setTag(9999)

    local  boomArr=CCArray:create()
    for kk=1,9 do
        local nameStr="acDresshat_action"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        boomArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(boomArr)
    animation:setDelayPerUnit(0.1)
    local animate1=CCAnimate:create(animation)
    actionSp:runAction(animate1)

    local function playCallback()
        actionSp:removeFromParentAndCleanup(true)
        if(callback)then
            callback()
        end
    end
    local delay=CCDelayTime:create(9*0.1)
    local fade=CCFadeOut:create(0.5)
    local callFunc2=CCCallFuncN:create(playCallback)
    local acArr=CCArray:create()
    acArr:addObject(delay)
    acArr:addObject(fade)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    actionSp:runAction(seq)
end

function acDresshatTab1:updateUI()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end
    local acVo = acDresshatVoApi:getAcVo()

    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101),"CCProgressTimer")
    timerSprite:setPercentage(acVo.rate*100)
    self.pointLabel:setString(getlocal("activity_dresshat_progress",{acVo.rate*100}))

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
    if(acVo.rate*100<25)then
        hatProgress = 1
    elseif(acVo.rate*100<50)then
        hatProgress = 2
    elseif(acVo.rate*100<75)then
        hatProgress = 3
    elseif(acVo.rate*100<100)then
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
        hat:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-600-yPosOffset/2+10))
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

function acDresshatTab1:playFireworks(idx)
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

function acDresshatTab1:playFirework(idx,color,i,j)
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

function acDresshatTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end