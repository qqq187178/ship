planeAttack2Dialog=commonDialog:new()

function planeAttack2Dialog:new(planeId)
  local nc={}
  setmetatable(nc,self)
  self.__index=self

  nc.tab1=nil
  nc.tab2=nil
  nc.layerTab1=nil
  nc.layerTab2=nil
  nc.planeId=planeId

  nc.bottomLayer = nil
  nc.planeBuildLv = nil

  return nc
end

function planeAttack2Dialog:resetTab()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/plane/planeModuleImage.plist")
    spriteController:addTexture("public/plane/planeModuleImage.pvr.ccz")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        
    local index=0
    local tabHeight=3
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    self:tabClick(self.selectedTabIndex,false)
    self:initBottom()
end

function planeAttack2Dialog:tabClick(idx,eFlag)
    if eFlag==nil then
        eFlag=true
    end
    if eFlag then
        PlayEffect(audioCfg.mouseClick)
    end
    
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType1(idx+1)

    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
        if otherGuideMgr.curStep==59 then
            if idx==0 then
                otherGuideMgr:toNextStep(60)
            end
        end
    end
end

function planeAttack2Dialog:getDataByType1(type)
    if(type==nil)then
        type=1
    end
    if(type==1)then
        if(self.tab1==nil)then
            self.planeBuildLv = planeVoApi:getPlaneLevel()
            require "luascript/script/game/scene/gamedialog/plane/planeEquipedDialog"
            self.tab1=planeEquipedDialog:new()
            self.layerTab1=self.tab1:init(self.layerNum,self,self.planeId)
            self.bgLayer:addChild(self.layerTab1)
            if(self.selectedTabIndex==0)then
                self:switchTab(1)
            end
        else
            self:switchTab(1)
            if self.tab1 and self.tab1.refreshTv and self.planeBuildLv~=planeVoApi:getPlaneLevel() then
                self.planeBuildLv=planeVoApi:getPlaneLevel()
                self.tab1:refreshTv()
            end
        end
    elseif(type==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/plane/planeSkillDialog"
            self.tab2=planeSkillDialog:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex==1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
    end
    if type==1 then
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-185))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160))
    else
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-255))
        self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160))
    end
end

function planeAttack2Dialog:switchTab(tabType)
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
        if self["tab"..i] and self["tab"..i].updateUI and (i==tabType) then
            self["tab"..i]:updateUI()
        end
    end
end

function planeAttack2Dialog:initBottom()
    local function refreshFreeFlag(event,data)
        if self.freeGetFlagIcon then
            if planeVoApi:checkIfHadFreeCost()==true then
                self.freeGetFlagIcon:setVisible(true)
            else
                self.freeGetFlagIcon:setVisible(false)
            end
        end
    end
    self.refreshListener=refreshFreeFlag
    eventDispatcher:addEventListener("skill.freeget.refresh",self.refreshListener)

    self.bottomLayer = CCLayer:create()
    self.bottomLayer:setPosition(0,0)
    self.bgLayer:addChild(self.bottomLayer)

    local btnScale=0.8
    local strSize2=G_getLS(20,16)
    local posXTb = {90,245,395,550}

    local function bookHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeVoApi:showSkillBookDialog(self.layerNum+1,self)
    end

    -- 技能图鉴
    local bookItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",bookHandler,1,getlocal("plane_skill_book_title"),strSize2/btnScale)
    bookItem:setScale(btnScale)
    bookItem:setPosition(ccp(posXTb[1],55))

    local function getHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeVoApi:showGetDialog(self.layerNum+1)
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
            if otherGuideMgr.curStep==61 then
                otherGuideMgr:toNextStep(62)
            end
        end
    end

    -- 装备获取
    local itemGet=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",getHandler,2,getlocal("skill_lottery"),strSize2/btnScale)
    itemGet:setScale(btnScale)
    itemGet:setPosition(ccp(posXTb[2],55))
    local capInSet1=CCRect(17, 17, 1, 1)
    local function touchClick()
    end
    self.freeGetFlagIcon=LuaCCScale9Sprite:createWithSpriteFrameName("newNumBg.png",capInSet1,touchClick)
    self.freeGetFlagIcon:setPosition(ccp(itemGet:getContentSize().width-5,itemGet:getContentSize().height))
    itemGet:addChild(self.freeGetFlagIcon,1)
    if planeVoApi:checkIfHadFreeCost() == true then
        self.freeGetFlagIcon:setVisible(true)
    else
        self.freeGetFlagIcon:setVisible(false)
    end
    local function bulkSaleHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeVoApi:showBulkSaleDialog(self.layerNum+1)
    end
    -- 批量分解
    local itemDecompose=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",bulkSaleHandler,3,getlocal("skill_decompose"),strSize2/btnScale)
    itemDecompose:setScale(btnScale)
    itemDecompose:setPosition(ccp(posXTb[3],55))

    local function advanceHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeVoApi:showAdvanceDialog(self.layerNum+1)
    end
    -- 装备进阶
    local itemAdvance=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",advanceHandler,4,getlocal("skill_merge"),strSize2/btnScale)
    itemAdvance:setScale(btnScale)
    itemAdvance:setPosition(ccp(posXTb[4],55))

    local menu=CCMenu:create()
    menu:addChild(bookItem)
    menu:addChild(itemGet)
    menu:addChild(itemDecompose)
    menu:addChild(itemAdvance)
    menu:setPosition(ccp(0,0))
    menu:setTouchPriority((-(self.layerNum-1)*20-4))
    self.bottomLayer:addChild(menu)
end

function planeAttack2Dialog:tick()
    for i=1,2 do
        if self["tab"..i]~=nil and self["tab"..i].tick and self.selectedTabIndex+1==i then
            self["tab"..i]:tick()
        end
    end
end

function planeAttack2Dialog:fastTick()
	for i=1,2 do
        if self["tab"..i]~=nil and self["tab"..i].fastTick and self.selectedTabIndex+1==i then
            self["tab"..i]:fastTick()
        end
    end
end


function planeAttack2Dialog:dispose()
    eventDispatcher:dispatchEvent("plane.guid.update")
	for i=1,2 do
		if (self["tab"..i]~=nil and self["tab"..i].dispose) then
			self["tab"..i]:dispose()
		end
	end
    self.tab1=nil
	self.tab2=nil
    self.layerTab1=nil
	self.layerTab2=nil
    
    self.bottomLayer = nil

    self.freeGetFlagIcon = nil
    self.planeBuildLv = nil

    spriteController:removePlist("public/plane/planeModuleImage.plist")
    spriteController:removeTexture("public/plane/planeModuleImage.pvr.ccz")
end
