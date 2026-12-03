acActiveShop2Dialog=commonDialog:new()

function acActiveShop2Dialog:new(callBack)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,

        callback=callBack,
    }
    setmetatable(nc,self)
    self.__index=self
    self.tabDisplayType="worldCup22"

    -- G_ap("public/acCND21/acCND21")
    -- G_ap("public/acCND21_2/acCND21_2")
    -- G_ap("public/acFhjtb/acFhjtbImages")
    G_ap("public/acWorldCup22/board")
    G_ap("public/acWorldCup22/activeShop2")
    G_ap("public/armyUniform/armyUniformImage")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/heroMinister.plist")
    
   
    return nc
end

function acActiveShop2Dialog:resetTab()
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
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1.05
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc,self.bgSize.height-tabBtnItem:getContentSize().height/2-70)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc-12,self.bgSize.height-tabBtnItem:getContentSize().height/2-70)
        elseif index==2 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width*2.5*sc-24,self.bgSize.height-tabBtnItem:getContentSize().height/2-70)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acActiveShop2Dialog:resetForbidLayer()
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

function acActiveShop2Dialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.activeShop2 then
            acActiveShop2VoApi:updateData(sData.data.activeShop2) 
            self:initTitle()
        end
    end
    socketHelper:activeShop2_refresh(realSwitchSubTab)
end

function acActiveShop2Dialog:initTitle()
    local vo = acActiveShop2VoApi:getAcVo()
    local acCfg = acActiveShop2VoApi:getCfg()
    local coin1Num = bagVoApi:getItemNumId(FormatItem(acCfg.shopProp,nil,true)[1].id)
    local coin2Num = bagVoApi:getItemNumId(FormatItem(acCfg.shopProp,nil,true)[2].id)

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    local bannerStr = "activeShop2_banner.png"
    -- if vo.version == 7 then
    --     bannerStr = "acDW22_shopBanner2.png"
    -- elseif vo.version == 9 then
    --     bannerStr = "acJSZLG_shopBanner.png"
    -- elseif vo.version >= 10 then
    --     bannerStr = "ac_acShop_banner"..vo.version..".png"
    -- end

    local banner = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-120), bannerStr, {anchorCcp=ccp(0.5,1),childNum=0})
    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function () end)
    topForbidBg:setTouchPriority(-(self.layerNum-1)*20-4)
    topForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,410))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(0.5,1))
    topForbidBg:setPosition(G_SW/2,G_SH)
    self.bgLayer:addChild(topForbidBg,9)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2, G_SH - 120), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)

    local infokey = "ac_activeShop2_info"

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-150), 3, infokey, {touchNum=9, scale=1})
    local function getWay()
        -- local sd=acBundleSmallDialog:new()
        -- sd:init(self.layerNum+2,acCfg.getActive)
        acActiveShop2VoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "activeShop", acCfg.getActive,nil)
    end

    local numbg1 = G_addSp(banner, ccp(G_getW(banner)-130,9), "worldCup_numBg.png", {anchorCcp=ccp(0,0),layerNum=self.layerNum,callFun=getWay, touchNum=5})
    local numbg2 = G_addSp(banner, ccp(G_getW(banner)-130,44), "worldCup_numBg.png", {anchorCcp=ccp(0,0),layerNum=self.layerNum,callFun=getWay, touchNum=5})
    numbg1:setScaleX(0.8)
    numbg2:setScaleX(0.8)
    self.coin1NumLb = G_addLb(banner, ccp(G_getW(banner)-110,10), coin1Num, 20, {anchorCcp=ccp(0,0),childNum=9})
    self.coin2NumLb = G_addLb(banner, ccp(G_getW(banner)-110,45), coin2Num, 20, {anchorCcp=ccp(0,0),childNum=9})

    G_addBtn(banner, self.layerNum, ccp(G_getW(banner)-110 + 70,10), "", "worldCup_add.png", "worldCup_add.png", getWay, {anchorCcp=ccp(0,0), touchNum=5})
    G_addBtn(banner, self.layerNum, ccp(G_getW(banner)-110 + 70,45), "", "worldCup_add.png", "worldCup_add.png", getWay, {anchorCcp=ccp(0,0), touchNum=5})

    G_addItem(self.coin1NumLb, self.layerNum, ccp(-5,10), 50, FormatItem(acCfg.shopProp,nil,true)[1], {anchorCcp=ccp(1,0.5),childNum=10,isNoBg=true, touchNum=6})
    G_addItem(self.coin2NumLb, self.layerNum, ccp(-5,10), 50, FormatItem(acCfg.shopProp,nil,true)[2], {anchorCcp=ccp(1,0.5),childNum=10,isNoBg=true, touchNum=6})
    
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    self.tv:setPosition(ccp(30,165))

    self.timeLb = G_addLb(self.bgLayer,ccp(320,G_SH-355),self:getTimeStr(),20,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(58,96,83)})

    self:tabClick(0)
end

function acActiveShop2Dialog:getTimeStr()
    local vo = acActiveShop2VoApi:getAcVo()
    local cfg = acActiveShop2VoApi:getCfg()
    local openday = cfg.openDate[self.selectedTabIndex+1]
    local needSecond = openday*24*60*60
    local curSecond = base.serverTime - vo.st
    local lastSecond = needSecond - curSecond
    if lastSecond < 0 then
        return getlocal("ac_activeShop2_ykq")
    else
        local day = math.floor(lastSecond/24/3600)
        local hour = math.floor((lastSecond%(24*3600))/3600)
        local min = math.floor((lastSecond%3600)/60)
        local sec = lastSecond%60
        -- return hour..":"..min..":"..sec
        return getlocal("ac_activeShop2_jlkqhy",{day,hour..":"..min..":"..sec})
    end
end

function acActiveShop2Dialog:tabClick(idx,isEffect)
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
    --     if ret==true and sData.data.activeShop then
    --         acActiveShop2VoApi:updata(sData.data.activeShop) 
            callBack()
    --     end
    -- end
    -- socketHelper:activeShop_getRank(realSwitchSubTab)
end

function acActiveShop2Dialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acActiveShop2Dialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acActiveShop2Dialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acActiveShop2Tab1:new()
      elseif(tabType==2)then
        tab=acActiveShop2Tab2:new()
    elseif(tabType==3)then
      tab=acActiveShop2Tab3:new()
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

function acActiveShop2Dialog:tick()
    if acActiveShop2VoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
        if self.timeLb then
            self.timeLb:setString(self:getTimeStr())
        end
    end
end

function acActiveShop2Dialog:update()
    local acCfg = acActiveShop2VoApi:getCfg()
    local coin1Num = bagVoApi:getItemNumId(FormatItem(acCfg.shopProp,nil,true)[1].id)
    local coin2Num = bagVoApi:getItemNumId(FormatItem(acCfg.shopProp,nil,true)[2].id)
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
    if self.acTab3 then
        self.acTab3:updateUI()
    end
    self.coin1NumLb:setString(coin1Num)
    self.coin2NumLb:setString(coin2Num)

end

function acActiveShop2Dialog:refreshIconTipVisible()
end

function acActiveShop2Dialog:dispose()
    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.callback then
        self.callback()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil

    -- G_rp("public/acCND21/acCND21")
    -- G_rp("public/acCND21_2/acCND21_2")
    -- G_rp("public/acFhjtb/acFhjtbImages")
    G_rp("public/acWorldCup22/board")
    G_rp("public/acWorldCup22/activeShop2")
    G_rp("public/armyUniform/armyUniformImage")
    
end
