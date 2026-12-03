acLxxfDialog=commonDialog:new()

function acLxxfDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer=nil
    self.layerNum=nil
    self.tv =nil
    self.needSetList = true
    self.cellHeight = 60
    self.tvHeight = G_VisibleSizeHeight-202-524

    return nc;

end

function acLxxfDialog:initTableView()
    local function lxxfRefreshCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        print_r(sData,"lxxfRefreshCallback")
        if ret==true then
            local acVo=acLxxfVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.lxxf)
            self:initLxxfDialog()
        end
    end
    socketHelper:lxxf_refresh(lxxfRefreshCallback)
end

function acLxxfDialog:initLxxfDialog()
    local acVo=acLxxfVoApi:getAcVo()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    if(self.bgLayer==nil)then
        return
    end
    self.panelLineBg:setVisible(false)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create("public/acArmorshop.jpg")
    local bg1=CCSprite:create("public/acLxxf_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setScaleY((G_VisibleSizeHeight-85)/bg:getContentSize().height)
    bg:setScaleX((G_VisibleSizeWidth-16*2)/bg:getContentSize().width)
    bg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-85)
    bg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(bg)
    bg1:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-161)
    bg1:setAnchorPoint(ccp(0.5,1))
    bg1:setScaleY((G_VisibleSizeHeight-161-107)/bg1:getContentSize().height)
    self.bgLayer:addChild(bg1)

    local stageSp=CCSprite:createWithSpriteFrameName("acLxxf_stage.png")
    stageSp:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(stageSp)
    stageSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-340))

    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(getlocal("activity_timeLabel")..":"..timeStr,24)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-120))
    self.bgLayer:addChild(messageLabel)
    messageLabel:setColor(ccc3(255,244,184))

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr = {" ",getlocal("activity_lxxf_info_3")," ",getlocal("activity_lxxf_info_2")," ",getlocal("activity_lxxf_info_1")," "}
        local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    -- menuItemDesc:setScale(0.8)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth-68,G_VisibleSizeHeight-120))
    self.bgLayer:addChild(menuDesc)

    local function initReward(reward,posX,posY)
        if reward.type=="se2" then
            reward.iconbg=""
        end
        local bigRewardIcon=G_getItemIcon(reward,100,true,self.layerNum)
        bigRewardIcon:setAnchorPoint(ccp(0.5,0.5))
        bigRewardIcon:setTouchPriority(-(self.layerNum-1)*20-5)
        self.bgLayer:addChild(bigRewardIcon,1)
        bigRewardIcon:setPosition(posX,posY)
        if reward.type=="se2" then
            bigRewardIcon:setScale(1.2)
        end
        local mvTo6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,posY+20))
        local mvBack6=CCMoveTo:create(1,ccp(G_VisibleSizeWidth*0.5,posY+40))
        local seq6=CCSequence:createWithTwoActions(mvTo6,mvBack6)
        bigRewardIcon:runAction(CCRepeatForever:create(seq6))
    end

    local bigReward=FormatItem(acVo.rewardTb.bigReward)
    if(#bigReward==1)then
        initReward(bigReward[1],320,G_VisibleSizeHeight-290)
    elseif(#bigReward==2)then
        initReward(bigReward[1],220,G_VisibleSizeHeight-290)
        initReward(bigReward[2],420,G_VisibleSizeHeight-290)
    elseif(#bigReward==3)then
        initReward(bigReward[1],170,G_VisibleSizeHeight-290)
        initReward(bigReward[2],320,G_VisibleSizeHeight-290)
        initReward(bigReward[3],470,G_VisibleSizeHeight-290)
    end

    local descLb1=GetTTFLabelWrap(getlocal("activity_lxxf_desc1",{acVo.rewardTb.daynums,acVo.rewardTb.days[1]}),20,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
    descLb1:setAnchorPoint(ccp(0.5,0.5))
    descLb1:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-418))
    self.bgLayer:addChild(descLb1)
    descLb1:setColor(ccc3(174,255,0))

    local size=26
    if G_isLongLanguage() then
        size=20 
    end
    local descLb2=GetTTFLabelWrap(getlocal("activity_lxxf_desc2".."_"..acVo.rewardType),size,CCSizeMake(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb2:setAnchorPoint(ccp(0.5,0.5))
    descLb2:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-475))
    self.bgLayer:addChild(descLb2)
    descLb2:setColor(ccc3(175,217,255))

    local descProgressLb1=GetTTFLabel(getlocal("activity_lxxf_progress"),22)
    descProgressLb1:setAnchorPoint(ccp(0.5,0.5))
    descProgressLb1:setPosition(ccp(G_VisibleSizeWidth/2,179))
    self.bgLayer:addChild(descProgressLb1)
    descProgressLb1:setColor(ccc3(243,209,92))

    AddProgramTimer(self.bgLayer,ccp(G_VisibleSizeWidth/2, 150),101,102,"","player_barBgGreen.png","player_barGreen.png",103)
    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101),"CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102),"CCLabelTTF")
    local timerSpriteBg = tolua.cast(self.bgLayer:getChildByTag(103),"CCSprite")
    timerSprite:setPercentage(50)
    timerSprite:setScaleX(530/timerSprite:getContentSize().width)
    timerSprite:setScaleY(18/timerSprite:getContentSize().height)
    timerSpriteBg:setScaleX(530/timerSpriteBg:getContentSize().width)
    timerSpriteBg:setScaleY(18/timerSpriteBg:getContentSize().height)

    local progressLb1=GetTTFLabel("0/0",16)
    progressLb1:setAnchorPoint(ccp(0.5,0.5))
    progressLb1:setPosition(ccp(G_VisibleSizeWidth/2,150))
    self.bgLayer:addChild(progressLb1,3)
    progressLb1:setColor(ccc3(255,255,255))
    self.progressLb1 = progressLb1

    local function left()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local needNums,needGems = self:getAllSignInfo()

        local function buyGems()
            if G_checkClickEnable()==false then
                do return end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        if playerVo.gems<needGems then
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(needGems),playerVo.gems,needGems-playerVo.gems}),nil,self.layerNum+1)
            return
        end

        local function onConfirm( ... )
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"lxxf_all")
                if ret==true then
                    acLxxfVoApi:daDian(2,needNums)
                    acLxxfVoApi:daDian(4)
                    acVo:updateSpecialData(sData.data.lxxf)
                    playerVoApi:setGems(playerVoApi:getGems()-sData.data.gems)
                    self:updateUI()
                end
            end
            socketHelper:lxxf_all(callback)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("activity_lxxf_list_btn_text"),getlocal("activity_lxxf_all_sign_confirm",{needGems,needNums}),nil,self.layerNum+1,nil,nil,nil,getlocal("activity_lxxf_list_btn_text"))
    end  
    local size=25
    if G_isLongLanguage() then
        size=18
    end
    local leftBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",left,6,getlocal("activity_lxxf_left_btn_text",{}),size,7)
    leftBtn:setAnchorPoint(ccp(0.5,0.5))
    self.leftBtn=leftBtn
    local leftMenu=CCMenu:createWithItem(leftBtn)
    leftMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    leftMenu:setPosition(ccp(115,63-5))
    self.bgLayer:addChild(leftMenu)

    local function mid()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            print_r(sData,"lxxf_gift")
            if ret==true then
                acLxxfVoApi:daDian(1)
                acVo:updateSpecialData(sData.data.lxxf)
                local award={}
                for k,v in pairs(sData.data.reward) do
                    local obj=FormatItem(v)[1]
                    table.insert(award,obj)
                    G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                end
                G_showRewardTip(award,true)
                self:updateUI()
            end
        end
        socketHelper:lxxf_gift(#acVo.giftlog,callback)
    end  
    local midBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",mid,6,getlocal("daily_scene_get"),25,7)
    midBtn:setAnchorPoint(ccp(0.5,0.5))
    self.midBtn=midBtn
    local midMenu=CCMenu:createWithItem(midBtn)
    midMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    midMenu:setPosition(ccp(320,63-5))
    self.bgLayer:addChild(midMenu)

    local function right()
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
    end
    local rightBtn=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall.png",right,8,getlocal("activity_lxxf_right_btn_text"),25,9)
    rightBtn:setAnchorPoint(ccp(0.5,0.5))
    self.rightBtn = rightBtn
    local rightMenu=CCMenu:createWithItem(rightBtn)
    rightMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    rightMenu:setPosition(ccp(530,63-5))
    self.bgLayer:addChild(rightMenu)

    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    tvBg:setContentSize(CCSizeMake(553,self.tvHeight))
    tvBg:setAnchorPoint(ccp(0,0))
    tvBg:setPosition(ccp(43,202))
    self.bgLayer:addChild(tvBg)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(553,self.tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(43,202))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv,5)

    local function bgClick( ... )
        -- body
    end
    local backSpriteMask=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),bgClick)
    backSpriteMask:setContentSize(CCSizeMake(G_VisibleSizeWidth,500))
    backSpriteMask:setAnchorPoint(ccp(0.5,1))
    backSpriteMask:setPosition(ccp(G_VisibleSizeWidth/2,202))
    self.bgLayer:addChild(backSpriteMask)
    backSpriteMask:setTouchPriority(-(self.layerNum-1)*20-3)
    backSpriteMask:setOpacity(0)

    local backSpriteMask=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),bgClick)
    backSpriteMask:setContentSize(CCSizeMake(G_VisibleSizeWidth,500))
    backSpriteMask:setAnchorPoint(ccp(0.5,0))
    backSpriteMask:setPosition(ccp(G_VisibleSizeWidth/2,202+self.tvHeight))
    self.bgLayer:addChild(backSpriteMask)
    backSpriteMask:setTouchPriority(-(self.layerNum-1)*20-3)
    backSpriteMask:setOpacity(0)

    self:updateUI()
end

function acLxxfDialog:eventHandler(handler,fn,idx,cel)
    local cellHeight = self.cellHeight
    local cellWidth = 553
    local acVo=acLxxfVoApi:getAcVo()
    if fn=="numberOfCellsInTableView" then
        return #acVo.dayInfo
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(cellWidth,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        -- 今天是活动第几天
        local todayIdx = math.floor((G_getWeeTs(base.serverTime)-G_getWeeTs(acVo.st))/86400)+1

        local function getListRewardCallback()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            else
                return
            end
            if(acVo.dayInfo[idx+1]>=acVo.rewardTb.days[1] and todayIdx>=idx+1 and acVo.giftlog[idx+1]==0)then --过去日子/今天 已经达到消费额 未领取
                PlayEffect(audioCfg.mouseClick)

                local function callback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    print_r(sData,"lxxf_gift")
                    if ret==true then
                        acVo:updateSpecialData(sData.data.lxxf)
                        local award={}
                        for k,v in pairs(sData.data.reward) do
                            local obj=FormatItem(v)[1]
                            table.insert(award,obj)
                            G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                        end
                        G_showRewardTip(award,true)
                        self:updateUI()
                    end
                end
                socketHelper:lxxf_gift(idx+1,callback)
            end
        end
        local backSprie1=LuaCCSprite:createWithSpriteFrameName("acLxxf_list_bg.png",getListRewardCallback)
        backSprie1:setPosition(ccp(3,cellHeight/2+2))
        backSprie1:setAnchorPoint(ccp(0,0.5))
        backSprie1:setScaleX((cellWidth-6)/backSprie1:getContentSize().width)
        cell:addChild(backSprie1,1)
        backSprie1:setVisible(false)
        backSprie1:setTouchPriority(-(self.layerNum-1)*20-2)

        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function () end)
        backSprie:setContentSize(CCSizeMake(cellWidth,cellHeight-5))
        backSprie:setPosition(ccp(0,cellHeight/2))
        backSprie:setAnchorPoint(ccp(0,0.5))
        backSprie:setScaleX(cellWidth/backSprie:getContentSize().width)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-1)    
        cell:addChild(backSprie,1)
        backSprie:setOpacity(0)
        
        local descLb1 = GetTTFLabel(getlocal("activity_lxxf_day",{idx+1}),22)
        descLb1:setPosition(15,cellHeight/2)
        descLb1:setAnchorPoint(ccp(0,0.5))
        backSprie:addChild(descLb1)
        descLb1:setColor(ccc3(255,255,255))

        local descLb2 = GetTTFLabel(getlocal("activity_lxxf_consume",{acVo.rewardTb.days[1]}),22)
        descLb2:setPosition(135,cellHeight/2)
        descLb2:setAnchorPoint(ccp(0,0.5))
        backSprie:addChild(descLb2)
        descLb2:setColor(ccc3(255,255,255))

        local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
        oneGemsSp:setAnchorPoint(ccp(0,0.5))
        backSprie:addChild(oneGemsSp)
        oneGemsSp:setPosition(ccp(descLb2:getPositionX()+descLb2:getContentSize().width,cellHeight/2))

        local line=CCSprite:createWithSpriteFrameName("acLxxf_list_line.png")
        line:setPosition(ccp(cellWidth/2,0))
        backSprie:addChild(line,1)

        local function checkTvScroll()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local award=FormatItem(acVo.rewardTb.days[2])
        for j=1,#award do
            local icon,iconScale=G_getItemIcon(award[j],45,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(318+(j-1)*50,cellHeight/2))
            backSprie:addChild(icon)

            local numLabel=GetTTFLabel("x"..award[j].num,18/iconScale)
            numLabel:setAnchorPoint(ccp(1,0))
            numLabel:setPosition(icon:getContentSize().width-10,-5)
            icon:addChild(numLabel,1)
        end

        local listSign=CCSprite:createWithSpriteFrameName("acGqlh_sign.png")
        listSign:setAnchorPoint(ccp(0.5,0.5))
        listSign:setPosition(ccp(505,cellHeight/2))
        backSprie:addChild(listSign,2)
        listSign:setVisible(false)

        local function listBtnSignCallback()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            else
                return
            end
            PlayEffect(audioCfg.mouseClick)

            local supplyIdx = acVo.count+1
            if(supplyIdx>#acVo.supply)then
                supplyIdx = #acVo.supply
            end
            local needGems = acVo.supply[supplyIdx]

            local function buyGems()
                if G_checkClickEnable()==false then
                    do return end
                end
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end

            if playerVo.gems<needGems then
                local smallD=smallDialog:new()
                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(needGems),playerVo.gems,needGems-playerVo.gems}),nil,self.layerNum+1)
                return
            end

            local function onConfirm( ... )
                local function callback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    print_r(sData,"lxxf_single")
                    if ret==true then
                        acLxxfVoApi:daDian(3)
                        acLxxfVoApi:daDian(2,1)
                        acVo:updateSpecialData(sData.data.lxxf)
                        playerVoApi:setGems(playerVoApi:getGems()-needGems)
                        self:updateUI()
                    end
                end
                socketHelper:lxxf_single(idx+1,callback)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("activity_lxxf_list_btn_text"),getlocal("activity_lxxf_sign_confirm",{needGems}),nil,self.layerNum+1)
        end
        local size=25
        if G_isLongLanguage() then
            size=18
            if G_getCurChoseLanguage()=="ru" then
                size=16
            end
        end
        local listSignBtn=GetButtonItem("acLxxf_btn_sign1.png","acLxxf_btn_sign2.png","acLxxf_btn_sign1.png",listBtnSignCallback,8,getlocal("activity_lxxf_list_btn_text"),size,9)
        listSignBtn:setAnchorPoint(ccp(0.5,0.5))
        listSignBtn:setScale(0.9)
        local listSignMenu=CCMenu:createWithItem(listSignBtn)
        listSignMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        listSignMenu:setPosition(ccp(505,cellHeight/2))
        backSprie:addChild(listSignMenu)
        listSignBtn:setVisible(false)

        local function listBtnGoCallback()
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            else
                return
            end
            PlayEffect(audioCfg.mouseClick)
            G_goToDialog("xf",self.layerNum+1,true)
        end
        local listGoBtn=GetButtonItem("acLxxf_btn_go1.png","acLxxf_btn_go2.png","acLxxf_btn_go1.png",listBtnGoCallback,8,"",25,9)
        listGoBtn:setAnchorPoint(ccp(0.5,0.5))
        listGoBtn:setScale(0.9)
        local listGoMenu=CCMenu:createWithItem(listGoBtn)
        listGoMenu:setTouchPriority(-(self.layerNum-1)*20-2)
        listGoMenu:setPosition(ccp(505,cellHeight/2))
        backSprie:addChild(listGoMenu)
        listGoBtn:setVisible(false)

        if(todayIdx==idx+1)then --是否是今天
            backSprie1:setVisible(true)
            
            if(acVo.dayInfo[idx+1]>=acVo.rewardTb.days[1])then
                listGoBtn:setVisible(false)
            else
                listGoBtn:setVisible(true)
            end
        end

        if(acVo.dayInfo[idx+1]>=acVo.rewardTb.days[1] and todayIdx>=idx+1)then --过去日子/今天 已经达到消费额
            listSign:setVisible(true)

            if(acVo.giftlog[idx+1]==0)then --未领取
                local time = 0.5
                local scale1=CCScaleTo:create(time, 1.2)
                local scale2=CCScaleTo:create(time, 0.7)
                local acArr=CCArray:create()
                acArr:addObject(scale1)
                acArr:addObject(scale2)
                local seq=CCSequence:create(acArr)
                local repeatForever=CCRepeatForever:create(seq)
                listSign:runAction(repeatForever)

                --可领取特效
                local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                lightSp:setAnchorPoint(ccp(0.5,0.5))
                lightSp:setPosition(ccp(505,cellHeight/2))
                backSprie:addChild(lightSp)
                -- 缩放
                local lightScale = (listSign:getContentSize().width+5)/lightSp:getContentSize().width
                lightSp:setScale(lightScale)
                local acRotate = CCRotateBy:create(1,90)
                local acForever = CCRepeatForever:create(acRotate)
                lightSp:runAction(acForever)

                local lightSp1 = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
                lightSp1:setAnchorPoint(ccp(0.5,0.5))
                lightSp1:setPosition(ccp(505,cellHeight/2))
                backSprie:addChild(lightSp1)
                lightSp1:setScale((listSign:getContentSize().width+5)/lightSp1:getContentSize().width)
                local acRotate1 = CCRotateBy:create(1,-90)
                local acForever1 = CCRepeatForever:create(acRotate1)
                lightSp1:runAction(acForever1)
            elseif(todayIdx~=idx+1)then
                descLb1:setColor(ccc3(165,165,165))
                descLb2:setColor(ccc3(165,165,165))
            end
        end

        if(acVo.dayInfo[idx+1]<acVo.rewardTb.days[1] and todayIdx>idx+1)then --过去日子 未达到消费额
            listSignBtn:setVisible(true)
        end

        -- if(todayIdx<idx+1)then --未到达的日子
        --     listGoBtn:setVisible(true)
        -- end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        -- print(self.tv:getRecordPoint().y)
    end
end

function acLxxfDialog:updateUI()
    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX()== true then
        yPosOffset=1136-960
    end
    local acVo=acLxxfVoApi:getAcVo()

    local timerSprite = tolua.cast(self.bgLayer:getChildByTag(101),"CCProgressTimer")
    local todayIdx = math.floor((G_getWeeTs(base.serverTime)-G_getWeeTs(acVo.st))/86400)+1
    timerSprite:setPercentage(acVo.dayInfo[todayIdx]/acVo.rewardTb.days[1]*100)
    self.progressLb1:setString(acVo.dayInfo[todayIdx].."/"..acVo.rewardTb.days[1])

    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    if(self.needSetList==true)then
        self.needSetList = false

        local firstLineY = -self.cellHeight*#acVo.dayInfo+(self.tvHeight)
        local curY = firstLineY + (todayIdx-1)*self.cellHeight
        if(curY>0)then
            curY = 0
        end
        recordPoint.y = curY
        self.tv:recoverToRecordPoint(recordPoint)
    else
        self.tv:recoverToRecordPoint(recordPoint)
    end

    self.leftBtn:setVisible(false)
    self.midBtn:setVisible(false)
    self.rightBtn:setVisible(false)

    local signCount = 0
    local maxCount = 0
    for k,v in pairs(acVo.giftlog) do
        if(k==#acVo.giftlog)then
            break
        end
        if(acVo.dayInfo[k]>=acVo.rewardTb.days[1] and todayIdx>=k)then
            signCount = signCount + 1
        else
            signCount = 0
        end
        if(signCount>maxCount)then
            maxCount = signCount
        end
    end
    -- print(maxCount)
    if(maxCount>=acVo.rewardTb.daynums and acVo.giftlog[#acVo.giftlog]==0)then -- 大奖可领取且未领取
        self.midBtn:setVisible(true)
    else
        self.leftBtn:setVisible(true)
        self.rightBtn:setVisible(true)

        if(maxCount>=acVo.rewardTb.daynums and acVo.giftlog[#acVo.giftlog]==1)then -- 大奖可领取且已领取
            self.leftBtn:setEnabled(false)
        else
            self.leftBtn:setEnabled(true)
        end
    end

    local needNums,needGems = self:getAllSignInfo()
    local leftBtnLabel=tolua.cast(self.leftBtn:getChildByTag(7),"CCLabelTTF")
    leftBtnLabel:setString(getlocal("activity_lxxf_left_btn_text",{needNums}))
    if(needNums==0 and needGems==0)then
        self.leftBtn:setEnabled(false)
    end
end

-- 返回需要补签的最小数量
function acLxxfDialog:getAllSignInfo()
    local acVo=acLxxfVoApi:getAcVo()
    local totalDays = #acVo.dayInfo --活动一共开启天数
    local maxSignDays = acVo.rewardTb.daynums --获大奖需要连续签到天数
    local todayIdx = math.floor((G_getWeeTs(base.serverTime)-G_getWeeTs(acVo.st))/86400)+1
    local curDayNum = todayIdx-1-- 今天之前的活动开启天数

    --今天是否已经完成,如果完成则加入计算
    if(acVo.dayInfo[todayIdx]>=acVo.rewardTb.days[1])then
        curDayNum = curDayNum + 1
    end

    -- 今天如果小于最大连签数则补签所有未补签的天数
    if(todayIdx<=maxSignDays)then
        local needNums,needGems = 0,0
        for i=1,curDayNum do
            if(acVo.dayInfo[i]<acVo.rewardTb.days[1])then
                needNums = needNums + 1 
                if(acVo.count+1>#acVo.supply)then
                    needGems = needGems + acVo.supply[#acVo.supply]
                else
                    needGems = needGems + acVo.supply[acVo.count+1+needNums]
                end 
            end
        end
        return needNums,needGems
    end

    local result = {} -- 索引为开始位置,值为开始位置到"获大奖需要连续签到天数"位置,每组需要补签的天数
    local signResultSize = curDayNum-(maxSignDays-1) -- 到今天前一天需要计算的补签组数

    -- print(totalDays,maxSignDays,curDayNum,signResultSize)
    for i=1,signResultSize do
        result[i] = 0
        -- print("------",i)
        for j=1,maxSignDays do
            local curIdx = j+(i-1) --当前实际索引
            -- print(curIdx)
            if(acVo.dayInfo[curIdx]<acVo.rewardTb.days[1])then
                result[i] = result[i]+1
            end
        end
    end
    -- print_r(result)

    local minSignNum = maxSignDays -- 需要补签数最少的组的补签数量
    local minSignGroup = 1 -- 需要补签数最少的组
    for k,v in pairs(result) do
        if(v<minSignNum)then
            minSignGroup = k
            minSignNum = v
        end
    end
    -- print(minSignGroup)

    if(next(result)==nil)then
        return 0,0
    end

    local needGems = 0
    for i=1,result[minSignGroup] do
        if(acVo.count+i>#acVo.supply)then
            needGems = needGems + acVo.supply[#acVo.supply]
        else
            needGems = needGems + acVo.supply[acVo.count+i]
        end 
    end
    -- print(needGems)

    return result[minSignGroup],needGems
end

function acLxxfDialog:tick()
    if acLxxfVoApi:isEnd()==true then
        self:close()
        do return end 
    end
end
function acLxxfDialog:dispose()
    if self.bgLayer then
        self.needSetList = true
        self.cellHeight = 0
        self.tvHeight = 0
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end