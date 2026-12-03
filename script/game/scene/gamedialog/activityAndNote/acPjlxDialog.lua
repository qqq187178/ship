acPjlxDialog = commonDialog:new()

function acPjlxDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acPjlx/acPjlx")
    G_ap("public/acPjlx/acPjlx1")
    G_ap("public/acPjlx/acPjlx2")
    G_ap("public/acPjlx/acPjlx3")
    G_ap("public/acPjlx/acPjlx4")
    G_ap("public/acPjlx/acPjlxEff")
   
    return nc
end

function acPjlxDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local tabBtnItem = v

         if index == 0 then
            tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index == 1 then
            tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index == 2 then
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index == self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function acPjlxDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acPjlxDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag() == idx then
                v:setEnabled(false)
                self:getDataByIdx(idx + 1)
                self.selectedTabIndex = idx
            else
                v:setEnabled(true)
            end
        end
    end
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.pjlx then
            acPjlxVoApi:updateData(sData.data.pjlx) 
            callBack()
        end
    end
    if idx==0 then
        socketHelper:pjlx_rankingList(realSwitchSubTab)
    elseif idx==1 then
        socketHelper:pjlx_tasks(realSwitchSubTab)
    elseif idx==2 then
        socketHelper:pjlx_shop(realSwitchSubTab)
    end
end

function acPjlxDialog:hideTabAll()
    for i = 1,3 do
        if self then
            if (self["layerTab"..i] ~= nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acPjlxDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType == nil then
        tabType = 1
    end
    self:switchTab(tabType)
end

function acPjlxDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType == 1)then
        tab = acPjlxTab1:new()
      elseif(tabType == 2)then
        tab = acPjlxTab2:new()
      else
        tab = acPjlxTab3:new()
      end
      self["acTab"..tabType] = tab
      self["layerTab"..tabType] = tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType], 0)
    end
    for i=1,3 do
      if(i == tabType)then
        if(self["layerTab"..i] ~= nil)then
          self["layerTab"..i]:setPosition(ccp(0,0))
          self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI()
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

function acPjlxDialog:tick()
    if acPjlxVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acPjlxDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acPjlxDialog:refreshIconTipVisible()
end

function acPjlxDialog:dispose()
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.acTab3 then
        self.acTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil
    G_rp("public/acPjlx/acPjlx")
    G_rp("public/acPjlx/acPjlx1")
    G_rp("public/acPjlx/acPjlx2")
    G_rp("public/acPjlx/acPjlx3")
    G_rp("public/acPjlx/acPjlx4")
    G_rp("public/acPjlx/acPjlxEff")
end