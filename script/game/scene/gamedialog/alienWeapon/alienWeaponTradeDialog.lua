alienWeaponTradeDialog=commonDialog:new() -- 异星武器护航与掠夺的框架界面

function alienWeaponTradeDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.layerTab1=nil
    nc.tab2=nil
    nc.layerTab2=nil
    nc.selectedTabIndex = tabIdx
    nc.goToDialogFlag = tabIdx~=nil
    require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponTradeDialogTab1"
    require "luascript/script/game/scene/gamedialog/alienWeapon/alienWeaponTradeDialogTab2"

    -- 异星武器 ui
    spriteController:addPlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:addTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")
    -- 异星武器 护航图片资源
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienWeapon/alienWeaponImage2.plist")
    -- 区域战海岛资源
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWarCityIcon.plist")
    return nc
end

function alienWeaponTradeDialog:resetTab()
    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+12,self.bgSize.height-tabBtnItem:getContentSize().height/2-84-tabHeight)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+31+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-84-tabHeight)
        end
        tabBtnItem:setScale(1.065)
        local lb = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        if lb then
            lb:setScale(1/1.065)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.panelLineBg:setVisible(false)
    if self.goToDialogFlag==true then
        -- 首次护航 分布式引导
        eventDispatcher:dispatchEvent("alienWeapon.guid.trade")
    end
end

function alienWeaponTradeDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType(idx+1)
    -- 点击第二个页签判断分布式引导
    if idx==1 then
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==25)then
            otherGuideMgr:toNextStep(26)
        end
    end
end

function alienWeaponTradeDialog:getDataByType(tabType)
    if tabType==nil then
        tabType=1
    end
    if self.tab1==nil and self.tab2==nil and self.selectedTabIndex~=nil then
        tabType=self.selectedTabIndex + 1
    end
    if(tabType==1)then
        if(self.tab1==nil)then
            local function callback()
                if self.bgLayer==nil then
                    do return end
                end
                self.tab1=alienWeaponTradeDialogTab1:new()
                self.layerTab1=self.tab1:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab1)
                if(self.selectedTabIndex==0)then
                    self:switchTab(1)
                end
            end
            alienWeaponTradeVoApi:requestTradeData(callback)
        else
            self:switchTab(1)
        end
    elseif(tabType==2)then
        if(self.tab2==nil)then
            local function callback()
                if self.bgLayer==nil then
                    do return end
                end
                self.tab2=alienWeaponTradeDialogTab2:new()
                self.layerTab2=self.tab2:init(self.layerNum,self)
                self.bgLayer:addChild(self.layerTab2)
                if(self.selectedTabIndex==1)then
                    self:switchTab(2)
                end
            end
            alienWeaponTradeVoApi:requestRobData(callback)
        else
            self:switchTab(2)
        end
    end
end

function alienWeaponTradeDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function alienWeaponTradeDialog:tick()

    if self.tab1 and self.tab1.tick then
        self.tab1:tick()
    end

    if self.tab2 and self.tab2.tick then
        self.tab2:tick()
    end

    -- 零点重置
    alienWeaponTradeVoApi:checkResetData()
end

function alienWeaponTradeDialog:dispose()

    if self.tab1 and self.tab1.dispose then
        self.tab1:dispose()
    end

    if self.tab2 and self.tab2.dispose then
        self.tab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.selectedTabIndex = nil
    self.goToDialogFlag = nil
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeapon_trade_bg.jpg")

    spriteController:removePlist("public/alienWeapon/alienWeaponImage.plist")
    spriteController:removeTexture("public/alienWeapon/alienWeaponImage.pvr.ccz")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienWeapon/alienWeaponImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeaponImage2.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/localWar/localWarCityIcon.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/localWar/localWarCityIcon.png")
end
