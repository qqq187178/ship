-- 战舰涂装 第2页
boatSkinDialogTab2={}

function boatSkinDialogTab2:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.selectSysId = 1
    nc.layerList = {}
    nc.needRefreshTab1 = false

	return nc
end

function boatSkinDialogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    self:initTabMenu()
    self:initTypeSystem()
    self:initFuncBtn()

	return self.bgLayer
end

function boatSkinDialogTab2:initTabMenu()
    local allTabs = {}
    local function tabChangeStatus(flag)
        local tabBtnItem = allTabs[self.selectSysId] 
        if tabBtnItem then
            tabBtnItem:setEnabled(flag)
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            if tabBtnLabel then
                if flag==true then
                    tabBtnLabel:setColor(G_tabTitleColorUnselected)
                else
                    tabBtnLabel:setColor(G_tabTitleColorSelected)
                end
            end
        end
    end
    local function clickTabHandler(tag)
        if self.selectSysId~=tag then
            tabChangeStatus(true)
            self.selectSysId = tag
            tabChangeStatus(false)
            self:showTypeLayer()
        end
    end
    local num = #boatSkinCfg.level
    local posXTb = G_getIconSequencePosx(2,160,G_VisibleSizeWidth/2,num)
    local tabMenu = CCMenu:create()
    local picName,picNameDown = G_getTabPicName(3)
    for k=1,num do
        local tabItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
        tabItem:registerScriptTapHandler(clickTabHandler)
        tabItem:setAnchorPoint(ccp(0.5,1))
        tabItem:setPosition(posXTb[k],G_VisibleSizeHeight-170)
        tabItem:setScale((G_VisibleSizeWidth/num-5)/tabItem:getContentSize().width)
        tabMenu:addChild(tabItem)
        tabItem:setTag(k)
        allTabs[k] = tabItem

        local lb=GetTTFLabelWrap(getlocal("alienArms_ship_name"..boatSkinVoApi:getTypeIdByIdx(k)),G_getLS(22,18),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabItem:getContentSize().width/2,tabItem:getContentSize().height/2))
        tabItem:addChild(lb,1)
        lb:setScale(1/tabItem:getScale())
        lb:setTag(31)
        if k~=1 then
            lb:setColor(G_tabTitleColorUnselected)
        else
            tabItem:setEnabled(false)
            lb:setColor(G_tabTitleColorSelected)
        end
    end
    tabMenu:setPosition(0,0)
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(tabMenu)

end

function boatSkinDialogTab2:showTypeLayer()
    if self.layerList then
        for k,v in pairs(self.layerList) do
            if k==self.selectSysId then
                v:setPosition(0,0)
                v:setVisible(true)
            else
                v:setPosition(-9999,-9999)
                v:setVisible(false)
            end
        end
    end
    self:initFuncBtn()
end

function boatSkinDialogTab2:initTypeSystem()
    
    local num = #boatSkinCfg.level
    for k=1,num do 
        self:initTypeLayer(k)
    end
end

function boatSkinDialogTab2:initTypeLayer(sysId)

    if self.layerList[sysId] then
        self.layerList[sysId]:removeFromParentAndCleanup(true)
        self.layerList[sysId] = nil
    end

    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),function()end)
    contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-255))
    contentBg:setAnchorPoint(ccp(0,0))
    contentBg:setPosition(0,0)
    contentBg:setTouchPriority(-(self.layerNum-1)*20-2)
    contentBg:setOpacity(0)
    self.bgLayer:addChild(contentBg,3)
    self.layerList[sysId] = contentBg
    if self.selectSysId~=sysId then
        contentBg:setVisible(false)
    end

    local bgWidth = contentBg:getContentSize().width
    local bgHeight = contentBg:getContentSize().height

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/boatRace/boatSkin/boatSkin_skinDisBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(bgWidth/2,bgHeight)
    if G_VisibleSizeHeight<=960 then
        topBg:setScale(0.9)
    else
        topBg:setScale(1.1)
    end
    contentBg:addChild(topBg)

    local fleetTypeLb = GetTTFLabelWrap(getlocal("boatSkin_systemTab"..sysId),G_t5,CCSizeMake(bgWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    fleetTypeLb:setAnchorPoint(ccp(0.5,1))
    fleetTypeLb:setPosition(bgWidth/2,bgHeight-10)
    contentBg:addChild(fleetTypeLb)

    local typeId = boatSkinVoApi:getTypeIdByIdx(sysId)
    local fleetKey = boatSkinCfg.typeList[typeId].pic
    local fleetCfg = G_getFleetCfgByKey(fleetKey)
    local fleetBigSp = CCSprite:createWithSpriteFrameName(fleetCfg.iconBig)
    fleetBigSp:setAnchorPoint(ccp(0.5,1))
    fleetBigSp:setPosition(bgWidth/2,fleetTypeLb:getPositionY()-fleetTypeLb:getContentSize().height-10)
    if G_VisibleSizeHeight<=960 then
        fleetBigSp:setScale(0.75)
    else
        fleetBigSp:setScale(0.85)
    end
    contentBg:addChild(fleetBigSp)

    local sysLevel = boatSkinVoApi:getSkinSysLv(sysId)
    local sysLvStr = G_LV()..sysLevel
    if sysLevel>=boatSkinVoApi:getUpgradeMaxLevel() then
        sysLvStr = sysLvStr.." ("..getlocal("donatePointMax")..")"
    end
    local sysLvLb = GetTTFLabelWrap(sysLvStr,25,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    sysLvLb:setAnchorPoint(ccp(0.5,0))
    sysLvLb:setPosition(bgWidth/2,topBg:getPositionY()-topBg:getContentSize().height*topBg:getScale()+5)
    contentBg:addChild(sysLvLb)

    local posY = topBg:getPositionY()-topBg:getContentSize().height*topBg:getScale()-15

    local unlockStr = boatSkinVoApi:getNextUnlockPrompt(sysId)
    if unlockStr then
        local unlockPrompt = GetTTFLabelWrap(unlockStr,G_t15,CCSizeMake(bgWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        unlockPrompt:setAnchorPoint(ccp(0.5,1))
        unlockPrompt:setPosition(bgWidth/2,posY)
        contentBg:addChild(unlockPrompt)
        posY = posY - unlockPrompt:getContentSize().height - 15
    end

    -- 属性数据 背景
    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),function()end)
    bottomBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,posY-220))
    bottomBg:setAnchorPoint(ccp(0.5,1))
    bottomBg:setPosition(G_VisibleSizeWidth/2,posY)
    contentBg:addChild(bottomBg)

    local attTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    attTitleBg:setAnchorPoint(ccp(0.5,1))
    attTitleBg:setPosition(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height)
    bottomBg:addChild(attTitleBg)

    local fleetAttLb = GetTTFLabelWrap(getlocal("boatSkin_systemUpTitle"),G_t5,CCSizeMake(bottomBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    fleetAttLb:setAnchorPoint(ccp(0.5,1))
    fleetAttLb:setPosition(bottomBg:getContentSize().width/2,bottomBg:getContentSize().height-5)
    bottomBg:addChild(fleetAttLb)

    local sysAttTb = boatSkinVoApi:getSkinSysAtt(sysId)
    local nextLvAtt = nil
    if sysLevel<boatSkinVoApi:getUpgradeMaxLevel() then
        nextLvAtt = boatSkinVoApi:getSkinSysAtt(sysId,sysLevel+1)
    end
    attPosY = fleetAttLb:getPositionY()-fleetAttLb:getContentSize().height-20
    for k,v in pairs(sysAttTb) do
        if v[2] and v[2]>0 then
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(22,18),CCSizeMake(G_getLS(bottomBg:getContentSize().width/4-50,150),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            attNameLb:setAnchorPoint(ccp(0,1))
            attNameLb:setPosition(((k+1)%2)*bottomBg:getContentSize().width/2,attPosY)
            attNameLb:setColor(G_subTitleColor)
            bottomBg:addChild(attNameLb)

            local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(22,16))
            attValueLb:setAnchorPoint(ccp(0,0.5))
            attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
            bottomBg:addChild(attValueLb)

            if nextLvAtt and nextLvAtt[k] then
                local skinAddAttLb = GetTTFLabel("("..redEquipVoApi:getEffectValueStr(nextLvAtt[k][1],nextLvAtt[k][2],true)..")",G_getLS(20,16))
                skinAddAttLb:setAnchorPoint(ccp(0,0.5))
                skinAddAttLb:setPosition(attValueLb:getPositionX()+attValueLb:getContentSize().width+15,attValueLb:getPositionY())
                skinAddAttLb:setColor(G_ColorEquipGreen)
                bottomBg:addChild(skinAddAttLb)
            end

            if k%2==0 then
                attPosY = attPosY - attNameLb:getContentSize().height - G_is5x(25,5)
            end
        end
    end
end

function boatSkinDialogTab2:initFuncBtn()

    local posX = G_VisibleSizeWidth*3/4 + 50
    local btnPosY = 100
    self.propEnough = {true,true,true,true}
    if self.funcMenu==nil then
        self.funcMenu = CCMenu:create()

        local function funcHandler(tag)
            if tag==1 then
                G_closeAllCommonDialog()
                boatRaceVoApi:showShopDialog(3)
            elseif tag==2 then
                boatSkinVoApi:showBookSmallDialog(self.layerNum+1,self)
            else
                if self.propEnough[self.selectSysId]==false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notenoughprop"),28)
                    do return end
                end
                local function upgradeCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        local sysCfg = boatSkinVoApi:getSysLevelCfg(self.selectSysId,boatSkinVoApi:getSkinSysLv(self.selectSysId))
                        if sysCfg.unlock then
                            boatSkinVoApi:showSkinUnlockSmallDialog(self.layerNum+1,self,sysCfg.unlock)
                        end
                        self.needRefreshTab1 = true
                        self:initTypeLayer(self.selectSysId)
                        self:initFuncBtn()
                    end
                end
                socketHelper:boatSkinLevelUp(upgradeCallBack,self.selectSysId)
            end 
        end

        local gotoItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",funcHandler,nil,getlocal("boatSkin_funcBtn1"),25)
        gotoItem:setAnchorPoint(ccp(0.5,1))
        gotoItem:setPosition(G_VisibleSizeWidth/4-50,btnPosY)
        self.funcMenu:addChild(gotoItem)
        gotoItem:setTag(1)

        local bookItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",funcHandler,nil,getlocal("boatSkin_funcBtn2"),25)
        bookItem:setAnchorPoint(ccp(0.5,1))
        bookItem:setPosition(G_VisibleSizeWidth/2,btnPosY)
        self.funcMenu:addChild(bookItem)
        bookItem:setTag(2)

        self.upgradeItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",funcHandler,nil,getlocal("boatSkin_funcBtn3"),25)
        self.upgradeItem:setAnchorPoint(ccp(0.5,1))
        self.upgradeItem:setPosition(posX,btnPosY)
        self.funcMenu:addChild(self.upgradeItem)
        self.upgradeItem:setTag(3)

        self.funcMenu:setPosition(0,0)
        self.funcMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(self.funcMenu)
    end

    if self.costBg~=nil then
        self.costBg:removeFromParentAndCleanup(true)
        self.costBg = nil
    end
    self.costBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,1,1),function()end)
    self.costBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,200))
    self.costBg:setAnchorPoint(ccp(0,0))
    self.costBg:setPosition(0,btnPosY)
    self.costBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.costBg:setOpacity(0)
    self.bgLayer:addChild(self.costBg,3)

    
    local sysLevel= boatSkinVoApi:getSkinSysLv(self.selectSysId)
    btnPosY = 5
    if sysLevel<boatSkinVoApi:getUpgradeMaxLevel() then
        if self.upgradeItem then
            self.upgradeItem:setEnabled(true)
        end
        local sysCfg = boatSkinVoApi:getSysLevelCfg(self.selectSysId,sysLevel+1)
        if sysCfg.cost then
            for k,v in pairs(sysCfg.cost) do
                local item = {boatskin={[k..""]=v}}
                item = FormatItem(item)
                item = item[1]
                local iconSp = G_getItemIcon(item,40,true,self.layerNum+1,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,true)
                iconSp:setAnchorPoint(ccp(1,0))
                iconSp:setPosition(posX-30,btnPosY)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-4)
                self.costBg:addChild(iconSp)

                local hasNum = boatSkinVoApi:getPropNumByKey(item.key)
                local numLb = GetTTFLabel(FormatNumber(hasNum).."/"..FormatNumber(item.num),20)
                numLb:setAnchorPoint(ccp(0,0.5))
                numLb:setPosition(iconSp:getPositionX()+5,iconSp:getPositionY()+20)
                self.costBg:addChild(numLb)
                if hasNum<item.num then
                    self.propEnough[self.selectSysId] = false
                    numLb:setColor(G_ColorRedFlower)
                else
                    numLb:setColor(G_ColorEquipGreen)
                end

                btnPosY = btnPosY + 40
            end
        end
    else
        if self.upgradeItem then
            self.upgradeItem:setEnabled(false)
        end
    end
end

function boatSkinDialogTab2:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil
end
