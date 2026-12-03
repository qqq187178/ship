acNsxDialog=commonDialog:new()

function acNsxDialog:new(callFun)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,

        btnLayerNum=100,
    }

    nc.callFun=callFun

    setmetatable(nc,self)
    self.__index=self
    --btnLayerNum=100
   
    return nc
end

function acNsxDialog:resetTab()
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

function acNsxDialog:initView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acNsxDialog:initTableView()
    local vo=acNsxVoApi:getAcVo()
    if vo.appear == 1 then
        G_ap("public/acNsx/acNsxTiny/acNsxTiny")
        G_ap("public/acNsx/acNsxAnima/acNsxAnima")
    elseif vo.appear == 2 then
        G_ap("public/acNsx/acNsxC2/acNsxC2") 
        G_ap("public/acNsx/acNsxC2Anima/acNsxC2Anima") 
    end
    G_ap("public/supplyShop/supplyShopImages") --商店页签的物品背景板
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.nsx then
            acNsxVoApi:updateData(sData.data.nsx) 
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:initView()
            end
        end
    end
    socketHelper:nsx_refresh(realSwitchSubTab)
end

function acNsxDialog:tabClick(idx,isEffect)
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
    -- local function realSwitchSubTab(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.##sName## then
    --         acNsxVoApi:updata(sData.data.##sName##) 
            callBack()
    --     end
    -- end
    -- socketHelper:##sName##_getRank(realSwitchSubTab)
end

function acNsxDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acNsxDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acNsxDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acNsxTab1:new()
      elseif(tabType==2)then
        tab=acNsxTab2:new()
      else
        tab=acNsxTab3:new()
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
                    --self["acTab"..tabType]:updateUI()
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

function acNsxDialog:tick()
    if acNsxVoApi:acIsStop()==true then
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

function acNsxDialog:fastTick()
    if self.acTab1 and self.acTab1.updateUI then
        self.acTab1:fastTick()
    end
end

function acNsxDialog:update()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
    if self.acTab3 then
        self.acTab3:updateUI()
    end
end

function acNsxDialog:refreshIconTipVisible()
end

function acNsxDialog:dispose()
    local vo=acNsxVoApi:getAcVo()
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.acTab3 then
        self.acTab3:dispose()
    end

    if self.callFun then
        self.callFun()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil

    G_rp("public/supplyShop/supplyShopImages")
    if vo.appear == 1 then
        G_rp("public/acNsx/acNsxTiny/acNsxTiny") 
        G_rp("public/acNsx/acNsxAnima/acNsxAnima")
    elseif vo.appear == 2 then
        G_rp("public/acNsx/acNsxC2/acNsxC2") 
        G_ap("public/acNsx/acNsxC2Anima/acNsxC2Anima") 
    end
end
