-- 超级装备 科技树第一页（科技）
seTechTreeDialogTab1={}

function seTechTreeDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	spriteController:addPlist("public/redEquip/redEquipImage.plist")
    spriteController:addTexture("public/redEquip/redEquipImage.png")
    spriteController:addPlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")
	return nc
end

function seTechTreeDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create("public/redEquip/redEquip_techTree.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-83)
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
        local strTb = {getlocal("seTechTree_info1"),getlocal("seTechTree_info2"),getlocal("seTechTree_info3"),getlocal("seTechTree_info4"),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(G_VisibleSizeWidth-80,G_VisibleSizeHeight-220)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoMenu,2)

    self:initContent()

	return self.bgLayer
end

function seTechTreeDialogTab1:initContent()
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

    local posTb = { {G_VisibleSizeWidth/2,G_VisibleSizeHeight-425+15},
    				{G_VisibleSizeWidth/2,G_VisibleSizeHeight-260+15}, 
    				{G_VisibleSizeWidth/2-200,G_VisibleSizeHeight-425+15}, 
    				{G_VisibleSizeWidth/2,G_VisibleSizeHeight-600+15}, 
    				{G_VisibleSizeWidth/2+200,G_VisibleSizeHeight-425+15}, 
    			}
    local treeCfg = redEquipVoApi:getTreeCfg()
    local function clickHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if redEquipVoApi:checkClassUnlock(tag)==false then
        	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),redEquipVoApi:getUnlockStr(treeCfg[tag].type,treeCfg[tag].para1,treeCfg[tag].para2),30)
        	do return end
        end
        redEquipVoApi:showTechTreeDetailDialog(self.layerNum+1,tag)
    end
    local btnMenu = CCMenu:create()
    for k,v in pairs(equipTreeCfg.unlock) do
    	local iconPicName = "equipTree_icon"..k..".png"
    	if redEquipVoApi:checkClassUnlock(k)==false then
    		iconPicName = "seMaster_lock.png"
    	end
    	local iconBgItem = GetButtonItem7("equipTree_iconBg1.png",iconPicName,clickHandler,0.9)
    	iconBgItem:setPosition(posTb[k][1],posTb[k][2])
    	btnMenu:addChild(iconBgItem)
    	iconBgItem:setTag(k)

        local levelBgSp = CCSprite:createWithSpriteFrameName("equipTree_numBg.png")
        levelBgSp:setAnchorPoint(ccp(0.5,1))
        levelBgSp:setPosition(iconBgItem:getContentSize().width/2,G_getLS(15,30))
        iconBgItem:addChild(levelBgSp,1)

        local levelLb = GetTTFLabelWrap(redEquipVoApi:getClassTotalLevel(k).."/"..redEquipVoApi:getClassMaxLevel(k),G_t5,CCSizeMake(levelBgSp:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        levelLb:setPosition(getCenterPoint(levelBgSp))
        levelBgSp:addChild(levelLb)

        local techNameLb = GetTTFLabelWrap(redEquipVoApi:getTreeName(k),G_getLS(22,16),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        techNameLb:setAnchorPoint(ccp(0.5,1))
        techNameLb:setPosition(iconBgItem:getPositionX(),iconBgItem:getPositionY()-iconBgItem:getContentSize().height/2*0.9-G_getLS(20,5))
        techNameLb:setColor(G_subTitleColor)
        self.contentBg:addChild(techNameLb)
    end
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.contentBg:addChild(btnMenu)

    local titleBg = CCSprite:createWithSpriteFrameName("aD_bgTitle.png")
    titleBg:setAnchorPoint(ccp(0.5,1))
    titleBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-700)
    self.contentBg:addChild(titleBg)

    local titleLb = GetTTFLabelWrap(getlocal("seTechTree_addInfo1"),G_t5,CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
    if G_VisibleSizeHeight>960 then
        oneHeight = 60
    end
    local tvHeight = bottomBg:getPositionY()-50
    local attUp = redEquipVoApi:getTreeAllAttUp()
    self.pageList = {}
    for i=1,3 do
        local attBgLayer = CCLayer:create()--LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
        attBgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,tvHeight))
        attBgLayer:setAnchorPoint(ccp(0,0))
        attBgLayer:setPosition(0,50)
        attBgLayer:setVisible(false)
        self.contentBg:addChild(attBgLayer,1)

        local treeType = i
        local attY = tvHeight-30
        local showAttUp = superEquipVoApi:getEquipAttUpForShow(attUp[treeType] or {})
        for k,v in pairs(showAttUp) do
            local attNameLb=GetTTFLabel(getlocal("superEquip_attUp_"..v[1]),G_t4)
            attNameLb:setAnchorPoint(ccp(0,1))
            attNameLb:setPosition(G_getLS(60,30)+50*(k%2)+((k-1)%2)*G_VisibleSizeWidth/2,attY)
            attBgLayer:addChild(attNameLb)

            local attLbAdd=GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_t5)
            attLbAdd:setAnchorPoint(ccp(0,1))
            attLbAdd:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width + 5,attY)
            -- attLbAdd:setScaleY(1/bgScaleY)
            attBgLayer:addChild(attLbAdd)
            if ((k-1)%2)==1 then
                attY = attY - oneHeight
            end
        end

        self.pageList[i] = attBgLayer
    end

    self.selectedPageIndex = 1

    local function updateDetail(tag)
        self.selectedPageIndex = tag
        if titleLb then
            titleLb:setString(getlocal("seTechTree_addInfo"..tag))
        end
    end
    require "luascript/script/componet/pageDialog"
    local pageLayer=pageDialog:new()
    pageLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,tvHeight),CCRect(20, 20, 10, 10),self.contentBg,ccp(0,0),self.layerNum,self.selectedPageIndex,self.pageList,false,true,updateDetail,ccp(30,tvHeight/2+45),ccp(G_VisibleSizeWidth-30,tvHeight/2+45))

end

function seTechTreeDialogTab1:dispose()
	
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
		self.bgLayer = nil
	end

	self = nil

	spriteController:removePlist("public/redEquip/redEquipImage.plist")
    spriteController:removeTexture("public/redEquip/redEquipImage.png")
    spriteController:removePlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/redEquip/redEquip_techTree.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/aD_contentBg.jpg")

end
