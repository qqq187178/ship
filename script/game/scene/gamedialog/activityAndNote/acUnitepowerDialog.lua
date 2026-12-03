acUnitepowerDialog=commonDialog:new()

function acUnitepowerDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        UnitepowerTab1=nil,
        UnitepowerTab2=nil,
        UnitepowerTab3=nil,
        isToday=false,
    }
    setmetatable(nc,self)
    self.__index=self
   
    self.btnLayerNum = 100
    self.btnTouchNum = 10
    G_ap("public/acUnitepower")
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/acJtzg")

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
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroministerEff3.plist")
  
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

-- function acUnitepowerDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acUnitepowerDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)

         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function acUnitepowerDialog:resetForbidLayer()
    -- if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
    --     if (self.selectedTabIndex==1) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
    --     elseif (self.selectedTabIndex==0) then
    --         self.topforbidSp:setContentSize(CCSizeMake(0, 0))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
    --     elseif (self.selectedTabIndex==2) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-210))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 210))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 130))
    --     end
    -- end
end

function acUnitepowerDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    -- local function nilFunction()
    -- end
    -- local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),nilFunction)
    -- lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height/2-66))
    -- lineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-180))
    -- self.bgLayer:addChild(lineBg)

    local touchMask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchMask:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-310))
    touchMask:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(touchMask,30)
    touchMask:setPosition(ccp(0,0))
    touchMask:setOpacity(200)
    touchMask:setTouchPriority(-(self.layerNum-1)*20-15)
    touchMask:setIsSallow(true)
    self.touchMask=touchMask
    self.touchMask:setPosition(9999,0)

    local maskLb=GetTTFLabel(getlocal("ac_unitepower_tab1_lb5"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(touchMask:getContentSize().width*0.5,touchMask:getContentSize().height*0.6))
    touchMask:addChild(maskLb)

    local function joinFun()
        G_goToDialog("ad",self.layerNum,true)
    end
    local joinBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",joinFun,nil,getlocal("newguide3_join"),25)
    joinBtn:setAnchorPoint(ccp(0.5,0.5))
    joinBtn:setScale(0.8)
    local joinMenu=CCMenu:createWithItem(joinBtn)
    joinMenu:setTouchPriority(-(self.layerNum-1)*20-20)
    joinMenu:setPosition(ccp(G_VisibleSizeWidth*0.5, touchMask:getContentSize().height*0.4))
    touchMask:addChild(joinMenu)

    self:tabClick(0)
end

function acUnitepowerDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.unitepower then
            acUnitepowerVoApi:updata(sData.data.unitepower)
            callBack()
        end
    end
    if idx==1 then
        socketHelper:unitepower_baglist(realSwitchSubTab)
    else
        socketHelper:unitepower_refresh(realSwitchSubTab)
    end
end

function acUnitepowerDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acUnitepowerDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acUnitepowerDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["UnitepowerTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acUnitepowerTab1:new()
	   	elseif(tabType==2)then
	   		tab=acUnitepowerTab2:new()
	   	else
	   		tab=acUnitepowerTab3:new()
	   	end
	   	self["UnitepowerTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["UnitepowerTab"..tabType].updateUI then
                    self["UnitepowerTab"..tabType]:updateUI()
                end
    		end
    	else
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(999333,0))
    			self["layerTab"..i]:setVisible(false)
    		end
    	end
    end
    if playerVoApi:getPlayerAid()==0 then
        self.touchMask:setPosition(0,0)
    else
        self.touchMask:setPosition(9999,0)
    end
end

function acUnitepowerDialog:tick()
    if acUnitepowerVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["UnitepowerTab"..i]~=nil and self["UnitepowerTab"..i].tick then
                self["UnitepowerTab"..i]:tick()
            end
        end
    end
end

function acUnitepowerDialog:update()
    if self.UnitepowerTab1 then
        self.UnitepowerTab1:updateUI()
    end
    if self.UnitepowerTab2 then
        self.UnitepowerTab2:updateUI()
    end
end

function acUnitepowerDialog:refreshIconTipVisible()
end

function acUnitepowerDialog:dispose()
    G_rp("public/acUnitepower")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/acJtzg")
    if self.UnitepowerTab1 then
        self.UnitepowerTab1:dispose()
    end
    if self.UnitepowerTab2 then
        self.UnitepowerTab2:dispose()
    end
    if self.UnitepowerTab3 then
        self.UnitepowerTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.UnitepowerTab1=nil
    self.UnitepowerTab2=nil
    self.UnitepowerTab3=nil
end
