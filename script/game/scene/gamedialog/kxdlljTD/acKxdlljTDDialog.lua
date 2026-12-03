--可选登录领奖（塔防）
acKxdlljTDDialog=commonDialog:new()

function acKxdlljTDDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.boxSp = nil

    spriteController:addPlist("public/acKxdllj/acKxdllj.plist")
    spriteController:addTexture("public/acKxdllj/acKxdllj.png")

    spriteController:addPlist("public/signTotal/signTotalImage.plist")
    spriteController:addTexture("public/signTotal/signTotalImage.pvr.ccz")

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

function acKxdlljTDDialog:initDialog(layerNum)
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
    self.heroBgSp = G_addSp_noPlist(self.bgLayer, "public/acKxdllj/bg_acKxdlljTDContent.png", ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight * 0.55), {anchorCcp=ccp(0.5, 0.5)})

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
	lbTimeDesc:setPosition(ccp(bgContentSize.width/2 + 5, 0))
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
    local heroTb = kxdlljTDVoApi:getHeroRewards()

    -- 两个内政官的点击区域
    for j=1, 2 do
        local heroCfg = heroTb[j]

        local function heroInfoShow()
            require "luascript/script/game/scene/gamedialog/activityAndNote/acKxdlljHeroInfoDialog"
            local sd=acKxdlljHeroInfoDialog:new(self.layerNum+1, j, heroCfg, true)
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

    -- 奖励箱子
    -- 箱子后面的动画
    local pzFrameName="signTotal_light0.png"
    local flickerSp=CCSprite:createWithSpriteFrameName(pzFrameName)
    flickerSp:setAnchorPoint(ccp(0.5, 0.5))
    flickerSp:setPosition(ccp(touchBottomSize.width/2 + 5, 225))
    flickerSp:setScale(1.6)
    flickerSp:setTag(22)
    flickerSp:setVisible(false)
    self.touchBlockBottom:addChild(flickerSp)

    local function boxTouch()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKxdlljRewardInfoDialog"
        local sd=acKxdlljRewardInfoDialog:new(self.layerNum+1, true)
        local dialog=sd:init()
        sceneGame:addChild(dialog,self.layerNum+1)
        print("点箱子")
    end


    local rewardBoxCanGet = CCSprite:createWithSpriteFrameName("ac_kxdljl_boxCanGet.png")

    local rewardTouch = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),boxTouch)
    rewardTouch:setTouchPriority(-(self.layerNum - 1)*20-4)
    rewardTouch:setContentSize(CCSizeMake(rewardBoxCanGet:getContentSize().width, rewardBoxCanGet:getContentSize().height))
    rewardTouch:setPosition(touchBottomSize.width/2 + 5, 180)
    rewardTouch:setAnchorPoint(ccp(0.5, 0))
    rewardTouch:setOpacity(0)
    self.touchBlockBottom:addChild(rewardTouch)

    -- 奖励箱子的描述
    local lbBoxDesc = GetTTFLabelWrap(getlocal("ac_kxdllj_lb3"),20,CCSizeMake(self.touchBlockBottom:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	lbBoxDesc:setPosition(ccp(bgContentSize.width/2, 140))
    lbBoxDesc:setColor(ccc3(254, 255, 161))
    lbBoxDesc:setAnchorPoint(ccp(0.5, 0))
    self.touchBlockBottom:addChild(lbBoxDesc)

    -- 七天的奖励内容
    for i=1,7 do
        local rewardcfg = kxdlljTDVoApi:getRewards(i)
        local award=FormatItem(rewardcfg,nil,true)
        for k,v in pairs(award) do
            -- 每日奖励领取回调
            local function getDailyRewardCallBack()
                local canReward = kxdlljTDVoApi:checkDailyRewardCanGet(i)
                local itemIcon = self.touchBlockBottom:getChildByTag(i)
                if itemIcon ~= nil then
                    if canReward then
                        G_addRectFlicker(itemIcon,1.4,1.4)
                    else
                        G_removeFlicker(itemIcon)
                    end
                end

                -- 刷新内政官数据
                if heroMinisterVoApi:isOpen() then
                    heroMinisterVoApi:getInitData()
                end
                -- 刷新箱子状态
                self:refreshBigReward()

                local hasGotStatus = kxdlljTDVoApi:checkCanGet(i)
                local maskBg = itemIcon:getChildByTag(30 + i)
                local lbGot = itemIcon:getChildByTag(40 + i)
                if maskBg ~= nil and lbGot ~= nil then
                    maskBg:setVisible(hasGotStatus)
                    lbGot:setVisible(hasGotStatus)
                end

            end
            local function clickIcon(parm)
                PlayEffect(audioCfg.mouseClick)
                local canGetReward = kxdlljTDVoApi:checkDailyRewardCanGet(i)
                if canGetReward == true then
                    -- 领奖
                    kxdlljTDVoApi:getDailyReward(getDailyRewardCallBack, i)
                else
                    -- 奖励信息展示
                    G_showItemInfo(v, self.layerNum, nil, nil, nil)
                end
            end
            
            local iconSize = 85
            if v.type == "h" then
                iconSize = 75
            end

			local icon, iconScale = G_getItemIcon(v,iconSize,false,self.layerNum,clickIcon,nil,nil,nil,nil,true)
			icon:ignoreAnchorPointForPosition(false)
	        icon:setAnchorPoint(ccp(0.5, 0.5))
	      	icon:setPosition(ccp(10+(i-1)*89+43, 55+43))
			icon:setIsSallow(false)
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setTag(i)

            -- 光圈
            local flickerSpScale = 90/80/iconScale

            local canGetReward = kxdlljTDVoApi:checkDailyRewardCanGet(i)
            if canGetReward then
                G_addRectFlicker(icon,flickerSpScale,flickerSpScale)
            else
                G_removeFlicker(icon)
            end

            self.touchBlockBottom:addChild(icon,1)
            
            -- 领取后的蒙板
            local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
            maskSp:setOpacity(255)
            local spSize=CCSizeMake(iconSize/iconScale, iconSize/iconScale)
            maskSp:setContentSize(spSize)
            maskSp:setPosition(getCenterPoint(icon))
            maskSp:setTag(30 + i)
            icon:addChild(maskSp,2)

            --已领取文字
            local lbHasGot=GetTTFLabel(getlocal("activity_hadReward"), 20/iconScale)
            lbHasGot:setPosition(getCenterPoint(icon))
            lbHasGot:setColor(ccc3(54, 255, 36))
            lbHasGot:setTag(40 + i)
            icon:addChild(lbHasGot, 3)

            maskSp:setVisible(false)
            lbHasGot:setVisible(false)
            
            -- 第几天
            local lbDay=GetTTFLabel(getlocal("ac_anniversary2_day", {i}),18)
            lbDay:setAnchorPoint(ccp(0.5, 0))
            lbDay:setPosition(ccp(10+(i-1)*89 + 43, 25))
            lbDay:setColor(G_ColorWhite)
            self.touchBlockBottom:addChild(lbDay)

            local hasGot = kxdlljTDVoApi:checkCanGet(i)
            maskSp:setVisible(hasGot)
            lbHasGot:setVisible(hasGot)
		end
    end

    self.heroBgSp:addChild(self.touchBlockBottom)

    -- 底下的一行提示文本
    local lbBottom=GetTTFLabel(getlocal("ac_kxdllj_lb1"),20)
	lbBottom:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight * 0.1))
	lbBottom:setColor(G_ColorWhite)
	self.bgLayer:addChild(lbBottom)
    self:refreshBigReward() -- 刷新大奖状态
    if heroMinisterVoApi:isOpen() then
        heroMinisterVoApi:getInitData() -- 初始化内政官数据
    end

    local function refreshListener(event,data)
        if self.touchBlockBottom~=nil then
            self:refreshBigReward()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("ac.kxdllj.refreshBigRewardTD",refreshListener)
end

-- 刷新七日奖励状态
function acKxdlljTDDialog:refreshBigReward()
    local rewardCanGet = kxdlljTDVoApi:checkSelectRewardCanGet()
    local boxIconStr = "ac_kxdljl_boxCanGet.png"
    if  self.boxSp ~= nil then
        self.touchBlockBottom:removeChild(self.boxSp,true)
        self.boxSp = nil
    end
    if rewardCanGet then
        self.boxSp=CCSprite:createWithSpriteFrameName(boxIconStr)
    else -- 不能领取的时候置灰
        self.boxSp=GraySprite:createWithSpriteFrameName(boxIconStr) 
    end

    self.boxSp:setPosition(self.touchBlockBottom:getContentSize().width/2 + 5, 180)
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

function acKxdlljTDDialog:hideMainUI()
end

-- 倒计时
function acKxdlljTDDialog:update()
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

function acKxdlljTDDialog:getLastTime()
	local endtime = kxdlljTDVoApi:getAcEndTime()
	if endtime and base.serverTime < endtime then
	    local time = (endtime - base.serverTime)
	    if time >= (3600*24) then
		    return getlocal("signDayNum",{math.floor(time/(3600*24))}).."  "..GetTimeStrForFleetSlot(time%(3600*24))
		end
		return GetTimeStrForFleetSlot(time)
	end
	return 0
end

function acKxdlljTDDialog:tick()
    if kxdlljTDVoApi:isStart() == false then
        self:close()
    else
        self:update()
    end
end

function acKxdlljTDDialog:dispose()
    eventDispatcher:removeEventListener("ac.kxdllj.refreshBigRewardTD",self.refreshListener)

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

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acKxdllj/bg_acDwqtlMain.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acKxdllj/bg_acKxdlljTDContent.png")
end
