acHyhxDialog=commonDialog:new()

function acHyhxDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        HyhxTab1=nil,
        HyhxTab2=nil,
        HyhxTab3=nil,
        isToday=false,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

-- function acHyhxDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acHyhxDialog:resetTab()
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

function acHyhxDialog:resetForbidLayer()
    if self.topforbidSp and self.bottomforbidSp then
        self.topforbidSp:setPosition(ccp(9999,0))
        self.bottomforbidSp:setPosition(ccp(9999,0))
    end
end

function acHyhxDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    local function nilFunction()
    end
    local lineBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(168, 86, 10, 10),nilFunction)
    lineBg:setPosition(ccp(G_VisibleSizeWidth/2,self.bgLayer:getContentSize().height/2-66))
    lineBg:setContentSize(CCSizeMake(600,G_VisibleSizeHeight-180))
    self.bgLayer:addChild(lineBg)

    self:tabClick(0)
end

function acHyhxDialog:tabClick(idx,isEffect)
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
        if self and self.bgLayer and ret==true and sData.data.hyhx then
            acHyhxVoApi:updata(sData.data.hyhx)
            callBack()
        end
    end
    if idx==2 then
        socketHelper:hyhx_rankingList(playerVoApi:getPlayerAid() or 0,realSwitchSubTab)
    elseif idx==1 then
        socketHelper:hyhx_route(realSwitchSubTab)
    else
        socketHelper:hyhx_refresh(realSwitchSubTab)
    end
end

function acHyhxDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acHyhxDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acHyhxDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["HyhxTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acHyhxTab1:new()
	   	elseif(tabType==2)then
	   		tab=acHyhxTab2:new()
	   	else
	   		tab=acHyhxTab3:new()
	   	end
	   	self["HyhxTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,3 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["HyhxTab"..tabType].updateUI then
                    self["HyhxTab"..tabType]:updateUI()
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

function acHyhxDialog:tick()
    if acHyhxVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["HyhxTab"..i]~=nil and self["HyhxTab"..i].tick then
                self["HyhxTab"..i]:tick()
            end
        end
    end
end

function acHyhxDialog:update()
    if self.HyhxTab1 and self.HyhxTab1.updateUI then
        self.HyhxTab1:updateUI()
    end
    if self.HyhxTab2 and self.HyhxTab2.updateUI then
        self.HyhxTab2:updateUI()
    end
end

function acHyhxDialog:refreshIconTipVisible()
end

function acHyhxDialog:dispose()
    if self.HyhxTab1 then
        self.HyhxTab1:dispose()
    end
    if self.HyhxTab2 then
        self.HyhxTab2:dispose()
    end
    if self.HyhxTab3 then
        self.HyhxTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.HyhxTab1=nil
    self.HyhxTab2=nil
    self.HyhxTab3=nil
end
