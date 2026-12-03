acXrqdDialog=commonDialog:new()

function acXrqdDialog:new()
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
   
    return nc
end

function acXrqdDialog:resetTab()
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

-- function acXrqdDialog:resetForbidLayer()
    -- if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
    --     if (self.selectedTabIndex==1) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
    --     elseif (self.selectedTabIndex==0) then
    --         self.topforbidSp:setContentSize(CCSizeMake(0, 0))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
    --     elseif (self.selectedTabIndex==2) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-210))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 210))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 130))
    --     end
    -- end
-- end

function acXrqdDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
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

    self:tabClick(0)
end

function acXrqdDialog:tabClick(idx,isEffect)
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
        if ret==true and sData.data.xrqd then
            acXrqdVoApi:updateData(sData.data.xrqd) 
            callBack()
        end
    end
    if idx==0 then
        socketHelper:xrqd_rankingList(realSwitchSubTab)
    elseif idx==1 then
        socketHelper:xrqd_tasks(realSwitchSubTab)
    elseif idx==2 then
        socketHelper:xrqd_shop(realSwitchSubTab)
    end
end

function acXrqdDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acXrqdDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acXrqdDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acXrqdTab1:new()
      elseif(tabType==2)then
        tab=acXrqdTab2:new()
      else
        tab=acXrqdTab3:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,3 do
      if(i==tabType)then
        if(self["layerTab"..i]~=nil)then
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

function acXrqdDialog:tick()
    if acXrqdVoApi:acIsStop()==true then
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

function acXrqdDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acXrqdDialog:refreshIconTipVisible()
end

function acXrqdDialog:dispose()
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
end
