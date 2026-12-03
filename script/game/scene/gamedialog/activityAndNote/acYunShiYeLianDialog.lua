acYunShiYeLianDialog=commonDialog:new()

function acYunShiYeLianDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        yunshiyelianTab1=nil,
        yunshiyelianTab2=nil,

        isEnd=false,

        descLb=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acYunShiYeLianDialog:resetTab()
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

-- function acYunShiYeLianDialog:resetForbidLayer()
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

function acYunShiYeLianDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self:tabClick(0)
end

function acYunShiYeLianDialog:tabClick(idx,isEffect)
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

function acYunShiYeLianDialog:goTaskDialog()
    -- self.oldSelectedTabIndex=self.selectedTabIndex
    -- self:tabClickColor(1)
    self:tabClick(0)
end

function acYunShiYeLianDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acYunShiYeLianDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acYunShiYeLianDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
   	if self["yunshiyelianTab"..tabType]==nil then
   		local tab
   		if(tabType==1)then
	   		tab=acYunShiYeLianTab1:new()
	   	elseif(tabType==2)then
	   		tab=acYunShiYeLianTab2:new()
	   	end
	   	self["yunshiyelianTab"..tabType]=tab
	   	self["layerTab"..tabType]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..tabType],10)
   	end
    for i=1,2 do
    	if(i==tabType)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
                if self["yunshiyelianTab"..tabType].updateUI then
                    self["yunshiyelianTab"..tabType]:updateUI()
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

function acYunShiYeLianDialog:tick()
    if acYunShiYeLianVoApi:isEnd()==true then
        self:close()
        do return end
    end

    self:refresh()
    self:setIconTipVisibleByIdx(acYunShiYeLianVoApi:isFree(),1)
    self:setIconTipVisibleByIdx(acYunShiYeLianVoApi:hastaskDraw(),2)
end

function acYunShiYeLianDialog:refresh()
    local vo=acYunShiYeLianVoApi:getAcVo()
    if not G_isToday(vo.lastTime) then
        acYunShiYeLianVoApi:refreshClear()
        if self.yunshiyelianTab1 then
            self.yunshiyelianTab1:updateUI()
        end
        if self.yunshiyelianTab2 then
            self.yunshiyelianTab2:updateUI()
        end
    end
end

function acYunShiYeLianDialog:dispose()
    if self.yunshiyelianTab1 then
        self.yunshiyelianTab1:dispose()
    end
    if self.yunshiyelianTab2 then
        self.yunshiyelianTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.yunshiyelianTab1=nil
    self.yunshiyelianTab2=nil
end
