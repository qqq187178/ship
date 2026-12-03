acGemwheelDialog=commonDialog:new()

function acGemwheelDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.award={} 
    self.lights={}
    self.chooses={}
    self.curIdx = 1

    return nc;

end

function acGemwheelDialog:initTableView()
    local function gemwheelRefreshCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        print_r(sData,"gemwheelRefreshCallback")
        if ret==true then
            local acVo=acGemwheelVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.gemwheel)
            self:initGemwheelDialog()
        end
    end
    socketHelper:gemwheel_refresh(gemwheelRefreshCallback)
end

function acGemwheelDialog:initGemwheelDialog()
    local acVo=acGemwheelVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    if(self.bgLayer==nil)then
        return
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-90))
    self.panelLineBg:setContentSize(CCSizeMake(600,850+yPosOffset))
    self.panelLineBg:setVisible(false)

    local function touchDialog()
        if(next(self.award)~=nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            self.bgLayer:stopAllActions()
            self:controlChoose(self.goal)
            self:controlLight(self.goal)

            G_showRewardTip(self.award,true)
            self:updateUI()
            -- self.runBtn:setEnabled(true)
            self.award={}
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
    titleBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-87-yPosOffset/4))
    self.bgLayer:addChild(titleBg)
    titleBg:setScaleX(605/titleBg:getContentSize().width)
    titleBg:setScaleY((235)/titleBg:getContentSize().height)

    local acVo=acGemwheelVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..timeStr,G_t5)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-112-yPosOffset/4))
    self.bgLayer:addChild(messageLabel)
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(470,55),getlocal("activity_gemwheel_desc"),G_t4,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(70,G_VisibleSizeHeight-180-yPosOffset/4))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(10)
    -- desLabel:setColor(ccc3(254,246,206))
    desLabel:setFontSize(20)

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={" ",getlocal("activity_gemwheel_notice3")," ",getlocal("activity_gemwheel_notice2")," ",getlocal("activity_gemwheel_notice1")," "}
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
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-65,G_VisibleSizeHeight-126-yPosOffset/4))
    self.bgLayer:addChild(menuDesc)

    -------------------------------------------------------------------

    local desTv2,descMidLb=G_LabelTableView(CCSizeMake(580,65),getlocal("activity_gemwheel_desc_mid",{acVo.rcLimit[2]}),G_getLS(G_t5,18),kCCTextAlignmentLeft)
    -- descMidLb:setAnchorPoint(ccp(0.5,0.5))
    desTv2:setPosition(30,G_VisibleSizeHeight-255-yPosOffset/4)
    self.bgLayer:addChild(desTv2)
    desTv2:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv2:setMaxDisToBottomOrTop(10)

    AddProgramTimer(self.bgLayer,ccp(264, G_VisibleSizeHeight-285-yPosOffset/4),1101,102,acVo.gems.."/"..acVo.rcLimit[2],"acGemwheel_bar2.png","acGemwheel_bar1.png",103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(1101),"CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102),"CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103),"CCProgressTimer")
    timerSprite:setPercentage((acVo.gems-acVo.rcLimit[1])/acVo.rcLimit[2]*100)

    local function goRecharge()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(self.layerNum)
        self:daDian(1)
    end
    local goBtn=GetButtonItem("acGemwheel_btn1.png","acGemwheel_btn2.png","acGemwheel_btn1.png",goRecharge,6,getlocal("recharge"),22,7)
    goBtn:setAnchorPoint(ccp(0.5,0.5))
    goBtn:setScale(0.9)
    local goMenu=CCMenu:createWithItem(goBtn)
    goMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    goMenu:setPosition(ccp(G_VisibleSizeWidth-95,G_VisibleSizeHeight-285-yPosOffset/4))
    self.bgLayer:addChild(goMenu)

    -------------------------------------------------------------------

    local leftLb=GetTTFLabel(getlocal("activity_gemwheel_left_desc",{acVo.numLimit-acVo.num,acVo.numLimit}),20)
    leftLb:setAnchorPoint(ccp(0.5,0.5))
    leftLb:setPosition(ccp(G_VisibleSizeWidth/2,112+yPosOffset/4))
    self.bgLayer:addChild(leftLb)
    self.leftLb = leftLb

    local function runBtnCallback()
        PlayEffect(audioCfg.mouseClick)
        
        local function gemwheelLottery( ... )
            self.runBtn:setEnabled(false)
            local function runRewardCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"runRewardCallback")
                if ret==true then
                    self:daDian(2)
                    acVo:updateSpecialData(sData.data.gemwheel)
                    self.award={}
                    local getGems = 0
                    for k,v in pairs(sData.data.gemwheel.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                        if(obj.key=="gems")then
                            getGems = obj.num
                        end
                    end

                    local function playColorCallback()
                        G_showRewardTip(self.award,true)
                        self:updateUI()
                        -- self.runBtn:setEnabled(true)
                        self.award={}
                    end
                    self:play(sData.data.gemwheel.target,playColorCallback)

                    local acVo = acGemwheelVoApi:getAcVo()
                    if(acVo.announce[sData.data.gemwheel.target]==1)then
                        local wheelData = FormatItem(acVo.pool,_,true)
                        if(wheelData[sData.data.gemwheel.target].key=="gems")then
                            local message={key="activity_gemwheel_server_msg1",param={playerVoApi:getPlayerName(),wheelData[sData.data.gemwheel.target].num}}
                            chatVoApi:sendSystemMessage(message)
                        else
                            local message={key="activity_gemwheel_server_msg2",param={playerVoApi:getPlayerName(),wheelData[sData.data.gemwheel.target].num,getGems}}
                            chatVoApi:sendSystemMessage(message)
                        end
                    end
                end
            end
            socketHelper:gemwheel_lottery(runRewardCallback)
        end

        if acVo.gems<acVo.rcLimit[2] and acVo.gems>=acVo.rcLimit[1] then
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gemwheelLottery,getlocal("dialog_title_prompt"),getlocal("activity_gemwheel_btn_notice"),nil,self.layerNum+1)
        else
            gemwheelLottery()
        end
    end
    local runBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",runBtnCallback,6,getlocal("activity_gemwheel_btn_desc"),22,7)
    runBtn:setAnchorPoint(ccp(0.5,0.5))
    self.runBtn = runBtn
    local runMenu=CCMenu:createWithItem(runBtn) 
    runMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    runMenu:setPosition(ccp(G_VisibleSizeWidth/2,60+yPosOffset/4))
    self.bgLayer:addChild(runMenu)

    -------------------------------------------------------------------

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local titleBg = CCSprite:create("public/acGemwheel_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-327-yPosOffset/2))
    self.bgLayer:addChild(titleBg)

    local item1Bg=CCSprite:createWithSpriteFrameName("acGemwheel_signBg.png")
    item1Bg:setAnchorPoint(ccp(0.5,0.5))
    item1Bg:setPosition(367,G_VisibleSizeHeight-372-yPosOffset/2-6)
    self.bgLayer:addChild(item1Bg)

    local item1Sp=CCSprite:createWithSpriteFrameName("acGemwheel_gold2.png")
    item1Sp:setAnchorPoint(ccp(0.5,0.5))
    item1Sp:setPosition(367,G_VisibleSizeHeight-372-yPosOffset/2+10)
    self.bgLayer:addChild(item1Sp)
    item1Sp:setScale(0.7)

    local item1Lb=GetTTFLabelWrap(getlocal("activity_gemwheel_desc_left"),G_getLS(20,18),CCSizeMake(165,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    item1Lb:setAnchorPoint(ccp(0,0.5))
    item1Lb:setPosition(ccp(420,G_VisibleSizeHeight-372-yPosOffset/2))
    self.bgLayer:addChild(item1Lb)

    local item2Bg=CCSprite:createWithSpriteFrameName("acGemwheel_signBg.png")
    item2Bg:setAnchorPoint(ccp(0.5,0.5))
    item2Bg:setPosition(70,G_VisibleSizeHeight-372-yPosOffset/2-6)
    self.bgLayer:addChild(item2Bg)

    local item2Sp=CCSprite:createWithSpriteFrameName("acGemwheel_card3.png")
    item2Sp:setAnchorPoint(ccp(0.5,0.5))
    item2Sp:setPosition(70,G_VisibleSizeHeight-372-yPosOffset/2+10)
    self.bgLayer:addChild(item2Sp)
    item2Sp:setScale(0.8)

    local item2Lb=GetTTFLabelWrap(getlocal("activity_gemwheel_desc_right"),G_getLS(20,18),CCSizeMake(165,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    item2Lb:setAnchorPoint(ccp(0,0.5))
    item2Lb:setPosition(ccp(122,G_VisibleSizeHeight-372-yPosOffset/2))
    self.bgLayer:addChild(item2Lb)

    -------------------------------------------------------------------

    local originX,originY = G_VisibleSizeWidth/2,G_VisibleSizeHeight-500-yPosOffset/2
    local stepX,stepY = 75,42
    local data = {
                    {originX,        originY,           1},
                    {originX+stepX,  originY-stepY,     2},
                    {originX+stepX*2,originY-stepY*2,   3},
                    {originX+stepX*3,originY-stepY*3,   4},
                    {originX+stepX*2,originY-stepY*4,   5},
                    {originX+stepX  ,originY-stepY*5,   6},
                    {originX,        originY-stepY*6,   7},
                    {originX-stepX  ,originY-stepY*5,   6},
                    {originX-stepX*2,originY-stepY*4,   5},
                    {originX-stepX*3,originY-stepY*3,   4},
                    {originX-stepX*2,originY-stepY*2,   3},
                    {originX-stepX,  originY-stepY,     2},
                }
    local acVo = acGemwheelVoApi:getAcVo()
    local wheelData = FormatItem(acVo.pool,_,true)
    for i=1,#data do
        local boxSp=CCSprite:createWithSpriteFrameName("acGemwheel_blue.png")
        boxSp:setAnchorPoint(ccp(0.5,0.5))
        boxSp:setPosition(data[i][1],data[i][2])
        self.bgLayer:addChild(boxSp,data[i][3])

        local chooseSp=CCSprite:createWithSpriteFrameName("acGemwheel_yellow.png")
        chooseSp:setAnchorPoint(ccp(0.5,0.5))
        chooseSp:setPosition(data[i][1],data[i][2])
        self.bgLayer:addChild(chooseSp,data[i][3])
        chooseSp:setVisible(false)
        self.chooses[i] = chooseSp

        if(wheelData[i].key=="gems")then
            local itemSp=CCSprite:createWithSpriteFrameName("acGemwheel_gold".. acVo.flash[i] ..".png")
            itemSp:setAnchorPoint(ccp(0.5,0.5))
            itemSp:setPosition(data[i][1],data[i][2]+8+15+10)
            self.bgLayer:addChild(itemSp,data[i][3])

            local numBMLb=GetBMLabel("+"..wheelData[i].num,G_GoldFontSrc2)
            numBMLb:setScale(0.5)
            numBMLb:setAnchorPoint(ccp(0.5,0.5))
            numBMLb:setPosition(data[i][1],data[i][2]+2)
            self.bgLayer:addChild(numBMLb,data[i][3])
        else
            local itemSp=CCSprite:createWithSpriteFrameName("acGemwheel_card".. acVo.flash[i] ..".png")
            itemSp:setAnchorPoint(ccp(0.5,0.5))
            itemSp:setPosition(data[i][1],data[i][2]+30)
            self.bgLayer:addChild(itemSp,data[i][3])

            local numBMLb=GetBMLabel(wheelData[i].num,G_GoldFontSrc2)
            numBMLb:setScale(0.5)
            numBMLb:setAnchorPoint(ccp(0.5,0.5))
            numBMLb:setPosition(data[i][1],data[i][2]+2)
            self.bgLayer:addChild(numBMLb,data[i][3])

            local sign1Sp=CCSprite:createWithSpriteFrameName("acGemwheel_sign1.png")
            sign1Sp:setScale(0.5)
            sign1Sp:setAnchorPoint(ccp(0.5,0.5))
            sign1Sp:setPosition(data[i][1]-numBMLb:getContentSize().width*0.5/2-sign1Sp:getContentSize().width/2*0.4,data[i][2]+2+2)
            self.bgLayer:addChild(sign1Sp,data[i][3])

            local sign2Sp=CCSprite:createWithSpriteFrameName("acGemwheel_sign2.png")
            sign2Sp:setScale(0.5)
            sign2Sp:setAnchorPoint(ccp(0.5,0.5))
            sign2Sp:setPosition(data[i][1]+numBMLb:getContentSize().width*0.5/2+sign2Sp:getContentSize().width/2/2,data[i][2]+2)
            self.bgLayer:addChild(sign2Sp,data[i][3])
        end

        local lightSp=CCSprite:createWithSpriteFrameName("acGemwheel_light.png")
        lightSp:setAnchorPoint(ccp(0.5,0.5))
        lightSp:setPosition(data[i][1],data[i][2]+30+12)
        self.bgLayer:addChild(lightSp,data[i][3])
        lightSp:setVisible(false)
        self.lights[i] = lightSp
    end
    self:controlChoose(self.curIdx)
    -------------------------------------------------------------------

    self:updateUI()
end

function acGemwheelDialog:play(goal,callback)
    self:controlLight()
    print(">>>>>>>>goal "..goal)
    self.goal = goal
    -- 到达起始位还需要几跳
    local left2First = 13-self.curIdx
    -- 从起始位到目标位还需要几跳
    local left2Goal = goal - 1
    -- 总跳数
    local jumpNum = left2First+left2Goal + 12

    local function playCallback()
        self:controlLight(goal)
        if(callback)then
            callback()
        end
    end
    local function flowerCallback()
        self.curIdx = self.curIdx + 1
        if(self.curIdx>12)then
            self.curIdx = 1
        end
        self:controlChoose(self.curIdx)
    end
    local acArr=CCArray:create()
    for i=1,jumpNum do
        local delayTime = 1
        if(jumpNum-i>12)then
            delayTime = 0.1
        elseif(jumpNum-i>5)then
            delayTime = 0.2
        elseif(jumpNum-i>3)then
            delayTime = 0.4
        elseif(jumpNum-i>1)then
            delayTime = 0.6
        elseif(jumpNum-i==1)then
            delayTime = 0.8
        end

        local delay=CCDelayTime:create(delayTime)
        local callFunc=CCCallFuncN:create(flowerCallback)
        acArr:addObject(delay)
        acArr:addObject(callFunc)
    end
    local callFunc2=CCCallFuncN:create(playCallback)
    acArr:addObject(callFunc2)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)

end

function acGemwheelDialog:controlLight(idx)
    for i=1,12 do
        self.lights[i]:setVisible(false)
    end
    if(idx)then
        self.lights[idx]:setVisible(true)
    end
end

function acGemwheelDialog:controlChoose(idx)
    for i=1,12 do
        self.chooses[i]:setVisible(false)
    end
    self.chooses[idx]:setVisible(true)
end

function acGemwheelDialog:updateUI()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()== true then
        yPosOffset=1136-960
    end
    local acVo=acGemwheelVoApi:getAcVo()

    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(1101),"CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102),"CCLabelTTF")
    timerSprite:setPercentage((acVo.gems-acVo.rcLimit[1])/acVo.rcLimit[2]*100)
    timerLabel:setString(acVo.gems.."/"..acVo.rcLimit[2])

    self.leftLb:setString(getlocal("activity_gemwheel_left_desc",{acVo.numLimit-acVo.num,acVo.numLimit}))
    if(acVo.num>=acVo.numLimit)then
        self.leftLb:setColor(G_notOwnedColor)
        self.runBtn:setEnabled(false)
    else
        self.leftLb:setColor(G_ownedColor)
        self.runBtn:setEnabled(true)
    end

    if(acVo.numLimit-acVo.num<1 or acVo.gems<acVo.rcLimit[1])then
        self.runBtn:setEnabled(false)
    else
        self.runBtn:setEnabled(true)
    end
end

function acGemwheelDialog:tick()
    local acVo=acGemwheelVoApi:getAcVo()
    if(acGemwheelVoApi:isToday()==false and acVo.num and acVo.num>0)then
        acVo.num = 0
        -- acVo.gems = 0
        self:updateUI()
    end
end

function acGemwheelDialog:dispose()
    if self.bgLayer then
        self.award={} 
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acGemwheelDialog:daDian(type)
    local events={}
    local oneKey=nil
    if type==1 then
        oneKey="ac_zuanshilunpan_1"
        events={ac_zuanshilunpan_1={type=1,value=1}}--通过界面跳转充值的次数
    elseif type==2 then
        oneKey="ac_zuanshilunpan_2"
        events={ac_zuanshilunpan_2={type=1,value=1}}--每人单次轮盘的次数
    else
        do return end
    end
    G_dadian(events)
end
