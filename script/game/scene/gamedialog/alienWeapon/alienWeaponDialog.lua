-- 异星武器点击建筑进入的面板
alienWeaponDialog=commonDialog:new()

function alienWeaponDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.leftBtn=nil
    nc.expandIdx={}
    nc.layerNum=layerNum
    nc.tipSp=nil

    nc.showAlienWeaponFuncList = true -- 当前显示的功能列表
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienWeapon/alienWeaponImage1.plist")
    return nc
end

--设置或修改每个Tab页签
function alienWeaponDialog:resetTab()

    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==1 then
         tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+23+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)
         elseif index==2 then
         tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80-tabHeight)

         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end

    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
        

end

function alienWeaponDialog:initFunctionTb()

    local tipFontSize = 25

    self.functionTb = {}

    if alienWeaponStoneVoApi:checkFuncOpen()==true and otherGuideMgr:checkGuide(15)==true then
        -- 异星宝石引导
        eventDispatcher:dispatchEvent("guid.alienStone.start")
    else
        -- 异星武器引导
        eventDispatcher:dispatchEvent("hero.guidAlienWeapon") 
    end

    -- 异星武器列表和装配信息
    local function callFunc1()
        alienWeaponVoApi:showAlienWeaponMainDialog(self.layerNum+1)
    end
    local function infoFunc1()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alienWeapon_list_info_2"),getlocal("alienWeapon_list_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local alienWeaponTb={icon="alienWeapon_icon_main.png",nameKey="alienWeapon",callBack=callFunc1,callBack2=infoFunc1,index=1}
    table.insert(self.functionTb,alienWeaponTb)

    local isShowTrade = true
    if alienWeaponTradeVoApi:checkOldTradeStatus() == 2 then
        isShowTrade = false
    end

    if tradeWarVoApi:checkOpen() == true then
        isShowTrade = true
    end

    if isShowTrade == true then
        -- 贸易护航
        local function callFunc2()
            alienWeaponTradeVoApi:showAlienWeaponTradeDialog(sceneGame,self.layerNum)
        end
        local function infoFunc2()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("alienWeapon_get_info_2"),getlocal("alienWeapon_get_info_1")," "}
            if tradeWarVoApi:checkOpen() == true then
                tabStr = {" ",getlocal("tradeWar_info2"),getlocal("tradeWar_info1")," "}
            end
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local strNameKey = "alienWeapon_get_title"
        if tradeWarVoApi:checkOpen() == true then
            strNameKey = "tradeWar_title"
        end
        local alienResourceTb={icon="alienWeapon_icon_trade.png",nameKey=strNameKey,callBack=callFunc2,callBack2=infoFunc2,index=3}
        table.insert(self.functionTb,alienResourceTb)
    end

    -- 神秘海域
    local function callFunc3()
        alienWeaponExploreVoApi:showAlienWeaponExploreDialog(true)
    end
    local function infoFunc3()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alienWeapon_explore_desc_2"),getlocal("alienWeapon_explore_desc_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local upgradeShipTb={icon="alienWeapon_icon_explore.png",nameKey="alienWeapon_explore_title",callBack=callFunc3,callBack2=infoFunc3,index=4}
    table.insert(self.functionTb,upgradeShipTb)

    -- 仓库
    local function callFunc4()
        alienWeaponVoApi:showAlienWeaponBagDialog(self.layerNum+1)
    end
    local function infoFunc4()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("lienWeapon_bg_tip2"),getlocal("lienWeapon_bg_tip1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local mysteryShopTb={icon="alienWeapon_icon_bag.png",nameKey="alienWeapon_bag",callBack=callFunc4,callBack2=infoFunc4,index=5}
    table.insert(self.functionTb,mysteryShopTb)

    if alienWeaponStoneVoApi:checkFuncShow() == true then
        -- 异星宝石
        local function callFunc5()
            if playerVoApi:getPlayerLevel()<alienStoneCfg.others.unlocklevel then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_open_level",{alienStoneCfg.others.unlocklevel}),28)
                do return end
            end
            alienWeaponStoneVoApi:showAlienStoneDialog(self.layerNum+1)
        end
        local function infoFunc5()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("aw_stone_info_3"),getlocal("aw_stone_info_2"),getlocal("aw_stone_info_1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local alienWeaponTb={icon="alien_stone_main_icon.png",nameKey="aw_stone",callBack=callFunc5,callBack2=infoFunc5,index=2}
        table.insert(self.functionTb,alienWeaponTb)
    end


    if tacticalVoApi:isShow() == 1 then
        --战术组件
        local function callFunc6()
            tacticalVoApi:showMainDialog(self.layerNum+1)
        end
        local function infoFunc6()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("tactical_info_2"),getlocal("tactical_info_1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local tacticalTb={icon="tactical_main_eye.png",nameKey="tactical_title",callBack=callFunc6,callBack2=infoFunc6,index=-1}
        table.insert(self.functionTb,tacticalTb)

        --战术组件-探宝
        local function callFunc7()
            tacticalVoApi:showLotteryDialog(self.layerNum+1)
        end
        local function infoFunc7()
            local td=smallDialog:new()
            local tabStr = {" ",getlocal("tacLottery_info_2"),getlocal("tacLottery_info_1")," "}
            local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
            sceneGame:addChild(dialog,self.layerNum+1)
        end
        local tacticalLotteryTb={icon="tacLottery_icon.png",nameKey="tacLottery_title",callBack=callFunc7,callBack2=infoFunc7,index=0}
        table.insert(self.functionTb,tacticalLotteryTb)
    end

    -- 按钮排序
    local function sortAsc(a, b)
        if a and b and a.index and b.index and tonumber(a.index) and tonumber(b.index) then
            return a.index < b.index
        end
    end
    table.sort(self.functionTb,sortAsc)
end

--设置对话框里的tableView
function alienWeaponDialog:initTableView()
    self:initFunctionTb()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-20,self.bgLayer:getContentSize().height-25-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienWeaponDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.functionTb)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(self.bgLayer:getContentSize().width-20,160) 
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)
        end
        local hei =150
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",capInSet,cellClick)
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30, hei))
        backSprie:ignoreAnchorPointForPosition(false);
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(ccp(5,5))
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)

        local index = self.functionTb[idx+1].index
        local mIcon
        if index == 0 or index == -1 then
            mIcon=CCSprite:createWithSpriteFrameName("blueBg.png")
            local addIcon = CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
            if index == -1 then
                addIcon:setScale((mIcon:getContentSize().width-30)/addIcon:getContentSize().width)
            end
            addIcon:setAnchorPoint(ccp(0.5,0.5))
            addIcon:setPosition(getCenterPoint(mIcon))
            mIcon:addChild(addIcon)
        else
            mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
        end
        mIcon:setAnchorPoint(ccp(0,0.5))
        mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
        backSprie:addChild(mIcon)

        local nameFontSize = 28
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            nameFontSize = 25
        end
        local qualityLb=GetTTFLabelWrap(getlocal(self.functionTb[idx+1].nameKey),G_t4,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        qualityLb:setAnchorPoint(ccp(0,1))
        qualityLb:setPosition(ccp(mIcon:getPositionX()+mIcon:getContentSize().width+15,backSprie:getContentSize().height-30-30))
        backSprie:addChild(qualityLb)

        local function callBack()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.functionTb[idx+1].callBack2()
            end
        end

        local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",callBack,11,nil,nil)
        local menu = CCMenu:createWithItem(menuItem)
        menu:setPosition(ccp(360,backSprie:getContentSize().height/2))
        menu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(menu,3)

        local function onSelectAll()
            -- 0604添加tv拖动判断
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.functionTb[idx+1].callBack()
            end
        end
        local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,getlocal("allianceWar_enter"),25)
        selectAllItem:setAnchorPoint(ccp(1,0.5))
        selectAllItem:setEnabled(true)
        local selectAllBtn=CCMenu:createWithItem(selectAllItem)
        selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2))
        backSprie:addChild(selectAllBtn)
       
        if self.functionTb[idx+1].nameKey=="alienWeapon_get_title" or self.functionTb[idx+1].nameKey=="tradeWar_title" then
            self.tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
            self.tipSp:setPosition(ccp(selectAllItem:getContentSize().width-10,selectAllItem:getContentSize().height-10))
            self.tipSp:setVisible(false)
            selectAllItem:addChild(self.tipSp)
            if tradeWarVoApi:checkOpen() == true and tradeWarVoApi:getPersonTradeCanRewardNum() > 0 then
                self.tipSp:setVisible(true)
            end
        end

        return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end

--点击tab页签 idx:索引
function alienWeaponDialog:tabClick(idx)
        PlayEffect(audioCfg.mouseClick)
        
        for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:tabClickColor(idx)
            self:doUserHandler()
            self:getDataByType(idx)
            
         else
            v:setEnabled(true)
         end
    end

    self:resetForbidLayer()
end

--用户处理特殊需求,没有可以不写此方法
function alienWeaponDialog:doUserHandler()

end

--点击了cell或cell上某个按钮
function alienWeaponDialog:cellClick(idx)

end

function alienWeaponDialog:tick()
    if G_isNull(self.tipSp) == false then
        if tradeWarVoApi:checkOpen() == true and tradeWarVoApi:getPersonTradeCanRewardNum() > 0 then
            self.tipSp:setVisible(true)
        else
            self.tipSp:setVisible(false)
        end
    end
end

function alienWeaponDialog:isShowLayer()
    if self and self.bgLayer then
        return self.bgLayer:isVisible()
    end
    return false
end

function alienWeaponDialog:dispose()
    self.tipSp=nil
    self.expandIdx=nil
    self.leftBtn=nil
    self.layerNum=nil
    self.showAlienWeaponFuncList = nil
    self=nil
    
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienWeapon/alienWeaponImage1.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeaponImage1.pvr.ccz")
end




