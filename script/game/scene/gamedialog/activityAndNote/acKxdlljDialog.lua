--可选登录领奖
acKxdlljDialog=commonDialog:new()

function acKxdlljDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.boxSp = nil

    spriteController:addPlist("public/acKxdllj/acKxdllj.plist")
    spriteController:addTexture("public/acKxdllj/acKxdllj.png")

    spriteController:addPlist("public/signTotal/signTotalImage.plist")
    spriteController:addTexture("public/signTotal/signTotalImage.pvr.ccz")

    spriteController:addPlist("public/acKxdlljV2/acKxdlljV2.plist")
    spriteController:addTexture("public/acKxdlljV2/acKxdlljV2.pvr.ccz")

    spriteController:addPlist("public/acKxdlljV2/acKxdlljV3.plist")
    spriteController:addTexture("public/acKxdlljV2/acKxdlljV3.pvr.ccz")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinister.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon3.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon4.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon5.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinisterIcon6.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroministerEff1.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroministerEff2.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)


    return nc
end

function acKxdlljDialog:initDialog(layerNum)
    self.version = acKxdlljVoApi:getVersion()
    local acVo = acKxdlljVoApi:getAcVo()
    local itemSize,itemSpace = 85,4
    local glowScale = 1.1
    if self.version == 3 then
        itemSize,itemSpace = 72,6
        self.versionX = 85
        self.versionY = 28
        glowScale = 1.1
    else
        self.versionX = 85/2+10
        self.versionY = 5
        if #acVo.acCfg.dailyReward == 5 then
            self.versionX = 90 + 85/2+10
            self.versionY = 5
        end
    end

    if(self.bgLayer == nil)then
        return
    end
    self.layerNum = layerNum
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- 界面关闭
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local function nilFunc()
    end

    self.bgLayer:setOpacity(0)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    self.bgLayer:addChild(touchDialogBg)

    -- 背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = CCSprite:create("public/acKxdllj/bg_acDwqtlMain.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight/2))
    bgSp:setScaleX(G_VisibleSizeWidth/bgSp:getContentSize().width)
    bgSp:setScaleY(G_VisibleSizeHeight/bgSp:getContentSize().height)
    self.bgLayer:addChild(bgSp)

    -- 人物背景
    if self.version == 1 then
        self.heroBgSp = G_addSp_noPlist(self.bgLayer, "public/acKxdllj/bg_acDwqtlContent.png", ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight * 0.55), {anchorCcp=ccp(0.5, 0.5)})
    else
        self.heroBgSp = G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight * 0.55), "bg_acDwqtlContent_v"..self.version..".png", {anchorCcp=ccp(0.5, 0.5)})
    end

    local bgContentSize = self.heroBgSp:getContentSize()

    -- 下面的活动结束倒计时
    local timeStr = self:getLastTime()
    -- local lbTime=GetTTFLabel(timeStr,18)
	-- lbTime:setPosition(ccp(bgContentSize.width/2, 0+self.versionY))
    -- lbTime:setColor(ccc3(253,116,84))
    -- lbTime:setHorizontalAlignment(kCCTextAlignmentRight)
    -- lbTime:setVerticalAlignment(kCCVerticalTextAlignmentBottom)
    -- lbTime:setAnchorPoint(ccp(1, 0))
    -- lbTime:setTag(21)

    local lbTimeDesc=GetTTFLabel(getlocal("ac_kxdllj_lb2", {timeStr}),18)
	lbTimeDesc:setPosition(ccp(bgContentSize.width/2 + 5, 0+self.versionY))
    lbTimeDesc:setColor(G_ColorWhite)
    lbTimeDesc:setHorizontalAlignment(kCCTextAlignmentLeft)
    lbTimeDesc:setVerticalAlignment(kCCVerticalTextAlignmentBottom)
    lbTimeDesc:setAnchorPoint(ccp(0.5, 0))
    lbTimeDesc:setTag(21)

    -- self.heroBgSp:addChild(lbTime)
    self.heroBgSp:addChild(lbTimeDesc)

    -- 防止点到这个区域把界面关了
    self.touchBlockBottom = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    self.touchBlockBottom:setTouchPriority(-(self.layerNum - 1)*20-2)
    self.touchBlockBottom:setContentSize(CCSizeMake(bgContentSize.width, bgContentSize.height - 60))
    self.touchBlockBottom:setPosition(bgContentSize.width/2, 0)
    self.touchBlockBottom:setAnchorPoint(ccp(0.5, 0))
    self.touchBlockBottom:setOpacity(0)

    local touchBottomSize = self.touchBlockBottom:getContentSize()

    -- 内政官的配置
    local heroTb = acKxdlljVoApi:getHeroRewards()

    -- 两个内政官的点击区域
    if self.version == 1 then
        for j=1, 2 do
            local heroCfg = heroTb[j]
    
            local function heroInfoShow()
                require "luascript/script/game/scene/gamedialog/activityAndNote/acKxdlljHeroInfoDialog"
                local sd=acKxdlljHeroInfoDialog:new(self.layerNum+1, j, heroCfg)
                local heroInfoDialog=sd:init()
                sceneGame:addChild(heroInfoDialog,self.layerNum+1)
            end 
    
            local heroTouch = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),heroInfoShow)
            heroTouch:setTouchPriority(-(self.layerNum - 1)*20-3)
            heroTouch:setContentSize(CCSizeMake(bgContentSize.width/2, touchBottomSize.height - 170))
            heroTouch:setPosition((j-1)*(bgContentSize.width/2), touchBottomSize.height)
            heroTouch:setAnchorPoint(ccp(0, 1))
            heroTouch:setOpacity(0)
    
            local heroTouchContentSize = heroTouch:getContentSize()
    
            -- 内政官名字背景
            local heroNameBg = CCSprite:createWithSpriteFrameName("bg_text_name.png")
            if j == 1 then
                heroNameBg:setAnchorPoint(ccp(0, 0))
                heroNameBg:setPosition(10, heroTouchContentSize.height * 0.4)
            elseif j == 2 then
                heroNameBg:setAnchorPoint(ccp(1, 0))
                heroNameBg:setPosition(heroTouchContentSize.width - 10, heroTouchContentSize.height * 0.15)
            end
            -- 内政官名字
            local lbHeroName=GetTTFLabel(getlocal(heroCfg.name), 18)
            lbHeroName:setPosition(ccp(heroNameBg:getContentSize().width/2, heroNameBg:getContentSize().height/2))
            lbHeroName:setColor(G_ColorWhite)
            heroNameBg:addChild(lbHeroName)
    
            heroTouch:addChild(heroNameBg)
    
            self.touchBlockBottom:addChild(heroTouch)
        end
    end

    if self.version == 3 then
        local rBg = G_addSp(self.heroBgSp, ccp(545,350), "acKxdlljV3_nameBg1.png", {anchorCcp=ccp(0.5,0.5), childNum=2, scale=1.0})
        G_addLb(rBg, getCenterPoint(rBg), getlocal("ac_kxdllj_r1_v3"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(255,246,136)})

        local lBg = G_addSp(self.heroBgSp, ccp(145,500), "acKxdlljV3_nameBg2.png", {anchorCcp=ccp(0.5,0.5), childNum=2, scale=1.0})
        G_addLb(lBg, getCenterPoint(lBg), getlocal("ac_kxdllj_r2_v3"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5),fColor=ccc3(255,246,136)})

    end

    -- 奖励箱子
    -- 箱子后面的动画
    local pzFrameName="signTotal_light0.png"
    local flickerSp=CCSprite:createWithSpriteFrameName(pzFrameName)
    flickerSp:setAnchorPoint(ccp(0.5, 0.5))
    if self.version == 3 then
        flickerSp:setPosition(ccp(touchBottomSize.width-60, 225))
    else
        flickerSp:setPosition(ccp(touchBottomSize.width/2 + 5, 225))
    end
    flickerSp:setScale(1.6)
    flickerSp:setTag(22)
    flickerSp:setVisible(false)
    self.touchBlockBottom:addChild(flickerSp)

    local function boxTouch()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKxdlljRewardInfoDialog"
        local sd=acKxdlljRewardInfoDialog:new(self.layerNum+1)
        local dialog=sd:init()
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local function emptyFun()
        
    end

    local selectRewardCanGet = acKxdlljVoApi:checkSelectRewardCanGet()

    local rewardBoxCanGet
    if self.version == 3 then
        rewardBoxCanGet = CCSprite:createWithSpriteFrameName("acKxdlljV3_box.png")
    else
        rewardBoxCanGet = CCSprite:createWithSpriteFrameName("ac_kxdljl_boxCanGet.png")
    end
    local rewardTouch = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),boxTouch)
    rewardTouch:setTouchPriority(-(self.layerNum - 1)*20-4)
    rewardTouch:setContentSize(CCSizeMake(rewardBoxCanGet:getContentSize().width, rewardBoxCanGet:getContentSize().height))
    if self.version == 3 then
        rewardTouch:setPosition(touchBottomSize.width-60, 180)
    else
        rewardTouch:setPosition(touchBottomSize.width/2 + 5, 180)
    end
    rewardTouch:setAnchorPoint(ccp(0.5, 0))
    rewardTouch:setOpacity(0)
    self.touchBlockBottom:addChild(rewardTouch)

    -- 奖励箱子的描述
    local acVo = acKxdlljVoApi:getAcVo()
    -- local lbBoxDescStr = "ac_kxdllj_lb3"
    -- if self.version == 2 then
    --     lbBoxDescStr = "ac_kxdllj_lb3_v2"
    -- end
    local lbBoxDescStr = "ac_kxdllj_lb3_v"..acVo.acCfg.descType
    
    local paramlb = 0
    if acVo and acVo.acCfg then
        paramlb = acVo.acCfg.chooseNums
    end
    local lbSize
    if self.version == 3 then
        lbSize = CCSizeMake(430,0)
    else
        lbSize = CCSizeMake(self.touchBlockBottom:getContentSize().width-20,0)
    end
    local lbBoxDesc = GetTTFLabelWrap(getlocal(lbBoxDescStr,{paramlb}),G_getLS(20,18),lbSize,kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    if self.version == 3 then
        lbBoxDesc:setPosition(ccp(bgContentSize.width/2-100, 142+self.versionY+self.versionY))
    else
        lbBoxDesc:setPosition(ccp(bgContentSize.width/2, 150+self.versionY+self.versionY))
    end
    lbBoxDesc:setColor(ccc3(254, 255, 161))
    lbBoxDesc:setAnchorPoint(ccp(0.5, 0.5))
    self.touchBlockBottom:addChild(lbBoxDesc,2)
    if self.version == 2 then
        local lbBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_kxdljl_textBg1.png",CCRect(40, 10, 1, 1),emptyFun)
        lbBg:setContentSize(CCSizeMake(470, 25))
        lbBg:setPosition(bgContentSize.width/2, 150)
        lbBg:setAnchorPoint(ccp(0.5, 0))
        self.touchBlockBottom:addChild(lbBg,1)
        lbBoxDesc:setColor(ccc3(0, 0, 0))
    end
    
    -- 七天的奖励内容
    self.iconScaleTb = {}
    for i=1,7 do
        local rewardcfg = acKxdlljVoApi:getRewards(i)
        local award=FormatItem(rewardcfg,nil,true)
        for k,v in pairs(award) do
            -- 每日奖励领取回调
            local function getDailyRewardCallBack()
                local canReward = acKxdlljVoApi:checkDailyRewardCanGet(i)
                local itemIcon = self.touchBlockBottom:getChildByTag(i)
                if itemIcon ~= nil then
                    if canReward then
                        G_addRectFlicker(itemIcon,glowScale/self.iconScaleTb[i],glowScale/self.iconScaleTb[i])
                    else
                        G_removeFlicker(itemIcon)
                    end
                end

                -- 刷新内政官数据
                heroMinisterVoApi:getInitData()
                -- 刷新箱子状态
                self:refreshBigReward()

                local hasGotStatus = acKxdlljVoApi:checkCanGet(i)
                local maskBg = itemIcon:getChildByTag(30 + i)
                local lbGot = itemIcon:getChildByTag(40 + i)
                if maskBg ~= nil and lbGot ~= nil then
                    maskBg:setVisible(hasGotStatus)
                    lbGot:setVisible(hasGotStatus)
                end

            end
            local function clickIcon(parm)
                PlayEffect(audioCfg.mouseClick)
                local canGetReward = acKxdlljVoApi:checkDailyRewardCanGet(i)
                if canGetReward == true then
                    -- 领奖
                    acKxdlljVoApi:getDailyReward(getDailyRewardCallBack, i)
                else
                    -- 奖励信息展示
                    G_showItemInfo(v, self.layerNum, nil, nil, nil)
                end
            end
            
            
			local icon,iconScale = G_getItemIcon(v,itemSize,false,self.layerNum,clickIcon,nil,nil,nil,nil,true)
			icon:ignoreAnchorPointForPosition(false)
	        icon:setAnchorPoint(ccp(0.5,0))
            if self.version == 3 then
                icon:setPosition(ccp((i-1)*(itemSize+itemSpace)+self.versionX, 67+self.versionY))
            else
                icon:setPosition(ccp((i-1)*(itemSize+itemSpace)+self.versionX, 55+self.versionY))
            end
			icon:setIsSallow(false)
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setTag(i)
            self.touchBlockBottom:addChild(icon,1)
            self.iconScaleTb[i] = iconScale
            
            -- 领取后的蒙板
            local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
            maskSp:setOpacity(255)
            local spSize=CCSizeMake(icon:getContentSize().width,icon:getContentSize().height)
            maskSp:setContentSize(spSize)
            maskSp:setPosition(getCenterPoint(icon))
            maskSp:setTag(30 + i)
            icon:addChild(maskSp,2)

            --已领取文字
            local lbHasGot=GetTTFLabel(getlocal("activity_hadReward"), 22)
            lbHasGot:setPosition(getCenterPoint(icon))
            lbHasGot:setColor(ccc3(54, 255, 36))
            lbHasGot:setTag(40 + i)
            lbHasGot:setScale(1/iconScale)
            icon:addChild(lbHasGot, 3)

            maskSp:setVisible(false)
            lbHasGot:setVisible(false)
            
            -- 第几天
            local lbDay=GetTTFLabel(getlocal("ac_anniversary2_day", {i}),18)
            lbDay:setAnchorPoint(ccp(0.5, 1))
            lbDay:setPosition(ccp(icon:getPositionX(), icon:getPositionY()-5))
            lbDay:setColor(G_ColorWhite)
            self.touchBlockBottom:addChild(lbDay)
		end
    end

    self.heroBgSp:addChild(self.touchBlockBottom)

    -- 底下的一行提示文本
    local lbBottom=GetTTFLabel(getlocal("ac_kxdllj_lb1"),20)
	lbBottom:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight * 0.1))
	lbBottom:setColor(G_ColorWhite)
	self.bgLayer:addChild(lbBottom)

    --V2配置 界面上显示宝箱里的三个道具
    if self.version == 2 then
        local itemPosY = 20
        local itemLbPosY = 60
        local itemPos = {ccp(430,G_is5x(1136-526,1136-526)-itemPosY),ccp(550,G_is5x(1136-669,1136-669)-itemPosY),ccp(510,G_is5x(1136-836,1136-836)-itemPosY)}
        local itemLbPos = {ccp(430,G_is5x(1136-526,1136-526)-itemLbPosY),ccp(550,G_is5x(1136-669,1136-669)-itemLbPosY),ccp(510,G_is5x(1136-836,1136-836)-itemLbPosY)}
        for i = 1, 3 do
            local item = acKxdlljVoApi:getBoxRewards(i)
            local itemIcon = G_addItem(self.heroBgSp, self.layerNum, itemPos[i], 80, item, {anchorCcp=ccp(0.5,0.5),isNoBg=true})
            local itemLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_kxdljl_textBg2.png",CCRect(20, 10, 1, 1),emptyFun)
            itemLbBg:setContentSize(CCSizeMake(190, 30))
            --itemLbBg:setVisible(false)
            itemLbBg:setPosition(itemLbPos[i])
            itemLbBg:setAnchorPoint(ccp(0.5, 1))
            self.heroBgSp:addChild(itemLbBg,1) 
            G_addLb(itemLbBg, ccp(G_getW(itemLbBg)/2,G_getH(itemLbBg)/2), item.name, G_getLS(18,14), {anchorCcp=ccp(0.5,0.5)})
        end
    end

    -- 刷新奖励数据
    local function refreshRewardData()
        -- 奖励外边的光圈
        for i = 1, 7 do
            local canGetReward = acKxdlljVoApi:checkDailyRewardCanGet(i)
            local itemIcon = self.touchBlockBottom:getChildByTag(i)
            if itemIcon ~= nil then
                if canGetReward then
                    G_addRectFlicker(itemIcon,glowScale/self.iconScaleTb[i],glowScale/self.iconScaleTb[i])
                else
                    G_removeFlicker(itemIcon)
                end

                local hasGot = acKxdlljVoApi:checkCanGet(i)
                local hasGot = acKxdlljVoApi:checkCanGet(i)
                local maskBg = itemIcon:getChildByTag(30 + i)
                local lbGot = itemIcon:getChildByTag(40 + i)
                if maskBg ~= nil and lbGot ~= nil then
                    maskBg:setVisible(hasGot)
                    lbGot:setVisible(hasGot)
                end
            end
        end
        self:refreshBigReward()
        -- 获取内政官的初始化数据
	    heroMinisterVoApi:getInitData()
    end
    
    local function callback()
        refreshRewardData()
    end
    acKxdlljVoApi:getAcData(callback)

    local function refreshListener(event,data)
        if self.touchBlockBottom~=nil then
            self:refreshBigReward()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("ac.kxdllj.refreshBigReward",refreshListener)
end

-- 刷新七日奖励状态
function acKxdlljDialog:refreshBigReward()
    local rewardCanGet = acKxdlljVoApi:checkSelectRewardCanGet()
    local boxIconStr
    if  self.boxSp ~= nil then
        self.touchBlockBottom:removeChild(self.boxSp,true)
        self.boxSp = nil
    end
    if self.version == 3 then
        boxIconStr = "acKxdlljV3_box.png"
    else
        boxIconStr = "ac_kxdljl_boxCanGet.png"
    end
    if rewardCanGet then
        self.boxSp=CCSprite:createWithSpriteFrameName(boxIconStr)
    else -- 不能领取的时候置灰
        self.boxSp=GraySprite:createWithSpriteFrameName(boxIconStr) 
    end

    if self.version == 3 then
        self.boxSp:setPosition(self.touchBlockBottom:getContentSize().width-60, 180)
    else
        self.boxSp:setPosition(self.touchBlockBottom:getContentSize().width/2 + 5, 180)
    end
    self.boxSp:setAnchorPoint(ccp(0.5, 0))
    self.touchBlockBottom:addChild(self.boxSp)

    local actionSp = self.touchBlockBottom:getChildByTag(22);
    if rewardCanGet then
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
        local repeatForever=CCRepeatForever:create(animate)
        actionSp:runAction(repeatForever)
    else
        actionSp:stopAllActions() 
    end
    actionSp:setVisible(rewardCanGet)
end

function acKxdlljDialog:hideMainUI()
end

-- 倒计时
function acKxdlljDialog:update()
    local str = getlocal("ac_kxdllj_lb2", {self:getLastTime()})
    if self and self.heroBgSp then
        local lbTime = self.heroBgSp:getChildByTag(21)
        if lbTime then
            lbTime = tolua.cast(lbTime,"CCLabelTTF")
            if lbTime then
                lbTime:setString(str)
            end
        end
    end
end

function acKxdlljDialog:getLastTime()
	local endtime = acKxdlljVoApi:getAcEndTime()
	if endtime and base.serverTime < endtime then
	    local time = (endtime - base.serverTime)
	    if time >= (3600*24) then
		    return getlocal("signDayNum",{math.floor(time/(3600*24))}).."  "..GetTimeStrForFleetSlot(time%(3600*24))
		end
		return GetTimeStrForFleetSlot(time)
	end
	return 0
end

function acKxdlljDialog:tick()
    local vo=acKxdlljVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then
        self:close()
    else
        self:update()
    end
end

function acKxdlljDialog:dispose()
    eventDispatcher:removeEventListener("ac.kxdllj.refreshBigReward",self.refreshListener)

    self.refreshListener = nil
    self.acEndTime = nil
    self.boxSp = nil
    self.touchBlockBottom = nil
    self.heroBgSp = nil
    self.layerNum = nil
    self = nil

    spriteController:removePlist("public/acKxdllj/acKxdllj.plist")
    spriteController:removeTexture("public/acKxdllj/acKxdllj.png")

    spriteController:removePlist("public/signTotal/signTotalImage.plist")
    spriteController:removeTexture("public/signTotal/signTotalImage.pvr.ccz")

    spriteController:removePlist("public/acKxdlljV2/acKxdlljV2.plist")
    spriteController:removeTexture("public/acKxdlljV2/acKxdlljV2.pvr.ccz")

    spriteController:removePlist("public/acKxdlljV2/acKxdlljV3.plist")
    spriteController:removeTexture("public/acKxdlljV2/acKxdlljV3.pvr.ccz")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acKxdllj/bg_acDwqtlMain.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acKxdllj/bg_acDwqtlContent.png")
end
