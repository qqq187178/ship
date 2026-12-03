-- 航空基地各功能入口汇总
planeFunTotalDialog=commonDialog:new()

function planeFunTotalDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.refreshListener = nil
    self.buildingUpFlag = nil--建筑升级标识，建筑升级后进入功能模块需要重新请求飞机数据
    self.buildTitleLb = nil--建筑升级文字
    spriteController:addPlist("public/plane/planeOLImages2.plist")
    spriteController:addTexture("public/plane/planeOLImages2.pvr.ccz")
    
    spriteController:addPlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")
    --标题背景
    spriteController:addPlist("public/killRace/killRaceImage.plist")
    spriteController:addTexture("public/killRace/killRaceImage.pvr.ccz")

    --小按钮
    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    return nc
end

function planeFunTotalDialog:initFunctionTb()
    local function callBack1()
        local ptb={bid=106}
        G_goto(GT_build, self.layerNum+1, nil, ptb)
    end
   
    local function callBack11()
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("plane2_build_enterTip3"),getlocal("plane2_build_enterTip2"),getlocal("plane2_build_enterTip1")," "},25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    
    local buildLv = planeVoApi:getPlaneLevel()
    self.functionTb={
        {icon="plane_build_icon.png",nameKey=getlocal("plane2_upBuilding",{buildLv}),callBack=callBack1,callBack2=callBack11,index = 1} -- 建筑升级
    }

    local function callBack2Show()
        if planeVoApi:getPlaneTotalNum()>0 then
            -- 飞机分布式引导
            if tonumber(planeVoApi:getPlaneLevel())>=tonumber(planeCfg.openLevel[1]) and otherGuideMgr:checkGuide(59)==false then
                -- eventDispatcher:dispatchEvent("guid.plane.start")
                otherGuideMgr:showGuide(59)
            end
            planeVoApi:showAttack2PlaneDialog(self.layerNum+1)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_tab_no_plane_prompt"),28)
        end
    end
    local function callBack2()
        if self.buildingUpFlag == true then
            self.buildingUpFlag = nil
            planeVoApi:planeGet(callBack2Show)
        else
            callBack2Show()
        end
    end
   
    local function callBack21()
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("plane2_plane_enterTip3"),getlocal("plane2_plane_enterTip2"),getlocal("plane2_plane_enterTip1")," "},25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    table.insert(self.functionTb,{icon="blueBg.png",icon2="plane_OL_plane_enterIcon.png",nameKey=getlocal("plane_sub_title1"),callBack=callBack2,callBack2=callBack21,index = 2}) -- 战机装配
    local function callBack3Show()
        planeOverLoadVoApi:showControlDialog(self.layerNum+1)
    end
    local function callBack3()
        if planeVoApi:getPlaneTotalNum()>0 then
            if self.buildingUpFlag == true then
                self.buildingUpFlag = nil
                planeVoApi:planeGet(callBack3Show)
            else
                callBack3Show()
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_tab_no_plane_prompt"),28)
        end
    end
   
    local function callBack31()
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("plane2_part_enterTip2"),getlocal("plane2_part_enterTip1")," "},25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end


    local function callBack4Show()
        planeOverLoadVoApi:showDeviceDialog(self.layerNum+1)
    end

    local function callBack4()
        if planeVoApi:getPlaneTotalNum()>0 then
            if self.buildingUpFlag == true then
                self.buildingUpFlag = nil
                planeVoApi:planeGet(callBack4Show)
            else
                callBack4Show()
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane_tab_no_plane_prompt"),28)
        end
    end
   
    local function callBack41()
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("plane2_device_enterTip2"),getlocal("plane2_device_enterTip1")," "},25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end

    table.insert(self.functionTb,{icon="blueBg.png",icon2="plane_OL_part_c1.png",nameKey=getlocal("plane2_sub_title1"),callBack=callBack3,callBack2=callBack31,index = 3}) -- 战机控制室
    table.insert(self.functionTb,{icon="blueBg.png",icon2="plane_OL_device_enterIcon.png",nameKey=getlocal("plane2_sub_title2"),callBack=callBack4,callBack2=callBack41,index = 4}) -- 过载装置

    -- 战机革新
    local function callBack5Show()
        -- 战机革新入口界面
        planeZjgxVoApi:showMainDialog(self.layerNum+1)
    end

    local function callBack5()
        local skillTreeOpenFlag = planeZjgxVoApi:isSkillTreeSystemOpen()
        if skillTreeOpenFlag == true then -- 四个飞机都解锁才行
            if self.buildingUpFlag == true then
                self.buildingUpFlag = nil
                planeVoApi:planeGet(callBack5Show)
            else
                callBack5Show()
            end
        else
            local needPlaneNum = SizeOfTable(planeCfg.plane)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("plane_skillTree_unlock",{needPlaneNum}),28)
        end
    end
   
    -- i
    local function callBack51()
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,{" ",getlocal("plane2_info_tip4"),getlocal("plane2_info_tip3"),getlocal("plane2_info_tip2"),getlocal("plane2_info_tip1")," "},25)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    if planeZjgxVoApi:checkSwitchOpen() == true then
        table.insert(self.functionTb,{icon="blueBg.png",icon2="plane_zjgx_enterIcon.png",nameKey=getlocal("plane2_sub_title3"),callBack=callBack5,callBack2=callBack51,index = 5}) -- 过载装置
    end
    -- self:updateGuide()

    local function refreshListener(event,data)
        self.buildingUpFlag = true
        self:refreshBuildLv()
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("plane.unlock.refresh",refreshListener)

    local function updateListener(event,data)
        self:updateGuide()
    end
    self.updateListener=updateListener
    eventDispatcher:addEventListener("plane.guid.update",updateListener)
end

--设置对话框里的tableView
function planeFunTotalDialog:initTableView()
    self:updateGuide()
    self:initFunctionTb()
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-120),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(20,30))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function planeFunTotalDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.functionTb)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(400,160)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rect = CCRect(0, 0, 50, 50);
        local capInSet = CCRect(20, 20, 10, 10);
        local function cellClick(hd,fn,idx)
        end

        local hei =150
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",capInSet,cellClick)
        backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40, hei))
        backSprie:ignoreAnchorPointForPosition(false);
        backSprie:setAnchorPoint(ccp(0,0));
        backSprie:setTag(1000+idx)
        backSprie:setIsSallow(false)
        backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(backSprie,1)
 
        local mIcon=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon)
        mIcon:setScale(100/mIcon:getContentSize().width)
        mIcon:setAnchorPoint(ccp(0,0.5))
        mIcon:setPosition(ccp(10,backSprie:getContentSize().height/2))
        backSprie:addChild(mIcon)
        if self.functionTb[idx+1].icon2 then
            local mIcon2=CCSprite:createWithSpriteFrameName(self.functionTb[idx+1].icon2)
            mIcon2:setScale((mIcon:getContentSize().width - 10)/mIcon2:getContentSize().width)
            mIcon2:setAnchorPoint(ccp(0.5,0.5))
            mIcon2:setPosition(getCenterPoint(mIcon))
            mIcon:addChild(mIcon2)
        end
 
        local titleLb=GetTTFLabelWrap(self.functionTb[idx+1].nameKey,G_t4,CCSizeMake(230,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(ccp(mIcon:getPositionX()+115,backSprie:getContentSize().height/2))---30))
        backSprie:addChild(titleLb)
        if self.functionTb[idx+1].index==1 then
            self.buildTitleLb = titleLb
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
                self.functionTb[idx+1].callBack2()
            end
        end
 
        local menuItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",callBack,11,nil,nil)
        local menu = CCMenu:createWithItem(menuItem)
        menu:setPosition(ccp(backSprie:getContentSize().width-220,backSprie:getContentSize().height/2))
        menu:setTouchPriority(-(self.layerNum-1)*20-2)
        backSprie:addChild(menu)
 
 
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
        local selectAllItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onSelectAll,nil,getlocal("allianceWar_enter"),G_t8)
        selectAllItem:setAnchorPoint(ccp(1,0.5))
        local selectAllBtn=CCMenu:createWithItem(selectAllItem);
        selectAllBtn:setTouchPriority(-(self.layerNum-1)*20-2);
        selectAllBtn:setPosition(ccp(backSprie:getContentSize().width-10,backSprie:getContentSize().height/2))
        backSprie:addChild(selectAllBtn)
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    end
end

--航空基地建筑升级刷新
function planeFunTotalDialog:refreshBuildLv()
    if self.buildTitleLb and self.tv and self.tv:getIsScrolled()==false then
        self.functionTb[1].nameKey = getlocal("plane2_upBuilding",{planeVoApi:getPlaneLevel()})
        self.buildTitleLb:setString(self.functionTb[1].nameKey)
    end
end
  
function planeFunTotalDialog:tick()

end
  
function planeFunTotalDialog:updateGuide()
    if planeVoApi:getPlaneTotalNum()>0 then
        if otherGuideMgr:checkGuide(107)==false then
            otherGuideMgr:showGuide(107)
            do return end
        end
        if otherGuideMgr:checkGuide(117)==false then
            otherGuideMgr:showGuide(117)
        end
    end
end
  
function planeFunTotalDialog:dispose()
    spriteController:removePlist("public/plane/planeOLImages2.plist")
    spriteController:removeTexture("public/plane/planeOLImages2.pvr.ccz")
  
  
    spriteController:removePlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")
  
    spriteController:removePlist("public/killRace/killRaceImage.plist")
    spriteController:removeTexture("public/killRace/killRaceImage.pvr.ccz")
  
    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
  
    if self.refreshListener then
        eventDispatcher:removeEventListener("plane.unlock.refresh",self.refreshListener)
        self.refreshListener = nil
    end
    if self.updateListener then
        eventDispatcher:removeEventListener("plane.guid.update",self.updateListener)
        self.updateListener = nil
    end
    self.buildingUpFlag = nil
    self.buildTitleLb = nil
    self=nil
end