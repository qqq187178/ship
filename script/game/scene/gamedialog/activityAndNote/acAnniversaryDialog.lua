acAnniversaryDialog=commonDialog:new()

function acAnniversaryDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        anniversaryTab1=nil,
        anniversaryTab2=nil,

        isEnd=false,

        descLb=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acAnniversaryDialog:doUserHandler()
    self:showActivityBg(175)
end

function acAnniversaryDialog:resetTab()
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
    self.selectedTabIndex = 0
end

function acAnniversaryDialog:resetForbidLayer()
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

function acAnniversaryDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self:tabClick(0)
end

function acAnniversaryDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end

    local function payHandler(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.anniversary then
                acAnniversaryVoApi:updata(sData.data.anniversary)
                self:update()
            end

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
    end
    socketHelper:anniversaryReq(0,0,payHandler)
end

function acAnniversaryDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acAnniversaryDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acAnniversaryDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["anniversaryTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acAnniversaryTab1:new()
	   	elseif(tabType==2)then
	   		tab=acAnniversaryTab2:new()
	   	end
	   	self["anniversaryTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,2 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["anniversaryTab"..tabType].updateUI then
                    self["anniversaryTab"..tabType]:updateUI()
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

function acAnniversaryDialog:refreshIconTipVisible()
end

function acAnniversaryDialog:update()
    print("refresh dialog")
    for i=1,2 do
        if(self["layerTab"..i]~=nil)then
            if self["anniversaryTab"..i].updateUI then
                self["anniversaryTab"..i]:updateUI()
            end
        end
    end
end

function acAnniversaryDialog:dispose()
    if self.anniversaryTab1 then
        self.anniversaryTab1:dispose()
    end
    if self.anniversaryTab2 then
        self.anniversaryTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.anniversaryTab1=nil
    self.anniversaryTab2=nil

    self.isEnd=false
    self.descLb=nil
end
