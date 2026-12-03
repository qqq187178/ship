acQshyDialog=commonDialog:new()

function acQshyDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acQshyDialog:resetTab()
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

function acQshyDialog:refreshRedBg()
    local show_tab2=acQshyVoApi:canReward_tab2()
    local show_tab3=acQshyVoApi:canReward_tab3()
    self:setIconTipVisibleByIdx(show_tab2, 2)
    self:setIconTipVisibleByIdx(show_tab3, 3)
end

function acQshyDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acQshyDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        if idx==0 then
          self:showRewardDialog()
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
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.qshy then
            acQshyVoApi:updateData(sData.data.qshy) 
            callBack()
            self:refreshRedBg()
        end
    end
    socketHelper:qshy_refresh(realSwitchSubTab)
end

function acQshyDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acQshyDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acQshyDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acQshyTab1:new()
      elseif(tabType==2)then
        tab=acQshyTab2:new()
      else
        local function gotoTab1()
          self:tabClick(0)
        end
        tab=acQshyTab3:new(gotoTab1)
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

function acQshyDialog:showRewardDialog()
    local vo=acQshyVoApi:getAcVo()

    local function sureFun(tag)
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.qshy then
                acQshyVoApi:updateData(sData.data.qshy) 
                self:update()
            end
        end
        socketHelper:qshy_init(tag , realSwitchSubTab)
    end
    if vo.m==nil then
        local sd=acQshyRewardDialog:new()
        sd:init(self.layerNum+1,CCSizeMake(600, 380),sureFun)
    end
end

function acQshyDialog:tick()
    if acQshyVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        self:refreshRedBg()
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acQshyDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acQshyDialog:refreshIconTipVisible()
end

function acQshyDialog:dispose()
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
