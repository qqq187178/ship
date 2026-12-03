superEquipGetDialogNew=commonDialog:new()

function superEquipGetDialogNew:new(tabIdx)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
		
	nc.tab1=nil
    nc.tab2=nil

    nc.layerTab1=nil
    nc.layerTab2=nil

    nc.selectedTabIndex = tabIdx or 0

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/redEquip/redEquipImage.plist")
    spriteController:addTexture("public/redEquip/redEquipImage.png")

    spriteController:addPlist("public/aliencampsite2.plist")
    spriteController:addTexture("public/aliencampsite2.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	return nc
end

function superEquipGetDialogNew:resetTab()
    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-87)
        else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-87)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setVisible(false)

    -- if self.closeBtn then
    --     self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    -- end
    -- if self.specialTabBtn then
    --     self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    -- end

    -- local function armsResHandler()
    --     PlayEffect(audioCfg.mouseClick)
    --     alienArmsVoApi:showResDialog(self.layerNum+1)
    -- end
    -- local armsResItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",armsResHandler,nil,getlocal("alienArms_armsRes"),27)
    -- armsResItem:setAnchorPoint(ccp(0.5,0.5))
    -- armsResItem:setScale(0.85)
    -- armsResItem:setPosition(G_VisibleSizeWidth/2,65)

    -- local btnMenu=CCMenu:createWithItem(armsResItem)
    -- btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    -- btnMenu:setPosition(ccp(0,0))
    -- self.bgLayer:addChild(btnMenu,1)

    -- local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    -- topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    -- topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- topForbidSp:setAnchorPoint(ccp(0.5, 0))
    -- topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    -- topForbidSp:setVisible(false)
    -- self.bgLayer:addChild(topForbidSp)

    -- local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    -- bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    -- bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    -- bottomForbidSp:setPosition(G_VisibleSizeWidth/2,150)
    -- bottomForbidSp:setVisible(false)
    -- self.bgLayer:addChild(bottomForbidSp)
end

function superEquipGetDialogNew:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType(idx+1)
    self:tabClickColor(idx)
end

function superEquipGetDialogNew:getDataByType(type)
    if(type==nil)then
        type=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    if(type==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipGetDialogTab1"
            self.tab1=superEquipGetDialogTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
            if(self.selectedTabIndex==0)then
                self:switchTab(1)
            end
        else
            self:switchTab(1)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipGetDialogTab2"
            self.tab2=superEquipGetDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex==1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
    end
end

function superEquipGetDialogNew:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function superEquipGetDialogNew:initContent()
	
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create("public/redEquip/redEquip_lottery.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setScaleY((G_VisibleSizeHeight-82)/towerBg:getContentSize().height)
    towerBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-82)
    self.bgLayer:addChild(towerBg)

end

function superEquipGetDialogNew:initTableView()
	self:initContent()
end

function superEquipGetDialogNew:tick()
	for i=1,2 do
        if self["tab"..i]~=nil and self["tab"..i].tick and (self.selectedTabIndex+1)==i then
            self["tab"..i]:tick()
        end
    end
end

function superEquipGetDialogNew:showCompleted()
    G_hideAllCommonDialog(self)
end

function superEquipGetDialogNew:dispose()

    G_displayAllCommonDialog()

    for i=1,2 do
        if self["tab"..i]~=nil and self["tab"..i].dispose then
            self["tab"..i]:dispose()
        end
    end
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/redEquip/redEquipImage.plist")
    spriteController:removeTexture("public/redEquip/redEquipImage.png")

    spriteController:removePlist("public/aliencampsite2.plist")
    spriteController:removeTexture("public/aliencampsite2.png")
end
