acMrthlbDialog={}

function acMrthlbDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acMrthlbDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1.05
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(12354,12345)
         elseif index==1 then
          tabBtnItem:setPosition(12354,12345)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

function acMrthlbDialog:init(layerNum,parent)
    G_ap("public/allianceGiftImages/allianceGiftImages")
    self.bgLayer=CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH-80-140))
    self.layerNum=layerNum
    self.parent=parent

    self:refreshData()
    return self.bgLayer
end

function acMrthlbDialog:resetForbidLayer()
end

function acMrthlbDialog:refreshData()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.mrthlb then
            acMrthlbVoApi:refresh(sData)
            self:initTableView()
        end
    end
    socketHelper:mrthlb_refresh(realSwitchSubTab)
end

function acMrthlbDialog:initTableView()
    self.refreshCount=0
    local function forbidClick()
        return
    end
    self.forbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
    self.forbidSp:setTouchPriority(-(self.layerNum-1)*20-9)
    self.forbidSp:setAnchorPoint(ccp(1,1))
    self.forbidSp:setContentSize(CCSize(G_SW,270))
    self.forbidSp:setPosition(G_SW,G_SH-220)
    self.bgLayer:addChild(self.forbidSp,9)
    self.forbidSp:setVisible(false)
    self.tTime = G_getWeeTs(base.serverTime + 24*60*60)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- local function callBack(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
    -- self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    -- self.tv:setPosition(ccp(30,165))

    --Bkg
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.tab1Bkg=CCSprite:create("public/acMrthlb/ac_mrthlb_banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.tab1Bkg:setAnchorPoint(ccp(0.5,1))
    self.tab1Bkg:setPosition(G_SW/2,G_getH(self.bgLayer))-- -180
    self.bgLayer:addChild(self.tab1Bkg)

    local infoNum = 6
    if acMrthlbVoApi:checkPackageSwitchOpen() == true then
        infoNum = 7
    end

    G_addInfoBtn(self.tab1Bkg, self.layerNum, ccp(G_getW(self.tab1Bkg)-40,G_getH(self.tab1Bkg)-30), infoNum, "ac_mrthlb_info", {anchorCcp=ccp(0.5,0.5),paramTb={},touchNum=10})

    local mainTitle = G_addLb(self.tab1Bkg, ccp(270,230), getlocal("ac_mrthlb_mainTitle"), G_getLS(24,14), {anchorCcp=ccp(0.5,0.5)})
    mainTitle:setRotation(10)
    local subTitle = G_addLb(self.tab1Bkg, ccp(340,150), getlocal("ac_mrthlb_subTitle"), G_getLS(26,16), {anchorCcp=ccp(0.5,0.5)})
    subTitle:setRotation(6.5)

    self:tabClick(0)
    self:showHeroIcon()
end

function acMrthlbDialog:showHeroIcon()
    self.cdLb=nil
    if self.UIBkg ~= nil then
        self.UIBkg:removeFromParentAndCleanup(true)
    end
    local vo=acMrthlbVoApi:getAcVo()
    self.UIBkg = CCNode:create()
    self.UIBkg:setPosition(0,0)
    self.bgLayer:addChild(self.UIBkg)

    local vo=acMrthlbVoApi:getAcVo()
    if vo.selectIndex ~= 0 then
        local cIdx = string.find(vo.acCfg.mainRewardList[vo.selectIndex].hero,"_") + 1
        local spAdd=heroVoApi:getHeroIcon(string.sub(vo.acCfg.mainRewardList[vo.selectIndex].hero,cIdx),nil,nil,nil,nil,nil,nil,nil,{showBg=false})
        spAdd:setAnchorPoint(ccp(0.5,0.5))
        spAdd:setPosition(95,G_SH-335)
        spAdd:setScale(0.9)
        self.UIBkg:addChild(spAdd)

        local function showHDialog()
            local heroVo = heroVoApi:getHeroVoForBest(string.sub(vo.acCfg.mainRewardList[vo.selectIndex].hero,cIdx))
            heroVoApi:showHeroDetailsDialog(self.layerNum + 1, nil, heroVo, true)
        end
        local forbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),showHDialog)
        forbidSp:setTouchPriority(-(self.layerNum-1)*20-10)
        forbidSp:setAnchorPoint(ccp(0.5,0.5))
        forbidSp:setContentSize(CCSize(120,120))
        forbidSp:setPosition(G_getW(spAdd)/2,G_getH(spAdd)/2)
        spAdd:addChild(forbidSp,9)
        forbidSp:setVisible(false)
    end

    local function boxFun()
        local function btnHandler()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.mrthlb then
                    if sData.data.mrthlb.rewards then
                        FormatItem2(sData.data.mrthlb.rewards,true,true)
                        G_dadian2("ac_mrthlb_free",1)
                    end
                    acMrthlbVoApi:refresh(sData)
                    self:update()
                end
            end
            socketHelper:mrthlb_freeReward(realSwitchSubTab)
        end
        
        local btnTb = {}
        btnTb.handler = btnHandler
        btnTb.name = getlocal("daily_scene_get")
        btnTb.click = true
        if vo.free ~= 0 then
            btnTb.click = false
            btnTb.name = getlocal("activity_hadReward")
        end
        G_showRewardSmallDialog(self.layerNum+1, FormatItem(vo.acCfg.freeRewardList[1].r,nil,true), {btnTb}, getlocal("ac_mrthlb_lb4"), nil, nil, 270, {armyUniformFlag = 0,orn = 3})
    end

    if vo.free == 0 then
        local lightSp = CCSprite:createWithSpriteFrameName("ac_mrthlb_fboxBg.png")
        lightSp:setAnchorPoint(ccp(0.5,0.5))
        lightSp:setPosition(G_SW-120,G_SH-420)
        self.UIBkg:addChild(lightSp)
        lightSp:setScale(0.8*1.1)
        local acRotate = CCRotateBy:create(1,90)
        local acForever = CCRepeatForever:create(acRotate)
        lightSp:runAction(acForever)
        G_addSp(self.UIBkg, ccp(G_SW-180,G_SH-480), "ac_mrthlb_fbox1.png", {layerNum=self.layerNum,callFun=boxFun,scale=0.8,touchNum=10})
    else
        local boxPic = G_addSp(self.UIBkg, ccp(G_SW-180,G_SH-480), "ac_mrthlb_fbox2.png", {layerNum=self.layerNum,callFun=boxFun,scale=0.8,touchNum=10})
        self.cdLb = G_addLb(boxPic, ccp(G_getW(boxPic)/2-G_getLS(0,30),G_getH(boxPic)/2-85), G_getCountdownTimeStr(self.tTime - base.serverTime), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5),fColor=G_PropertyColor18,scale=1/0.8})
    end
end

function acMrthlbDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        self:getDataByIdx(idx+1)
        self.selectedTabIndex=idx
    end
    -- local function realSwitchSubTab(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.mrthlb then
    --         acMrthlbVoApi:updata(sData.data.mrthlb) 
            callBack()
    --     end
    -- end
    -- socketHelper:mrthlb_getRank(realSwitchSubTab)
end

function acMrthlbDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acMrthlbDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acMrthlbDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
      local tab
      if(tabType==1)then
        tab=acMrthlbTab1:new()
      elseif(tabType==2)then
        tab=acMrthlbTab2:new()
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

function acMrthlbDialog:tick()
    -- if acMrthlbVoApi:acIsStop()==true then
    --     self:close()
    --     do return end
    -- end
    if self.cdLb ~= nil then
        self.cdLb:setString(G_getCountdownTimeStr(self.tTime - base.serverTime))
        if self.tTime - base.serverTime < 0 and self.refreshCount < 5 then
            self.refreshCount = self.refreshCount + 1
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.mrthlb then
                    acMrthlbVoApi:refresh(sData)
                    self:update()
                end
            end
            socketHelper:mrthlb_refresh(realSwitchSubTab)
        end
    end
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acMrthlbDialog:update()
    self:showHeroIcon()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
end

function acMrthlbDialog:refreshIconTipVisible()
end

function acMrthlbDialog:dispose()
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

    G_rj("public/acMrthlb/ac_mrthlb_banner.jpg")
    G_rp("public/allianceGiftImages/allianceGiftImages")
    self=nil
end
