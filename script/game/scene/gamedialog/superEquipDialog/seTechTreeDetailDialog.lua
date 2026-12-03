-- 超级装备 科技树第一页（科技）
seTechTreeDetailDialog=commonDialog:new()

function seTechTreeDetailDialog:new(class)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.class = class

	return nc
end

function seTechTreeDetailDialog:initTableView()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create("public/redEquip/redEquip_lottery.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
    towerBg:setScaleY(1.3)
    self.bgLayer:addChild(towerBg)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("seTechTree_techInfo1"),getlocal("seTechTree_techInfo2"),getlocal("seTechTree_techInfo3"),getlocal("seTechTree_techInfo4"),getlocal("seTechTree_techInfo5"),getlocal("seTechTree_techInfo6")}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    if G_VisibleSizeHeight == 960 then
        infoItem:setPosition(G_VisibleSizeWidth-60,G_VisibleSizeHeight-120)
    else
        infoItem:setPosition(G_VisibleSizeWidth-60,G_VisibleSizeHeight-130)
    end

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoMenu,2)

    self:initContent()

end

function seTechTreeDetailDialog:initContent()
	if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(ccp(0,0))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    local posX = 30
    local posY
    if G_isIphoneX() == true then
        posY = G_VisibleSizeHeight-130
    elseif G_isIphone5() == true then
        posY = G_VisibleSizeHeight-120
    else
        posY = G_VisibleSizeHeight-105
    end
    local propIconHeight = 50
    local showPropTb = FormatItem(equipTreeCfg.main.useItem)
    for k,v in pairs(showPropTb) do

        local propSp = G_getItemIcon(v,propIconHeight,true,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        propSp:setAnchorPoint(ccp(0,0.5))
        propSp:setPosition(posX,posY)
        self.contentBg:addChild(propSp,1)

        local propNumLb = GetTTFLabel("x"..bagVoApi:getItemNumId(v.id),G_t4)
        propNumLb:setAnchorPoint(ccp(0,0.5))
        propNumLb:setPosition(propSp:getPositionX()+propIconHeight+2,posY)
        self.contentBg:addChild(propNumLb,1)

        posX = propNumLb:getPositionX()+propNumLb:getContentSize().width+30
    end

    local treeDetailCfg = redEquipVoApi:getTreeTechCfg(self.class)

    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if redEquipVoApi:checkTechUnlock(self.class,tag)==false then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("seTechTree_techUnlockPrompt",{treeDetailCfg[tag].condition}),30)
        	do return end
        end
        redEquipVoApi:showTechUpgradeSmallDialog(self.layerNum+1,self,self.class,tag)
    end

    posY = G_VisibleSizeHeight - 180
    local posXTb = {150,320,490,490,320,150,150,320,490,490,320,150}
    local diffY = 150
    if G_isIphoneX() == true then

    elseif G_isIphone5() == true then
        posY = posY + 40
    else
        posY = posY + 60
        diffY = 130
    end

    local iconNum = #treeDetailCfg
    local btnMenu = CCMenu:create()
    for k,v in pairs(treeDetailCfg) do
    	local iconPicName = nil
    	if redEquipVoApi:checkTechUnlock(self.class,k)==false then
    		iconPicName = "seMaster_lock.png"
    	end
    	local iconBgItem = self:getTechItem(clickHandler,"equipTree_iconBg2.png",iconPicName==nil and v.icon1 or iconPicName,iconPicName==nil and v.icon2 or nil,v.layer1,v.layer2)
        iconBgItem:setAnchorPoint(ccp(0.5,1))
    	iconBgItem:setPosition(posXTb[k],posY-math.floor((k-1)/3)*diffY)
    	btnMenu:addChild(iconBgItem)
    	iconBgItem:setTag(k)

        local levelBgSp = CCSprite:createWithSpriteFrameName("equipTree_numBg.png")
        levelBgSp:setAnchorPoint(ccp(0.5,1))
        levelBgSp:setPosition(iconBgItem:getContentSize().width/2,15)
        iconBgItem:addChild(levelBgSp,1)

        local levelLb = GetTTFLabelWrap(redEquipVoApi:getTechLevel(self.class,k).."/"..v.maxLv,G_t5,CCSizeMake(levelBgSp:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        levelLb:setPosition(getCenterPoint(levelBgSp))
        levelBgSp:addChild(levelLb)

        if k==iconNum then -- 最后一个科技
            posY = posY-math.floor((k-1)/3)*diffY - diffY
        else
            local nextTechStatus = redEquipVoApi:getTechLineStatus(self.class,k)
            local techLineSp = CCSprite:createWithSpriteFrameName("equipTree_line"..nextTechStatus..".png")
            techLineSp:setAnchorPoint(ccp(0.5,1))
            techLineSp:setPosition(iconBgItem:getPositionX(),iconBgItem:getPositionY()-iconBgItem:getContentSize().height/2)
            techLineSp:setScale(2)
            self.contentBg:addChild(techLineSp,4)
            -- 画线
            if k==4 or k==5 or k==10 or k==11 then
                techLineSp:setRotation(90)
            elseif k%3~=0 then
                techLineSp:setRotation(-90)
            end
        end
    end
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.contentBg:addChild(btnMenu,5)

    local titleBg = CCSprite:createWithSpriteFrameName("aD_bgTitle.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(G_VisibleSizeWidth/2,posY)
    self.contentBg:addChild(titleBg)

    local unLockCfg = redEquipVoApi:getTreeCfg(self.class)
    local titleLb = GetTTFLabelWrap(getlocal("seTechTree_addInfo"..unLockCfg.effectNeed),G_t5,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2+5)
	titleBg:addChild(titleLb)

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bottomBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bottomBg:setAnchorPoint(ccp(0.5, 1))
    bottomBg:setPosition(G_VisibleSizeWidth / 2, titleBg:getPositionY()-titleBg:getContentSize().height)
    local bgScaleY = bottomBg:getPositionY()/bottomBg:getContentSize().height
    bottomBg:setScaleY(bgScaleY)
    self.contentBg:addChild(bottomBg)
    	
	local oneHeight = 35
    local attUp = redEquipVoApi:getClassAttUp(self.class)
    local attY = bottomBg:getContentSize().height-10
    if G_isIphoneX() == true then

    elseif G_isIphone5() == true then
        oneHeight = 32
    else
        attY = attY + 7
        oneHeight = 32
    end
    local showAttUp = superEquipVoApi:getEquipAttUpForShow(attUp[unLockCfg.effectNeed] or {})
    for k,v in pairs(showAttUp) do
        local attNameLb=GetTTFLabel(getlocal("superEquip_attUp_"..v[1]),G_t4)
        attNameLb:setAnchorPoint(ccp(0,1))
        attNameLb:setPosition(G_getLS(60,30)+50*(k%2)+((k-1)%2)*G_VisibleSizeWidth/2,attY)
        attNameLb:setScaleY(1/bgScaleY)
        bottomBg:addChild(attNameLb,1)

        local attLbAdd=GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_t5)
        attLbAdd:setAnchorPoint(ccp(0,1))
        attLbAdd:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width + 5,attY)
        attLbAdd:setScaleY(1/bgScaleY)
        bottomBg:addChild(attLbAdd,1)
        if ((k-1)%2)==1 then
            attY = attY - oneHeight
        end
    end

    --一键升级
    local function gotoUpgradeLv(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local totalLv = redEquipVoApi:getClassTotalLevel(self.class)
        local maxLv = redEquipVoApi:getClassMaxLevel(self.class)
        if totalLv < maxLv then
            local upIndex--待升级的科技index
            local nextLv
            for i=1,SizeOfTable(treeDetailCfg) do
                if redEquipVoApi:checkTechUnlock(self.class,i)==true then
                    local techCfg = redEquipVoApi:getTreeTechCfg(self.class,i)
                    local nowLv = redEquipVoApi:getTechLevel(self.class,i)
                    if techCfg and nowLv < techCfg.maxLv then
                        upIndex = i
                        nextLv = nowLv + 1
                        break
                    end
                end
            end
            if upIndex and nextLv then
                local costNotEnought = false--升级所需材料不足
                local costProp = FormatItem(redEquipVoApi:getTechUpgradeCostProp(self.class,upIndex,nextLv),nil,true)
                for k,v in pairs(costProp) do
                    if bagVoApi:getItemNumId(v.id) < v.num then
                        costNotEnought = true
                        break
                    end
                end
                if costNotEnought == true then
                    local function gotoGetHandler()
                        self.upgradeFlag = false
                        self:close()
                        G_goToDialog2New("superEquip",3,true)
                        superEquipVoApi:showGetEquipDialog(5,nil,1)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoGetHandler,getlocal("dialog_title_prompt"),getlocal("seTechTree_no_prop1"),nil,self.layerNum+1)
                else
                    local function upSuccessBack(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                            self:initContent()
                        end
                    end
                    local function sureToUp()
                        socketHelper:redEquipTechUpgradeOneKey(self.class,upSuccessBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToUp,getlocal("dialog_title_prompt"),getlocal("seTechTree_upOneKey_tip"),nil,self.layerNum+1)
                end
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30051"),28)
        end
    end
    local upItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoUpgradeLv,nil,getlocal("tactical_btn_upLv"),25)
    upItem:setAnchorPoint(ccp(0.5,0.5))
    local upMenu=CCMenu:createWithItem(upItem)
    upMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(upMenu)
    upMenu:setPosition(ccp(self.contentBg:getContentSize().width/2 - 160,45))
    local totalLv = redEquipVoApi:getClassTotalLevel(self.class)
    local maxLv = redEquipVoApi:getClassMaxLevel(self.class)
    upItem:setEnabled(totalLv < maxLv)


    --重置
    local function gotoReset(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local highClassTb = equipTreeCfg.main.resetPre[self.class]
        local highFlag = false--是否有重置该科技需要先重置的科技。
        if highClassTb and SizeOfTable(highClassTb) > 0 then
            for k,v in pairs(highClassTb) do
                -- print("~~~~~~~~~highClassTb: ",redEquipVoApi:checkClassUnlock(v), redEquipVoApi:getClassTotalLevel(v), v, k)
                if redEquipVoApi:checkClassUnlock(v)==true and redEquipVoApi:getClassTotalLevel(v) > 0 then
                    highFlag = true
                    break
                end
            end
        end
        if highFlag == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("seTechTree_reset_tip1"),30)
        else
            local totalLv = redEquipVoApi:getClassTotalLevel(self.class)
            if totalLv > 0 then
                local costGems = equipTreeCfg.main.resetCost[self.class] * totalLv--重置花费的钻石
                local function resetSuccessBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        playerVoApi:setGems(playerVoApi:getGems()-costGems)
                        self:initContent()
                        G_dadian2("se_tech_tree_"..self.class,1)
                    end
                end
                local function sureToReset()
                    if playerVoApi:getGems()<costGems then
                        GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),self.layerNum+1,costGems,nil)
                    else
                        socketHelper:redEquipTechReset(self.class,costGems,resetSuccessBack)
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToReset,getlocal("dialog_title_prompt"),getlocal("seTechTree_reset_tip2",{costGems,equipTreeCfg.main.returnRate * 100}),nil,self.layerNum+1)
            end
        end
    end
    local resetItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",gotoReset,nil,getlocal("dailyTaskReset"),25)
    resetItem:setAnchorPoint(ccp(0.5,0.5))
    local resetMenu=CCMenu:createWithItem(resetItem)
    resetMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(resetMenu)
    resetMenu:setPosition(ccp(self.contentBg:getContentSize().width/2 + 160,45))
    local totalLv = redEquipVoApi:getClassTotalLevel(self.class)
    resetItem:setEnabled(totalLv > 0)
end

function seTechTreeDetailDialog:getTechItem(handler,btnName,iconName1,iconName2,iconLayer1,iconLayer2)

    local spTb = {}
    local selectN = CCSprite:createWithSpriteFrameName(btnName)
    -- 按下效果为缩小
    local selectS = CCSprite:createWithSpriteFrameName(btnName)
    selectS:setScale(0.9)
    selectS:setPosition(selectS:getContentSize().width*0.05,selectS:getContentSize().height*0.05)
    local selectD = GraySprite:createWithSpriteFrameName(btnName)
    table.insert(spTb,selectN)
    table.insert(spTb,selectS)
    table.insert(spTb,selectD)
    for k,v in pairs(spTb) do

        if iconName2~=nil then
            local iconSp1 = CCSprite:createWithSpriteFrameName(iconName1)
            iconSp1:setPosition(38,110-42)
            v:addChild(iconSp1,1+iconLayer1)
            iconSp1:setScale(0.75)

            local iconSp2 = CCSprite:createWithSpriteFrameName(iconName2)
            iconSp2:setPosition(72,110-70)
            v:addChild(iconSp2,1+iconLayer2)
            iconSp2:setScale(0.75)
        else
            local iconSp = CCSprite:createWithSpriteFrameName(iconName1)
            iconSp:setPosition(getCenterPoint(v))
            v:addChild(iconSp,1)
        end
    end  
    local menuItem3 = CCMenuItemSprite:create(selectN,selectS,selectD)
    menuItem3:registerScriptTapHandler(handler)
    return menuItem3
end

function seTechTreeDetailDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function seTechTreeDetailDialog:dispose()
	
    eventDispatcher:dispatchEvent("redEquip.tech.refresh")
    
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
    G_displayAllCommonDialog()
end
