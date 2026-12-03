acJzzzDialog=commonDialog:new()

function acJzzzDialog:new()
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

function acJzzzDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5+15,self.bgSize.height-tabBtnItem:getContentSize().height/2-135)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-135)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acJzzzDialog:resetForbidLayer()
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

function acJzzzDialog:getTabBtnPic(tabNum)
    return "minister_tabBtn4.png","minister_tabBtn3.png"
end

function acJzzzDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local vo=acJzzzVoApi:getAcVo()
    local cfg=vo.acCfg

    local bkg=G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH-80), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_SW-20, 52), {anchorCcp=ccp(0.5,1), childNum=100} )
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)
    G_addAcTime(bkg, vo.st, vo.acEt, ccp(320, bkgH - 15), {anchorCcp=ccp(0.5,0.5), type=1, fsize=18})
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acJzzzVoApi.name)
        local reward = FormatItem(rewardData)[1]
        G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 35, bkgH - 25), 4, "sh_ac_jzzz_info",{touchNum=5, scale=0.8, paramTb={{reward.name},{reward.name}}})
    else
        G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 35, bkgH - 25), 4, "ac_jzzz_info",{touchNum=5, scale=0.8})
    end

    self:tabClick(0)
end

function acJzzzDialog:tabClick(idx,isEffect)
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
        if ret==true and sData.data.jzzz then
            acJzzzVoApi:updateData(sData.data.jzzz) 
            callBack()
        end
    end
    socketHelper:jzzz_refresh(realSwitchSubTab)
end

function acJzzzDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJzzzDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acJzzzDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acJzzzTab1:new()
      elseif(tabType==2)then
        tab=acJzzzTab2:new()
      else
        tab=acJzzzTab3:new()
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

function acJzzzDialog:tick()
    if acJzzzVoApi:acIsStop()==true then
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

function acJzzzDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acJzzzDialog:refreshIconTipVisible()
end

function acJzzzDialog:dispose()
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
