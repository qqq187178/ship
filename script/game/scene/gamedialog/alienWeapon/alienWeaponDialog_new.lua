-- 异星武器点击建筑进入的面板
alienWeaponDialog_new=commonDialog:new()

function alienWeaponDialog_new:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    G_ap("public/tactical/zjtz_join")
    return nc
end

--设置或修改每个Tab页签
function alienWeaponDialog_new:resetTab()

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

function alienWeaponDialog_new:initFunctionTb()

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
    local alienWeaponTb={nameKey="alienWeapon",callBack=callFunc1,callBack2=infoFunc1,index=1}
    table.insert(self.functionTb,alienWeaponTb)

    local isShowTrade = true
    if alienWeaponTradeVoApi:checkOldTradeStatus() == 2 then
        isShowTrade = false
    end

    if tradeWarVoApi:checkOpen() == true then
        isShowTrade = true
    end

    -- if isShowTrade == true then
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
        local alienResourceTb={nameKey=strNameKey,callBack=callFunc2,callBack2=infoFunc2,index=3}
        table.insert(self.functionTb,alienResourceTb)
    -- end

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
    local upgradeShipTb={nameKey="alienWeapon_explore_title",callBack=callFunc3,callBack2=infoFunc3,index=4}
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
    local mysteryShopTb={nameKey="alienWeapon_bag",callBack=callFunc4,callBack2=infoFunc4,index=5}
    table.insert(self.functionTb,mysteryShopTb)

    -- if alienWeaponStoneVoApi:checkFuncShow() == true then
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
        local alienWeaponTb={nameKey="aw_stone",callBack=callFunc5,callBack2=infoFunc5,index=2}
        table.insert(self.functionTb,alienWeaponTb)
    -- end


    -- if tacticalVoApi:isShow() == 1 then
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
        local tacticalTb={nameKey="tactical_title",callBack=callFunc6,callBack2=infoFunc6,index=-1}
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
        local tacticalLotteryTb={nameKey="tacLottery_title",callBack=callFunc7,callBack2=infoFunc7,index=0}
        table.insert(self.functionTb,tacticalLotteryTb)
    -- end

    -- 组件拓展
    local function infoFunc8()
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("zjtz_info_2"),getlocal("zjtz_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,tipFontSize)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    -- local zjtzState = zjtzVoApi:isOpen()
    -- if zjtzState~=0 then
        local function callFunc8()
            zjtzVoApi:showMainDialog(self.layerNum+1)
        end
        local tacticalLotteryTb={nameKey="zjtz_title",callBack=callFunc8,callBack2=infoFunc8,index=-2}
        table.insert(self.functionTb,tacticalLotteryTb)
    -- end

    -- 按钮排序
    local function sortAsc(a, b)
        if a and b and a.index and b.index and tonumber(a.index) and tonumber(b.index) then
            return a.index < b.index
        end
    end
    table.sort(self.functionTb,sortAsc)
end

--设置对话框里的tableView
function alienWeaponDialog_new:initTableView()
    G_addSp_noPlist(self.bgLayer, "public/tactical/zjkz_join_bkg1.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
    G_addSp_noPlist(self.bgLayer, "public/tactical/zjkz_join_bkg2.jpg", ccp(0,0), {anchorCcp=ccp(0,0), childNum=0})

    self:initFunctionTb()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0;
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, G_SH-100),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,0)
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function alienWeaponDialog_new:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_SW, 960) 
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local sy = 960
        for k,v in pairs(self.functionTb) do
            local sx = 16
            if k==3 or k==6 or k==8 then
                sx = G_SW - 316
            end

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
                    v.callBack()
                end
            end
            local buildSp=G_addSp(cell, ccp(sx,sy) , "zjkz_join"..k..".png", {anchorCcp=ccp(0,1), layerNum=self.layerNum, touchNum=2, callFun=onSelectAll})
            local bw = G_getW(buildSp)
            local bh = G_getH(buildSp)

            G_addLb(buildSp, ccp(bw-22, 12), getlocal(v.nameKey), G_getLS(20,18), {anchorCcp=ccp(1, 0)})

            if v.nameKey=="alienWeapon_get_title" or v.nameKey=="tradeWar_title" then
                self.tipSp = CCSprite:createWithSpriteFrameName("IconTip.png")
                self.tipSp:setPosition(ccp(buildSp:getContentSize().width-10,buildSp:getContentSize().height-10))
                self.tipSp:setVisible(false)
                buildSp:addChild(self.tipSp,10)
                if tradeWarVoApi:checkOpen() == true and tradeWarVoApi:getPersonTradeCanRewardNum() > 0 then
                    self.tipSp:setVisible(true)
                end
            end
            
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
                    v.callBack2()
                end
            end

            local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",callBack,11,nil,nil)
            local menu = CCMenu:createWithItem(menuItem)
            menu:setPosition(bw-5, bh-5)
            menuItem:setAnchorPoint(ccp(1,1))
            menu:setTouchPriority(-(self.layerNum-1)*20-3)
            buildSp:addChild(menu,3)

            if k==1 or k==3 or k==4 or k==6 then
                sy = sy - 185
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
function alienWeaponDialog_new:tabClick(idx)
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
function alienWeaponDialog_new:doUserHandler()

end

--点击了cell或cell上某个按钮
function alienWeaponDialog_new:cellClick(idx)

end

function alienWeaponDialog_new:tick()
    if G_isNull(self.tipSp) == false then
        if tradeWarVoApi:checkOpen() == true and tradeWarVoApi:getPersonTradeCanRewardNum() > 0 then
            self.tipSp:setVisible(true)
        else
            self.tipSp:setVisible(false)
        end
    end
end

function alienWeaponDialog_new:isShowLayer()
    if self and self.bgLayer then
        return self.bgLayer:isVisible()
    end
    return false
end

function alienWeaponDialog_new:dispose()
    self.tipSp=nil
    self.expandIdx=nil
    self.leftBtn=nil
    self.layerNum=nil
    self.showAlienWeaponFuncList = nil
    self=nil
    
    G_rp("public/tactical/zjtz_join")
end




