acJzgfDialog = commonDialog:new()

function acJzgfDialog:new()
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
    G_ap("public/acJzgf/acJzgf")
    G_ap("public/acZzjx/acZzjx")
   
    return nc
end

function acJzgfDialog:resetTab()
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
    self.redicon = G_addSp(self.allTabs[2], ccp(self.allTabs[2]:getContentSize().width - 15, 55), "newNumBg.png",{scale=1, tag = 101})
    self.redicon:setVisible(false)
end

function acJzgfDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acJzgfDialog:tabClick(idx,isEffect)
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
        if ret==true and sData.data.jzgf then
            acJzgfVoApi:updateData(sData.data.jzgf) 
            if idx == 0 then
             armyUniformVoApi:requestInit(callBack, true)
            else

                callBack()
            end
        end
    end
    socketHelper:jzgf_refresh(realSwitchSubTab)
    -- if idx==0 then
    --     socketHelper:pjlx_rankingList(realSwitchSubTab)
    -- elseif idx==1 then
    --     socketHelper:pjlx_tasks(realSwitchSubTab)
    -- elseif idx==2 then
    --     socketHelper:pjlx_shop(realSwitchSubTab)
    -- end
end

function acJzgfDialog:hideTabAll()
    for i = 1,3 do
        if self then
            if (self["layerTab"..i] ~= nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJzgfDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType == nil then
        tabType = 1
    end
    self:switchTab(tabType)
end

function acJzgfDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType == 1)then
        tab = acJzgfTab1:new()
      elseif(tabType == 2)then
        tab = acJzgfTab2:new()
      else
        tab = acJzgfTab3:new()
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

function acJzgfDialog:tick()
    if acJzgfVoApi:acIsStop()==true then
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

    if self.redicon and tolua.cast(self.redicon,"CCSprite") then
        self.redicon:setVisible(acJzgfVoApi:canReward())
    end
end

function acJzgfDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acJzgfDialog:refreshIconTipVisible()
end

function acJzgfDialog:dispose()
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.acTab3 then
        self.acTab3:dispose()
    end
    self.redicon = nil 
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil
    G_rp("public/acJzgf/acJzgf")
    G_rp("public/acZzjx/acZzjx")

end