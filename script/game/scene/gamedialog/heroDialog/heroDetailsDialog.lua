heroDetailsDialog=commonDialog:new()

function heroDetailsDialog:new(heroVo, isDisplay, callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,

        heroVo=heroVo,
        isDisplay=isDisplay,
        callBack=callBack,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function heroDetailsDialog:resetTab()
    local isAwake=heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo)
    local isEquip=heroVoApi:heroEquipIsOpen()

    local honor1,honor2 = heroVoApi:checkHonored(self.heroVo)
    if honor1 or honor2 then
        isAwake=true
    end
    if playerVoApi:getPlayerLevel()<heroFeatCfg.levelLimit then
        isAwake=false
    end

    local btnY=self.bgSize.height-39-75
    local btnXTb2={110,320,530}
    
    if self.grayBtn2 then
        self.grayBtn2:removeFromParentAndCleanup(true)
        self.grayBtn2=nil
    end
    if self.grayBtn3 then
        self.grayBtn3:removeFromParentAndCleanup(true)
        self.grayBtn3=nil
    end

    if self.isDisplay==true then
    elseif isAwake==false and isEquip==false then
        self.allTabs[1]:setPosition(99999,btnY)
        self.allTabs[2]:setPosition(99999,btnY)
        self.allTabs[3]:setPosition(99999,btnY)
    elseif isEquip==false then
        self.allTabs[1]:setPosition(btnXTb2[1],btnY)
        self.allTabs[2]:setPosition(99999,btnY)
        self.allTabs[3]:setPosition(btnXTb2[2],btnY)
        if self.grayBtn2==nil then
            local picStr=G_getTabPicName(2)
            self.grayBtn2=GraySprite:createWithSpriteFrameName(picStr)
            self.grayBtn2:setAnchorPoint(ccp(0.5,0.5))
            self.grayBtn2:setPosition(btnXTb2[2],btnY)
            self.bgLayer:addChild(self.grayBtn2,4)

            G_addLb(self.grayBtn2, G_getC(self.grayBtn3), getlocal("hero_honor_doHonor"), G_getLS(26,18), {anchorCcp=ccp(0.5,0.5), fColor=G_tabTitleColorUnselected})
        end
    -- elseif isAwake==false then
    --     self.allTabs[1]:setPosition(btnXTb2[1],btnY)
    --     self.allTabs[2]:setPosition(btnXTb2[2],btnY)
    --     self.allTabs[3]:setPosition(99999,btnY)

    --     if self.grayBtn3==nil then
    --         local picStr=G_getTabPicName(2)
    --         self.grayBtn3=GraySprite:createWithSpriteFrameName(picStr)
    --         self.grayBtn3:setAnchorPoint(ccp(0.5,0.5))
    --         self.grayBtn3:setPosition(btnXTb2[3],btnY)
    --         self.bgLayer:addChild(self.grayBtn3,4)

    --         G_addLb(self.grayBtn3, G_getC(self.grayBtn3), getlocal("hero_honor_doHonor"), G_getLS(26,18), {anchorCcp=ccp(0.5,0.5), fColor=G_tabTitleColorUnselected})
    --     end
    else
        -- btnPic=G_getTabPicName(3)
        self.allTabs[1]:setPosition(btnXTb2[1],btnY)
        self.allTabs[2]:setPosition(btnXTb2[2],btnY)
        self.allTabs[3]:setPosition(btnXTb2[3],btnY)
    end

    if self.tabTipsTb then
        for k,v in pairs(self.tabTipsTb) do
            v:removeFromParentAndCleanup(true)
            v=nil
        end
    end
    self.tabTipsTb={}

    local index=0
    for k,v in pairs(self.allTabs) do
        -- v:initWithSpriteFrameName(btnPic)
        if index==self.selectedTabIndex then
            v:setEnabled(false)
        end
        index=index+1
        self.tabTipsTb[index]=G_addSp(v, ccp(G_getW(v)-10, G_getH(v)-10), "IconTip.png", {anchorCcp=ccp(1,1), scale=1.2})
        local isShow=heroVoApi:isShowNewTipsTab(index-1, self.heroVo)
        self.tabTipsTb[index]:setVisible(isShow)
    end
end

function heroDetailsDialog:dispose()
    G_rp("public/nbSkill")

    if self.callBack then
        self.callBack()
    end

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

    G_rj("public/hero/heroMainBkg.jpg")
end

function heroDetailsDialog:initTableView()
    require "luascript/script/game/scene/gamedialog/heroDialog/heroInfoDialog"
    require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipDialog"
    require "luascript/script/game/scene/gamedialog/heroDialog/heroHonorTaskDialog"

    G_ap("public/nbSkill")

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    G_addSp_noPlist(self.bgLayer, "public/hero/heroMainBkg.jpg", ccp(0, G_SH-75), {anchorCcp=ccp(0, 1), childNum=0})

    self:tabClick(0)
end

function heroDetailsDialog:checkTabClkFun(idx)
    if idx==2 then
        local isAwake=heroVoApi:heroHonorIsOpen() and heroVoApi:checkCanHonor(self.heroVo)
        local isEquip=heroVoApi:heroEquipIsOpen()

        local honor1,honor2 = heroVoApi:checkHonored(self.heroVo)
        if honor1 or honor2 then
            return true
        end
        if playerVoApi:getPlayerLevel()<heroFeatCfg.levelLimit then
            self:tabClick(self.oldSelectedTabIndex)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("newUI_hero_honor_noOpenTips"),28)
            return false
        elseif heroVoApi:getHeroStars(self.heroVo.productOrder)<heroFeatCfg.fusionLimit then
            self:tabClick(self.oldSelectedTabIndex)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("newUI_hero_honor_noQTips"),28)
            return false
        elseif self.heroVo.level<heroFeatCfg.levelLimit then
            self:tabClick(self.oldSelectedTabIndex)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("newUI_hero_honor_noLevelTips"),28)
            return false
        end
    end
    return true
end

function heroDetailsDialog:tabClick(idx,isEffect)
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

    local function callbackHandler4(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data.equip then
                heroEquipVoApi:formatData(sData.data.equip)
            end
            if sData and sData.data and sData.data.hchallenge then
                heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
            end
            callBack()
        end
    end

    if idx==0 then
        callBack()
    elseif idx==1 and heroVoApi:heroEquipIsOpen()==true then
        if heroEquipVoApi and heroEquipVoApi.ifNeedSendRequest==true then
            if heroEquipChallengeVoApi:getIfNeedSendECRequest()==true then
                socketHelper:getHeroEquip(callbackHandler4,1)
            else
                socketHelper:getHeroEquip(callbackHandler4)
            end
        else
            callBack()
        end
    else
        if self:checkTabClkFun(idx) then
            callBack()
        end
    end
end

function heroDetailsDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function heroDetailsDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function heroDetailsDialog:uppdateDialog(heroVo)
    self.heroVo=heroVo
    self:resetTab()
end

function heroDetailsDialog:switchTab(tabType)
    local function callBack(heroVo)
        self:uppdateDialog(heroVo)
    end
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local function gotoTab3()
            self:tabClick(2)
        end
      local tab
      if(tabType==1)then
        tab=heroInfoDialog:new(self.heroVo, self.isDisplay, gotoTab3, callBack)
      elseif(tabType==2)then
        tab=heroEquipDialog:new(self.heroVo, callBack)
      else
        tab=heroHonorTaskDialog:new(self.heroVo)
      end
      self["acTab"..tabType]=tab
      self["layerTab"..tabType]=tab:init(self.layerNum,self)
      self.bgLayer:addChild(self["layerTab"..tabType],10)
    else
        if self["acTab"..tabType].updateUI then
            self["acTab"..tabType]:updateUI(self.heroVo)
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
      if self.tabTipsTb[i] then
            local isShow=heroVoApi:isShowNewTipsTab(i-1, self.heroVo)
            self.tabTipsTb[i]:setVisible(isShow)
      end
    end
end

function heroDetailsDialog:tick()
    if self and self.bgLayer then
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end

        if self.tabTipsTb and self.heroVo then
            for k, v in pairs(self.tabTipsTb) do
                if G_isNull(v) == false then
                    local isShow = heroVoApi:isShowNewTipsTab(k - 1, self.heroVo)
                    v:setVisible(isShow)
                end
            end
        end
    end
end

function heroDetailsDialog:update()
end


