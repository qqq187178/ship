heroGetDialog=commonDialog:new(gotoIdx)

function heroGetDialog:new(gotoIdx, successCallBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,

        -- btnLayerNum=10,
        gotoIdx=gotoIdx or 0,
        successCallBack=successCallBack,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function heroGetDialog:resetTab()
    local btnY=self.bgSize.height-39-75
    local btnXTb2={110,320,530}
    
    self.allTabs[1]:setPosition(btnXTb2[1],btnY)
    self.allTabs[2]:setPosition(btnXTb2[2],btnY)
    self.allTabs[3]:setPosition(btnXTb2[3],btnY)

    if heroAdjutantVoApi:isOpen()==false then
        self.allTabs[2]:setPosition(9999,btnY)
        self.allTabs[3]:setPosition(btnXTb2[2],btnY)
    end

    if heroMinisterVoApi:isOpen()==false then
        self.allTabs[3]:setPosition(9999,btnY)
    end

    local index=0
    for k,v in pairs(self.allTabs) do
        -- v:initWithSpriteFrameName(btnPic)
        if index==self.selectedTabIndex then
            v:setEnabled(false)
        end
        index=index+1
    end
end

function heroGetDialog:dispose()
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

    G_rp("public/allianceDomain/allianceDomainMiniMap")
    G_rp("public/hero/heroAdjutant/heroAdjutantLotteryImages")

    G_rp("public/signTotal/signTotalImage")
    G_rp("public/heroMinister")
    G_rp("public/heroMinisterIcon2")
    G_rp("public/heroMinisterIcon3")
    G_rp("public/heroMinisterIcon4")
    G_rp("public/heroMinisterIcon5")
    G_rp("public/heroMinisterIcon6")
    G_rp("public/heroministerEff1")
    G_rp("public/heroministerEff2")
    G_rp("public/heroministerEff3")
end

function heroGetDialog:initTableView()

    -- 222222222
    G_ap("public/allianceDomain/allianceDomainMiniMap")
    G_ap("public/hero/heroAdjutant/heroAdjutantLotteryImages", 1, true)

    -- 33333333
    G_ap("public/signTotal/signTotalImage")
    G_ap("public/heroMinister",1)
    G_ap("public/heroMinisterIcon2",1)
    G_ap("public/heroMinisterIcon3",1)
    G_ap("public/heroMinisterIcon4",1)
    G_ap("public/heroMinisterIcon5",1)
    G_ap("public/heroMinisterIcon6",1)
    G_ap("public/heroministerEff1",1)
    G_ap("public/heroministerEff2",1)
    G_ap("public/heroministerEff3",1)

    require "luascript/script/game/scene/gamedialog/heroDialog/heroAndEquipGetDialog"
    require "luascript/script/game/scene/gamedialog/heroDialog/heroAdjutantGetDialog"
    require "luascript/script/game/scene/gamedialog/heroDialog/heroMinister/heroMinisterTab4"

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self:tabClick(self.gotoIdx)
end

function heroGetDialog:tabClick(idx,isEffect)
    local path=nil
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
        if self.topBg then
            self.topBg:removeFromParentAndCleanup(true)
            self.topBg=nil
        end
        if path then
            self.topBg=G_addSp_noPlist(self.bgLayer, path, ccp(G_SW*0.5, G_SH-75), {anchorCcp=ccp(0.5,1), childNum=0})
        end
    end

    local function callbackHandler4(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data.equip then
                heroEquipVoApi:formatData(sData.data.equip)
            end
            callBack()
        end
    end

    if idx==0 then
        if playerVoApi:getPlayerLevel()>(base.heroEquipOpenLv or 30) and heroEquipVoApi and heroEquipVoApi.ifNeedSendRequest==true then
            socketHelper:getHeroEquip(callbackHandler4)
        else
            callBack()
        end
    elseif idx==1 then
        path = "public/hero/heroAdjutant/adj_lottery_bg.jpg"
        callBack()
    elseif idx==2 then
        path = "public/heroMinister_tab1Bkg.jpg"
        heroMinisterVoApi:getInitData(callBack)
    end
end

function heroGetDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function heroGetDialog:getDataByIdx(tabType)
    self:hideTabAll()
    self:switchTab(tabType or 1)
end

function heroGetDialog:switchTab(tabType)
    local function callBack(heroVo)
        self:uppdateDialog(heroVo)
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
       tab=heroAndEquipGetDialog:new(self.successCallBack)
      elseif(tabType==2)then
        tab=heroAdjutantGetDialog:new()
      else
        tab=heroMinisterTab4:new()
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    else
        if self["acTab"..tabType].updateUI then
            self["acTab"..tabType]:updateUI()
        end
    end
    for i=1,3 do
      if(i==tabType)then
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(0,0))
          self["layerTab"..i]:setVisible(true)
                -- if self["acTab"..tabType].updateUI then
                --     self["acTab"..tabType]:updateUI()
                -- end
        end
      else
        if(self["layerTab"..i]~=nil)then
          self["layerTab"..i]:setPosition(ccp(999333,0))
          self["layerTab"..i]:setVisible(false)
        end
      end
    end
end

function heroGetDialog:tick()
    if self and self.bgLayer then
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function heroGetDialog:update()
end


