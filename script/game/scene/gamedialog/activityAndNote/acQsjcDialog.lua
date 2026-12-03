acQsjcDialog=commonDialog:new()

function acQsjcDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        tabType = nil,
        isInit = false,

        btnLayerNum=100,
    }
    self.tabDisplayType="worldCup22"
    setmetatable(nc,self)
    self.__index=self
   
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQsjcTab1"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQsjcTab2"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQsjcTab3"

    G_ap("public/acQsjc/acQsjc")
    return nc
end

function acQsjcDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-65)
         elseif index==1 then
         tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-65)

         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-65)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function acQsjcDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.tabType == nil then
        self.tabType = 0
    end
    self:initTopContent()
    local that = self

    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.qsjc then
            acQsjcVoApi:updateData(sData.data.qsjc)

            acQsjcVoApi:checkCanQuickDraw()
            that:tabClick(that.tabType)
            that.isInit = true
        end
    end
    socketHelper:qsjc_refresh(realSwitchSubTab)
    
    G_setCache("qsjc_cur_day_no_open_"..G_getWeeTs(base.serverTime),"false")
end

function acQsjcDialog:initTopContent()
  if self.panelLineBg then
      self.panelLineBg:setVisible(false)
  end
  
  G_addSp_noPlist(self.bgLayer,"public/acWorldCup22/worldCup_bkg.jpg",ccp(0,G_SH),{anchorCcp=ccp(0,1)})
  if self.closeBtn then
      self.closeBtn:setVisible(false)
  end
  if self.closeBtnItem then
      self.closeBtnItem:setEnabled(false)
  end

  local function close()
      PlayEffect(audioCfg.mouseClick,self.resetVolume)    
      return self:close()
  end
  local btnClose, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-25,G_SH-10), "", "worldCup_close2.png", "worldCup_close2.png", close, {anchorCcp=ccp(1, 1), childNum=1, touchNum=4})
  self.closeBtnItem = btnClose
  self.closeBtn = btnMenu

end

function acQsjcDialog:tabClick(idx,isEffect)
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

    if idx==1 then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data then
                acQsjcVoApi:updateData(sData.data.qsjc)
                acQsjcVoApi:updateData(sData.data)
                callBack()
            end
        end
        socketHelper:acQsjc_getrank(realSwitchSubTab)
    else
        callBack()
    end
end

function acQsjcDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acQsjcDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acQsjcDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acQsjcTab1:new()
      elseif(tabType==2)then
        tab=acQsjcTab2:new()
      else
        tab=acQsjcTab3:new()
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

function acQsjcDialog:tick()
    if self.isInit then
        local tabBtn1 = self.allTabs[1]:getChildByTag(10)
        local tabLb1 = tolua.cast(tabBtn1:getChildByTag(11),"CCLabelTTF")
        if tabLb1~=nil and tabLb1:isVisible()==true then
            tabLb1:setVisible(false)
            tabBtn1:setContentSize(CCSizeMake(25, 25))
        end
        tabBtn1:setVisible(acQsjcVoApi:canQuickDrawFun())

        local tabBtn3 = self.allTabs[3]:getChildByTag(10)
        local tabLb3 = tolua.cast(tabBtn3:getChildByTag(11),"CCLabelTTF")
        if tabLb3~=nil and tabLb3:isVisible()==true then
            tabLb3:setVisible(false)
            tabBtn3:setContentSize(CCSizeMake(25, 25))
        end
        tabBtn3:setVisible(acQsjcVoApi:canRewardAC())
    end
    if self.acTab1 then
        self.acTab1:tick()
    end
    if self.acTab3 then
        self.acTab3:tick()
    end
end

function acQsjcDialog:dispose()
    G_rp("public/acQsjc/acQsjc")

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
    self.isInit = nil
end
