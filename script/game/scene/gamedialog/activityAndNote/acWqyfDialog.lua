acWqyfDialog=commonDialog:new()

function acWqyfDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        WqyfTab1=nil,
        WqyfTab2=nil,

        isEnd=false,

        descLb=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
   G_ap("public/acWqyfNew")
   CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acTopBkg.plist")
    return nc
end


function acWqyfDialog:dispose()
    G_rp("public/acWqyfNew")
    if self.WqyfTab1 then
        self.WqyfTab1:dispose()
    end
    if self.WqyfTab2 then
        self.WqyfTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.WqyfTab1=nil
    self.WqyfTab2=nil
end

function acWqyfDialog:resetTab()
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

function acWqyfDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self:tabClick(0)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
end

function acWqyfDialog:tabClick(idx,isEffect)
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
        if sData and sData.data and sData.data.wqyf then
            acWqyfVoApi:updata(sData.data.wqyf)
            callBack()
        end
    end
    socketHelper:wqyf_refresh(realSwitchSubTab)
end

function acWqyfDialog:goTaskDialog()
    self:tabClick(0)
end

function acWqyfDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acWqyfDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acWqyfDialog:update()
    if self.WqyfTab2 and self.WqyfTab2.updateUI then
        self.WqyfTab2:updateUI()
    end      
end

function acWqyfDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["WqyfTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acWqyfTab1:new()
	   	elseif(tabType==2)then
	   		tab=acWqyfTab2:new()
	   	end
	   	self["WqyfTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,2 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["WqyfTab"..tabType].updateUI then
                    self["WqyfTab"..tabType]:updateUI()
                end
    		end
    	else
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(999333,0))
    			self["layerTab"..i]:setVisible(false)
    		end
    	end
    end
    -- self:refreshInfo()
end

function acWqyfDialog:tick()
    if acWqyfVoApi:isEnd()==true then
        self:close()
        do return end
    end

   local vo=acWqyfVoApi:getAcVo()
    if not G_isToday(vo.t) then
        if self.WqyfTab1 then
            self.WqyfTab1:updateUI()
        end
    end
end

