acAinltDialog=commonDialog:new()

function acAinltDialog:new()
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

function acAinltDialog:resetTab()
    local index=0
    local btnY=G_SH-60-200
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(119,btnY)
         elseif index==1 then
         tabBtnItem:setPosition(320,btnY)

         elseif index==2 then
         tabBtnItem:setPosition(521,btnY)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
end

function acAinltDialog:getTabBtnPic(tabNum)
    return "minister_tabBtn6.png","minister_tabBtn5.png"
end

function acAinltDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local bkg = G_addSp_noPlist(self.bgLayer, "public/ac_ainlt_bkg2.jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5,1)})
    local bkgW=G_getW(bkg)
    local bkgH=G_getH(bkg)

    local vo=acAinltVoApi:getAcVo()
    local cfg=vo.acCfg

    G_addScale9Sp(bkg, ccp(bkgW*0.5, bkgH), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(bkgW-20, 52), {anchorCcp=ccp(0.5,1)} )
    G_addAcTime(bkg, vo.st, vo.acEt, ccp(320, bkgH - 15), {anchorCcp=ccp(0.5,0.5), type=1, fsize=18})
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acAinltVoApi.name)
        local reward = FormatItem(rewardData)[1]
        G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 35, bkgH - 25), 8, "sh_ac_ainlt_info",{touchNum=5, scale=0.8, paramTb={{reward.name},{reward.name}}})
    else
        G_addInfoBtn(bkg, self.layerNum, ccp(bkgW - 35, bkgH - 25), 8, "ac_ainlt_info",{touchNum=5, scale=0.8})
    end

    self:tabClick(0)
end

function acAinltDialog:tabClick(idx,isEffect)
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
        if ret==true and sData.data.ainlt then
            acAinltVoApi:updateData(sData.data.ainlt) 
            callBack()
        end
    end
    socketHelper:ainlt_refresh(realSwitchSubTab)
end

function acAinltDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acAinltDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acAinltDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acAinltTab1:new()
      elseif(tabType==2)then
        tab=acAinltTab2:new()
      else
        tab=acAinltTab3:new()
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

function acAinltDialog:tick()
    if acAinltVoApi:acIsStop()==true then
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

function acAinltDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acAinltDialog:refreshIconTipVisible()
end

function acAinltDialog:dispose()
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
