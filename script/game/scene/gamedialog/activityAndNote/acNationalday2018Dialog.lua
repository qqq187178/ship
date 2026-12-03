acNationalday2018Dialog=commonDialog:new()

function acNationalday2018Dialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        Nationalday2018Tab1=nil,
        Nationalday2018Tab2=nil,
        Nationalday2018Tab3=nil,
        isToday=false,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

-- function acNationalday2018Dialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acNationalday2018Dialog:resetTab()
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

function acNationalday2018Dialog:resetForbidLayer()
    if self.topforbidSp and self.bottomforbidSp then
        self.topforbidSp:setPosition(ccp(9999,0))
        self.bottomforbidSp:setPosition(ccp(9999,0))
    end
end

function acNationalday2018Dialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    local function nilFunction()
    end
    local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),nilFunction)
    lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height/2-66))
    lineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-180))
    self.bgLayer:addChild(lineBg)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newTopImages.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupLiHua.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    self:tabClick(0)
end

function acNationalday2018Dialog:tabClick(idx,isEffect)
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
        if self and self.bgLayer and ret==true and sData.data.nationalday2018 then
            acNationalday2018VoApi:update(sData.data.nationalday2018)
            callBack()
        end
    end
    if idx==2 then
        socketHelper:nationalday2018_rankingList(realSwitchSubTab)
    else
        socketHelper:nationalday2018_refresh(realSwitchSubTab)
    end
end

function acNationalday2018Dialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acNationalday2018Dialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acNationalday2018Dialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["Nationalday2018Tab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acNationalday2018Tab1:new()
	   	elseif(tabType==2)then
	   		tab=acNationalday2018Tab2:new()
	   	else
	   		tab=acNationalday2018Tab3:new()
	   	end
	   	self["Nationalday2018Tab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType])
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["Nationalday2018Tab"..tabType].refresh then
                    self["Nationalday2018Tab"..tabType]:refresh()
                end
                if i==1 then
                    self.Nationalday2018Tab1:PlayEffectxx()
                end
    		end
    	else
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(999333,0))
    			self["layerTab"..i]:setVisible(false)
    		end
    	end
    end
end

function acNationalday2018Dialog:tick()
    if acNationalday2018VoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["Nationalday2018Tab"..i]~=nil and self["Nationalday2018Tab"..i].tick then
                self["Nationalday2018Tab"..i]:tick()
            end
        end
    end
end

function acNationalday2018Dialog:update()
    if self.Nationalday2018Tab1 and self.Nationalday2018Tab1.updateUI then
        self.Nationalday2018Tab1:updateUI()
    end
    if self.Nationalday2018Tab2 and self.Nationalday2018Tab2.updateUI then
        self.Nationalday2018Tab2:updateUI()
    end
end

function acNationalday2018Dialog:refreshIconTipVisible()
end

function acNationalday2018Dialog:dispose()
    if self.Nationalday2018Tab1 then
        self.Nationalday2018Tab1:dispose()
    end
    if self.Nationalday2018Tab2 then
        self.Nationalday2018Tab2:dispose()
    end
    if self.Nationalday2018Tab3 then
        self.Nationalday2018Tab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.Nationalday2018Tab1=nil
    self.Nationalday2018Tab2=nil
    self.Nationalday2018Tab3=nil
end
