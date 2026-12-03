acHygdDialog=commonDialog:new()

function acHygdDialog:new()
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
    G_ap("public/acHygd/acHygd")
    G_ap("public/acHygd/acHygd_2")
    G_ap("public/supplyShop/supplyShopImages")
    G_ap("boatImage/newUI2/newUI_tankFactory")

   
    return nc
end

function acHygdDialog:resetTab()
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

function acHygdDialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hygd then
            acHygdVoApi:updateData(sData.data.hygd) 
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:initView()
            end
        end
    end
    socketHelper:hygd_refresh(realSwitchSubTab)
end

function acHygdDialog:initView()
    local vo=acHygdVoApi:getAcVo()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function () end)
    topForbidBg:setTouchPriority(-(self.layerNum-1)*20-6)
    topForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,500))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(0.5,1))
    topForbidBg:setPosition(G_SW/2,G_SH)
    self.bgLayer:addChild(topForbidBg,999999)
    self:tabClick(0)

    local timeLb =G_addAcTime(self.bgLayer, vo.activeSt, vo.activeEt, ccp(G_SW/2, G_SH-170), {anchorCcp=ccp(0.5,0.5), type=0, fsize=22, fColor=ccc3(255,255,255), childNum=99999})
    timeLb:setColor(ccc3(255,255,255))

end

function acHygdDialog:tabClick(idx,isEffect)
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
    --     if ret==true and sData.data.hygd then
    --         acHygdVoApi:updata(sData.data.hygd) 
            callBack()
    --     end
    -- end
    -- socketHelper:hygd_getRank(realSwitchSubTab)
end

function acHygdDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acHygdDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acHygdDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acHygdTab1:new()
      elseif(tabType==2)then
        tab=acHygdTab2:new()
      else
        tab=acHygdTab3:new()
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
    if tabType == 1 then
        self.acTab1:setLayerEnable(true)
    else
        self.acTab1:setLayerEnable(false)
    end
end

function acHygdDialog:tick()
    if acHygdVoApi:acIsStop()==true then
        -- self:close()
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

function acHygdDialog:update()
    if self.acTab3 then
        self.acTab3:updateUI()
    end
end

function acHygdDialog:refreshIconTipVisible()
end

function acHygdDialog:dispose()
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
    G_rp("public/acHygd/acHygd")
    G_rp("public/acHygd/acHygd_2")
    G_rp("public/supplyShop/supplyShopImages")
    G_rp("boatImage/newUI2/newUI_tankFactory")


end
