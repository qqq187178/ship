acYfqhDialog=commonDialog:new()

function acYfqhDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=21,
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acYfqh/acYfqh")
    G_ap("public/acYfqh/acYfqhV2")
    G_ap("public/acYfqh/acYfqhEff1")
    G_ap("public/acYfqh/acYfqhEff2")
    G_ap("public/newYearImages_2021/newYearImages2_2021",1)
    G_ap("boatImage/newUI2/newUI_tankFactory")
   
    return nc
end

function acYfqhDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1.05
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acYfqhDialog:resetForbidLayer()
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
end

function acYfqhDialog:initTableView()

    local acVo = acYfqhVoApi:getAcVo()

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function () end)
    topForbidBg:setTouchPriority(-(self.layerNum-1)*20-6)
    topForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,430))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(0.5,1))
    topForbidBg:setPosition(G_SW/2,G_SH)
    self.bgLayer:addChild(topForbidBg,999999)

    local function realSwitchSubTab(fn,data)
    local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.yfqh then
            acYfqhVoApi:updateData(sData.data.yfqh) 
            self:initView()
        end
    end
    socketHelper:yfqh_refresh(realSwitchSubTab)
end

function acYfqhDialog:initView()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    local function clickTab()
        self:tabClick(0)
    end
    local alienTechOpenLv=base.alienTechOpenLv or alienTechCfg.openlevel
    if base.alien==1 and base.richMineOpen==1 and alienTechVoApi and alienTechVoApi.getTechData and playerVoApi:getPlayerLevel()>=alienTechOpenLv then
        alienTechVoApi:getTechData(clickTab)
    end
    
end

function acYfqhDialog:tabClick(idx,isEffect)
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
    --     if ret==true and sData.data.yfqh then
    --         acYfqhVoApi:updata(sData.data.yfqh) 
            callBack()
    --     end
    -- end
    -- socketHelper:yfqh_getRank(realSwitchSubTab)
end

function acYfqhDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acYfqhDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acYfqhDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acYfqhTab1:new()
      elseif(tabType==2)then
        tab=acYfqhTab2:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,2 do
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

function acYfqhDialog:tick()
    if acYfqhVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    local flag1 = acYfqhVoApi:taskCanReward()
    self:setNewIconTipVisibleByIdx(flag1, 2)
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acYfqhDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
end

function acYfqhDialog:refreshIconTipVisible()
end

function acYfqhDialog:dispose()
    local acVo = acYfqhVoApi:getAcVo()
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil
    G_rp("public/acYfqh/acYfqh")
    G_rp("public/acYfqh/acYfqhV2")
    G_rp("public/newYearImages_2021/newYearImages2_2021",1)
    G_rp("boatImage/newUI2/newUI_tankFactory")
    G_rp("public/acYfqh/acYfqhEff1")
    G_rp("public/acYfqh/acYfqhEff2")
end
