--已授勋将领列表
heroHonorDialogTabNB = {}
function heroHonorDialogTabNB:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    nc.heroList = nil
    nc.selectSmallTabIdx = nil
    nc.selectHeroTb = {}
    return nc
end

function heroHonorDialogTabNB:updateHeroList()
    self.heroList = G_clone(heroVoApi:getHonoredHeroList())
end
function heroHonorDialogTabNB:getHeroList()
    if self.heroList == nil then
        self.heroList = {}
    end
    if self.selectSmallTabIdx==1 then
        return self.heroList
    else
        local list = {}
        for k,v in pairs(self.heroList) do
            local honor1,honor2 = heroVoApi:checkHonored(v)
            if self.selectSmallTabIdx==3 and honor2==true then
                table.insert(list,v)
            elseif self.selectSmallTabIdx==2 and honor1==true and honor2==nil then
                table.insert(list,v)
            end
        end
        return list
    end
end

function heroHonorDialogTabNB:init(layerNum, parent)
    self.layerNum = layerNum
    self.parent = parent
    self.bgLayer = CCLayer:create()

    self:updateHeroList()
    
    self:initTabBtn()
    
    self:initTableView()
    
    local function honorListener(event, data)
        self:dealWithEvent(event, data)
    end
    self.honorListener = honorListener
    eventDispatcher:addEventListener("hero.honor", honorListener)
    return self.bgLayer
end

function heroHonorDialogTabNB:refreshSelectHero()
    self.selectHeroTb = self:getHeroList()
    if self.tv then
        self.tv:reloadData()
    end
    if self.noHeroLb~=nil then
        if self.selectHeroTb and SizeOfTable(self.selectHeroTb) <= 0 then
            self.noHeroLb:setVisible(true)
        else
            self.noHeroLb:setVisible(false)
        end
    end
end

function heroHonorDialogTabNB:initTabBtn()
    local tabTb = {}
    local function tabClick(tag)
        PlayEffect(audioCfg.mouseClick)
        if self.selectSmallTabIdx==tag then
            do return end
        end
        self.selectSmallTabIdx = tag
        for k,v in pairs(tabTb) do
            local tabBtnLabel=tolua.cast(v:getChildByTag(11),"CCLabelTTF")
            if v:getTag()==tag then
                v:setEnabled(false)
                if tabBtnLabel then
                    tabBtnLabel:setColor(ccc3(183,247,255))
                end
            else
                v:setEnabled(true)
                if tabBtnLabel then
                    tabBtnLabel:setColor(ccc3(112,148,163))
                end
            end
        end
        self:refreshSelectHero()
    end

    local tabNum = 2
    if heroVoApi:heroHonor2IsOpen()==true then
        tabNum = tabNum + 1
    end
    local tabMenu = CCMenu:create()
    for k=1,tabNum do
        local tabItem1 = GetButtonItem4("RankBtnTab.png","RankBtnTab_Down.png",nil,tabClick)
        tabItem1:setAnchorPoint(ccp(0,1))
        tabItem1:setPosition(25+(k-1)*(tabItem1:getContentSize().width+3),G_VisibleSizeHeight-175)
        
        local titleLb1=GetTTFLabelWrap(getlocal("hero_honor_hero_tab_"..k),G_t5,CCSizeMake(tabItem1:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        titleLb1:setTag(11)
        titleLb1:setPosition(ccp(tabItem1:getContentSize().width/2,tabItem1:getContentSize().height/2))
        tabItem1:addChild(titleLb1,6)

        tabMenu:addChild(tabItem1)
        tabItem1:setTag(k)
        table.insert(tabTb,tabItem1)

        if self.selectSmallTabIdx==nil then
            self.selectSmallTabIdx = k
        end
        if k==1 then
            tabItem1:setEnabled(false)
            titleLb1:setColor(ccc3(183,247,255))
        end
    end
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    tabMenu:setPosition(0,0)
    if base.herofeat2==1 then
        self.bgLayer:addChild(tabMenu,2)
    end

    self:refreshSelectHero()
end

--设置对话框里的tableView
function heroHonorDialogTabNB:initTableView()
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    local height = G_VisibleSizeHeight - 200
    if base.herofeat2==1 then
        height = G_VisibleSizeHeight - 250
    end
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth - 50,height), nil)
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setPosition(ccp(25, 30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
    
    self.noHeroLb = GetTTFLabelWrap(getlocal("hero_honor_no_had_honor"), G_t5, CCSizeMake(G_VisibleSizeWidth - 80, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.noHeroLb:setPosition(ccp(G_VisibleSizeWidth / 2, (G_VisibleSizeHeight - 135) * 2 / 3))
    self.noHeroLb:setVisible(false)
    self.bgLayer:addChild(self.noHeroLb)

    local heroList = self:getHeroList()
    if heroList and SizeOfTable(heroList) <= 0 then
        self.noHeroLb:setVisible(true)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function heroHonorDialogTabNB:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return #self.selectHeroTb
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth - 50, 160)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local hero = self.selectHeroTb[idx + 1]
        local function cellClick(hd, fn, idx)
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                heroVoApi:showHeroRealiseDialog(hero, self.layerNum + 1)
            end
        end
        local height = 150

        local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),cellClick)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 50, height))
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setTag(1001 + idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)

        local mIcon = heroVoApi:getHeroIcon(hero.hid, hero.productOrder, nil, nil, nil, true)
        mIcon:setPosition(ccp(80, height / 2 + 7))
        mIcon:setScale(0.6)
        backSprie:addChild(mIcon, 1)
        
        local nameStr = getlocal(heroListCfg[hero.hid].heroName)
        if heroVoApi:isInQueueByHid(hero.hid) then
            nameStr = nameStr..getlocal("designate")
        end
        local nameLb = GetTTFLabel(nameStr, G_t11)
        local color = heroVoApi:getHeroColor(hero.productOrder)
        nameLb:setColor(color)
        nameLb:setAnchorPoint(ccp(0, 0.5))
        nameLb:setPosition(ccp(mIcon:getContentSize().width + 10, height - 48))
        backSprie:addChild(nameLb)
        local qualityLevel, qualityStr, qualityLevelColor = heroVoApi:getQualityLevel(hero.realiseNum)
        local qualityLb = GetTTFLabelWrap(getlocal("hero_honor_quality_level", {qualityStr}), G_t11, CCSizeMake(200, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        qualityLb:setAnchorPoint(ccp(0, 0.5))
        qualityLb:setPosition(ccp(mIcon:getContentSize().width + 10,30+17))
        qualityLb:setColor(qualityLevelColor)
        backSprie:addChild(qualityLb)
        
        local function callBack()
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                heroVoApi:showHeroRealiseDialog(hero, self.layerNum + 1)
            end
        end
        local selectAllItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall.png", callBack, nil, getlocal("hero_honor_realise"), 25)
        selectAllItem:setAnchorPoint(ccp(1, 0.5))
        selectAllItem:setScale(0.85)
        selectAllItem:setPosition(backSprie:getContentSize().width-20,height/2)
        local selectAllBtn = CCMenu:createWithItem(selectAllItem)
        selectAllBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        selectAllBtn:setPosition(0,0)
        backSprie:addChild(selectAllBtn)
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
        
    end
end

function heroHonorDialogTabNB:tick()
    
end

function heroHonorDialogTabNB:dealWithEvent(event, data)
    if(data.type == "success")then
        self.heroList = G_clone(heroVoApi:getHonoredHeroList())
        self:refreshSelectHero()
    elseif(data.type == "update")then
        self.heroList = G_clone(heroVoApi:getHonoredHeroList())
        self:refreshSelectHero()
    end
end

function heroHonorDialogTabNB:dispose()
    eventDispatcher:removeEventListener("hero.honor", self.honorListener)
    self.bgLayer:removeFromParentAndCleanup(true)
    self.layerNum = nil
    self.bgLayer = nil
    self.selectSmallTabIdx = nil
    self.selectHeroTb = nil
    self = nil
end
