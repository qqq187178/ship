-- 点奖励箱子弹出来的小弹板，可以领签到满七天的奖励
acKxdlljRewardInfoDialog=smallDialog:new()

function acKxdlljRewardInfoDialog:new(layerNum, isTD)
	local nc={}
	setmetatable(nc,self)
	self.__index= self
    self.layerNum=layerNum
    self.selectRewardIndex=1
    self.isTD = isTD -- 是不是塔防配置

	return nc
end

function acKxdlljRewardInfoDialog:init()
    local acVo
    self.version = 1
    if self.isTD ~= true and acKxdlljVoApi then
        acVo = acKxdlljVoApi:getAcVo()
        self.version = acKxdlljVoApi:getVersion()
    end
	self.isTouch=true
    self.isUseAmi=true
    self.dialogLayer=CCLayer:create()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local function nilFunc()
    end

	local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close);
	touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
	local rect=CCSizeMake(640,G_VisibleSizeHeight)
	touchDialogBg:setContentSize(rect)
	touchDialogBg:setOpacity(180)
	touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg);

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local dialogBg = CCSprite:create("public/acKxdllj/bg_dw_small.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

	dialogBg:setPosition(getCenterPoint(self.dialogLayer))
	self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(dialogBg:getContentSize().width,dialogBg:getContentSize().height)
	self.bgLayer:setContentSize(self.bgSize)
	self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setBSwallowsTouches(true)

	local dialogBgSize = dialogBg:getContentSize()
    
    -- 防止页面关掉
    local touchBlock = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1), nilFunc);
	touchBlock:setTouchPriority(-(self.layerNum-1)*20-2)
	touchBlock:setContentSize(CCSizeMake(dialogBgSize.width, dialogBgSize.height))
	touchBlock:setOpacity(0)
	touchBlock:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchBlock);

	local cmSize=30
    if G_isLongLanguage()==true then
      cmSize=20
    end

    -- 标题底
    local titleBg = LuaCCSprite:createWithSpriteFrameName("bg_title_small.png", nilFunc)
    titleBg:setAnchorPoint(ccp(0.5, 1))
    titleBg:setPosition(dialogBgSize.width * 0.5, dialogBgSize.height - 20)

    -- 标题文字
    local lbBoxDescStr = "ac_kxdllj_lb4"
    if self.version == 2 then
        lbBoxDescStr = "ac_kxdllj_lb4_v2"
    end
    local paramlb = 0
    if acVo and acVo.acCfg then
        paramlb = acVo.acCfg.chooseNums
    end
    local titleLb=GetTTFLabel(getlocal(lbBoxDescStr,{paramlb}),cmSize)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setColor(G_ColorWhite)
    titleLb:setPosition(ccp(titleBg:getContentSize().width * 0.5, titleBg:getContentSize().height * 0.5))
    titleBg:addChild(titleLb)    
    self.bgLayer:addChild(titleBg)

    -- 描述文字
    local descLbStr = "ac_kxdllj_lb6"
    if self.version >= 2 then
        descLbStr = "ac_kxdllj_lb6_v"..self.version
    end
    local descLb=GetTTFLabelWrap(getlocal(descLbStr),20,CCSizeMake(dialogBgSize.width - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    descLb:setColor(G_ColorBlue)
    descLb:setPosition(ccp(dialogBgSize.width * 0.5, dialogBgSize.height - 80))
    self.bgLayer:addChild(descLb)

    -- 两个道具的展示
    local itemNum = 2
    local itemX = 107
    local itemXSpace = 220
    local textSize = 24
    if self.version == 2 then
        itemNum = 3
        itemX = 45
        itemXSpace = 170
        textSize = 21
    end
    for i = 1, itemNum do
        -- 道具底下的框
        self["itemFrame_unSelect"..i] = LuaCCSprite:createWithSpriteFrameName("bg_unselected_hero.png", nilFunc)
        self["itemFrame_unSelect"..i]:setAnchorPoint(ccp(0, 1))
        self["itemFrame_unSelect"..i]:setPosition(itemX + (i - 1)*itemXSpace , dialogBgSize.height - 95)
        self.bgLayer:addChild(self["itemFrame_unSelect"..i])

        local awardInfo
        if self.isTD == true then
            awardInfo = towerDefenceCfg.optionalReward[i]
        else
            awardInfo = acVo.acCfg.optionalReward[i]
        end

        local award=FormatItem(awardInfo,nil,true)
        for k,v in pairs(award) do
            -- 奖励点击
            local function clickIcon(parm)
                PlayEffect(audioCfg.mouseClick)
                if self.selectRewardIndex == i then -- 已经选中的话弹奖励信息
                    G_showItemInfo(v, self.layerNum, nil, nil, nil)
                else  -- 道具外边的选中框展示出来
                    self.selectRewardIndex = i
                    for j = 1, itemNum do
                        self["itemFrame_select"..j]:setVisible(self.selectRewardIndex == j)
                        self["itemFrame_unSelect"..j]:setVisible(self.selectRewardIndex ~= j)
                        if self.selectRewardIndex == j then
                            self["lbItemName"..j]:setColor(ccc3(255, 246, 189))
                        else
                            self["lbItemName"..j]:setColor(G_ColorWhite)
                        end
                    end
                end
            end

            -- 奖励图标
            local isNoBg
            if self.version == 2 then
                isNoBg = 1
            end
			local icon = G_getItemIcon(v,85,false,self.layerNum,nil,nil,nil,nil,nil,true,nil,nil,nil,nil,isNoBg)
			icon:ignoreAnchorPointForPosition(false)
	        icon:setAnchorPoint(ccp(0.5, 0.5))
	      	icon:setPosition(self["itemFrame_unSelect"..i]:getPositionX() + 70, self["itemFrame_unSelect"..i]:getPositionY() - 82)
			icon:setIsSallow(false)
            icon:setTouchPriority(-(self.layerNum-1)*20-1)
            self.bgLayer:addChild(icon,1)     
            
            local iconTouch = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1), clickIcon);
            iconTouch:setTouchPriority(-(self.layerNum-1)*20-3)
            iconTouch:setContentSize(CCSizeMake(self["itemFrame_unSelect"..i]:getContentSize().width,self["itemFrame_unSelect"..i]:getContentSize().height))
            iconTouch:setOpacity(0)
            iconTouch:setPosition(self["itemFrame_unSelect"..i]:getPositionX() + 70, self["itemFrame_unSelect"..i]:getPositionY() - 82)
            self.bgLayer:addChild(iconTouch);
            
            -- 奖励名字
            self["lbItemName"..i]=GetTTFLabelWrap(award[1].name,textSize,CCSizeMake(240,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            self["lbItemName"..i]:setAnchorPoint(ccp(0.5, 0.5))
            self["lbItemName"..i]:setPosition(icon:getContentSize().width / 2, -30)
            icon:addChild(self["lbItemName"..i])
		end

        -- 奖励选中框
        self["itemFrame_select"..i] = LuaCCSprite:createWithSpriteFrameName("bg_selected_hero.png", nilFunc)
        self["itemFrame_select"..i]:setAnchorPoint(ccp(0, 1))
        self["itemFrame_select"..i]:setPosition(itemX + (i - 1)*itemXSpace - 10 , dialogBgSize.height - 88)
        self.bgLayer:addChild(self["itemFrame_select"..i])

        self["itemFrame_select"..i]:setVisible(self.selectRewardIndex == i)
        self["itemFrame_unSelect"..i]:setVisible(self.selectRewardIndex ~= i)

        if self.selectRewardIndex == i then
            self["lbItemName"..i]:setColor(ccc3(255, 246, 189))
        else
            self["lbItemName"..i]:setColor(G_ColorWhite)
        end

    end

    -- 领取按钮

    -- 领取可选奖励之后的回调
    local function awardGetCallBack()
        -- 刷新内政官数据
        if heroMinisterVoApi:isOpen() then
            heroMinisterVoApi:getInitData()
        end
        self:close()
        if self.isTD == true then
            eventDispatcher:dispatchEvent("ac.kxdllj.refreshBigRewardTD")
        else
            eventDispatcher:dispatchEvent("ac.kxdllj.refreshBigReward")
        end
    end

    local function onConfirmSell()
        PlayEffect(audioCfg.mouseClick)
        if self.isTD == true then
            kxdlljTDVoApi:getSelectReward(awardGetCallBack, self.selectRewardIndex)
        else
            acKxdlljVoApi:getSelectReward(awardGetCallBack, self.selectRewardIndex, self.layerNum)
        end
    end

    
    local canGetAward = false
    local selectAwardStatus
    if self.isTD == true then
        canGetAward = kxdlljTDVoApi:checkSelectRewardCanGet()
        selectAwardStatus = kxdlljTDVoApi:getBigRewardState()
    else
        canGetAward = acKxdlljVoApi:checkSelectRewardCanGet()
        selectAwardStatus = acVo.r
    end
    local btnStr
    if canGetAward then
        btnStr = getlocal("confirm")
    elseif selectAwardStatus == 0 then
        btnStr = getlocal("confirm")
    else
        btnStr = getlocal("activity_hadReward")
    end

    local buttonGetAward = GetButtonItem("common_cy_btn.png","common_cy_btnDown.png","common_cy_btnDown.png",onConfirmSell,nil,btnStr,G_t10)
    buttonGetAward:setEnabled(canGetAward)

    local confirmBtn=CCMenu:createWithItem(buttonGetAward)
    confirmBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    confirmBtn:setAnchorPoint(ccp(0.5, 0))
    confirmBtn:setPosition(dialogBgSize.width * 0.5, 35)
    self.bgLayer:addChild(confirmBtn)

    self:updateUI()
	
  	return self.dialogLayer
end

function acKxdlljRewardInfoDialog:updateUI()

end

function acKxdlljRewardInfoDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acKxdllj/bg_dw_small.jpg")
    self.selectRewardIndex = nil
    self.isTD = nil
    self.layerNum = nil
    for j = 1, 2 do
        self["itemFrame_select"..j] = nil
        self["itemFrame_unSelect"..j] = nil
    end
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end

end

