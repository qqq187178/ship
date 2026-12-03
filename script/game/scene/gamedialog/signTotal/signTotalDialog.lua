signTotalDialog=commonDialog:new()

function signTotalDialog:new()
    local nc=commonDialog:new()
    setmetatable(nc,self)
    self.__index=self

	self.topBg=nil
	self.supplementBtn=nil
    spriteController:addPlist("public/signTotal/signTotalImage.plist")
    spriteController:addTexture("public/signTotal/signTotalImage.pvr.ccz")
    return nc
end

--设置对话框里的tableView
function signTotalDialog:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/signTotal/sign_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,0))
    topBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-topBg:getContentSize().height-90))
    self.bgLayer:addChild(topBg)
    self.topBg = topBg

	local function tipTouch()
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("signTotal_tip4")," ",getlocal("signTotal_tip3")," ",getlocal("signTotal_tip2")," ",getlocal("signTotal_tip1")," "},G_t5,nil)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local tipItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",tipTouch,11,nil,nil)
    tipItem:setScale(0.8)
    local tipMenu = CCMenu:createWithItem(tipItem)
    tipMenu:setPosition(ccp(topBg:getContentSize().width-tipItem:getContentSize().width*0.5,topBg:getContentSize().height-tipItem:getContentSize().height*0.5))
    tipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    topBg:addChild(tipMenu)

    local bgWidth=topBg:getContentSize().width
	local bgHeight=topBg:getContentSize().height
	local pox1,poy1=20,bgHeight/2
	local barWidth=499

 	local barBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    barBgSp:setContentSize(CCSizeMake(barWidth,barBgSp:getContentSize().height))
    barBgSp:setPosition(ccp(bgWidth*0.5,poy1))
    topBg:addChild(barBgSp)

	local per=signTotalVoApi:getSignDayPer()
	AddProgramTimer(topBg,ccp(bgWidth/2,poy1),11,12,"","sign_barYellow.png","sign_barYellow.png",13,1,1,nil,nil,1)
    
    local timerSpriteLv=tolua.cast(topBg:getChildByTag(11),"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    local timerSpriteBg=tolua.cast(topBg:getChildByTag(13),"CCSprite")
    timerSpriteBg:setVisible(false)

    local lightSp = CCSprite:createWithSpriteFrameName("sign_light.png")
    lightSp:setAnchorPoint(ccp(0.5,0.5))
    topBg:addChild(lightSp,2)
    lightSp:setPosition(57+499*per*0.01,poy1)
    lightSp:setTag(15)

	local daysLb=GetTTFLabel(getlocal("signTotal_days",{signTotalVoApi:getSignTotalDays()}),G_t5)
	daysLb:setAnchorPoint(ccp(1,0.5))
	daysLb:setPosition(ccp(bgWidth-10,20))
	topBg:addChild(daysLb)
    daysLb:setTag(20)
    daysLb:setColor(G_ColorYellow2)

	local cdLb=GetTTFLabelWrap(getlocal("signTotal_cd",{signTotalVoApi:getLastTime()}),G_t5,CCSizeMake(bgWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	cdLb:setAnchorPoint(ccp(0.5,0.5))
	cdLb:setPosition(ccp(bgWidth/2,bgHeight-20))
	topBg:addChild(cdLb)
    cdLb:setTag(21)
	
    local boxBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    boxBgSp:setContentSize(CCSizeMake(topBg:getContentSize().width,100))
    boxBgSp:setPosition(ccp(topBg:getContentSize().width*0.5,poy1+15))
    topBg:addChild(boxBgSp,3)
    boxBgSp:setOpacity(100)
    boxBgSp:setTag(10)

	local nodeNum=signTotalVoApi:getBigRewardNum()
    local spaceW = barWidth / (nodeNum-1)
    local px,py = (topBg:getContentSize().width - barWidth)*0.5,poy1+5
    local py2 = 50
    for i=1,nodeNum do
        local bigCfg = signTotalVoApi:getBigRewardCfgByIndex(i)
        if bigCfg then
    		local numLb=GetTTFLabel(getlocal("signDayNum",{bigCfg.daysNeed}),G_t5)
    		numLb:setPosition(ccp(px,py-55))
    		topBg:addChild(numLb)
            px = px + spaceW
        end
	end
        
    local bgY = topBg:getPositionY() - 10
    local tvY = 160
    local bgH = bgY - tvY + 5

    self.panelLineBg:setContentSize(CCSizeMake(topBg:getContentSize().width,bgH))
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth* 0.5,bgY))

	local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(topBg:getContentSize().width,bgH-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp((G_VisibleSizeWidth-topBg:getContentSize().width)*0.5,tvY))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(0)

    local supplementDayLb=GetTTFLabelWrap(getlocal("signTotal_supplement",{signTotalVoApi:getSupplementDays()}),G_t5,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    supplementDayLb:setAnchorPoint(ccp(0.5,0))
    supplementDayLb:setPosition(ccp(G_VisibleSizeWidth*0.5,100))
    self.bgLayer:addChild(supplementDayLb)
    supplementDayLb:setTag(22)

	local function supplementHandler(tag,object)
		if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if signTotalVoApi:isTodaySign() == false then
            local function signCallback()
                self:update()
            end
            signTotalVoApi:sign(signCallback)
            do return end
        end
        local function supplementCallBack()
            self:update()
        end
        local function gotoSupplement()
            signTotalVoApi:supplement(supplementCallBack)
        end
        local costGems = signTotalVoApi:getSupplementCost()
        if costGems>playerVoApi:getGems() then --金币不足
            GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+1,costGems)
        else 
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoSupplement,getlocal("dialog_title_prompt"),getlocal("signTotal_supplement_remind",{costGems}),nil,self.layerNum+1)
	    end
    end
	self.supplementBtn=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",supplementHandler,1,getlocal("signTotal_supplementBtn"),G_t8,101)
    self.supplementBtn:setAnchorPoint(ccp(0.5,0.5))
    local supplementMenu=CCMenu:createWithItem(self.supplementBtn)
    supplementMenu:setPosition(ccp(G_VisibleSizeWidth*0.5,60))
    supplementMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(supplementMenu)
    
    self:update()
    self:resetForbidLayer()

    if signTotalVoApi:checkIfHadHeFuReward() == true then
        signTotalVoApi:showHeFuSDialog(self.layerNum+1)
    end

    local function listener(event,data)
        self:update()
    end
    self.resetListener = listener
    eventDispatcher:addEventListener("signTotal.refresh",self.resetListener)
end

--顶部和底部的遮挡层
function signTotalDialog:resetForbidLayer()
    -- self.bottomforbidSp:setVisible(true)
    -- self.topforbidSp:setVisible(true)
    if(self.tv~=nil)then
        local tvX,tvY=self.tv:getPosition()
        local topY=tvY+self.tv:getViewSize().height
        local topHeight=G_VisibleSizeHeight-topY
        self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,topHeight))
        self.topforbidSp:setPosition(0,topY)
     
        self.bottomforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,tvY))
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function signTotalDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local days = signTotalVoApi:getCfgDays()
        if days > 0 then
            return math.ceil(days/5)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(614,125)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cfgIndex,cfg
        local MAX = 5
        local days = signTotalVoApi:getCfgDays()
        if days > 0 then
            if idx+1 ==  math.ceil(days/5) then
               MAX = days - idx * 5
            end
        end
        local todayIndex = signTotalVoApi:getTodayDayIndex()
        local iconW = (614)/5
        local cellH = 125
        local startX = 0
        local iconSize = 80
        for i=1,MAX do
            cfgIndex = idx * 5 + i
            --此条活动配置
            cfg = signTotalVoApi:getCfgByDay(cfgIndex)

            if cfg and cfg.r then
                local reward = FormatItem(cfg.r)
                local function clickIcon(cfgIndex2)
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        return true
                    end
                    return false
                end
                local showItem
                for k,v in pairs(reward) do
                    if v then
                        showItem = v
                    end
                end
                local iconBg,indexColor
                if cfg.vip then
                    iconBg = CCSprite:createWithSpriteFrameName("sign_boxGold.png")
                    indexColor = ccc3(119,54,18)
                else
                    iconBg = CCSprite:createWithSpriteFrameName("sign_boxBlue.png")
                    indexColor = ccc3(0,97,125)
                end
                iconBg:setAnchorPoint(ccp(0.5,1))
                iconBg:setPosition(startX+(i-1)*iconW+iconW/2,cellH)
                cell:addChild(iconBg)

                local indexLb = GetTTFLabel(tostring(cfgIndex),18)
                indexLb:setAnchorPoint(ccp(0.5,0.5))
                indexLb:setPosition(ccp(13,iconBg:getContentSize().height-13))
                iconBg:addChild(indexLb)
                indexLb:setColor(indexColor)

                local icon =  G_getItemIcon(showItem,iconSize,true,self.layerNum,clickIcon,self.tv,nil,nil,cfgIndex)
                icon:ignoreAnchorPointForPosition(false)
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setIsSallow(false)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setPosition(getCenterPoint(iconBg))
                iconBg:addChild(icon)
                
                local numLb = GetTTFLabel(FormatNumber(showItem.num),G_t5)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(icon:getPositionX()+iconSize/2 - 5,icon:getPositionY()-iconSize/2 +5)
                iconBg:addChild(numLb)

                if cfg.vip then
                    local vipBg = CCSprite:createWithSpriteFrameName("sign_vipBg.png")
                    vipBg:setAnchorPoint(ccp(1,0))
                    vipBg:setPosition(iconBg:getContentSize().width,0)
                    iconBg:addChild(vipBg)
                    
                    local doubleLb=GetTTFLabel("x"..cfg.mul,18)
                    doubleLb:setAnchorPoint(ccp(1,0.5))
                    doubleLb:setPosition(vipBg:getContentSize().width-5,vipBg:getContentSize().height/2)
                    vipBg:addChild(doubleLb)
                    doubleLb:setColor(G_ColorYellow2)

                    local vipSp = CCSprite:createWithSpriteFrameName("Vip"..cfg.vip..".png")
                    vipSp:setAnchorPoint(ccp(1,0.5))
                    vipSp:setPosition(vipBg:getContentSize().width-doubleLb:getContentSize().width-10,vipBg:getContentSize().height/2)
                    vipBg:addChild(vipSp)
                    vipSp:setScale(0.8)
                end
                
                if cfgIndex == todayIndex then--当天
                    if signTotalVoApi:isTodaySign() == true then -- 已领取
                        local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
                        mask:setContentSize(CCSizeMake(iconBg:getContentSize().width,iconBg:getContentSize().height))
                        mask:setOpacity(130)
                        mask:setPosition(getCenterPoint(iconBg))
                        iconBg:addChild(mask)

                        local rightIcon=CCSprite:createWithSpriteFrameName("sign_success.png")
                        rightIcon:setAnchorPoint(ccp(1,0))
                        rightIcon:setPosition(ccp(iconBg:getContentSize().width,0))
                        iconBg:addChild(rightIcon)
                    else
                        self:addRectFlicker(iconBg,1,1)
                    end 
                elseif cfgIndex < todayIndex then
                    local mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
                    mask:setContentSize(CCSizeMake(iconBg:getContentSize().width,iconBg:getContentSize().height))
                    mask:setOpacity(130)
                    mask:setPosition(getCenterPoint(iconBg))
                    iconBg:addChild(mask)

                    local rightIcon=CCSprite:createWithSpriteFrameName("sign_success.png")
                    rightIcon:setAnchorPoint(ccp(1,0))
                    rightIcon:setPosition(ccp(iconBg:getContentSize().width,0))
                    iconBg:addChild(rightIcon)
                else
                    local supplementDays = signTotalVoApi:getSupplementDays()
                    if cfgIndex <= todayIndex + supplementDays then
                        local rightIcon=CCSprite:createWithSpriteFrameName("sign_supplement.png")
                        rightIcon:setAnchorPoint(ccp(1,0))
                        rightIcon:setPosition(ccp(iconBg:getContentSize().width,0))
                        iconBg:addChild(rightIcon)
                    end
                end
            end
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

function signTotalDialog:updateBigReward()
    if self.topBg then
        local boxBgSp = tolua.cast(self.topBg:getChildByTag(10),"LuaCCScale9Sprite")
        if boxBgSp then
            boxBgSp:removeAllChildrenWithCleanup(true)
            local nodeNum=signTotalVoApi:getBigRewardNum()
            local barWidth = 499
            local spaceW = barWidth / (nodeNum-1)
            local px = (self.topBg:getContentSize().width - barWidth)*0.5
            local py2 = 50
            for i=1,nodeNum do
                local bigCfg = signTotalVoApi:getBigRewardCfgByIndex(i)
                if bigCfg then
                    -- 是否已经领取过
                    local isReward=signTotalVoApi:checkIfGetBigReward(i)

                    local function clickBoxHandler(object, name, tag)
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        local sDialog
                        local function getRewardBack()
                            self:updateBigReward()
                        end

                        local function rewardPointCallback()
                            if sDialog then
                                sDialog:close()
                                sDialog = nil
                            end            
                        end
                        if signTotalVoApi:checkIfGetBigReward(tag) == false and  signTotalVoApi:checkIfCanGetBigReward(tag) == true then
                            signTotalVoApi:getBigReward(tag,getRewardBack)
                        else
                            sDialog = signTotalVoApi:showRewardSDialog(tag,self.layerNum+1,rewardPointCallback)
                        end 
                    end
                    local boxStr="sign_box_"..i
                    if isReward==true then
                        boxStr=boxStr.."_1"
                    else
                        boxStr=boxStr.."_0"
                    end
                    local boxSp=LuaCCSprite:createWithSpriteFrameName(boxStr..".png",clickBoxHandler)
                    boxSp:setAnchorPoint(ccp(0.5,0.5))
                    boxSp:setTouchPriority(-(self.layerNum-1)*20-6)
                    boxSp:setPosition(ccp(px,py2))
                    boxBgSp:addChild(boxSp,3)
                    boxSp:setTag(i)
                    boxSp:setScale(0.8)
                    
                    if isReward==false then
                        if signTotalVoApi:getSignTotalDays() >= bigCfg.daysNeed then
                            local pzFrameName="signTotal_light0.png"
                            local flickerSp=CCSprite:createWithSpriteFrameName(pzFrameName)
                            local pzArr=CCArray:create()
                            for kk=0,9 do
                                local nameStr="signTotal_light"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                if frame then
                                    pzArr:addObject(frame)
                                end
                            end
                            local animation=CCAnimation:createWithSpriteFrames(pzArr)
                            animation:setDelayPerUnit(0.08)
                            local animate=CCAnimate:create(animation)
                            flickerSp:setAnchorPoint(ccp(0.5,0.5))
                            flickerSp:setPosition(ccp(px+3,py2))
                            -- local blendFunc=ccBlendFunc:new()
                            -- blendFunc.src=GL_ONE
                            -- blendFunc.dst=GL_ONE
                            -- flickerSp:setBlendFunc(blendFunc)
                            boxBgSp:addChild(flickerSp,1)
                            local repeatForever=CCRepeatForever:create(animate)
                            flickerSp:runAction(repeatForever)


                            local fadeIn = CCFadeTo:create(0.33,255)
                            local fadeOut = CCFadeTo:create(0.33,200)
                            local delay = CCDelayTime:create(0.24)
                            local fadeArr=CCArray:create()
                            fadeArr:addObject(fadeIn)
                            fadeArr:addObject(delay)
                            fadeArr:addObject(fadeOut)
                            local fadeSeq = CCSequence:create(fadeArr)
                            boxSp:setOpacity(0)
                            boxSp:runAction(CCRepeatForever:create(fadeSeq))
                        elseif bigCfg.showItem then
                            local showSp = CCSprite:createWithSpriteFrameName("sign_pointIcon.png")
                            showSp:setAnchorPoint(ccp(0.5,0))
                            showSp:setPosition(ccp(boxSp:getContentSize().width*0.5,boxSp:getContentSize().height*0.5))
                            boxSp:addChild(showSp)

                            local awardTab = FormatItem(bigCfg.showItem)[1]
                            local rewardIcon = G_getItemIcon(awardTab,showSp:getContentSize().width-14)
                            rewardIcon:setAnchorPoint(ccp(0.5,1))
                            rewardIcon:setPosition(showSp:getContentSize().width*0.5,showSp:getContentSize().height-5)
                            showSp:addChild(rewardIcon,-1)


                            local flickerSp = CCSprite:createWithSpriteFrameName("signTotal_tubiao0.png")
                            flickerSp:setAnchorPoint(ccp(0.5,0.5))
                            flickerSp:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5+6))
                            showSp:addChild(flickerSp)
                            flickerSp:setTag(11)
                            
                            
                            local flickerSp2=CCSprite:createWithSpriteFrameName("signTotal_re0.png")
                            flickerSp2:setAnchorPoint(ccp(0.5,0.5))
                            flickerSp2:setPosition(ccp(showSp:getContentSize().width*0.5,showSp:getContentSize().height*0.5))
                            showSp:addChild(flickerSp2)
                            flickerSp2:setTag(22)

                            showSp:setScale(0.33)
                            flickerSp:setOpacity(0)
                            flickerSp2:setOpacity(0)

                            local function playAc3(spIcon)
                                spIcon:setScale(0.33)
                                local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
                                if flickerSp then
                                    flickerSp:setOpacity(0)
                                end
                                local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
                                if flickerSp2 then
                                    flickerSp2:setOpacity(0)
                                end
                            end
                            local function playAc2(spIcon)
                                local flickerSp = tolua.cast(spIcon:getChildByTag(11),"CCSprite")
                                if flickerSp then
                                    flickerSp:stopAllActions()
                                end
                                local flickerSp2 = tolua.cast(spIcon:getChildByTag(22),"CCSprite")
                                if flickerSp2 then
                                    flickerSp2:stopAllActions()
                                end

                                local pzArr=CCArray:create()
                                for kk=0,10 do
                                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_tubiao"..kk..".png")
                                    if frame then
                                        pzArr:addObject(frame)
                                    end
                                end
                                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                                animation:setDelayPerUnit(0.08)


                                local pzArr2=CCArray:create()
                                for kk=0,9 do
                                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("signTotal_re"..kk..".png")
                                    if frame then
                                        pzArr2:addObject(frame)
                                    end
                                end
                                local animation2=CCAnimation:createWithSpriteFrames(pzArr2)
                                animation2:setDelayPerUnit(0.08)
                                flickerSp:setOpacity(255)
                                flickerSp2:setOpacity(255)
                                flickerSp:runAction(CCAnimate:create(animation))
                                flickerSp2:runAction(CCAnimate:create(animation2))
                            end
                            local scaleTo1 = CCScaleTo:create(0.25,1.2)
                            local delay = CCDelayTime:create(0.5)
                            local scaleArr=CCArray:create()
                            scaleArr:addObject(scaleTo1)
                            scaleArr:addObject(delay)
                            local scaleSeq = CCSequence:create(scaleArr)

                            local rotate1=CCRotateTo:create(0.25, 11)
                            local rotate2 = CCRotateTo:create(0.25,-11)
                            local rotate3=CCRotateTo:create(0.25, 0)
                            local rotateArr=CCArray:create()
                            rotateArr:addObject(rotate1)
                            rotateArr:addObject(rotate2)
                            rotateArr:addObject(rotate3)
                            local rotateSeq = CCSequence:create(rotateArr)
                            
                            local spawnArr = CCArray:create()
                            spawnArr:addObject(scaleSeq)
                            spawnArr:addObject(rotateSeq)
                            local spawn=CCSpawn:create(spawnArr)
                            local seqArr=CCArray:create()
                            seqArr:addObject(spawn)
                            seqArr:addObject(CCCallFuncN:create(playAc2))
                            seqArr:addObject(CCDelayTime:create(1))
                            seqArr:addObject(CCCallFuncN:create(playAc3))

                            local seq = CCSequence:create(seqArr)
                            showSp:runAction(CCRepeatForever:create(seq))
                        end
                    end

                    px = px + spaceW
                end
            end
        end
    end
end

function signTotalDialog:update()
    if self.topBg then
        local per = signTotalVoApi:getSignDayPer()
        local lightSp = tolua.cast(self.topBg:getChildByTag(15),"CCSprite")
        local newPosX = 57+499*per*0.01
        if lightSp and lightSp:getPositionX() ~= newPosX then
            lightSp:setPositionX(newPosX)
        end

        local timerSpriteLv=tolua.cast(self.topBg:getChildByTag(11),"CCProgressTimer")
        if timerSpriteLv then
            timerSpriteLv:setPercentage(per)
        end
        local daysLb = tolua.cast(self.topBg:getChildByTag(20),"CCLabelTTF")
        if daysLb then
            daysLb:setString(getlocal("signTotal_days",{signTotalVoApi:getSignTotalDays()}))
        end
        
        if self.supplementBtn then
            local btnLb = tolua.cast(self.supplementBtn:getChildByTag(101),"CCLabelTTF")
            local supplementDayLb = tolua.cast(self.bgLayer:getChildByTag(22),"CCLabelTTF")
            if signTotalVoApi:isTodaySign() == true then
                local days = signTotalVoApi:getSupplementDays()
                if days > 0 then
                    self.supplementBtn:setEnabled(true)
                    self.supplementBtn:setPosition(ccp(0,0))
                    btnLb:setString(getlocal("signTotal_supplementBtn"))
                    supplementDayLb:setString(getlocal("signTotal_supplement",{days}))
                    supplementDayLb:setVisible(true)
                else
                    btnLb:setString(getlocal("activity_sdrl_tab1_signed_btn"))
                    self.supplementBtn:setEnabled(false)
                    self.supplementBtn:setPosition(ccp(0,20))
                    supplementDayLb:setVisible(false)
                end
            else
                btnLb:setString(getlocal("signBtn"))
                self.supplementBtn:setEnabled(true)
                self.supplementBtn:setPosition(ccp(0,20))
                supplementDayLb:setVisible(false)
            end
        end
        self:updateBigReward()
    end
    if self.tv then
        self.tv:reloadData()
        local days = signTotalVoApi:getCfgDays()
        if days then
            local maxLen = math.ceil(days/5)
            local itemH = 125
            if itemH * maxLen > self.tv:getContentSize().height then
                local todayIndex = signTotalVoApi:getTodayDayIndex()
                if todayIndex then
                    local posIndex = math.ceil(todayIndex/5)
                    local hang = self.tv:getViewSize().height - itemH * maxLen + itemH * (posIndex-1)
                    if hang > 0 then
                        hang = 0
                    end
                    local recordPoint = self.tv:getRecordPoint()
                    recordPoint.y = hang
                    self.tv:recoverToRecordPoint(recordPoint)
                end
            end
        end
    end
end

function signTotalDialog:addRectFlicker(parentBg,scaleX,scaleY,flickerPos,lnum)
    if parentBg then
        local m_iconScaleX,m_iconScaleY=scaleX,scaleY
        local pzFrameName="signTotal_rect0.png"
        local flickerSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        for kk=0,9 do
            local nameStr="signTotal_rect"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.08)
        local animate=CCAnimate:create(animation)
        flickerSp:setAnchorPoint(ccp(0.5,0.5))
        if m_iconScaleX~=nil then
            flickerSp:setScaleX(m_iconScaleX)
        end
        if m_iconScaleY~=nil then
            flickerSp:setScaleY(m_iconScaleY)
        end
        flickerSp:setPosition(ccp(parentBg:getContentSize().width/2,parentBg:getContentSize().height/2))
        flickerSp:setTag(10101)
        if lnum==nil then
            lnum=5
        end
        -- local blendFunc=ccBlendFunc:new()
        -- blendFunc.src=GL_ONE
        -- blendFunc.dst=GL_ONE
        -- flickerSp:setBlendFunc(blendFunc)
        parentBg:addChild(flickerSp,lnum)
        local repeatForever=CCRepeatForever:create(animate)
        flickerSp:runAction(repeatForever)
        return flickerSp
    end
end

--用户处理特殊需求,没有可以不写此方法
function signTotalDialog:doUserHandler()
end

function signTotalDialog:tick()
    if self and self.topBg then
        local cdLb = self.topBg:getChildByTag(21)
        if cdLb then
            cdLb = tolua.cast(cdLb,"CCLabelTTF")
            if cdLb then
                cdLb:setString(getlocal("signTotal_cd",{signTotalVoApi:getLastTime()}))
            end
        end
    end
end

function signTotalDialog:dispose()
    if self.resetListener then
        eventDispatcher:removeEventListener("signTotal.refresh",self.resetListener)
        self.resetListener = nil
    end
    spriteController:removePlist("public/signTotal/signTotalImage.plist")
    spriteController:removeTexture("public/signTotal/signTotalImage.pvr.ccz")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/signTotal/sign_bg.jpg")
	self.topBg=nil
	self.supplementBtn=nil
    self=nil
end




