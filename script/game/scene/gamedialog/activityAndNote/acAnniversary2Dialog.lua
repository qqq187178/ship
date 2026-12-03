acAnniversary2Dialog=commonDialog:new()

function acAnniversary2Dialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        rtTab1=nil,
        rtTab2=nil,
        rtTab3=nil,
    }
    setmetatable(nc,self)
    self.__index=self
    self.tabDisplayType = "anniversary2"
   
    return nc
end

-- function acAnniversary2Dialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acAnniversary2Dialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
          tabBtnItem:setPosition(195,self.bgSize.height-127)
         elseif index==1 then
          tabBtnItem:setPosition(320,self.bgSize.height-127)
        elseif index==2 then
          tabBtnItem:setPosition(445,self.bgSize.height-127)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end 
         index=index+1
    end
    self.selectedTabIndex = 0
end

-- function acAnniversary2Dialog:resetForbidLayer()
--     if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
--         if (self.selectedTabIndex==1) then
--             self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
--             self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
--             self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
--         elseif (self.selectedTabIndex==0) then
--             self.topforbidSp:setContentSize(CCSizeMake(0, 0))
--             self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
--         end
--     end
-- end

function acAnniversary2Dialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-200))
    -- self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-(G_VisibleSize.height-740)))
    self.panelLineBg:setVisible(false)

    self:tabClick(0)
end

function acAnniversary2Dialog:tabClick(idx,isEffect)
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
    -- if idx==0 then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.anniversary2 then
                -- print_r(sData.data.anniversary2,"anniversary2_refresh")
                acAnniversary2VoApi:updata(sData.data.anniversary2)
                callBack()
            end
        end
        socketHelper:anniversary2_refresh(realSwitchSubTab)
    -- else
    --     callBack()
    -- end
end

function acAnniversary2Dialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acAnniversary2Dialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acAnniversary2Dialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["rtTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acAnniversary2Tab1:new()
	   	elseif(tabType==2)then
	   		tab=acAnniversary2Tab2:new()
        elseif(tabType==3)then
            tab=acAnniversary2Tab3:new()
	   	end
	   	self["rtTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["rtTab"..tabType].updateUI then
                    self["rtTab"..tabType]:updateUI()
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

function acAnniversary2Dialog:update()
    if self.rtTab1 and self.rtTab1.updateUI then
        -- self.rtTab1:updateUI()
    end
    if self.rtTab2 and self.rtTab2.updateUI then
        self.rtTab2:updateUI()
    end
    if self.rtTab3 and self.rtTab3.updateUI then
        self.rtTab3:updateUI()
    end
end

function acAnniversary2Dialog:tick()
    if acAnniversary2VoApi:isEnd()==true then
        self:close()
        do return end
    end
    if acAnniversary2VoApi:isToday()==false then
        self:update()
        local vo=acAnniversary2VoApi:getAcVo()
        if vo and vo.t then
            vo.t=G_getWeeTs(base.serverTime)
        end
    end
    if self.rtTab2 and self.rtTab2.tick then
        self.rtTab2:tick()
    end
end

function acAnniversary2Dialog:fastTick()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:fastTick()
    end
end

function acAnniversary2Dialog:dispose()
    if self.rtTab1 then
        self.rtTab1:dispose()
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
    end
    if self.rtTab3 then
        self.rtTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.rtTab1=nil
    self.rtTab2=nil
    self.rtTab3=nil
end
