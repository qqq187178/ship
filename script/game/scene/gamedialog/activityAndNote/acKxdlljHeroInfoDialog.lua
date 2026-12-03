-- 点内政官的位置出来的弹板，可以查看内政官信息
acKxdlljHeroInfoDialog=smallDialog:new()

function acKxdlljHeroInfoDialog:new(layerNum, heroIndex, heroCfg, isTD)
	local nc={}
	setmetatable(nc,self)
	self.__index= self
    self.layerNum=layerNum
    self.heroIndex=heroIndex
    self.heroCfg = heroCfg
    self.isTD = isTD -- 是不是塔防那个

	return nc
end

function acKxdlljHeroInfoDialog:init()
	self.isTouch=true
    self.isUseAmi=true
    self.dialogLayer=CCLayer:create()
    local attrMaxValue = {
        -- m11, m15
        {value1=600, value2=3000, value3=900},
        -- m14
        {value1=900, value2=3000, value3=600}
    }

    local strengthValue = self.heroCfg.initQd -- 强度值
    local buildNameTb = {} -- 建筑名
    local buffTb = {} -- 天赋

    for k = 1, SizeOfTable(self.heroCfg.eid) do
        local eid = self.heroCfg.eid[k]
        for k1, v1 in pairs(ministerCfg.buffEffectList) do
            if v1.eid == eid then
                local buildingIndex = v1.buildingIndex
                local buildingName = ministerCfg.buildingList[buildingIndex].name
                strengthValue = strengthValue + v1.initQd
                table.insert(buildNameTb, buildingName)
                table.insert(buffTb, v1)
            end
        end
    end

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
	local dialogBg = CCSprite:create("public/acKxdllj/bg_hero_small.jpg")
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
    self.dialogLayer:addChild(touchBlock)

    -- 内政官半身像
    local portraitImgStr = "portrait_hero_"..(self.heroIndex - 1)..".png"
    local portraitPosX = 40
    if self.heroIndex - 1 == 0 and self.isTD == true then
        portraitImgStr = "portrait_hero_TD_"..(self.heroIndex - 1)..".png"
        portraitPosX = 20
    end
    local ministerPortrait = CCSprite:createWithSpriteFrameName(portraitImgStr)
    ministerPortrait:setAnchorPoint(ccp(0, 0))
    ministerPortrait:setPosition(portraitPosX, 10)
    self.bgLayer:addChild(ministerPortrait)

    -- 左上角的稀有度标志
    local function getQualityIcon(quality)
        local iconStr = ""
        if quality == 1 then
            iconStr = "rarity_b.png"
        elseif quality == 2 then
            iconStr = "rarity_a.png"
        elseif quality == 3 then
            iconStr = "rarity_s.png"
        else
            iconStr = "rarity_c.png"
        end
        return iconStr
    end
    local qualityIcon = getQualityIcon(self.heroCfg.quality)
    local ministerQualityIcon = CCSprite:createWithSpriteFrameName(qualityIcon)
    ministerQualityIcon:setAnchorPoint(ccp(0, 1))
    ministerQualityIcon:setPosition(20, dialogBgSize.height - 20)
    self.bgLayer:addChild(ministerQualityIcon)

    -- 内政官名字
    local posX = dialogBgSize.width * 0.5
    local ministerNameLb=GetTTFLabel(getlocal(self.heroCfg.name), 24, false)
    ministerNameLb:setAnchorPoint(ccp(0, 0.5))
    ministerNameLb:setColor(ccc3(226, 138, 39))
    ministerNameLb:setPosition(posX, dialogBgSize.height - 40)
    ministerNameLb:setHorizontalAlignment(kCCTextAlignmentLeft)
    self.bgLayer:addChild(ministerNameLb)

    -- 星级、强度
    local starLv = 0
    for i = 1, 5 do
        local starIconStr
        if i <= starLv then
            starIconStr = "icon_star_light.png"
        else
            starIconStr = "icon_star_dark.png"
        end
        local starItem = CCSprite:createWithSpriteFrameName(starIconStr)
        starItem:setAnchorPoint(ccp(0, 0.5))
        starItem:setPosition(posX + (i - 1) * 20, dialogBgSize.height - 70)
        self.bgLayer:addChild(starItem)
    end
    local ministerStrengthLb=GetTTFLabel(getlocal("superEquip_infoStrong", {strengthValue}), 20, false)
    ministerStrengthLb:setAnchorPoint(ccp(0, 0.5))
    ministerStrengthLb:setColor(G_ColorWhite)
    ministerStrengthLb:setPosition(posX + 120, dialogBgSize.height - 70)
    ministerStrengthLb:setHorizontalAlignment(kCCTextAlignmentLeft)
    self.bgLayer:addChild(ministerStrengthLb)

    -- 委任
    if SizeOfTable(buildNameTb) > 0 then
        local ministerAppointLb=GetTTFLabelWrap(getlocal("ac_kxdllj_lb7", {getlocal(buildNameTb[1])}),20,CCSizeMake(dialogBgSize.width * 0.5 - 5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        ministerAppointLb:setAnchorPoint(ccp(0, 0.5))
        ministerAppointLb:setColor(G_ColorWhite)
        ministerAppointLb:setPosition(posX, dialogBgSize.height - 105)
        ministerAppointLb:setHorizontalAlignment(kCCTextAlignmentLeft)
        self.bgLayer:addChild(ministerAppointLb)
    end

    -- 执行、统筹、规划进度条
    for j = 1, 3 do
        -- 数值
        local numLb=GetTTFLabel(getlocal("ac_kxdllj_pro_lb"..j, {self.heroCfg["initAttrValue"..j]}), 20, false)
        numLb:setAnchorPoint(ccp(0, 0.5))
        numLb:setColor(G_ColorWhite)
        numLb:setPosition(posX, dialogBgSize.height - 150 - (j - 1) * 40)
        numLb:setHorizontalAlignment(kCCTextAlignmentLeft)
        self.bgLayer:addChild(numLb)
        -- 进度条
        local barProBg
        if j == 1 then
            barProBg = "progressBar_yellow.png"
        elseif j == 2 then
            barProBg = "progressBar_red.png"
        elseif  j == 3 then
            barProBg = "progressBar_green.png"
        end

        AddProgramTimer(self.bgLayer,ccp(posX + 83, dialogBgSize.height - 170 - (j - 1) * 40),(10 + j),(20 + j),"","progressBar_bg.png",barProBg,11)
        local ccprogress = self.bgLayer:getChildByTag(10 + j)
        ccprogress = tolua.cast(ccprogress,"CCProgressTimer")
        ccprogress:setPercentage(self.heroCfg["initAttrValue"..j] * 100/attrMaxValue[self.heroIndex]["value"..j])
    end


    -- i
    local vo=heroMinisterVoApi:getMinisterVoByMid(self.heroCfg.mid)
    local function iTouch()
        heroMinisterVoApi:showSXInfo(self.layerNum+1, vo)
    end

    local ministerDesc = GetButtonItem("yellow_info_btn.png","yellow_info_btnDown.png","yellow_info_btnDown.png", iTouch, nil, nil, 0)
    ministerDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(ministerDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    menuDesc:setPosition(ccp(dialogBgSize.width - 60, dialogBgSize.height - 150))
    if vo ~= nil then
        self.bgLayer:addChild(menuDesc)
    end

    -- 天赋
    local ministerTalentLb=GetTTFLabel(getlocal("ac_kxdllj_lb8"), 20, false)
    ministerTalentLb:setAnchorPoint(ccp(0, 0))
    ministerTalentLb:setColor(G_ColorWhite)
    ministerTalentLb:setPosition(posX, 35)
    ministerTalentLb:setHorizontalAlignment(kCCTextAlignmentLeft)
    self.bgLayer:addChild(ministerTalentLb)

    -- 天赋图标
    for m = 1, SizeOfTable(buffTb) do
        local function clickSkillFun()
            -- heroMinisterVoApi:showSkillInfoDialog(self.layerNum+1, buffTb[m].eid, nil, self.heroCfg.mid, true)
        end

        local buffIconStr = buffTb[m].icon
        local buffItem = LuaCCSprite:createWithSpriteFrameName(buffIconStr,clickSkillFun)
        buffItem:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        buffItem:setAnchorPoint(ccp(0, 0.5))
        buffItem:setScale(0.6)
        buffItem:setPosition(posX + ministerTalentLb:getContentSize().width + 5 + (m - 1) * 70, 40)
        self.bgLayer:addChild(buffItem)
    end

  	return self.dialogLayer
end

function acKxdlljHeroInfoDialog:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acKxdllj/bg_hero_small.jpg")
    self.layerNum = nil
    self.heroIndex = nil
    self.heroCfg = nil
    self.isTD = nil
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
end

