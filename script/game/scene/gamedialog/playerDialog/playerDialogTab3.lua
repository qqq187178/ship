playerDialogTab3={

}

function playerDialogTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.tv=nil
    self.bgLayer=nil
    self.tableCell3={}
    self.tableCellItem3={}
    self.layerNum=nil
    self.dataSource={}
    self.cellNum=0

    self.autoSwitchLabel = nil --自动升级的状态文字label
    self.switchMenuToggle = nil -- 自动升级的状态按钮
    self.autoUpgradeSpBg = nil -- 自动升级icon信息的背景精灵
    self.isAutoOpening=false--是否正在发送开启自动建造的请求
    self.canSpeedTime=0
    self.speedUpSmallDialog = nil--选择加速升级道具进行加速升级的小面板
    self.dialogListener = nil


    self.selectedFlag = 1--显示类型  1显示全部建筑  2仅显示核心建筑
    --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/optimizeImage.plist")
    G_ap("public/optimizeImage")
    return nc;

end

function playerDialogTab3:init(layerNum)

    if base.fs==1 then
        self.canSpeedTime=playerVoApi:getFreeTime()
    end
    self:refreshDataSource()
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self:initTableView()
    self:refreshNoneLabel()
    if base.autoUpgrade==1 then
        -- 初始化自动升级建筑
        self:initBuildingAutoUpgrade()
    end
    
    if base.speedUpPropSwitch == 1 then
        local function dialogListener(event,data)
            if(data.type==1)then
                self.tableCell3={}
                self.tableCellItem3={}
                self:refreshDataSource()
                if self.tv then
                    self.tv:reloadData()
                end
            end
        end
        self.dialogListener=dialogListener
        eventDispatcher:addEventListener("speedUpProp.useProp",self.dialogListener)
    end
    return self.bgLayer
end

-- 更新自动升级的icon及信息  operation: true:添加 nil:移除
function playerDialogTab3:upDateAutoUpgradeIcon(operation)
    if operation==true then
        -- 移除已存在的
        if self.autoUpgradeSpBg~=nil then
            self.autoUpgradeSpBg:removeFromParentAndCleanup(true)
            self.autoUpgradeSpBg = nil
        end
        if self.bottomBgSp then
            self.bottomBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, 260))
        end
        local capInSet = CCRect(20, 20, 10, 10)
        local function cellClick(hd,fn,idx)
        end
        self.autoUpgradeSpBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,cellClick)
        self.autoUpgradeSpBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,100))
        self.autoUpgradeSpBg:ignoreAnchorPointForPosition(false)
        self.autoUpgradeSpBg:setAnchorPoint(ccp(0.5,1))
        self.autoUpgradeSpBg:setTouchPriority(-(self.layerNum-1)*20-5)
        self.autoUpgradeSpBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,225))
        self.autoUpgradeSpBg:setOpacity(0)
        self.bgLayer:addChild(self.autoUpgradeSpBg,3)

        -- 图标
        local autoIcon = propCfg["p2129"].icon
        -- 名称
        local autoName = propCfg["p2129"].name
        -- 描述
        local autoDes = propCfg["p2129"].description
        -- 自动升级的剩余时间
        local autoExpire = buildingVoApi:getAutoUpgradeExpire()
        if buildingVoApi:getAutoUpgradeBuilding()==1 then
            autoExpire = autoExpire - base.serverTime
        end

        -- 图标精灵
        local autoUpgradeSp = CCSprite:createWithSpriteFrameName(autoIcon)
        autoUpgradeSp:setAnchorPoint(ccp(0,0.5))
        autoUpgradeSp:setPosition(ccp(35,self.autoUpgradeSpBg:getContentSize().height/2))
        self.autoUpgradeSpBg:addChild(autoUpgradeSp,1)

        -- 名称label
        local autoNameLabel = GetTTFLabel(getlocal(autoName),G_t5)
        autoNameLabel:setAnchorPoint(ccp(0,1))
        autoNameLabel:setPosition(ccp(165,self.autoUpgradeSpBg:getContentSize().height-10))
        autoNameLabel:setColor(G_specialColor)
        self.autoUpgradeSpBg:addChild(autoNameLabel,1)

        -- 剩余时间文字label
        local leftTimeLabel = GetTTFLabel(getlocal("activity_shareHappiness_sub2_time")..":",G_t6)
        leftTimeLabel:setAnchorPoint(ccp(0,0))
        leftTimeLabel:setPosition(ccp(autoNameLabel:getPositionX(),10))
        self.autoUpgradeSpBg:addChild(leftTimeLabel,1)

        if autoExpire>0 then
            -- 剩余时间数字label
            local autoExpireLabel = GetTTFLabel(GetTimeStr(autoExpire),G_t6)
            autoExpireLabel:setAnchorPoint(ccp(0,0.5))
            autoExpireLabel:setPosition(ccp(leftTimeLabel:getPositionX()+leftTimeLabel:getContentSize().width+3,leftTimeLabel:getPositionY()+leftTimeLabel:getContentSize().height/2))
            self.autoUpgradeSpBg:addChild(autoExpireLabel,1)
        else
            -- 剩余时间数字label
            local autoExpireLabel = GetTTFLabel("0",G_t6)
            autoExpireLabel:setAnchorPoint(ccp(0,0.5))
            autoExpireLabel:setPosition(ccp(leftTimeLabel:getPositionX()+leftTimeLabel:getContentSize().width+3,leftTimeLabel:getPositionY()+leftTimeLabel:getContentSize().height/2))
            self.autoUpgradeSpBg:addChild(autoExpireLabel,1)
        end

        if self.propNumLabel then
            self.propNumLabel:setString("("..getlocal("propHave")..bagVoApi:getItemNumId(2129)..")")
        end

        -- 重置tableView的位置
        self:resetTabelView(260,G_VisibleSize.height-210-260)
    else
        if self.autoUpgradeSpBg then
            self.autoUpgradeSpBg:removeFromParentAndCleanup(true)
            self.autoUpgradeSpBg = nil
        end
        if self.bottomBgSp then
            self.bottomBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, 200))
        end
        -- 重置tableView的位置
        self:resetTabelView(200,G_VisibleSize.height-210-200)
    end
end

-- 初始化自动升级功能
function playerDialogTab3:initBuildingAutoUpgrade()

    local posX = 0 -- 未使用
    local posY = 85
    -- 自动升级的状态开关
    local autoSwitch = buildingVoApi:getAutoUpgradeBuilding()
    -- 自动升级的剩余时间
    local autoExpire = buildingVoApi:getAutoUpgradeExpire()
    print("autoSwitch=",autoSwitch)
    print("autoExpire=",autoExpire)

    self.bottomBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("ui2022_bottomBg.png",CCRect(0,55,640,5),function()end)
    self.bottomBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, 260))
    self.bottomBgSp:setAnchorPoint(ccp(0,0))
    -- self.bottomBgSp:setIsSallow(false)
    self.bottomBgSp:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.bottomBgSp)

    -- 自动升级的label
    local autoLabel = GetTTFLabelWrap(getlocal("ui2022_buildAutoDesc"),G_t4,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    autoLabel:setPosition(G_VisibleSizeWidth/2,25)
    autoLabel:setColor(G_weakWarningColor)
    self.bgLayer:addChild(autoLabel,3)

    -- 建筑自动升级开启
    local function autoTurnOn()
        local function serverAutoUpgradeOn(fn,data)
            if base:checkServerData(data)==true then
                self.isAutoOpening=false
                self:upDateAutoUpgradeIcon()
                 -- 成功，置为开启
                if self.switchMenuToggle then
                    self.switchMenuToggle:setSelectedIndex(1)
                end
                -- 更新状态文字
                if self.autoSwitchLabel then
                    local autoExpire = buildingVoApi:getAutoUpgradeExpire()-base.serverTime
                    -- 剩余时间有效
                    if autoExpire>0 then
                        self.autoSwitchLabel:setString(GetTimeStr(autoExpire))
                    end
                end
            else
                -- 失败，置为关闭
                if self.switchMenuToggle then
                    self.switchMenuToggle:setSelectedIndex(0)
                end
            end
        end
        self.isAutoOpening=true
        socketHelper:autoUpgradeBuildingsTurnOn(serverAutoUpgradeOn)
    end

    -- 建筑自动升级暂停
    local function autoTurnOff()
        local function sureFunc()
            local function serverAutoUpgradeOff(fn,data)
                if base:checkServerData(data)==true then
                    self:upDateAutoUpgradeIcon(true)
                    -- 更新状态文字
                    if self.autoSwitchLabel then
                        self.autoSwitchLabel:setString("("..getlocal("building_auto_upgrade_off")..")")
                    end 
                    if self.switchMenuToggle then
                        self.switchMenuToggle:setSelectedIndex(0)
                    end 
                else
                    -- 置为开启
                    if self.switchMenuToggle then
                        self.switchMenuToggle:setSelectedIndex(1)
                    end 
                end
            end
            socketHelper:autoUpgradeBuildingsTurnOff(serverAutoUpgradeOff)
        end
        local smallD=smallDialog:new()
        -- 提示是否使用道具
        smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFunc,getlocal("dialog_title_prompt"),getlocal("building_auto_upgrade_sure"),nil,self.layerNum+1)
    end

    -- 状态文字
    local autoState
    -- 按钮状态
    local toggleState
    if autoSwitch==1 and autoExpire>0 then
        local endTime = autoExpire-base.serverTime
        -- 剩余时间有效
        if endTime>0 then
            autoState = GetTimeStr(endTime)
            toggleState = 1
            self:upDateAutoUpgradeIcon()
        else
            autoState = getlocal("building_auto_upgrade_off")
            toggleState = 0
            self:upDateAutoUpgradeIcon(true)
        end
    else
        autoState = getlocal("building_auto_upgrade_off")
        toggleState = 0
        self:upDateAutoUpgradeIcon(true)
    end

    local function menuToggleFunc()
        PlayEffect(audioCfg.mouseClick)
        if (buildingVoApi:getAutoUpgradeBuilding()==1 and (buildingVoApi:getAutoUpgradeExpire()-base.serverTime)>0) or (buildingVoApi:getAutoUpgradeBuilding()==0 and buildingVoApi:getAutoUpgradeExpire()>0) then
            local index = self.switchMenuToggle:getSelectedIndex()
            if index==0 then
                self.switchMenuToggle:setSelectedIndex(1)
                autoTurnOff()
            else
                autoTurnOn()
            end
        else
            local function serverAutoUpgrade(fn,data)
                if base:checkServerData(data)==true then
                    self:upDateAutoUpgradeIcon()
                    -- 更新按钮状态
                    if self.switchMenuToggle then
                        self.switchMenuToggle:setSelectedIndex(1)
                    end
                    -- 更新状态文字
                    if self.autoSwitchLabel then
                        local autoExpire = buildingVoApi:getAutoUpgradeExpire()-base.serverTime
                        -- 剩余时间有效
                        if autoExpire>0 then
                            self.autoSwitchLabel:setString(GetTimeStr(autoExpire))
                        end
                        -- self.autoSwitchLabel:setString("("..getlocal("building_auto_upgrade_on")..")")
                    end
                end
            end
            -- 购买道具
            local function autoUpgradeBuy()
                socketHelper:autoUpgradeBuildings(serverAutoUpgrade,1)
            end
            -- 使用道具
            local function autoUpgradeUse()
                socketHelper:autoUpgradeBuildings(serverAutoUpgrade,0)
            end
            local smallD=smallDialog:new()
            local autoGemCost = propCfg["p2129"].gemCost
            local autoPropName = propCfg["p2129"].name
            if bagVoApi:getItemNumId(2129)<=0 then
                local function buyGems()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    end
                    vipVoApi:showRechargeDialog(self.layerNum+1)
                end
                -- 钻石不够提示充值
                if playerVo.gems<autoGemCost then
                    local num=autoGemCost-playerVo.gems
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{autoGemCost,playerVo.gems,num}),nil,self.layerNum+1)
                else
                    -- 提示是否购买道具
                    smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),autoUpgradeBuy,getlocal("dialog_title_prompt"),getlocal("activity_republicHui_notEnough",{autoGemCost,1,getlocal(autoPropName)}),nil,self.layerNum+1,nil,nil,nil,getlocal("buy"))
                end
            else
                -- 提示是否使用道具
                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),autoUpgradeUse,getlocal("dialog_title_prompt"),getlocal("island_sureUse",{getlocal(autoPropName)}),nil,self.layerNum+1)
            end
            -- 恢复按钮状态
            if self.switchMenuToggle then
                self.switchMenuToggle:setSelectedIndex(0)
            end
        end
    end

    local turnOnItem = GetButtonItem("ui2022_setBtn1.png","ui2022_setBtn1.png","ui2022_setBtn1.png",autoTurnOn)
    local turnOffItem = GetButtonItem("ui2022_setBtn2.png","ui2022_setBtn2.png","ui2022_setBtn2.png",autoTurnOff)
    self.switchMenuToggle = CCMenuItemToggle:create(turnOffItem)
    self.switchMenuToggle:addSubItem(turnOnItem)
    self.switchMenuToggle:setAnchorPoint(CCPointMake(0,0))
    self.switchMenuToggle:setPosition(25,posY)
    self.switchMenuToggle:setSelectedIndex(toggleState)
    self.switchMenuToggle:registerScriptTapHandler(menuToggleFunc)
    local switchMenu = CCMenu:create()
    switchMenu:addChild(self.switchMenuToggle)
    switchMenu:setPosition(0,0)
    switchMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(switchMenu,3)

    -- 建筑自动升级的状态文字label
    self.autoSwitchLabel = GetTTFLabelWrap(autoState,G_t13,CCSizeMake(150,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.autoSwitchLabel:setAnchorPoint(ccp(0,0.5))
    self.autoSwitchLabel:setPosition(ccp(165,self.switchMenuToggle:getPositionY()+self.switchMenuToggle:getContentSize().height/2))
    self.bgLayer:addChild(self.autoSwitchLabel,3)

    -- 购买建筑自动升级
    local function touch3()
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable==false then
            do return end
        end
        local function serverAutoUpgrade(fn,data)
            if base:checkServerData(data)==true then
                self:upDateAutoUpgradeIcon()
                -- 更新按钮状态
                if self.switchMenuToggle then
                    self.switchMenuToggle:setSelectedIndex(1)
                end
                -- 更新状态文字
                if self.autoSwitchLabel then
                    local autoExpire = buildingVoApi:getAutoUpgradeExpire()-base.serverTime
                    -- 剩余时间有效
                    if autoExpire>0 then
                        self.autoSwitchLabel:setString(GetTimeStr(autoExpire))
                    end
                end
            end
        end
        -- 购买道具
        local function autoUpgradeBuy()
            socketHelper:autoUpgradeBuildings(serverAutoUpgrade,1)
        end
        -- 使用道具
        local function autoUpgradeUse()
            socketHelper:autoUpgradeBuildings(serverAutoUpgrade,0)
        end
        local smallD=smallDialog:new()
        local autoGemCost = propCfg["p2129"].gemCost
        local autoPropName = propCfg["p2129"].name
        if bagVoApi:getItemNumId(2129)<=0 then
            local function buyGems()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                vipVoApi:showRechargeDialog(self.layerNum+1)
            end
            if playerVo.gems<autoGemCost then
                local num=autoGemCost-playerVo.gems
                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{autoGemCost,playerVo.gems,num}),nil,self.layerNum+1)
            else
                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),autoUpgradeBuy,getlocal("dialog_title_prompt"),getlocal("prop_buy_tip",{autoGemCost,getlocal(autoPropName)}),nil,self.layerNum+1)
            end
        else
            -- 提示是否使用道具
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),autoUpgradeUse,getlocal("dialog_title_prompt"),getlocal("island_sureUse",{getlocal(autoPropName)}),nil,self.layerNum+1)
        end
        
    end
    local btnName,fontSize
    if bagVoApi:getItemNumId(2129)<=0 then
        btnName = getlocal("buy")..getlocal("use")
        fontSize = 25
        if G_getCurChoseLanguage()=="fr" then
            fontSize = 24
            btnName = getlocal("buy").."\n"..getlocal("use")
        elseif G_getCurChoseLanguage()=="de" then
            fontSize = 20
        elseif G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="nl" then
            fontSize = 20
            btnName = getlocal("buy").."\n"..getlocal("use")
        elseif G_getCurChoseLanguage()=="in" then
            btnName = getlocal("buy").." "..getlocal("use")
        elseif G_getCurChoseLanguage()=="es" then
            fontSize=20
            btnName = "Comprar y Usar"
        end
    else
        btnName = getlocal("use")
        fontSize = 27
    end
    self.menuItem3 = GetButtonItem6("newUI_btn5.png",touch3,btnName,G_getLS(22,18))
    self.menuItem3:setAnchorPoint(ccp(1,0))
    self.menuItem3:setPosition(G_VisibleSizeWidth-60,posY-4)
    local menu3 = CCMenu:createWithItem(self.menuItem3)
    menu3:setPosition(0,0)
    menu3:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(menu3,3)

    -- 钻石精灵
    local goldSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldSp:setAnchorPoint(ccp(1,0.5))
    goldSp:setPosition(self.menuItem3:getPositionX()-self.menuItem3:getContentSize().width+5,self.menuItem3:getPositionY()+self.menuItem3:getContentSize().height+15)
    goldSp:setScale(1.1)
    self.bgLayer:addChild(goldSp,3)

    posX = posX + goldSp:getContentSize().width

    -- 当前钻石数的label
    local goldLabel = GetTTFLabel(propCfg["p2129"].gemCost,G_t6)
    goldLabel:setAnchorPoint(ccp(0,0.5))
    goldLabel:setPosition(goldSp:getPositionX(),goldSp:getPositionY())
    self.bgLayer:addChild(goldLabel,3)

    -- 当前拥有的道具数量label
    self.propNumLabel = GetTTFLabel("("..getlocal("propHave")..bagVoApi:getItemNumId(2129)..")",G_t6)
    self.propNumLabel:setAnchorPoint(ccp(0,0.5))
    self.propNumLabel:setPosition(goldLabel:getPositionX()+goldLabel:getContentSize().width,goldSp:getPositionY())
    self.bgLayer:addChild(self.propNumLabel,3)

    self:checkItemEnable()
end

-- 根据荣誉勋章数判断item是否可点击
function playerDialogTab3:checkItemEnable()
    if buildingVoApi:isAllBuildingsMax()==true and self.menuItem3 then
        self.menuItem3:setEnabled(false)
    else
        self.menuItem3:setEnabled(true)
    end
end

function playerDialogTab3:resetTabelView(posY,tvHeight)
    if self.tv then
        self.tv:setViewSize(CCSizeMake(self.bgLayer:getContentSize().width,tvHeight))
        self.tv:setPosition(ccp(0,posY))
        base.refreshupgrade = true
    end
end

function playerDialogTab3:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width,G_VisibleSize.height-200-265),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(0,265)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    buildingSlotVoApi:resetTab3NeedRefresh()

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(9,9,2,2),function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, 260))
    topForbidSp:setAnchorPoint(ccp(0.5,0))
    topForbidSp:setTouchPriority(-(self.layerNum-1)*20-5)
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-210)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local function touch1(object,name,tag)   
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if tag==self.selectedFlag+10 then
            return
        else
            PlayEffect(audioCfg.mouseClick)
            self.selectedFlag=tag-10
            for i=1,2 do
                local typeSp = tolua.cast(self.bgLayer:getChildByTag(i+10), "LuaCCSprite")
                if typeSp then
                    if i == self.selectedFlag then
                        typeSp:initWithSpriteFrameName("LegionCheckBtn.png")
                    else
                        typeSp:initWithSpriteFrameName("LegionCheckBtnUn.png")
                    end
                end
            end
            self.tableCell3={}
            self.tableCellItem3={}
            self:refreshDataSource()
            if self.tv then
                self.tv:reloadData()
            end
        end
    end
    for i=1,2 do
        local typeSp
        if self.selectedFlag == i then
            typeSp=LuaCCSprite:createWithSpriteFrameName("newUI_select1.png",touch1)
        else
            typeSp=LuaCCSprite:createWithSpriteFrameName("newUI_select2.png",touch1)
        end
        typeSp:setTag(i+10)
        typeSp:setTouchPriority(-(self.layerNum-1)*20-6)
        typeSp:setPosition(i == 1 and 50 or G_VisibleSizeWidth/2,G_VisibleSizeHeight-180)
        self.bgLayer:addChild(typeSp,10)

        local typeLb = GetTTFLabelWrap(getlocal("showBuilding_type"..i),G_getLS(22, 17),CCSizeMake(225,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        typeLb:setAnchorPoint(ccp(0,0.5))
        typeLb:setPosition(ccp(typeSp:getPositionX() + typeSp:getContentSize().width/2 + 20,typeSp:getPositionY()))
        self.bgLayer:addChild(typeLb,10)
        typeLb:setTag(i+30)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function playerDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
   elseif fn=="tableCellSizeForIndex" then
       return CCSizeMake(G_VisibleSizeWidth,129)
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()
       -- 如果有建筑可升级，则移除全部满级提示label
       if idx==0 then
            self:refreshNoneLabel()
       end
       
       local hei =125
       local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(9,9,2,2),function()end)
       backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-18, hei))
       backSprie:ignoreAnchorPointForPosition(false);
       backSprie:setAnchorPoint(ccp(0.5,0.5))
       backSprie:setTag(1000+idx)
       backSprie:setIsSallow(false)
       backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
       backSprie:setPosition(G_VisibleSizeWidth/2,(hei+4)/2)
       cell:addChild(backSprie,1)
       
        local blackFlag = 0--空地标识(1 是3种矿  2 是石油)  0 不是空地标识
        if self.dataSource[idx+1].status == 0 then
            local bCfg = homeCfg.buildingUnlock[self.dataSource[idx+1].id]
            if type(bCfg.type) == "number" and bCfg.type == 4 then
                blackFlag = 2
            elseif type(bCfg.type) == "table" then
                blackFlag = 1
            end
        end
        local strname,strLbName
        if blackFlag == 0 then
            strname=buildingCfg[self.dataSource[idx+1].type].icon;
            if self.dataSource[idx+1].type == 7 then
                -- if base.worldCupSwitch == 1 then
                --     strname = "worldCup_zhu_ji_di.png"
                -- else
                --     local iconPic = baseSkinVoApi:getUseBuildingPicIcon()
                --     if iconPic then
                --       strname = iconPic
                --     end
                -- end
            elseif self.dataSource[idx+1].type == 14 then -- 改船厂
                strname = "gai_zhuang_chang_building.png"
            elseif self.dataSource[idx+1].type == 18 then -- 航空基地
                strname = "buildPlanePic.png"
            elseif self.dataSource[idx+1].type == 20 then -- 飞艇
                strname = "warAirShip_build.png"
            end
            strLbName = getlocal(buildingCfg[self.dataSource[idx+1].type].buildName).." "..getlocal("fightLevel",{self.dataSource[idx+1].level})
            if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="in" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en"  then
                strLbName = getlocal(buildingCfg[self.dataSource[idx+1].type].buildName).." "..getlocal("fightLevel",{self.dataSource[idx+1].level})
            end
        elseif blackFlag == 1 then
            strname = "di_kuai_normal.png"
            strLbName = getlocal("showBuilding_blankName").." "..getlocal("fightLevel",{1})
        elseif blackFlag == 2 then
            strname = "di_kuai_tai.png"
            strLbName = getlocal("showBuilding_blankOilName").." "..getlocal("fightLevel",{1})
        end

        local buildingSp = CCSprite:createWithSpriteFrameName(strname);
        buildingSp:setAnchorPoint(ccp(0,0.5));
        buildingSp:setPosition(ccp(25,72));
        buildingSp:setScale(100/G_getW(buildingSp))
        cell:addChild(buildingSp,2);
        
        
        local nameLb = GetTTFLabel(strLbName,G_t5);
        nameLb:setAnchorPoint(ccp(0,0.5));
        nameLb:setPosition(ccp(140,hei-27));
        cell:addChild(nameLb,2);
        
        if self.dataSource[idx+1].status==1 then
            local function touch2()
                if self.tv:getIsScrolled()==true then
                    return
                end
                PlayEffect(audioCfg.mouseClick)
                local td=smallDialog:new()
                local dialog,container=td:initShowBuilding("TankInforPanel.png",CCSizeMake(530,400),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),nil,true,true,self.layerNum+1)
                dialog:setPosition(ccp(0,0))
                require "luascript/script/componet/upgradeRequire"
                local upgradeBg=upgradeRequire:new();
                upgradeBg:create(container,"build",self.dataSource[idx+1].id,self.dataSource[idx+1].type)
                sceneGame:addChild(dialog,self.layerNum+1)
            
            end

            local function touch1()
                 if self.tv:getIsScrolled()==true then
                    return
                end
                PlayEffect(audioCfg.mouseClick)
                local function serverUpgrade(fn,data)
                              --local retTb=OBJDEF:decode(data)
                              if base:checkServerData(data)==true then
                                  if buildingVoApi:upgrade(self.dataSource[idx+1].id,self.dataSource[idx+1].type) then
                                        self.tableCell3={}
                                        self.tableCellItem3={}
                                        self:refreshDataSource()
                                        if self.bgLayer and self.tv then
                                            self.tv:reloadData()
                                        end
                                  end
                              end
                 end
                local checkResult=buildingVoApi:checkUpgradeBeforeSendServer(self.dataSource[idx+1].id,self.dataSource[idx+1].type)
                if(checkResult==0)then
                    socketHelper:upgradeBuild(self.dataSource[idx+1].id,self.dataSource[idx+1].type,serverUpgrade)
                elseif(checkResult==1 and G_vipQueueOpen())then
                    local targetBid=self.dataSource[idx+1].id
                    local targetType=self.dataSource[idx+1].type
                    local function onSpeed()
                        socketHelper:upgradeBuild(targetBid,targetType,serverUpgrade)
                    end
                    vipVoApi:showQueueFullDialog(1,self.layerNum+1,onSpeed)
                end
            end

            local menuItem1 = GetButtonItem6("ui2022_btnBuild.png",touch1)
            local menu1 = CCMenu:createWithItem(menuItem1);
            menu1:setPosition(ccp(560,hei/2));
            menu1:setTouchPriority(-(self.layerNum-1)*20-3);
            cell:addChild(menu1,3);
            self.tableCellItem3[idx+1]=menuItem1;
            
            local timeSp = CCSprite:createWithSpriteFrameName("IconTime.png");
           timeSp:setAnchorPoint(ccp(0,0.5));
           timeSp:setPosition(140,50)
           cell:addChild(timeSp,2)

            local timeLable = GetTTFLabelWrap(" ",G_t6,CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
             timeLable:setAnchorPoint(ccp(0,0.5));
             timeLable:setPosition(ccp(timeSp:getPositionX()+timeSp:getContentSize().width,50));
             cell:addChild(timeLable,1);
             
            local isRequire = buildingVoApi:checkUpgradeRequire(self.dataSource[idx+1].id,self.dataSource[idx+1].type)
            if isRequire==false then
                menuItem1:setEnabled(false);
                timeLable:setString(getlocal("cannot_build_up"))
            else
                menuItem1:setEnabled(true);
                local buffData=G_findBuffData("b1")
                local leftTime=tonumber(buildingVoApi:getBuildingTime(self.dataSource[idx+1].type,self.dataSource[idx+1].level, buffData and buffData.rate or nil))
                
                local desVate = 1
                if self.dataSource[idx+1].type == 7 then -- 指挥中心
                  local levelVo = activityVoApi:getActivityVo("leveling")
                  if levelVo ~= nil and activityVoApi:isStart(levelVo) == true then
                    desVate = acLevelingVoApi:getDesVate()
                  end
                  local level2Vo = activityVoApi:getActivityVo("leveling2")
                  if level2Vo ~= nil and activityVoApi:isStart(level2Vo) == true then
                    if acLeveling2VoApi:checkIfDesVate() == true then
                      desVate = acLeveling2VoApi:getDesVate()
                    end
                  end
                end

                local str= GetTimeStr(math.ceil(leftTime * desVate))
                timeLable:setString(str)
            end
            
            local menuItem2 = GetButtonItem6("BtnInfor.png",touch2)
            local menu2 = CCMenu:createWithItem(menuItem2);
            menu2:setPosition(ccp(480,hei/2));
            menu2:setTouchPriority(-(self.layerNum-1)*20-3);
            cell:addChild(menu2,3);
            
            

        elseif self.dataSource[idx+1].status==2 then
            self.tableCell3[idx+1]=cell
            local function touch2()
                if self.tv:getIsScrolled()==true then
                    do
                        return
                    end
                end
                PlayEffect(audioCfg.mouseClick)
                local function cancleUpgrade()
                    
                    local function serverCancleUpgrade(fn,data)
                        
                        --local retTb=OBJDEF:decode(data)
                        if base:checkServerData(data)==true then
                            if buildingVoApi:cancleUpgradeBuild(self.dataSource[idx+1].id)==false then --取消失败

                            else--取消成功
                                self:refreshDataSource()
                                self.tableCell3={}
                                self.tableCellItem3={}
                                self.tv:reloadData()
                            end
                        end
                    end
                    if buildingVoApi:checkCancleUpgradeBuildBeforeServer(self.dataSource[idx+1].id)==true then
                            socketHelper:cancleUpgradeBuild(self.dataSource[idx+1].id,self.dataSource[idx+1].type,serverCancleUpgrade)
                    end


                end
                local smallD=smallDialog:new()
                local contenStr
                if base.autoUpgrade==1 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then
                    contenStr = getlocal("BuildBoard_cancel_prompt")..getlocal("building_auto_upgrade_cancle")
                else
                    contenStr = getlocal("BuildBoard_cancel_prompt")
                end

             smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cancleUpgrade,getlocal("dialog_title_prompt"),contenStr,nil,self.layerNum+1)
                
            
            end

            local function touch1()
                if self.tv:getIsScrolled()==true then
                    return
                end
                PlayEffect(audioCfg.mouseClick)
                
                local function superUpgradeHandler()
                    local function superUpgrade()
                          local function serverSuperUpgrade(fn,data)
                              --local retTb=OBJDEF:decode(data)
                              if base:checkServerData(data)==true then  
                                    local cost,discount
                                    local vo =activityVoApi:getActivityVo("speedupdisc")
                                    if vo and activityVoApi:isStart(vo) then
                                        local open = acSpeedUpDiscVoApi:checkIfOpen("building")
                                        if open and vo.currentCost>0 and vo.rand>0 then
                                           cost = vo.currentCost
                                           discount = vo.rand
                                           vo:resetDiscountAndCost()
                                        end
                                    end
                                    if self.speedUpSmallDialog ~= nil then
                                        self.speedUpSmallDialog:close()
                                        self.speedUpSmallDialog = nil
                                    end
                                    if buildingVoApi:superUpgradeBuild(self.dataSource[idx+1].id,cost,discount) then --加速成功
                                        self:tick()
                                    end
                              end
                          end
                          
                          if buildingVoApi:checkSuperUpgradeBuildBeforeServer(self.dataSource[idx+1].id)==true then
                                socketHelper:superUpgradeBuild(self.dataSource[idx+1].id,self.dataSource[idx+1].type,serverSuperUpgrade)
                          end


                    end
                    local bsv=buildingSlotVoApi:getSlotByBid(self.dataSource[idx+1].id)
                    local leftTime=buildingVoApi:getUpgradeLeftTime(self.dataSource[idx+1].id)
                    if leftTime>0 then
                            local needGemsNum=TimeToGems(leftTime-(self.canSpeedTime or 0))
                            local needGems=getlocal("speedUp",{needGemsNum})
                         if needGemsNum>playerVoApi:getGems() then --金币不足
                            GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),self.layerNum+2,needGemsNum)
                         else
                            local contenStr
                            if base.autoUpgrade==1 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then
                                contenStr = needGems..getlocal("building_auto_upgrade_quick")
                            else
                                contenStr = needGems
                            end
                            local addContent
                            local vo =activityVoApi:getActivityVo("speedupdisc")
                            if vo and activityVoApi:isStart(vo) then
                                local open = acSpeedUpDiscVoApi:checkIfOpen("building")
                                if open and vo.speedup and vo.speedup["building"] then
                                  local speedCfg = vo.speedup["building"]
                                  addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                                end
                            end
                            if addContent then
                                smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),contenStr,addContent,nil,self.layerNum+2)
                            else
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),superUpgrade,getlocal("dialog_title_prompt"),contenStr,nil,self.layerNum+2)
                            end
                         end
                    end
                end
                --使用加速道具
                if base.speedUpPropSwitch == 1 then
                    if self.speedUpSmallDialog ~= nil then
                        self.speedUpSmallDialog:close()
                        self.speedUpSmallDialog = nil
                    end
                    require "luascript/script/componet/speedUpPropSmallDialog"
                    self.speedUpSmallDialog=speedUpPropSmallDialog:new(1,self.dataSource[idx+1].id,superUpgradeHandler)
                    self.speedUpSmallDialog:init(self.layerNum+1)
                else
                    superUpgradeHandler()
                end

            end

            local menuItem1 = GetButtonItem6("ui2022_btnSpeed.png",touch1)
            local menu1 = CCMenu:createWithItem(menuItem1);
            menu1:setPosition(ccp(560,hei/2));
            menu1:setTag(101)
            menu1:setTouchPriority(-(self.layerNum-1)*20-3);
            cell:addChild(menu1,3);
            
            
            local menuItem2 = GetButtonItem6("ui2022_btnCancle.png",touch2)
            local menu2 = CCMenu:createWithItem(menuItem2);
            menu2:setPosition(ccp(480,hei/2));
            menu2:setTouchPriority(-(self.layerNum-1)*20-3);
            cell:addChild(menu2,3);

            local leftTime=buildingVoApi:getUpgradeLeftTime(self.dataSource[idx+1].id)

            local isFree=false
            if base.fs==1 then
                local function touch3()
                    if self.tv:getIsScrolled()==true then
                        return
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function superUpgrade()
                          local function serverSuperUpgrade(fn,data)
                              --local retTb=OBJDEF:decode(data)
                              if base:checkServerData(data)==true then  
                                  if buildingVoApi:superUpgradeBuild(self.dataSource[idx+1].id) then --加速成功
                                      self:tick()
                                  end
                              end
                          end
                          
                          if buildingVoApi:checkSuperUpgradeBuildBeforeServer(self.dataSource[idx+1].id)==true then
                                 socketHelper:freeUpgradeBuild(self.dataSource[idx+1].id,self.dataSource[idx+1].type,serverSuperUpgrade)
                          end


                    end
                    local leftTime=buildingVoApi:getUpgradeLeftTime(self.dataSource[idx+1].id)
                    if leftTime>0 and leftTime<=self.canSpeedTime then
                        superUpgrade()
                    end

                end
                
                local menuItem3 = GetButtonItem6("ui2022_btnSpeedFree.png",touch3)
                local menu3 = CCMenu:createWithItem(menuItem3);
                menu3:setPosition(ccp(560,hei/2));
                menu3:setTag(103)
                menu3:setTouchPriority(-(self.layerNum-1)*20-3);
                cell:addChild(menu3,3)

                local acScale1 = CCScaleTo:create(0.8,1.1)
                local acScale2 = CCScaleTo:create(0.8,1)
                local seq = CCSequence:createWithTwoActions(acScale1,acScale2)
                local repeatForever=CCRepeatForever:create(seq)
                menuItem3:runAction(repeatForever)

                local freeParticle = CCParticleSystemQuad:create("public/freeSpeedUpParticle.plist")
                freeParticle:setPositionType(kCCPositionTypeGrouped)
                freeParticle:setAutoRemoveOnFinish(true)
                freeParticle:setPosition(ccp(menuItem3:getContentSize().width/2,menuItem3:getContentSize().height/2))
                menuItem3:addChild(freeParticle)

                -- local freeLb = GetTTFLabelWrap(getlocal("daily_lotto_tip_2"),20,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                -- menuItem3:addChild(freeLb)
                -- freeLb:setPosition(menuItem3:getContentSize().width/2,menuItem3:getContentSize().height+20)

                if leftTime>self.canSpeedTime then
                    menu3:setVisible(false)
                    menu1:setEnabled(true)
                else
                    menu3:setVisible(true)
                    menu1:setEnabled(false)
                    isFree=true
                end
            end
            
            if base.allianceHelpSwitch==1 then
                local function seekHelpHandler()
                    if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)

                        local function helpCallback(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if sData and sData.data and sData.data.newhelp then
                                    allianceHelpVoApi:noticeOthersHelpMessage(sData)
                                    self:tick()
                                end
                            end
                        end

                        local leftTime=buildingVoApi:getUpgradeLeftTime(self.dataSource[idx+1].id)
                        local buildingSlotVo=buildingSlotVoApi:getSlotByBid(self.dataSource[idx+1].id)
                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if selfAlliance and leftTime and leftTime>0 and buildingSlotVo and buildingSlotVo.hid==nil then
                            if base.fs==1 then
                                local canSpeedTime=playerVoApi:getFreeTime()
                                if leftTime>canSpeedTime then
                                    local bid=self.dataSource[idx+1].id
                                    local btype=self.dataSource[idx+1].type
                                    socketHelper:buildingAlliancehelp(bid,btype,helpCallback)
                                end
                            else
                                local bid=self.dataSource[idx+1].id
                                local btype=self.dataSource[idx+1].type
                                socketHelper:buildingAlliancehelp(bid,btype,helpCallback)
                            end
                        end
                    end
                end
                local menuItem4 = GetButtonItem6("allianceHelpBtn.png",seekHelpHandler)
                menuItem4:setScale(0.66)
                local seekHelpBtn = CCMenu:createWithItem(menuItem4);
                seekHelpBtn:setPosition(ccp(560,hei/2));
                seekHelpBtn:setTag(104)
                seekHelpBtn:setTouchPriority(-(self.layerNum-1)*20-3);
                cell:addChild(seekHelpBtn,3)

                local buildingSlotVo=buildingSlotVoApi:getSlotByBid(self.dataSource[idx+1].id)
                local selfAlliance=allianceVoApi:getSelfAlliance()
                if selfAlliance and leftTime and leftTime>0 and buildingSlotVo and buildingSlotVo.hid==nil and isFree==false then
                    seekHelpBtn:setVisible(true)
                    seekHelpBtn:setEnabled(true)
                    menu1:setVisible(false)
                    menu1:setEnabled(false)
                else
                    seekHelpBtn:setVisible(false)
                    seekHelpBtn:setEnabled(false)
                    menu1:setVisible(true)
                    menu1:setEnabled(true)
                end
            end
            
            

            
            local totalTime=buildingSlotVoApi:getSlotByBid(self.dataSource[idx+1].id).et-buildingSlotVoApi:getSlotByBid(self.dataSource[idx+1].id).st
            local leftTime=buildingSlotVoApi:getSlotByBid(self.dataSource[idx+1].id).et-base.serverTime
            if leftTime<0 then
                leftTime=0
            end
            AddProgramTimer(cell,ccp(266,35),21,22,GetTimeStr(leftTime),"ui2022_bar11.png","ui2022_bar12.png",19)
            local timerSpriteLv = cell:getChildByTag(21);
            timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
            timerSpriteLv:setPercentage((1-leftTime/totalTime)*100)
            local timerNameLb = timerSpriteLv:getChildByTag(22);
            timerNameLb=tolua.cast(timerNameLb,"CCLabelTTF")
            if timerNameLb then
                timerNameLb:setPosition(timerNameLb:getPositionX(),28)
            end

        elseif blackFlag ~= 0 then
            local function touch2()
                if self.tv:getIsScrolled()==true then
                    return
                end
                PlayEffect(audioCfg.mouseClick)
                if blackFlag == 2 then
                    local td=smallDialog:new()
                    local dialog,container=td:initShowBuilding("TankInforPanel.png",CCSizeMake(530,400),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),nil,true,true,self.layerNum+1)
                    dialog:setPosition(ccp(0,0))
                    require "luascript/script/componet/upgradeRequire"
                    local upgradeBg=upgradeRequire:new();
                    upgradeBg:create(container,"build",self.dataSource[idx+1].id,1)
                    sceneGame:addChild(dialog,self.layerNum+1)
                else
                    local tabStr={"\n",getlocal("showBuilding_blankDesc2"),"",getlocal("showBuilding_blankDesc1"),"\n"}
                    local tabColor={}
                    local td=smallDialog:new()
                    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor)
                    sceneGame:addChild(dialog,self.layerNum+1)
                end
            
            end

            local function touch1()
                if self.tv:getIsScrolled()==true then
                    return
                end
                PlayEffect(audioCfg.mouseClick)
                G_closeAllCommonDialog()
                require "luascript/script/game/scene/gamedialog/resourceBuildDialog"
                local td=resourceBuildDialog:new(self.dataSource[idx+1].id)
                local tbArr={getlocal("building")}

                local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("resourceBuilding"),true)
                sceneGame:addChild(dialog,3)
            end

            local menuItem1 = GetButtonItem6("ui2022_btnBuild.png",touch1)
            local menu1 = CCMenu:createWithItem(menuItem1);
            menu1:setPosition(ccp(560,hei/2));
            menu1:setTouchPriority(-(self.layerNum-1)*20-3);
            cell:addChild(menu1,3);
            self.tableCellItem3[idx+1]=menuItem1;
            
            local timeSp = CCSprite:createWithSpriteFrameName("IconTime.png");
            timeSp:setAnchorPoint(ccp(0,0.5));
            timeSp:setPosition(130-10,35)
            cell:addChild(timeSp,2)


            local bCfg
            if blackFlag == 1 then
                bCfg = buildingCfg[1]
            elseif blackFlag == 2 then
                bCfg = buildingCfg[4]
            end
            if bCfg then
                local leftTime=GetTimeStr(tonumber(Split(bCfg.timeConsumeArray,",")[1]))
                local timeLable = GetTTFLabelWrap(leftTime,G_t6,CCSizeMake(180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                timeLable:setAnchorPoint(ccp(0,0.5));
                timeLable:setPosition(ccp(timeSp:getPositionX()+timeSp:getContentSize().width,timeSp:getPositionY()));
                cell:addChild(timeLable,1);
            end
             
            
            local menuItem2 = GetButtonItem6("BtnInfor.png",touch2)
            local menu2 = CCMenu:createWithItem(menuItem2);
            menu2:setPosition(ccp(480,hei/2));
            menu2:setTouchPriority(-(self.layerNum-1)*20-3);
            cell:addChild(menu2,3);

        end

        return cell;
       elseif fn=="ccTouchBegan" then
           self.isMoved=false
           return true
       elseif fn=="ccTouchMoved" then
           self.isMoved=true
       elseif fn=="ccTouchEnded"  then
           
       end


end

function playerDialogTab3:refreshDataSource()
    self.dataSource={}
    self.dataSource= buildingVoApi:getBuildingsEnableUpgradeForShow(self.selectedFlag)
    local newNum = SizeOfTable(self.dataSource)
    local bRet = newNum == self.cellNum
    self.cellNum = newNum
    return bRet
end

function playerDialogTab3:tick()
    
    if self:refreshDataSource() == false or buildingSlotVoApi:checkNeedRefreshForPlayerDialogTab3() == true then
        buildingSlotVoApi:resetTab3NeedRefresh()
        self.tableCell3={}
        self.tableCellItem3={}
        self.tv:reloadData()
        do return end
    end
    
    for k,v in pairs(self.tableCell3) do
            local cell = self.tableCell3[k]
            if self.dataSource[k].status==2 then
                local progress= tolua.cast(cell:getChildByTag(21),"CCProgressTimer")
                if progress == nil then
                    do return end
                end
                local totalTime=buildingVoApi:getUpgradingTotalUpgradeTime(self.dataSource[k].id)
                if totalTime==nil then
                     break
                end
                local leftTime= buildingVoApi:getUpgradeLeftTime(self.dataSource[k].id)
                progress:setPercentage((1-leftTime/totalTime)*100)
                tolua.cast(progress:getChildByTag(22),"CCLabelTTF"):setString(GetTimeStr(leftTime))

                local isFree=false
                if base.fs==1 then
                    local menu1=tolua.cast(cell:getChildByTag(101),"CCMenu")
                    local menu3=tolua.cast(cell:getChildByTag(103),"CCMenu")
                    if leftTime>self.canSpeedTime then
                        if menu1 then
                            menu1:setVisible(true)
                            menu1:setEnabled(true)
                        end
                        if menu3 then
                            menu3:setVisible(false)
                            menu3:setEnabled(false)
                        end
                    else
                        if menu1 then
                            menu1:setVisible(false)
                            menu1:setEnabled(false)
                        end
                        if menu3 then
                            menu3:setVisible(true)
                            menu3:setEnabled(true)
                            isFree=true
                        end
                    end
                end
               
                if base.allianceHelpSwitch==1 then
                    local menu1=tolua.cast(cell:getChildByTag(101),"CCMenu")
                    local seekHelpBtn=tolua.cast(cell:getChildByTag(104),"CCMenu")
                    if menu1 and seekHelpBtn then
                        local buildingSlotVo=buildingSlotVoApi:getSlotByBid(self.dataSource[k].id)
                        local selfAlliance=allianceVoApi:getSelfAlliance()
                        if selfAlliance and leftTime and leftTime>0 and buildingSlotVo and buildingSlotVo.hid==nil and isFree==false then
                            seekHelpBtn:setVisible(true)
                            seekHelpBtn:setEnabled(true)
                            menu1:setVisible(false)
                            menu1:setEnabled(false)
                        else
                            seekHelpBtn:setVisible(false)
                            seekHelpBtn:setEnabled(false)
                            menu1:setVisible(true)
                            menu1:setEnabled(true)
                        end
                    end
                end

            elseif self.dataSource[k].status==1 or self.dataSource[k].status==0 then
                local progress= tolua.cast(cell:getChildByTag(21),"CCProgressTimer")
                local progressBg= tolua.cast(cell:getChildByTag(23),"CCProgressTimer")
                if progress == nil or progressBg == nil then
                    do return end
                end
                progress:removeFromParentAndCleanup(true)
                progressBg:removeFromParentAndCleanup(true)
                self.tableCell3={}
                self.tableCellItem3={}
                self:refreshDataSource()
                self.tv:reloadData()
                break;

            end

        end

        -- 建筑自动升级功能开启
        if base.autoUpgrade==1 then
            -- 当前为开启状态
            if self.switchMenuToggle and self.switchMenuToggle:getSelectedIndex()==1 then
                -- 判断建筑自动升级是否暂停或者已使用完
                if self.isAutoOpening==false and buildingVoApi:getAutoUpgradeBuilding()==0 or buildingVoApi:getAutoUpgradeExpire()-base.serverTime<=0 then
                    self.switchMenuToggle:setSelectedIndex(0)
                    self:upDateAutoUpgradeIcon(true)
                end
                if self.autoSwitchLabel then
                    local autoExpire = buildingVoApi:getAutoUpgradeExpire()-base.serverTime
                    -- 剩余时间有效
                    if autoExpire>0 then
                        self.autoSwitchLabel:setString(GetTimeStr(autoExpire))
                    else
                        self.autoSwitchLabel:setString(getlocal("building_auto_upgrade_off"))
                    end
                end
            end
            -- 刷新tableview
            if base.refreshupgrade==true then 
                self.tableCell3={}
                self.tableCellItem3={}
                self.tv:reloadData()
                base.refreshupgrade=nil
                -- 判断是否可自动升级建筑
                self:checkItemEnable()
            end 
        end

    if self.speedUpSmallDialog then
        self.speedUpSmallDialog:tick()
    end
end

function playerDialogTab3:refreshNoneLabel()
    if self.dataSource~=nil and SizeOfTable(self.dataSource)<=0 then
        local noneLb = GetTTFLabel(getlocal("all_building_max_level"),G_t5)
        noneLb:setAnchorPoint(ccp(0.5,0.5))
        noneLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2))
        noneLb:setTag(13012)
        self.bgLayer:addChild(noneLb,3)
    else
        local nodeLb = tolua.cast(self.bgLayer:getChildByTag(13012),"CCLabelTTF")
        if nodeLb~=nil then
            nodeLb:removeFromParentAndCleanup(true)
            nodeLb = nil
        end
    end
end

--用户处理特殊需求,没有可以不写此方法
function playerDialogTab3:doUserHandler()

end

function playerDialogTab3:dispose()
    --CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/optimizeImage.plist")
    --CCTextureCache:sharedTextureCache():removeTextureForKey("public/optimizeImage.pvr.ccz")
    G_rp("public/optimizeImage")
    if self.speedUpSmallDialog then
        self.speedUpSmallDialog:close()
        self.speedUpSmallDialog = nil
    end
    if self.dialogListener then
        eventDispatcher:removeEventListener("speedUpProp.useProp",self.dialogListener)
        self.dialogListener = nil
    end
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer=nil
    self.tv=nil
    self.tableCell3={}
    self.tableCell3=nil
    self.tableCellItem3={}
    self.tableCellItem3=nil
    self.layerNum=nil

    self.autoSwitchLabel = nil --自动升级的状态文字label
    self.switchMenuToggle = nil -- 自动升级的状态按钮
    self.autoUpgradeSpBg = nil -- 自动升级icon信息的背景精灵
    self.isAutoOpening=false

    self.selectedFlag = nil
end
