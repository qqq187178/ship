-- 抵抗叛军（叛军详情弹板）
defenceEnemyRebelDetailSD=smallDialog:new()

function defenceEnemyRebelDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.allTabs = nil
    self.selectedTabIndex = 1
    self.layerTb = nil

    return nc
end

function defenceEnemyRebelDetailSD:init(bgSrc, size, layerNum, titleStr, nextRoundNum, closeCallBack)
    
    self.layerNum = layerNum
    self.nextRoundNum = nextRoundNum
    -- roundList字段对应的值
    self.roundTotalCfg = defenceEnemyVoApi:getRoundConfig(nextRoundNum)
    -- 对应叛军等级的配置 enemyList字段
    self.enemyCfg = defenceEnemyVoApi:getEnemyLvConfig(self.roundTotalCfg.lv + defenceEnemyVoApi:getCurRebelLv())
    -- 军队形象 npcList字段
    self.fleetCfg = defenceEnemyVoApi:getEnemyDetailConfig(self.roundTotalCfg.nid)

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function close()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
            closeCallBack()
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    -- 标题
    local tfs = G_getLS(24,20)
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)

    -- 背景
    local botBg = G_addScale9Sp(dialogBg, ccp(self.bgSize.width/2, 5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width - 4, self.bgSize.height - 50 - 5 - 5), {anchorCcp=ccp(0.5, 0), childNum=1})
    botBg:setOpacity(120)

    local topHeight = self:initTopContent()

    -- tab按钮
    self.allTabs={}
    local tabBtn=CCMenu:create()
    -- 舰队 将领 超级装备 AI部队
    -- local tabStrTb = {getlocal("fleetInfoTitle2"),getlocal("heroTitle"),getlocal("superEquip_title"),getlocal("aitroops_title")}
    local tabStrTb = {getlocal("fleetInfoTitle2"),getlocal("heroTitle")}
    self.allTabNum = SizeOfTable(tabStrTb)

    local btnW1=(self.bgSize.width - 20)/#tabStrTb - 10
    local midW1=10
    local sx=G_getCenterSx(self.bgSize.width, btnW1, #tabStrTb, midW1)
    local tabPosY = self.bgSize.height - 50 - topHeight
    for k,v in pairs(tabStrTb) do
        local function tabClick()
            return self:tabClick(k)
        end
        local picName,picNameDown = self:getTabPic()
        local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,12),CCSizeMake(btnW1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(getCenterPoint(tabBtnItem))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    tabBtn:setPosition(ccp(0,0))
    dialogBg:addChild(tabBtn, 2)

    self:initTabContent(tabPosY - G_getH(self.allTabs[1]) - 2)

    self:tabClick(1)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

-- 头部信息（第几波 叛军类型 叛军等级）
function defenceEnemyRebelDetailSD:initTopContent()
    if self.roundTotalCfg == nil then
        do return end
    end
    local topHeight = 150

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_troopIndex.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(self.bgSize.width/2, self.bgSize.height - 50)
    jpgBgSp:setScaleX((self.bgSize.width-10)/G_getW(jpgBgSp))
    jpgBgSp:setScaleY(topHeight/G_getH(jpgBgSp))
    self.bgLayer:addChild(jpgBgSp, 1)

    local rebelType = self.roundTotalCfg.bossType -- 类型
    local rebelLv = self.roundTotalCfg.lv -- 等级

    local fontSize = G_getLS(20,18)
    -- 叛军头像
    local headBgStr = "acDE_bg_enemyType_"..rebelType..".png"
    local headStr = "acDE_icon_enemyType_"..rebelType..".png"

    local headBG = G_addSp(self.bgLayer, ccp(35, self.bgSize.height - 50 - topHeight/2), headBgStr, {anchorCcp=ccp(0,0.5), childNum=2})
    G_addSp(headBG, getCenterPoint(headBG), headStr, {anchorCcp=ccp(0.5, 0.5), childNum=1})

    -- 第几波
    local roundLb = G_addWrapLb(self.bgLayer, ccp(headBG:getPositionX() + G_getW(headBG) + 30, headBG:getPositionY() + G_getH(headBG)/2), getlocal("alliance_boss_checkpoint", {self.nextRoundNum}), fontSize, self.bgSize.width - (headBG:getPositionX() + G_getW(headBG) + 10) - 10, {fColor=G_ColorWhite, anchorCcp=ccp(0, 1), childNum=2})

    -- 叛军类型 叛军等级

    local typeStr = defenceEnemyVoApi:getRebelTypeAndLvStr(rebelType, rebelLv)
    local typeLb = G_addWrapLb(self.bgLayer, ccp(roundLb:getPositionX(), roundLb:getPositionY() - G_getH(roundLb) - 5), typeStr, fontSize, G_getW(roundLb), {fColor=G_ColorWhite, anchorCcp=ccp(0, 1), childNum=2})

    -- 叛军战力
    local powerLbStr = ""
    if self.enemyCfg then
        powerLbStr = getlocal("platWar_power", {FormatNumber(self.enemyCfg.fightPower)})
    end
    G_addWrapLb(self.bgLayer, ccp(roundLb:getPositionX(), typeLb:getPositionY() - G_getH(typeLb) - 5), powerLbStr, fontSize, G_getW(roundLb), {fColor=G_ColorWhite, anchorCcp=ccp(0, 1), childNum=2})

    return topHeight
end

-- 部队的详细信息
function defenceEnemyRebelDetailSD:initTabContent(beginY)
	local fontSize = G_getLS(20,18)
    if self.layerTb==nil then
		self.layerTb = {}
        local layerWidth = self.bgSize.width
        local tvWidth = layerWidth - 4

	    for kk=1,self.allTabNum do
            local tvHeight = beginY
            local blackBgPosY = 5

	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(layerWidth, tvHeight))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, 0)
	        layer:setVisible(false)

            -- tv下面的黑背景
            local function nilFunc()
            end
            local blackBgHeight = tvHeight - blackBgPosY
            local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
            blackBg:setContentSize(CCSize(tvWidth, blackBgHeight))
            blackBg:setAnchorPoint(ccp(0.5,0))
            blackBg:setPosition(self.bgSize.width/2, blackBgPosY)
            blackBg:setOpacity(0)
            layer:addChild(blackBg, 1)

	        self.bgLayer:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end

            if kk == 1 then -- 部队
                self:initFleet(blackBg)
            elseif kk == 2 then -- 将领
                self:initHero(blackBg)
            -- elseif kk == 3 then -- 超级装备
            --     self:initSuperEquip(blackBg)
            -- elseif kk == 4 then -- AI部队
            --     self:initAI(blackBg)
			end
	    end
	end
end

function defenceEnemyRebelDetailSD:initFleet(parent)
    -- enemyList
    -- self.enemyCfg = defenceEnemyVoApi:getEnemyDetailConfig(self.roundTotalCfg.lv)
    -- npcList字段
    -- self.fleetCfg = defenceEnemyVoApi:getEnemyDetailConfig(self.roundTotalCfg.nid)
    local fontSize = G_getLS(20,18)
    local oneRowNum = 2
    local lineNum = math.ceil(6/oneRowNum)
    local parentWidth = G_getW(parent)
    local parentHeight = G_getH(parent)
    local fleetScale = 0.5
    local sx = 10
    local interval = 10
    local bgWidth = (parentWidth - (sx*2) - interval*(oneRowNum-1))/oneRowNum
    local bgHeight = (parentHeight - (sx*2) - interval*(lineNum-1))/lineNum
    for i = 1, 6 do
        -- 位置
        local posX = (math.ceil(i/3) == 1) and (sx + (oneRowNum - 1) * (bgWidth + interval)) or sx
        local posY = (i%3 == 0) and (parentHeight - sx - 2 * (bgHeight + interval)) or (parentHeight - sx - ((i%3) - 1) * (bgHeight + interval))
        
        -- 船下面的底板
        local fleetBkg = G_addScale9Sp(parent, ccp(posX, posY), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(bgWidth, bgHeight), {anchorCcp=ccp(0, 1)})
    
        local fleetId = tonumber(RemoveFirstChar(self.fleetCfg.troops[i]))
        if tankCfg[fleetId] then

            -- 船的图标
            local fleetSp = tankVoApi:getFleetPicSp(fleetId,function()end,4,true)
            fleetSp:setAnchorPoint(ccp(0, 0.5))
            fleetSp:setPosition(ccp(10, bgHeight/2))
            fleetSp:setScale(fleetScale)
            fleetBkg:addChild(fleetSp,3)
    
            -- 船的名字
            local nameStr = getlocal(tankCfg[fleetId].name)
            local nameLb = G_addWrapLb(fleetBkg, ccp(fleetSp:getPositionX() + G_getW(fleetSp)*fleetScale + 15, fleetSp:getPositionY() + G_getH(fleetSp)/2 * fleetScale), nameStr, fontSize, 160, {anchorCcp=ccp(0, 1), childNum=1, lbType="left"})

            local colcfg=colorCfg[nameStr]
            if colcfg~=nil then
                nameLb:setColor(colcfg)
            end
            -- 船的数量
            G_addLb(fleetBkg, ccp(nameLb:getPositionX(), fleetSp:getPositionY() - G_getH(fleetSp)/2 * fleetScale), self.enemyCfg.troopNums, fontSize, {anchorCcp=ccp(0, 0), childNum=1})

        end
    end

end

function defenceEnemyRebelDetailSD:initHero(parent)
    local fontSize = G_getLS(20,18)
    local oneRowNum = 2
    local lineNum = math.ceil(6/oneRowNum)
    local parentWidth = G_getW(parent)
    local parentHeight = G_getH(parent)
    local heroIconScale = 0.5
    local sx = 10
    local interval = 10
    local bgWidth = (parentWidth - (sx*2) - interval*(oneRowNum-1))/oneRowNum
    local bgHeight = (parentHeight - (sx*2) - interval*(lineNum-1))/lineNum
    
    for i = 1, 6 do
        -- 位置
        local posX = (math.ceil(i/3) == 1) and (sx + (oneRowNum - 1) * (bgWidth + interval)) or sx
        local posY = (i%3 == 0) and (parentHeight - sx - 2 * (bgHeight + interval)) or (parentHeight - sx - ((i%3) - 1) * (bgHeight + interval))
        
        -- 将领头像下面的底板
        local heroBkg = G_addScale9Sp(parent, ccp(posX, posY), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(bgWidth, bgHeight), {anchorCcp=ccp(0, 1)})
    
        -- 将领ID
        local heroId = self.fleetCfg.heros[i]
        local heroCfg = heroVoApi:getHeroListCfg(heroId)
        if heroCfg then
            -- 将领星级
            local star = self.enemyCfg.heroColor[i]

            -- 将领头像
            local heroSp=heroVoApi:getHeroIcon(heroId, star)
            heroSp:setScale(heroIconScale)
            heroSp:setAnchorPoint(ccp(0, 0.5))
            heroSp:setPosition(ccp(30, bgHeight/2))
            heroBkg:addChild(heroSp)
    
            -- 将领名字
            local nameStr = getlocal(heroCfg.heroName)
            local nameLb = G_addLb(heroBkg, ccp(heroSp:getPositionX() + G_getW(heroSp)*heroIconScale + 15, heroSp:getPositionY() + G_getH(heroSp)/2 * heroIconScale), nameStr, fontSize, {anchorCcp=ccp(0, 1), childNum=1})

            -- 将领等级
            G_addLb(heroBkg, ccp(nameLb:getPositionX(), heroSp:getPositionY() - G_getH(heroSp)/2 * heroIconScale), G_LV()..self.enemyCfg.heroLv, fontSize, {anchorCcp=ccp(0, 0), childNum=1})

        end
    end
end

function defenceEnemyRebelDetailSD:initSuperEquip(parent)

end

function defenceEnemyRebelDetailSD:initAI(parent)

end

function defenceEnemyRebelDetailSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:switchTab(idx)
end

function defenceEnemyRebelDetailSD:switchTab(tabIdx)
    if tabIdx==nil then
        tabIdx=1
    end
    for i=1,self.allTabNum do
        if(i==tabIdx)then
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(0, 0))
                self.layerTb[i]:setVisible(true)
            end
        else
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(999999,0))
                self.layerTb[i]:setVisible(false)
            end
        end
    end
end

function defenceEnemyRebelDetailSD:getTabPic()
    local picName,picNameDown
    if self.allTabNum>=4 then
        picName,picNameDown = G_getTabPicName(3)
    elseif self.allTabNum>=2 then
        picName,picNameDown = G_getTabPicName(1)
    else
        picName,picNameDown = G_getTabPicName(2)
    end
    return picName,picNameDown
end

function defenceEnemyRebelDetailSD:dispose()
    spriteController:removeTexture("public/platWar/platWar_troopIndex.jpg")

    self.layerNum = nil
    self.allTabNum = nil
    self.nextRoundNum = nil
    self.roundTotalCfg = nil
    self.enemyCfg = nil
    self.fleetCfg = nil

    for k1, v1 in pairs(self.layerTb) do
        if self.layerTb[k1] then
            self.layerTb[k1] = nil
        end
    end
    self.layerTb = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end