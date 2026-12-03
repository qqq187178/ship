alienWeaponStoneDialog=commonDialog:new()

function alienWeaponStoneDialog:new(tab)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil
    nc.tab4=nil

    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil
    nc.layerTab4=nil

    nc.selectedTabIndex = tab or 0

    nc.stoneTabTb = {}
    nc.stoneTabIdx = 1
    nc.stoneTv = nil
    nc.oneRowNum = 6 -- 一行显示6个宝石
    nc.oneRowHight = G_VisibleSizeHeight==1136 and 125 or 150

    nc.allStone = {}
    nc.stoneNum = 0

    nc.selectStoneSp = nil -- 当前选中的宝石精灵
    nc.showStoneSpTb = {} -- 当前显示的所有宝石精灵

    G_ap("public/allianceDomain/allianceDomainMiniMap")

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienStone/alienStoneImage.plist")
    G_ap("public/allianceDomain/allianceDomainImage2")

    return nc
end

function alienWeaponStoneDialog:resetTab()
    local index=0
    local btnScale = 1.15
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setScale(btnScale)
        tabBtnItem:setAnchorPoint(ccp(0,1))
        if index==0 then
            tabBtnItem:setPosition(2,self.bgSize.height-90)
        elseif index==1 then
            tabBtnItem:setPosition(2+tabBtnItem:getContentSize().width*(k-1)*btnScale,self.bgSize.height-90)
        elseif index==2 then
            tabBtnItem:setPosition(2+tabBtnItem:getContentSize().width*(k-1)*btnScale,self.bgSize.height-90)
        else
            tabBtnItem:setPosition(2+tabBtnItem:getContentSize().width*(k-1)*btnScale,self.bgSize.height-90)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        local label = tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF") 
        if label then
            label:setScale(1/btnScale)
        end
        index=index+1
    end
    self:tabClick(self.selectedTabIndex,false)

    self.panelLineBg:setPositionX(-99933)
    self.panelLineBg:setVisible(false)

    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)

    self.topforbidSp:setPosition(-9999,-9999)
    self.bottomforbidSp:setPosition(-9999,-9999)
end

function alienWeaponStoneDialog:tabClickReal(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            
            self.selectedTabIndex=idx
            self:switchTab(idx+1)
            if idx==2 then
                -- 如果切换到洗练页面，则宝石显示顶级宝石包裹
                self:clickStoneTab(8,true)
            elseif idx<2 then
                self:clickStoneTab(1,true)
            end
        else
            v:setEnabled(true)
        end
    end

    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
        if otherGuideMgr.curStep==51 then
            if idx==0 then
                otherGuideMgr:toNextStep(52)
            end
        elseif otherGuideMgr.curStep==53 then
            if idx==1 then 
                otherGuideMgr:toNextStep(54)
            end
        elseif otherGuideMgr.curStep==55 then
            if idx==2 then 
                otherGuideMgr:toNextStep(56)
            end
        elseif otherGuideMgr.curStep==57 then
            if idx==3 then 
                otherGuideMgr:toNextStep(58)
            end
        end
    end
end

function alienWeaponStoneDialog:tabClick(idx,isEffect)
    if self.oldSelectedTabIndex==1 then -- 切换之前在合成界面
        eventDispatcher:dispatchEvent("alienWeapon.stone.compose")
        self:tabClickReal(idx,isEffect)
    elseif self.oldSelectedTabIndex==2 then -- 切换之前在转置界面
        -- 从洗练界面切换到别的界面需要判断是否有洗练属性未保存
        if idx~=2 then
            local function callBack()
                eventDispatcher:dispatchEvent("alienWeapon.stone.wash")
                self:tabClickReal(idx,isEffect)
            end
            self:checkWashIsSave(callBack)
        end
    else
        self:tabClickReal(idx,isEffect)
    end
end

function alienWeaponStoneDialog:checkWashIsSave(callBack)
    if self.tab3 and self.tab3:checkSaveWash()==true then
        local function onConfirm()
            local function saveCallBack()
                if callBack then
                    callBack()
                end
            end
            self.tab3:saveHandler(saveCallBack)
        end
        local function onCancel()
            if callBack then
                callBack()
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("aw_stone_effect_no_save"),nil,self.layerNum+1,nil,nil,onCancel)
    else
        if callBack then
            callBack()
        end 
    end
end

function alienWeaponStoneDialog:switchTab(tType)

    if tType==1 then
        if self.layerTab1 == nil then
            require "luascript/script/game/scene/gamedialog/alienStone/alienWeaponStoneDialogTab1"
            self.tab1 = alienWeaponStoneDialogTab1:new()
            self.layerTab1 = self.tab1:init(self.layerNum+1, self)
            self.bgLayer:addChild(self.layerTab1)
        end
    elseif tType==2 then
        if self.layerTab2 == nil then
            require "luascript/script/game/scene/gamedialog/alienStone/alienWeaponStoneDialogTab2"
            self.tab2 = alienWeaponStoneDialogTab2:new()
            self.layerTab2 = self.tab2:init(self.layerNum+1, self)
            self.bgLayer:addChild(self.layerTab2)
        end
    elseif tType==3 then
        if self.layerTab3 == nil then
            require "luascript/script/game/scene/gamedialog/alienStone/alienWeaponStoneDialogTab3"
            self.tab3 = alienWeaponStoneDialogTab3:new()
            self.layerTab3 = self.tab3:init(self.layerNum+1, self)
            self.bgLayer:addChild(self.layerTab3)
        end
    elseif tType==4 then
        if self.layerTab4 == nil then
            local function requestCallBack4( ... )
                require "luascript/script/game/scene/gamedialog/alienStone/alienWeaponStoneDialogTab4"
                self.tab4 = alienWeaponStoneDialogTab4:new()
                self.layerTab4 = self.tab4:init(self.layerNum+1, self)
                self.bgLayer:addChild(self.layerTab4)
            end
            alienWeaponStoneVoApi:initShopData(requestCallBack4)
        end
    end

    if self.tvBg==nil then
        self:initTableViewNew()
    end

    for k=1,4 do
        if k==tType then
            if self["layerTab"..k] then
                self["layerTab"..k]:setPosition(ccp(0,0))
                self["layerTab"..k]:setVisible(true)
            end
        else
            if self["layerTab"..k] then
                self["layerTab"..k]:setPosition(ccp(999999,0))
                self["layerTab"..k]:setVisible(false)
            end
        end
    end

    -- 商店页面不显示包裹
    if tType==4 then
        if self.tvBg then
            self.tvBg:setPositionX(9999)
            self.tvBg:setVisible(false)
        end
    else
        if self.tvBg then
            self.tvBg:setPositionX(0)
            self.tvBg:setVisible(true)
        end
    end
end

function alienWeaponStoneDialog:initTableView()
end

function alienWeaponStoneDialog:clickStoneTab(tabIdx,refresh)
    if self.stoneTabIdx~=tabIdx or refresh==true then
        PlayEffect(audioCfg.mouseClick)
        for k,v in pairs(self.stoneTabTb) do
            if v:getTag()==(tabIdx+10) then
                v:setEnabled(false)
                self.stoneTabIdx=tabIdx
                local tabBtnItem = v
                local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
                if tabBtnLabel then
                    tabBtnLabel:setColor(G_ColorWhite)
                end
             else
                v:setEnabled(true)
                local tabBtnItem = v
                local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
                if tabBtnLabel then
                    tabBtnLabel:setColor(G_TabLBColorGreen)
                end
             end
        end
        self:refreshBag(true)
    end
end

function alienWeaponStoneDialog:initTableViewNew()

    local sPosY = G_VisibleSizeHeight-610

    local forbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("alien_stone_effect_label_bg.png",CCRect(45,25,5,5),function()end)
    forbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,680))
    forbidSp:setAnchorPoint(ccp(0.5,0))
    forbidSp:setPosition(G_VisibleSizeWidth/2,sPosY-70)
    forbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
    forbidSp:setOpacity(0)
    self.bgLayer:addChild(forbidSp)

    self.tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    self.tvBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,sPosY))
    self.tvBg:ignoreAnchorPointForPosition(false)
    self.tvBg:setIsSallow(false)
    self.tvBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tvBg:setAnchorPoint(ccp(0,0))
    self.tvBg:setPosition(0,20)
    self.tvBg:setOpacity(0)
    self.bgLayer:addChild(self.tvBg,10)

    local topBorderSp = CCSprite:createWithSpriteFrameName("aD_line2.png")
    topBorderSp:setAnchorPoint(ccp(0.5,0))
    topBorderSp:setPosition(self.tvBg:getContentSize().width/2,self.tvBg:getContentSize().height-40)
    self.tvBg:addChild(topBorderSp,2)

    local tabFontTb = { getlocal("local_war_alliance_feat_all"),1,2,3,4,5,6,getlocal("donatePointMax") }
    
    local function onClickTab(tag)
        local tabIdx = tag-10
        self:clickStoneTab(tabIdx)
    end

    local tabArray = CCArray:create()
    local tabNum = SizeOfTable(tabFontTb)
    for k,v in pairs(tabFontTb) do
        local tabItem = CCMenuItemImage:create("alien_stone_tab.png", "alien_stone_tab_down.png","alien_stone_tab_down.png")
        tabItem:registerScriptTapHandler(onClickTab)
        tabItem:setPosition(ccp(79/2+(k-1)*79+4,self.tvBg:getContentSize().height-tabItem:getContentSize().height-10))
        tabItem:setTag(k+10)
        tabItem:setEnabled(false)
        tabArray:addObject(tabItem)

        local lb
        if k==1 or k==tabNum then
            lb=GetTTFLabelWrap(v,23,CCSizeMake(tabItem:getContentSize().width-5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            lb:setPosition(CCPointMake(tabItem:getContentSize().width/2,tabItem:getContentSize().height/2))
            lb:setTag(31)
            tabItem:addChild(lb,1)
        else
            local colorSp = CCSprite:createWithSpriteFrameName("alien_stone_small_icon_"..v..".png")
            colorSp:setPosition(getCenterPoint(tabItem))
            tabItem:addChild(colorSp)
        end

        if k~=self.stoneTabIdx then
            tabItem:setEnabled(true)
            if lb then
                lb:setColor(G_TabLBColorGreen)
            end
        end

        self.stoneTabTb[k] = tabItem
    end
    local tabMenu = CCMenu:createWithArray(tabArray)
    tabMenu:setPosition(ccp(0,0))
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.tvBg:addChild(tabMenu,1)

    -- 默认显示全部宝石的页签
    self:refreshBag()

    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.stoneTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvBg:getContentSize().width,self.tvBg:getContentSize().height-95),nil)
    self.stoneTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.stoneTv:setAnchorPoint(ccp(0,0))
    self.stoneTv:setPosition(ccp(0,0))
    self.tvBg:addChild(self.stoneTv,1)
    self.stoneTv:setMaxDisToBottomOrTop(120)

    local function refreshListener(event,data)
        self:refreshBag()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienWeapon.stone.bagRefresh",refreshListener)
end

function alienWeaponStoneDialog:refreshBag(tabClick)
    if self.stoneTabIdx==1 then -- 全部
        self.allStone = G_clone(alienWeaponStoneVoApi:getAllStone())
    elseif self.stoneTabIdx==8 then -- 10级
        self.allStone = G_clone(alienWeaponStoneVoApi:getStoneByLevel(10))
    else 
        self.allStone = G_clone(alienWeaponStoneVoApi:getStoneByColor(self.stoneTabIdx-1))
    end
    -- 除去装备中的宝石
    self.allStone = alienWeaponStoneVoApi:ProcessExceptEquip(self.allStone)
    
    -- 无可用宝石的提示
    local noStoneStr = getlocal("aw_stone_no_stone_tab_"..self.selectedTabIndex)
    -- 根据功能页签筛选
    if self.selectedTabIndex==0 then

    elseif self.selectedTabIndex==1 then
        local needRemoveIdxTb = {}
        for k,v in pairs(self.allStone) do
            if v.tid~=nil or v.num<2 then
                table.insert(needRemoveIdxTb,k)
            end
        end
        -- 倒序
        local function sortAsc(a, b)
            if a and b then
                return a > b
            end
        end
        table.sort(needRemoveIdxTb,sortAsc)
        for k,v in pairs(needRemoveIdxTb) do
            table.remove(self.allStone,v)
        end
    elseif self.selectedTabIndex==2 then
        local needRemoveIdxTb = {}
        for k,v in pairs(self.allStone) do
            if v.tid==nil then
                table.insert(needRemoveIdxTb,k)
            end
        end
        -- 倒序
        local function sortAsc(a, b)
            if a and b then
                return a > b
            end
        end
        table.sort(needRemoveIdxTb,sortAsc)
        for k,v in pairs(needRemoveIdxTb) do
            table.remove(self.allStone,v)
        end
    else
        noStoneStr = ""
    end

    self.stoneNum = SizeOfTable(self.allStone)

    if self.noStoneLb==nil then
        if self.tvBg then
            self.noStoneLb = GetTTFLabelWrap(noStoneStr,25,CCSizeMake(self.tvBg:getContentSize().width-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            self.noStoneLb:setPosition(self.tvBg:getContentSize().width/2,self.tvBg:getContentSize().height/2)
            self.tvBg:addChild(self.noStoneLb,1)
        end
    else
        self.noStoneLb:setString(noStoneStr)
    end
    if self.noStoneLb then
        if self.stoneNum<=0 then
            self.noStoneLb:setVisible(true)
        else
            self.noStoneLb:setVisible(false)
        end
    end
    if self.stoneTv then
        self.selectStoneSp = nil
        self.showStoneSpTb = {}
        -- local recordPoint=self.stoneTv:getRecordPoint()
        self.stoneTv:reloadData()
        -- if tabClick==nil then
        --     self.stoneTv:recoverToRecordPoint(recordPoint)
        -- end
    end
end

function alienWeaponStoneDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(self.stoneNum/self.oneRowNum) 
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgLayer:getContentSize().width,self.oneRowHight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgLayer:getContentSize().width
        local cellHeight = self.oneRowHight

        local function clickIconFunc(object,name,tag)
            if self.stoneTv and self.stoneTv:getScrollEnable()==true and self.stoneTv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                local sIdx = tag-1000
                if self.allStone[sIdx] then
                    local stoneVo = self.allStone[sIdx]
                    -- 只有镶嵌界面才会显示详情面板
                    if self.selectedTabIndex==0 then
                        local wIdx = self.tab1:getSelectWeaponIdx()
                        alienWeaponStoneVoApi:showStoneInfoSmallDialog(self.layerNum+1,self.selectedTabIndex,stoneVo,wIdx)
                    elseif self.selectedTabIndex==1 then -- 合成
                        if stoneVo.tid then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_compose_max_lv"),28)
                            do return end
                        end
                        if stoneVo.num<2 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_compose_num_error"),28)
                            do return end
                        end
                        eventDispatcher:dispatchEvent("alienWeapon.stone.compose",stoneVo)
                    elseif self.selectedTabIndex==2 then -- 洗练
                        if stoneVo.tid==nil then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_wash_need_lv"),28)
                            do return end
                        end
                        local function saveCallBack()
                            eventDispatcher:dispatchEvent("alienWeapon.stone.wash",stoneVo)
                            if self.selectStoneSp then
                                local selectBorderSp = tolua.cast(self.selectStoneSp:getChildByTag(101),"CCSprite")
                                if selectBorderSp then
                                    selectBorderSp:setVisible(false)
                                end
                            end
                            if self.showStoneSpTb then
                                local stoneSp = self.showStoneSpTb[sIdx]
                                if stoneSp then
                                    local selectBorderSp = tolua.cast(stoneSp:getChildByTag(101),"CCSprite")
                                    if selectBorderSp then
                                        selectBorderSp:setVisible(true)
                                    end
                                    self.selectStoneSp = stoneSp
                                end
                            end
                        end
                        self:checkWashIsSave(saveCallBack)
                    end
                end
            end
        end

        local stoneVo
        local iconSclae = 1
        for k=1,self.oneRowNum do
            if self.allStone[idx*self.oneRowNum+k] then
                local stoneVo = self.allStone[idx*self.oneRowNum+k]
                local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(stoneVo.id)

                local hideNum = nil
                if stoneVo.tid~=nil then
                    hideNum = true
                end
                local iconSp = alienWeaponStoneVoApi:getStoneIcon(clickIconFunc,stoneVo,hideNum)
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(ccp(11+(iconSp:getContentSize().width+5)*(k-1),cellHeight/2))
                iconSp:setScale(iconSclae)
                iconSp:setTag(1000+idx*self.oneRowNum+k)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(iconSp,2)
                if self.showStoneSpTb then
                    self.showStoneSpTb[idx*self.oneRowNum+k] = iconSp
                end

                local iconBgSp = CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
                iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSclae/2,iconSp:getPositionY())
                cell:addChild(iconBgSp,1)

                local selectBorderSp = CCSprite:createWithSpriteFrameName("alien_stone_select.png")
                selectBorderSp:setPosition(getCenterPoint(iconSp))
                selectBorderSp:setVisible(false)
                selectBorderSp:setScale(1/iconSclae)
                selectBorderSp:setTag(101)
                iconSp:addChild(selectBorderSp,3)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    elseif fn=="ccScrollEnable" then
    end
end

function alienWeaponStoneDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function alienWeaponStoneDialog:dispose()
    G_displayAllCommonDialog()

    eventDispatcher:removeEventListener("alienWeapon.stone.bagRefresh",self.refreshListener)
    if self.tab1 then
        self.tab1:dispose()
        self.tab1=nil
    end
    if self.tab2 then
        self.tab2:dispose()
        self.tab2=nil
    end
    if self.tab3 then
        self.tab3:dispose()
        self.tab3=nil
    end
    if self.tab4 then
        self.tab4:dispose()
        self.tab4=nil
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.layerTab4=nil

    self.selectedTabIndex = nil

    self.stoneTabTb = nil
    self.stoneTabIdx = nil
    self.stoneTv = nil
    self.oneRowNum = nil -- 一行显示6个宝石
    self.oneRowHight = nil

    self.allStone = nil
    self.stoneNum = nil

    self.selectStoneSp = nil -- 当前选中的宝石精灵
    self.showStoneSpTb = nil

    G_rp("public/allianceDomain/allianceDomainMiniMap")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienStone/alienStoneImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alienStoneImage.pvr.ccz")

    G_rp("public/allianceDomain/allianceDomainImage2")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienStone/alien_stone_func_bg.jpg")
end
