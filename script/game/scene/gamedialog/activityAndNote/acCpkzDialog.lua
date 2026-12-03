acCpkzDialog=commonDialog:new()

function acCpkzDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        rechargeTab1=nil,
        rechargeTab2=nil,
        isEnd=false,
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acCpkzDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        end
        if index==self.selectedTabIndex then
         tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self:tabClick(0,false)
end

function acCpkzDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex==1) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        elseif (self.selectedTabIndex==0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function acCpkzDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.isEnd=acCpkzVoApi:acIsStop()
end

function acCpkzDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self:getDataByType(idx+1)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
end

function acCpkzDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acCpkzDialog:getDataByType(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acCpkzDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["rechargeTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acCpkzTab1:new()
	   	elseif(tabType==2)then
	   		tab=acCpkzTab2:new()
	   	end
        if tab then
            self["rechargeTab"..tabType]=tab
            self["layerTab"..tabType]=tab:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..tabType])
        end
   	end
    for i=1,2 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
    		end

            if self["rechargeTab"..i].updateUI then
                self["rechargeTab"..i]:updateUI()
            end
    	else
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(999333,0))
    			self["layerTab"..i]:setVisible(false)
    		end
    	end
    end
end

function acCpkzDialog:update()
    if self.rechargeTab1 then
        self.rechargeTab1:updateUI()
    end
end

function acCpkzDialog:tick()
    if acCpkzVoApi:acIsStop()==true then
        self:close()
        do return end
    end
end

function acCpkzDialog:dispose()
    if self.rechargeTab1 then
        self.rechargeTab1:dispose()
    end
    if self.rechargeTab2 then
        self.rechargeTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.rechargeTab1=nil
    self.rechargeTab2=nil
    self.isEnd=false
end
