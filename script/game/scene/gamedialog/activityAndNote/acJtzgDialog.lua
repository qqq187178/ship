acJtzgDialog=commonDialog:new()

function acJtzgDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        JtzgTab1=nil,
        JtzgTab2=nil,
        JtzgTab3=nil,
        isToday=false,
    }
    setmetatable(nc,self)
    self.__index=self

    self.btnLayerNum = 100   
    return nc
end

-- function acJtzgDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acJtzgDialog:resetTab()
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

function acJtzgDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,360))
        self.topforbidSp:setPosition(ccp(0,G_VisibleSizeHeight-360))
        self.bottomforbidSp:setPosition(ccp(9999,0))
    end
end

function acJtzgDialog:initTableView()
    
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- local function callBack(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
    -- self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    -- self.tv:setPosition(ccp(30,165))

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

    local maskLb=GetTTFLabelWrap(getlocal("activity_banzhangshilian_time_end"),G_getLS(30,22),CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(touchMask:getContentSize().width*0.5,touchMask:getContentSize().height*0.5))
    touchMask:addChild(maskLb)

    self:tabClick(0)
end

function acJtzgDialog:tabClick(idx,isEffect)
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
        if ret==true and sData.data.jtzg then
            acJtzgVoApi:updata(sData.data.jtzg)
            callBack()
        end
    end
    if idx==2 then
        socketHelper:jtzg_rankingList(playerVoApi:getPlayerAid() or 0,realSwitchSubTab)
    else
        socketHelper:jtzg_refresh(realSwitchSubTab)
    end
end

function acJtzgDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJtzgDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acJtzgDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["JtzgTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acJtzgTab1:new()
	   	elseif(tabType==2)then
	   		tab=acJtzgTab2:new()
	   	else
	   		tab=acJtzgTab3:new()
	   	end
	   	self["JtzgTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["JtzgTab"..tabType].updateUI then
                    self["JtzgTab"..tabType]:updateUI()
                end
    		end
    	else
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(999333,0))
    			self["layerTab"..i]:setVisible(false)
    		end
    	end
    end
    if acJtzgVoApi:isOver() and tabType~=3 then
        self.touchMask:setPosition(0,0)
    else
        self.touchMask:setPosition(9999,0)
    end
end

function acJtzgDialog:tick()
    if acJtzgVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["JtzgTab"..i]~=nil and self["JtzgTab"..i].tick then
                self["JtzgTab"..i]:tick()
            end
        end

        if self.touchMask and  acJtzgVoApi:isOver() and self.selectedTabIndex~=2 then
            self.touchMask:setPosition(0,0)
        else
            self.touchMask:setPosition(9999,0)
        end
    end
end

function acJtzgDialog:update()
    if self.JtzgTab1 then
        self.JtzgTab1:updateUI()
    end
    if self.JtzgTab2 then
        self.JtzgTab2:updateUI()
    end
end

function acJtzgDialog:refreshIconTipVisible()
end

function acJtzgDialog:dispose()
    if self.JtzgTab1 then
        self.JtzgTab1:dispose()
    end
    if self.JtzgTab2 then
        self.JtzgTab2:dispose()
    end
    if self.JtzgTab3 then
        self.JtzgTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.JtzgTab1=nil
    self.JtzgTab2=nil
    self.JtzgTab3=nil
end
