--玩法整合弹板
playIntegrateDialog={}
function playIntegrateDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.dialogLayer = nil--基础层
    self.touchDialogBg = nil--遮罩层
    self.bgLayer = nil--内容层

    self.noticeSp = nil--红点

    self.layerNum = nil
    self.dialogWidth = nil--内容层宽度
    self.dialogHeight = nil--内容层高度
    
    self.raidCfg = nil--扫荡配置
    self.raidNumCfg = nil--扫荡次数配置
    self.lotteryCfg = nil--抽奖配置

    self.allTabs = nil--页签集合
    self.selectedTabIndex = nil--所选页签
    self.typeTabs = nil--显示系统集合
    self.info = nil--模块数据
    self.confirmMenu = nil--抽奖或扫荡按钮
    self.raidMenu = nil
    self.adjustMenu = nil
    self.doFlag = nil--是否正在抽奖或扫荡
    self.raidResult = nil--扫荡结果

    self.adjustFlag = false--是否正在调整模块数据

    self.batchLotteryResult=nil -- 一键抽奖的返回数据
    self.batchRaidResult=nil -- 一键扫荡的返回数据


    G_ap("public/killRace/killRaceImage")
    G_ap("public/allianceDomain/allianceDomainMiniMap")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    G_ap("public/playIntegrateImage", 1)
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    G_ap("public/plane/planeOLImages2")
    G_ap("public/armyUniform/armyUniformImage")

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainActive.plist")
    return nc
end


function playIntegrateDialog:init(layerNum,parentLayer,zOrder)
    self.layerNum = layerNum
    local function touchDialog()
        -- PlayEffect(audioCfg.mouseClick)
        -- self:close()
    end

    self.dialogWidth = 394
    self.dialogHeight = G_VisibleSizeHeight - 100

    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("playIntegrate_panel.png",CCRect(190, 53, 2, 1),touchDialog)
    self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))

    local openPanelX = G_VisibleSizeWidth - self.dialogWidth
    local closePanelX = G_VisibleSizeWidth
    local function closeOrOpenPanel(...)
        if (base.allShowedCommonDialog>0 or SizeOfTable(G_SmallDialogDialogTb)>0) then
            do return end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tmpToPos
        if self.dialogLayer:getPositionX() == openPanelX then
            tmpToPos = ccp(closePanelX,0)
            self.touchDialogBg:setPosition(ccp(0,0))
        else--展开
            if newGuidMgr:isNewGuiding()==true then
                do return end
            end
            tmpToPos = ccp(openPanelX,0)
            self:updataUI()
        end
        local function updateInvaderShow()
            self.dialogLayer:stopAllActions()
            if self.dialogLayer:getPositionX() == openPanelX then 
                self.touchDialogBg:setPosition(ccp(-openPanelX,0))
            end
        end
        local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
        local cceaseOut=CCEaseOut:create(ccmoveTo,3)
        local updateFun = CCCallFuncN:create(updateInvaderShow)
        local acArr=CCArray:create()
        acArr:addObject(cceaseOut)
        acArr:addObject(updateFun)
        local seq=CCSequence:create(acArr)        
        self.dialogLayer:runAction(seq)
    end
    local arrowBtn = LuaCCSprite:createWithSpriteFrameName("playIntegrate_arrowBtn.png",closeOrOpenPanel)
    arrowBtn:setAnchorPoint(ccp(1,0.5))
    arrowBtn:setPosition(2,self.dialogHeight * 0.5)
    arrowBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(arrowBtn)

    self.noticeSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
    self.noticeSp:setAnchorPoint(ccp(1, 1))
    self.noticeSp:setPosition(ccp(arrowBtn:getContentSize().width-10, arrowBtn:getContentSize().height-10))
    arrowBtn:addChild(self.noticeSp)
    self.noticeSp:setVisible(false)

    self.lotteryCfg = {
        hero={title="task_tab3_jlzm_lab1",pic="militaryAcademy.png"},--将领
        se={title="sample_build_name_103",pic="superEquip_build.png"},--超级装备
        armor={title="armorMatrix",pic="armor_Matrix_build.png"},--海兵方阵
        plane={title="plane_sub_title2",pic="play_enterIcon_plane.png"},--海军航空兵（战机技能）
        plane1={title="plane2_sub_title1",pic="play_enterIcon_plane1.png"},--海军航空兵（控制室）
        lottery={title=base.harmonyversion == 1 and "harmony_daily_scene_title" or "daily_scene_title",pic="main_ui_lottery.png"}, --幸运币
        alienArms={title="alienArms_name",pic="alien_tech_building.png"},--异星战略
        
        tactical={title="tactical_title",pic="play_enterIcon_tactical.png"}, -- 战术组件
        adjutant={title="chapterTask_guider",pic="play_enterIcon_adjutant.png"}, -- 副官
        minister={title="heroMiniSter_title",pic="play_enterIcon_minister.png"}, -- 内政官
        armyUniform={title="armyUniform_title",pic="play_enterIcon_armyUniform.png"}, -- 军装
        warDirector={title="warDirect_title",pic="play_enterIcon_warDirector.png"}, -- 战争指挥部
        aiTroops={title="aitroops_title",pic="play_enterIcon_aiTroops.png"}, -- AI部队
        tender={title="tender_name",pic="play_enterIcon_tender.png"}, -- 补给舰
        tacLottery={title="tacLottery_title",pic="play_enterIcon_tacLottery.png"}, -- 刺激探宝
        awTrade={title="task_titleName_4_2",pic="play_enterIcon_awTrade.png"}, -- 贸易护航
        heroAnneal={title="ac_yfqh_3_3",pic="play_enterIcon_heroAnneal.png"}, -- 将领试炼
        boatRace={title="boatSkin_title",pic="play_enterIcon_boatRace.png"}, -- 战舰涂装
        dormitory={title="dormitory_title",pic="play_enterIcon_dormitory.png"}, -- 军营疗养所
        tenderTech={title="tenderTech",pic="play_enterIcon_tenderTech.png"}, -- 补给舰科技

        warTale={title="warTale_title",pic="play_enterIcon_warTale.png"}, -- 战争传记研究
        mechaGame={title="mecha_title",pic="play_enterIcon_mecha.png"}, -- 机甲小游戏
        strategyCenter={title="strategyCenter_text",pic="play_enterIcon_strategyCenter.png"}, -- 战略中心
        dockRefit={title="dockRefit_title",pic="play_enterIcon_dockRefit.png"}, -- 船坞改造厂
        towerDefence={title="td_build_name",pic="play_enterIcon_td.png"}, -- 塔防
        airShip={title="warAirShip_title",pic="play_enterIcon_as.png"}, -- 战争飞艇
    }
    self.raidCfg = {
            arena={title="arena_title",pic="militaryAcademy.png",setting=1,index=1},--军事演习
            expedition={title="expedition",pic="superEquip_build.png",setting=1,index=2},--远征军
            accessory={title="accessory_title_2",pic="armor_Matrix_build.png",setting=2,index=3},--补给线
            challenge={title="RankScene_star",pic="buildPlanePic.png",setting=1,index=4},--普通副本
            elite={title="elite_point_title",pic="buildPlanePic.png",setting=2,index=5},--精英副本
            explore={title="equip_explore_title",pic="main_ui_lottery.png",setting=2,index=6}, --装备探索
            medal={title="medal_fuben1",pic="main_ui_lottery.png",setting=1,index=7}, --徽章副本
            alienTower={title="alienTower_name",pic="alien_tech_building.png",setting=1,index=8}, --异能塔扫荡
            awExplore={title="alienWeapon_explore_title",pic="alien_tech_building.png",setting=1,index=9}, -- 神秘海域探索
            warTale={title="warTale_title",pic="alien_tech_building.png",setting=0,index=10}, -- 战争传记
            alliance={title="alliance_technology",pic="alien_tech_building.png",setting=5,index=11}, -- 军团捐献
        }
    self.raidNumCfg = {5,10,20,0}--0代表扫荡所有体力或次数
    self.typeTabs = {{},{}}
    --抽奖（将领，超级装备，海兵方阵，海军航空兵，幸运币）
    if base.heroSwitch==1 then
        table.insert(self.typeTabs[1],"hero")--将领
    end
    if base.superEquipSwitch==1 then
        table.insert(self.typeTabs[1],"se")--超级装备
    end
    if armorMatrixVoApi:isOpenArmorMatrix() == true then
        table.insert(self.typeTabs[1],"armor")--海兵方阵
    end
    if base.plane==1 then --海军航空兵
        table.insert(self.typeTabs[1],"plane") -- 战机技能
        if base.plane2 == 1 then
            table.insert(self.typeTabs[1],"plane1") -- 控制室
        end
    end
    table.insert(self.typeTabs[1],"lottery")--幸运币
    if base.alienArmsSwitch==1 then
        table.insert(self.typeTabs[1],"alienArms")--异星资源
    end

    if base.tacticalSwitch == 1 then
        table.insert(self.typeTabs[1],"tactical")--战术组件
    end

    if base.adjSwitch == 1 then
        table.insert(self.typeTabs[1],"adjutant")--副官
    end

    if base.armyUniformSwitch == 1 then
        table.insert(self.typeTabs[1],"armyUniform")--军装
    end

    if base.minister == 1 then
        table.insert(self.typeTabs[1],"minister")--内政官
    end

    if base.warDirectorSwitch == 1 then
        table.insert(self.typeTabs[1],"warDirector")--战争指挥部
    end

    if base.AITroopsSwitch == 1 then
        table.insert(self.typeTabs[1],"aiTroops")--AI部队
    end

    if base.tenderSwitch == 1 then
        table.insert(self.typeTabs[1],"tender")--补给舰
    end

    if base.tacticalSwitch == 1 then
        table.insert(self.typeTabs[1],"tacLottery")--刺激探宝
    end

    if base.alienWeaponSwitch == 1 then
        table.insert(self.typeTabs[1],"awTrade")--贸易护航
    end

    if base.heroTrial==1 then
        table.insert(self.typeTabs[1],"heroAnneal")--将领试炼
    end

    if base.boatRaceSwitch==1 then
        table.insert(self.typeTabs[1],"boatRace")--战舰涂装
    end

    if G_checkSwitchOpen("dormitory") == true then
        table.insert(self.typeTabs[1],"dormitory")--军营疗养所
    end

    if G_checkSwitchOpen("tenderTechSwitch") == true then
        table.insert(self.typeTabs[1],"tenderTech")--补给舰科技
    end

    if warTaleVoApi:checkSwitchOpen() == true then
        table.insert(self.typeTabs[1],"warTale")--战争传记
    end

    if mechaGameVoApi:checkSwitchOpen() == true then
        table.insert(self.typeTabs[1],"mechaGame")--机甲小游戏
    end
    
    if strategyCenterVoApi:isCanEnter(false) then
        table.insert(self.typeTabs[1],"strategyCenter")--战略中心
    end

    if dockRefitVoApi:checkOpen() then
        table.insert(self.typeTabs[1],"dockRefit")--船坞改造厂
    end

    if TDSelectChapterVoApi:isOpen() then
        table.insert(self.typeTabs[1],"towerDefence")--塔防
    end

    if warAirShipVoApi:checkSysOpen(false) then
        table.insert(self.typeTabs[1],"airShip")--飞艇
    end
    
    --扫荡(军事演习＞远征军＞补给线＞普通副本＞精英副本＞装备探索)
    local dataKey="playraid@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local keyValue=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if keyValue and keyValue~="" then
        self.typeTabs[2] = Split(keyValue,",")
    end

    local function insertToTab(typeName)
        for k,v in pairs(self.typeTabs[2]) do
            if v == typeName then
                do return end
            end
        end
        table.insert(self.typeTabs[2],typeName)
    end

    local function removeFromTab(typeName)
        for k,v in pairs(self.typeTabs[2]) do
            if v == typeName then
                table.insert(self.typeTabs[2],k)
            end
        end
    end
    
    if base.ifMilitaryOpen == 1 then--军事演习
        insertToTab("arena")
    else
        removeFromTab("arena")
    end
    if base.heroSwitch==1 and base.expeditionSwitch==1 and base.ea==1 then--远征军
        insertToTab("expedition")
    else
        removeFromTab("expedition")
    end
    if base.ifAccessoryOpen == 1 then--补给线
        insertToTab("accessory")
    else
        removeFromTab("accessory")
    end
    insertToTab("challenge")--普通副本
    if elitePointVoApi:getElitePointSwitch()==true and base.elitePointRaid==1 then--精英副本
        insertToTab("elite")
    else
        removeFromTab("elite")
    end
    if base.he==1 then--装备探索
        insertToTab("explore")
    else
        removeFromTab("explore")
    end
    if base.medalSwitch==1 then--徽章副本
        insertToTab("medal")
    else
        removeFromTab("medal")
    end
    if base.alienTowerSwitch==1 then--异能塔扫荡
        insertToTab("alienTower")
    else
        removeFromTab("alienTower")
    end
    if base.alienWeaponSwitch==1 then--神秘海域探索扫荡
        insertToTab("awExplore")
    else
        removeFromTab("awExplore")
    end

    if warTaleVoApi:checkSwitchOpen() then--战争传记
        insertToTab("warTale")
    else
        removeFromTab("warTale")
    end

    if playerVoApi:getPlayerAid()==0 then       
        removeFromTab("alliance")--军团捐献
    else
        insertToTab("alliance")--军团捐献
    end

    local function listener(event,data)
        self:resetNewIcon()
    end
    self.resetListener = listener
    eventDispatcher:addEventListener("playIntegrate.resetIcon",self.resetListener)
    -- eventDispatcher:dispatchEvent("playIntegrate.resetIcon")
    
    self:initBtn()

    self.dialogLayer=CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
    self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setContentSize(G_VisibleSize)
    self.dialogLayer:setAnchorPoint(ccp(0,0))
    self.dialogLayer:setPosition(ccp(closePanelX,0))
    parentLayer:addChild(self.dialogLayer,zOrder)

    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),closeOrOpenPanel)
    self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.touchDialogBg:setContentSize(G_VisibleSize)
    self.touchDialogBg:setOpacity(180)
    self.touchDialogBg:setAnchorPoint(ccp(0,0))
    self.touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(self.touchDialogBg,1)

    self.bgLayer:setAnchorPoint(ccp(0,0)) 
    self.bgLayer:setPosition(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.dialogLayer:addChild(self.bgLayer,2)
end

function playIntegrateDialog:initBtn()
    local bgSp = CCSprite:createWithSpriteFrameName("playIntegrate_bg1.jpg")
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(ccp(self.dialogWidth*0.5,self.bgLayer:getContentSize().height - 24))
    self.bgLayer:addChild(bgSp)


    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("play_info_1"),getlocal("play_info_2"),getlocal("play_info_3"),}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setScale(0.8)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(self.dialogWidth-40,self.bgLayer:getContentSize().height - 50)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoMenu)

    self.allTabs = {}
    self.selectedTabIndex = 1
    local tabTb = {getlocal("play_lottery"),getlocal("elite_challenge_raid_btn")}
    local tabBtn=CCMenu:create()
    local tabIndex=1
    local tabBtnItem
    for k,v in pairs(tabTb) do
        local picName,picNameDown = "playIntegrate_btn.png","playIntegrate_btnDown.png"
        tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        local function tabClick(idx)
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("playIntegrate_bg"..idx..".jpg")
            if frame then
                bgSp:setDisplayFrame(frame)
            end
            return self:tabClickColor(idx)
        end
        tabBtnItem:registerScriptTapHandler(tabClick)

        local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        tabBtnItem:addChild(lb,1)
        lb:setTag(31)
        if k~=1 then
          lb:setColor(G_tabTitleColorUnselected)
        else
          lb:setColor(G_tabTitleColorSelected)
        end

        local numHeight=25
        local iconWidth=36
        local iconHeight=36
        local newsNumLabel = GetTTFLabel("0",G_t5)
        newsNumLabel:setPosition(ccp(newsNumLabel:getContentSize().width/2+5,iconHeight/2))
        newsNumLabel:setTag(1)
        local function touchClick()
        end
        local newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),touchClick)
        if newsNumLabel:getContentSize().width+10>iconWidth then
            iconWidth=newsNumLabel:getContentSize().width+10
        end
        newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
        newsIcon:setAnchorPoint(CCPointMake(1,0.5))
        newsIcon:setPosition(ccp(tabBtnItem:getContentSize().width,tabBtnItem:getContentSize().height-15))
        newsIcon:addChild(newsNumLabel,1)
        newsIcon:setTag(10)
        newsIcon:setVisible(false)
        tabBtnItem:addChild(newsIcon)

        self.allTabs[k]=tabBtnItem
        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(tabIndex)
        tabBtnItem:setAnchorPoint(ccp(0.5,0.5))
        if tabIndex==1 then
            tabBtnItem:setPosition(self.dialogWidth/2-tabBtnItem:getContentSize().width/2-15,tabBtnItem:getContentSize().height/2)
        elseif tabIndex==2 then
            tabBtnItem:setPosition(self.dialogWidth/2+tabBtnItem:getContentSize().width/2+15,tabBtnItem:getContentSize().height/2)
        end

        if tabIndex==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        tabIndex=tabIndex+1
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    tabBtn:setPosition(0,bgSp:getPositionY() - bgSp:getContentSize().height - tabBtnItem:getContentSize().height - 10)
    self.bgLayer:addChild(tabBtn)

    local function showResult(resultData)
        if resultData and SizeOfTable(resultData) > 0 then
            require "luascript/script/game/scene/gamedialog/playIntegrate/playResultDialog"
            local td = playResultDialog:new(self.selectedTabIndex,resultData)
            local params = {layerNum = self.layerNum+1, titleStr = getlocal("play_result"..self.selectedTabIndex), width = 540, height = 700, dataTb={}}
            td:init(params)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("task_tab3_jsyx_lab1"),30)
        end
    end
    
    -- 一键抽奖
    local function lotteryCallBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.adjustFlag == true then
            do return end
        end
        if self.doFlag == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("play_doing"..self.selectedTabIndex),30)
            do return end
        end
        if self.selectedTabIndex == 1 then
            self.batchLotteryResult = nil
            self.ai_makeExp=aiTroopsVoApi:getMakeExp()
            self:gotoLottery(showResult)
        end
    end
    local confirmItem=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",lotteryCallBack,101,getlocal("play_oneKey1"),25,102)
    confirmItem:setAnchorPoint(ccp(0.5,0.5))
    self.confirmMenu=CCMenu:createWithItem(confirmItem)
    self.confirmMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.confirmMenu:setPosition(self.dialogWidth/2,50)
    self.bgLayer:addChild(self.confirmMenu)
    -- confirmItem:setEnabled(false)
    -- self.confirmMenu:setVisible(false)


    local function raidCallBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.adjustFlag == true then
            do return end
        end
        if self.doFlag == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("play_doing"..self.selectedTabIndex),30)
            do return end
        end
        if self.selectedTabIndex == 2 then
            self.batchRaidResult = nil
            self:gotoRaid(showResult)
        end
    end
    local raidItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",raidCallBack,101,getlocal("play_oneKey2"),25,102)
    raidItem:setAnchorPoint(ccp(0.5,0.5))
    raidItem:setScale(0.8)
    self.raidMenu=CCMenu:createWithItem(raidItem)
    self.raidMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.raidMenu:setPosition(self.dialogWidth - 100,50)
    self.bgLayer:addChild(self.raidMenu)
    raidItem:setEnabled(false)
    self.raidMenu:setVisible(false)

    --调整顺序
    local adjustStr = getlocal("play_adjustOrder")
    local function adjustCallBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.selectedTabIndex == 1 then
            do return end
        end
        if self.doFlag == true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("play_doing"..self.selectedTabIndex),30)
            do return end
        end

        if self.adjustFlag == true then
            --todo 保存顺序
            local dataKey="playraid@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            local keyValue = ""
            if self.typeTabs[2] then
                for i=1,SizeOfTable(self.typeTabs[2]) do
                    if keyValue ~= "" then
                        keyValue = keyValue .. ","
                    end
                    keyValue = keyValue .. self.typeTabs[2][i]
                end
            end
            CCUserDefault:sharedUserDefault():setStringForKey(dataKey,keyValue)
            CCUserDefault:sharedUserDefault():flush()

            self.adjustFlag = false
            adjustStr = getlocal("play_adjustOrder")
        else
            self.adjustFlag = true
            adjustStr = getlocal("play_saveOrder")
        end
        self:refresh()
        if self.adjustMenu then
            local adjustItem = tolua.cast(self.adjustMenu:getChildByTag(101),"CCMenuItemSprite")
            if adjustItem then
                local adjustLb = tolua.cast(adjustItem:getChildByTag(102),"CCLabelTTF")
                if adjustLb then
                    adjustLb:setString(adjustStr)
                end
            end
        end
    end
    local adjustItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",adjustCallBack,101,adjustStr,25,102)
    adjustItem:setAnchorPoint(ccp(0.5,0.5))
    adjustItem:setScale(0.8)
    self.adjustMenu=CCMenu:createWithItem(adjustItem)
    self.adjustMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.adjustMenu:setPosition(100,50)
    self.bgLayer:addChild(self.adjustMenu)
    adjustItem:setEnabled(false)
    self.adjustMenu:setVisible(false)

    local descStr = getlocal("play_draw_desc")
    if self.selectedTabIndex == 2 then
        descStr = getlocal("play_raid_desc")
    end
    self.descLb = GetTTFLabelWrap(descStr,G_t15,CCSizeMake(self.dialogWidth-8,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    self.descLb:setAnchorPoint(ccp(0.5,0))
    self.descLb:setPosition(ccp(self.dialogWidth*0.5,90))
    self.bgLayer:addChild(self.descLb)

    -- 防止点穿
    self.touchBlock = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth*0.5, self.descLb:getPositionY() + G_getH(self.descLb)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, callFun=function()end, touchNum=5, opacity=0} )

end

function playIntegrateDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_tabTitleColorSelected)
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_tabTitleColorUnselected)
         end
    end
    if self.info then
        self:refresh(true)
    end
end

function playIntegrateDialog:initTableView()
    local tvY = self.descLb:getPositionY() + self.descLb:getContentSize().height + 10
    local tvH = self.dialogHeight-210-tvY
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            if self.selectedTabIndex == 1 then
                return math.ceil(SizeOfTable(self.typeTabs[1])/2)
            else
                return SizeOfTable(self.typeTabs[self.selectedTabIndex])
            end
        elseif fn=="tableCellSizeForIndex" then
            if self.selectedTabIndex == 1 then
                return CCSizeMake(self.dialogWidth,200)
            else
                return CCSizeMake(self.dialogWidth,105)
            end
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local len = SizeOfTable(self.typeTabs[self.selectedTabIndex])
            local cellH
            local showIndex
            if self.selectedTabIndex == 1 then
                cellH = 200
                -- 界面跳转
                local function goFunc(object,fn,tag)
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end

                    if self.tv and self.tv:getIsScrolled()==true then
                        do
                            return
                        end
                    end


                    PlayEffect(audioCfg.mouseClick)
                    local systemType = self.typeTabs[self.selectedTabIndex][tag]

                    -- 等级限制
                    local limitLv
                    
                    if systemType=="tactical" then
                        limitLv = tacticalVoApi:getPermitLevel()
                    elseif systemType=="adjutant" then
                        limitLv = heroAdjutantVoApi:getOpenLv()
                    elseif systemType=="minister" then
                        limitLv = ministerCfg.openLv
                    elseif systemType=="armyUniform" then
                        limitLv = armyUniformVoApi:getConfig()["openLv"]
                    elseif systemType == "warTale" then
                        limitLv = warTaleVoApi:getCfg("lv")
                    elseif systemType == "mechaGame" then
                        limitLv = mechaGameVoApi:getConfig("levelLimit")
                    elseif systemType == "strategyCenter" then
                        limitLv = strategyCenterVoApi:getOpenLv()
                    elseif systemType == "dockRefit" then
                        limitLv = dockRefitVoApi:getOpenLv()
                    elseif systemType == "airShip" then
                        limitLv = warAirShipVoApi:getSysOpenLv()
                    end

                    if limitLv and playerVoApi:getPlayerLevel() < limitLv then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("exchangeGrade", {limitLv}), 28)
                        do return end
                    end

                    if systemType=="armor" then--海兵方阵
                        G_goToDialog("fz",self.layerNum + 1,true)
                    elseif systemType=="se" then--超级装备
                        -- G_goToDialog("cc",self.layerNum + 1,false)
                        superEquipVoApi:showGetEquipDialog(self.layerNum + 1,nil,0)
                    elseif systemType=="hero" then--将领招募
                        G_goToDialog("jz",self.layerNum + 1,true)
                    elseif systemType=="plane" then--海军航空兵（战机技能）
                        planeVoApi:showAttack2PlaneDialog(self.layerNum + 1,0)
                    elseif systemType=="plane1" then--海军航空兵（控制室）
                        planeOverLoadVoApi:showControlDialog(self.layerNum+1)
                    elseif systemType=="lottery" then--幸运抽奖
                        G_goToDialog("xy",self.layerNum + 1,true)
                    elseif systemType=="alienArms" then--异星资源
                        alienArmsVoApi:showEnterDialog(self.layerNum + 1)
                    elseif systemType=="tactical" then -- 战术组件
                        tacticalVoApi:showMainDialog(self.layerNum+1)                        
                    elseif systemType=="adjutant" then -- 副官
                        local heroList = heroVoApi:getHeroList()
                        local heroCount = SizeOfTable(heroList)
                        if heroCount <= 0 then
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("heroAdjutant_notHeroTips"), 30)
                            do return end
                        end
                        G_goToDialog("fg",self.layerNum + 1,true)
                    elseif systemType=="minister" then -- 内政官
                        G_goToDialog("ms_minister",self.layerNum + 1,true)
                    elseif systemType=="armyUniform" then -- 军装
                        playerVoApi:showPlayerDialog(4,self.layerNum + 1)
                    elseif systemType=="warDirector" then
                        warDirectorVoApi:showMainDialog(self.layerNum + 1)
                    elseif systemType=="aiTroops" then
                        AITroopsFleetVoApi:showDialog(self.layerNum + 1)
                    elseif systemType=="tender" then
                        tenderVoApi:showEnterDialog(self.layerNum + 1)
                    elseif systemType=="tacLottery" then
                        tacticalVoApi:showLotteryDialog(self.layerNum + 1)
                    elseif systemType=="awTrade" then
                        alienWeaponTradeVoApi:showAlienWeaponTradeDialog(sceneGame,self.layerNum + 1)
                    elseif systemType=="heroAnneal" then
                        G_goToDialog("heroTrial",self.layerNum + 1)
                    elseif systemType=="boatRace" then
                        boatRaceVoApi:showMainDialog(self.layerNum + 1)
                    elseif systemType=="dormitory" then
                        G_goToDialog("jl",3,true)
                    elseif systemType=="tenderTech" then
                        tenderVoApi:showTechDialog(self.layerNum + 1, 1)
                    elseif systemType == "warTale" then
                        warTaleVoApi:showStuDialog(self.layerNum + 1)
                    elseif systemType == "mechaGame" then
                        mechaGameVoApi:showMainDialog(self.layerNum+1)
                    elseif systemType == "strategyCenter" then
                        strategyCenterVoApi:showStrategyCenterDialog(self.layerNum+1)
                    elseif systemType == "dockRefit" then
                        dockRefitVoApi:showShopDialog(self.layerNum+1, 1)
                    elseif systemType == "towerDefence" then
                        TDSelectChapterVoApi:showDialog()
                    elseif systemType == "airShip" then
                        warAirShipVoApi:showGetDialog(self.layerNum+1)
                    end
                    self:closePanel()
                end

                for i=1,2 do
                    showIndex = idx * 2 + i
                    if showIndex <= len then
                        -- local bgSp = LuaCCSprite:createWithSpriteFrameName("playIntegrate_box.png",testLottery)
                        local bgSp = LuaCCSprite:createWithSpriteFrameName("playIntegrate_box.png",goFunc)
                        bgSp:setTouchPriority(-(self.layerNum-1)*20-4)
                        bgSp:setAnchorPoint(ccp(0.5,1))
                        bgSp:setTag(showIndex)
                        if i == 1 then
                            bgSp:setPosition(ccp(self.dialogWidth * 0.5 - 2 - bgSp:getContentSize().width * 0.5, cellH))
                        elseif i == 2 then
                            bgSp:setPosition(ccp(self.dialogWidth * 0.5 + 2 + bgSp:getContentSize().width * 0.5, cellH))
                        end
                        cell:addChild(bgSp, 1)
                        bgSp:setTag(showIndex)
                        local systemType = self.typeTabs[self.selectedTabIndex][showIndex]
                        local typeCfg = self.lotteryCfg[systemType]
                        if typeCfg then
                            local typeSp = CCSprite:createWithSpriteFrameName(typeCfg.pic)
                            typeSp:setAnchorPoint(ccp(0.5,0.5))
                            bgSp:addChild(typeSp)
                            local spx,spy,spscale=bgSp:getContentSize().width * 0.5,bgSp:getContentSize().height * 0.5,1
                            if systemType=="armor" then--海兵方阵
                                spscale=0.6
                                spx = spx + 10
                            elseif systemType=="se" then--超级装备
                                spscale=0.6
                            elseif systemType=="hero" then--将领招募
                                spscale=0.6
                                spx = spx + 10
                            elseif systemType=="plane" or systemType=="plane1" then--海军航空兵
                                spy = spy + 8
                            elseif systemType=="lottery" then--幸运抽奖
                                spy = spy + 20
                            elseif systemType=="alienArms" then--异星资源
                                spscale=0.5
                                spx = spx + 10
                                spy = spy+8
                            elseif systemType=="tactical" then -- 战术组件
                                -- spx = spx + 10
                            elseif systemType=="adjutant" then -- 副官
                                -- spx = spx + 10
                            elseif systemType=="minister" then -- 内政官
                                -- spx = spx + 10
                            elseif systemType=="armyUniform" then -- 军装
                                -- spx = spx + 10
                            end
                            typeSp:setPosition(ccp(spx,spy))
                            typeSp:setScale(spscale)

                            -- 显示名字
                            local nameLb = GetTTFLabelWrap(getlocal(typeCfg.title),G_getLS(20,16),CCSizeMake(bgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            nameLb:setAnchorPoint(ccp(0.5,0.5))
                            nameLb:setPosition(ccp(bgSp:getContentSize().width * 0.5,bgSp:getContentSize().height - 16))
                            bgSp:addChild(nameLb)

                            local bgH = G_getLS(70,100)
                            if systemType=="mechaGame" then
                                bgH = 120
                            end

                            local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
                            contentBg:setAnchorPoint(ccp(0.5,0))
                            contentBg:setContentSize(CCSize(bgSp:getContentSize().width-10,bgH))
                            contentBg:setPosition(ccp(bgSp:getContentSize().width * 0.5, 5))
                            bgSp:addChild(contentBg) 

                            if systemType=="armor" then--海兵方阵
                                self:add_hbfz(contentBg)
                            elseif systemType=="se" then--超级装备
                                self:add_cjwq(contentBg)
                            elseif systemType=="hero" then--将领招募
                                self:add_jlzm(contentBg)
                            elseif systemType=="plane" then--海军航空兵（战机技能）
                                self:add_hkjd(contentBg)
                            elseif systemType=="plane1" then--海军航空兵（控制室）
                                self:add_hkjd1(contentBg)
                            elseif systemType=="lottery" then--幸运抽奖
                                self:add_xycj(contentBg)
                            elseif systemType=="alienArms" then--异星资源
                                self:add_yxzy(contentBg)
                            elseif systemType=="tactical" then -- 战术组件
                                self:add_tactical(contentBg)
                            elseif systemType=="adjutant" then -- 副官
                                self:add_adjutant(contentBg)
                            elseif systemType=="minister" then -- 内政官
                                self:add_minister(contentBg)
                            elseif systemType=="armyUniform" then -- 军装
                                self:add_armyUniform(contentBg)
                            elseif systemType=="warDirector" then -- 战争指挥部
                                -- 每周一星
                                local hasRewardTimes = warDirectorVoApi:getWeekRewardTimes()
                                local limit = warDirectorCfg.main.buyLimit
                                local rTime = limit-hasRewardTimes
                                local str2 = getlocal("playIntegrate_warDir1", {rTime, limit})
                                local color2 = rTime > 0 and G_ColorEquipGreen or nil

                                local canRewardTime = math.floor(warDirectorVoApi:getWeekRecharge()/warDirectorCfg.main.rechargeNum)
                                if canRewardTime<=hasRewardTimes then
                                    color2 = G_ColorWhite
                                end
                                self:add_common(contentBg,warDirectorVoApi:getOpenLevel(),getlocal("ac_jzzz_lb2"), nil, str2, color2)
                            elseif systemType=="aiTroops" then -- AI部队
                                local num1, num2 = aiTroopsVoApi:getProduceLeftNum()
                                local str = getlocal("aiTroops_produceLeftNum",{num1,num2})

                                -- 挂机经验
                                local makeExp = aiTroopsVoApi:getMakeExp()
                                local maxExp = aiTroopsCfg.expStore

                                local per = tonumber(string.format("%.2f", makeExp/maxExp))
                                local str2 = getlocal("aiTroops_expPer", {per*100})
                                local color2 = makeExp > 0 and G_ColorEquipGreen or nil

                                self:add_common(contentBg,AITroopsFleetVoApi:getOpenLevel(),str,num1 > 0 and G_ColorEquipGreen or nil, str2, color2)
                            elseif systemType=="tender" then -- 补给舰
                                local str = getlocal("tender_taskLeftNum",{SizeOfTable(tenderVoApi:getTaskList() or {})})
                                self:add_common(contentBg,tenderVoApi:getPermitLevel(),str)
                            elseif systemType=="tacLottery" then -- 刺激探宝
                                local cur1 = tacticalVoApi:getCanLotteryTimesToday()
                                local max1 = tacticalVoApi:getLotteryTimesEveryDay()
                                local str1 = getlocal("playIntegrate_tacLottery1",{cur1,max1})
                                local color1 = cur1 > 0 and G_ColorEquipGreen or nil
                                local cur2 = tacticalVoApi:getCanHelpTimesToday()
                                local max2 = tacticalVoApi:getHelpTimesEveryDay()
                                local str2 = getlocal("playIntegrate_tacLottery2",{cur2,max2})
                                local color2 = cur2 > 0 and G_ColorEquipGreen or nil
                                self:add_common(contentBg,tacticalVoApi:getPermitLevel(),str1,color1,str2,color2)
                            elseif systemType=="awTrade" then -- 贸易护航
                                local tradeMaxNum = alienWeaponTradingCfg.taskNum
                                local tradeLeftNum = tradeMaxNum - alienWeaponTradeVoApi:getCompleteTaskNum()
                                local robLeftNum = alienWeaponTradeVoApi:getLeftRobNum()
                                local robMaxNum = alienWeaponTradingCfg.freeNum
                                local str1 = getlocal("alienWeapon_trade_fleet_num",{tradeLeftNum,tradeMaxNum})
                                local color1 = tradeLeftNum > 0 and G_ColorEquipGreen or nil
                                local str2 = getlocal("alienWeapon_rob_left_num",{getlocal("ac_redbagback_lb3",{robLeftNum,robMaxNum})})
                                local color2 = tradeLeftNum > 0 and G_ColorEquipGreen or nil
                                self:add_common(contentBg,alienWeaponCfg.funcOpenLv,str1,color1,str2,color2)
                            elseif systemType=="heroAnneal" then -- 将领试炼
                                local cur,max = heroTrialVoApi:getLeftNum()
                                local str = getlocal("playIntegrate_heroAnnealNum",{cur,max})
                                self:add_common(contentBg,heroAnneal.heroAnnealLeve,str,cur > 0 and G_ColorEquipGreen or nil)
                            elseif systemType=="boatRace" then -- 战舰涂装
                                local cur,max = boatRaceVoApi:getTaskLeftRewardNum()
                                local str = getlocal("playIntegrate_boatRaceTaskNum",{cur,max})
                                self:add_common(contentBg,boatRaceCfg.main.level,str,cur > 0 and G_ColorEquipGreen or nil)
                            elseif systemType=="dormitory" then -- 军营疗养所
                                self:add_common(contentBg,dormitoryVoApi:getOpenLv(),getlocal("dormitory_dispatch_title"))
                            elseif systemType=="tenderTech" then -- 补给舰科技
                                local cur,max = tenderTechVoApi:getQueueLeftNum()
                                self:add_common(contentBg,tenderTechCfg.levelLimit,getlocal("playIntegrate_tenderTechNum",{cur,max}),cur > 0 and G_ColorEquipGreen or nil)
                            elseif systemType=="warTale" then -- 战争传记研究
                                local vo = warTaleVoApi:getVo()
                                local cur = vo.stuTimes
                                self:add_common(contentBg,warTaleVoApi:getCfg("lv"),getlocal("playIntegrate_warTale1",{cur}),cur > 0 and G_ColorEquipGreen or nil)
                            elseif systemType=="mechaGame" then -- 机甲小游戏
                                -- 剩余物资
                                local curDomainInfo = mechaGameVoApi:getDomainData(true)
                                local boxList = curDomainInfo.boxList or {}
                                local bNum, maxBNum = 0, mechaGameVoApi:getConfig("boxNum")
                                for i = 1, #boxList, 1 do
                                    local bInfo = boxList[i]
                                    if bInfo and next(bInfo) ~= nil then
                                        bNum = bNum + 1
                                    end
                                end
                                local str1 = getlocal("playIntegrate_mechaGame1", {bNum, maxBNum})
                                local c1 = bNum > 0 and G_ColorEquipGreen or nil
                                -- 抢夺次数
                                local leftRobTime, maxRobNum = mechaGameVoApi:getLeftRobTime()
                                local str2 = getlocal("playIntegrate_mechaGame2", {leftRobTime, maxRobNum})
                                local c2 = leftRobTime > 0 and G_ColorEquipGreen or nil
                                -- 刷新次数
                                local freeTime = mechaGameVoApi:getNextRefreshLeftTime()
                                local maxFreeTime = mechaGameVoApi:getMaxFreeRefreshTime()
                                local str3 = getlocal("playIntegrate_mechaGame3", {freeTime, maxFreeTime})
                                local c3 = freeTime > 0 and G_ColorEquipGreen or nil

                                self:add_common(contentBg,mechaGameVoApi:getConfig("levelLimit"),str1, c1, str2, c2, str3, c3)
                            elseif systemType=="strategyCenter" then -- 战略中心将领派遣
                                local dispatchState = strategyCenterVoApi:getHeroDispatchState()
                                local str1= getlocal("playIntegrate_strategy"..dispatchState)
                                local c1
                                if dispatchState == 0 or dispatchState == 2 then
                                    c1 = G_ColorEquipGreen
                                end
                                self:add_common(contentBg,strategyCenterVoApi:getOpenLv(),str1,c1)
                            elseif systemType=="dockRefit" then -- 船坞改造厂
                                if G_isToday(dockRefitVoApi:getLotteryLastTime()) == false then
                                    dockRefitVoApi:resetLotteryData()
                                end
                                local cur = dockRefitVoApi:getLotteryFreeLeftNum()
                                local max = dockRefitVoApi:getCfg("freeDraw")
                                self:add_common(contentBg,dockRefitVoApi:getOpenLv(),getlocal("playIntegrate_dockRefit1",{cur,max}),cur > 0 and G_ColorEquipGreen or nil)
                            elseif systemType=="towerDefence" then -- 塔防
                                local needLv = TDSelectChapterVoApi:getHookNeedMinLv()
                                -- 当前通关数量
                                local curLv = TDSelectChapterVoApi:getTotalPassLevel()
                                local c1
                                if curLv < needLv then
                                    str1 = getlocal("playIntegrate_td0")
                                else
                                    str1 = getlocal("playIntegrate_td2")
                                    local totalCollectTime = TDSelectChapterVoApi:getTotalCollectTime() -- 当前总收集时间
                                    local hookWaitTime = TDSelectChapterVoApi:getConfig("hookWaitTime") -- 单次收集等待时间
                                    if totalCollectTime >= hookWaitTime then
                                        str1 = getlocal("playIntegrate_td1")
                                        c1 = G_ColorEquipGreen
                                    end
                                end
                                self:add_common(contentBg,1,str1,c1)
                            elseif systemType=="airShip" then -- 战争飞艇
                                local hasFree = warAirShipVoApi:checkHasFreeGemLottory()
                                local cur = hasFree == true and 1 or 0
                                local max = 1
                                self:add_common(contentBg,warAirShipVoApi:getSysOpenLv(),getlocal("playIntegrate_as1",{cur,max}),cur > 0 and G_ColorEquipGreen or nil)
                            end
                        end
                    end
                end
            else
                cellH = 105
                showIndex = idx + 1
                if showIndex <= len then
                    local systemType = self.typeTabs[self.selectedTabIndex][showIndex]
                    local typeCfg = self.raidCfg[systemType]
                    if typeCfg then  
                        local bgPic = "playIntegrate_raidBg"..typeCfg.index..".jpg"
                        local bgSp = CCSprite:createWithSpriteFrameName(bgPic)
                        bgSp:setAnchorPoint(ccp(0.5,1))
                        bgSp:setPosition(ccp(self.dialogWidth*0.5,cellH))
                        cell:addChild(bgSp)

                        -- 显示名字
                        local nameLb = GetTTFLabelWrap(getlocal(typeCfg.title),G_t5,CCSizeMake(bgSp:getContentSize().width-12,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        nameLb:setAnchorPoint(ccp(0,0.5))
                        nameLb:setPosition(ccp(6,bgSp:getContentSize().height - 14))
                        bgSp:addChild(nameLb)

                        local btnX,btnY = bgSp:getContentSize().width - 25,25

                        if typeCfg.setting and typeCfg.setting > 0 then
                            local settingSp
                            local function gotoSet(...)
                                if G_checkClickEnable()==false then
                                    do
                                        return
                                    end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)
                                if self.adjustFlag == true then
                                    do return end
                                end
                                if self.doFlag == true then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("play_doing"..self.selectedTabIndex),30)
                                    do return end
                                end
                                local function showSetting()
                                    local panelH = 400
                                    if systemType=="accessory" then--补给线
                                        panelH = 500
                                    elseif systemType=="challenge" or systemType=="elite" or systemType=="explore" or systemType=="medal" then--关卡/剧情战役/装备探索
                                        panelH = 500
                                    elseif systemType=="alienTower" then--异能塔扫荡
                                        panelH = 500
                                    elseif systemType=="alliance" then--异能塔扫荡
                                        panelH = 700
                                    end
                                    if systemType == "expedition" then
                                        G_cache_setInt("play_set"..systemType,1)
                                    end
                                    require "luascript/script/game/scene/gamedialog/playIntegrate/playSettingDialog"
                                    local td = playSettingDialog:new(systemType,typeCfg,self.info)
                                    local params = {layerNum = self.layerNum+1, titleStr = getlocal("play_setting"), width = 540, height = panelH, dataTb={}}
                                    td:init(params)
                                end
                                if systemType=="arena" then--军事演习
                                    if base.ifMilitaryOpen==0 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_noOpen"),30)
                                        do return end
                                    end
                                    local limitLv=10
                                    if playerVoApi:getPlayerLevel()<limitLv then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("arena_limit",{limitLv}),30)
                                        do return end
                                    end
                                    showSetting()
                                elseif systemType=="expedition" then--远征军
                                    if base.heroSwitch==0 or base.expeditionSwitch==0 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage13000"),30)
                                        do return end
                                    end

                                    local expeditionOpenLv=base.expeditionOpenLv or 25
                                    if playerVoApi:getPlayerLevel()<expeditionOpenLv then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("expeditionNotEnough",{expeditionOpenLv}),30)
                                        do return end
                                    end
                                    showSetting()
                                elseif systemType=="accessory" then--补给线
                                    if base.ifAccessoryOpen==0 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage6004"),30)
                                        do return end
                                    end
                                    if (playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv) then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{accessoryCfg.accessoryUnlockLv}),30)
                                        do return end
                                    end
                                    showSetting()
                                elseif systemType=="challenge" then--关卡
                                    showSetting()
                                elseif systemType=="elite" then--剧情战役
                                    showSetting()
                                elseif systemType=="explore" then--装备探索
                                    if base.heroSwitch==0 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroSwitch_false"),30)
                                        do return end
                                    end

                                    if base.he==0 then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("he_false"),30)
                                        do return end
                                    end
                                    local equipOpenLv=base.heroEquipOpenLv or 30
                                    if (playerVoApi:getPlayerLevel()<equipOpenLv) then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{equipOpenLv}),30)
                                        do return end
                                    end
                                    showSetting()
                                elseif systemType=="medal" then--徽章副本
                                    local openFlag,openLv = medalVoApi:isOpenMedal()
                                    if openFlag == 1 then
                                        showSetting()
                                    elseif openFlag == 2 then--等级不足
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("elite_challenge_unlock_level",{openLv}),30)
                                    else--功能尚未开启
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("funcWillOpen"),30)
                                    end
                                elseif systemType=="alienTower" then--一异能塔扫荡
                                    if base.alienTowerSwitch~=1 then --开关没开
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),30)
                                        do return end
                                    end
                                    local permitLevel = alienArmsVoApi:getPermitLevel()
                                    if playerVoApi:getPlayerLevel() < permitLevel then --等级不足
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{permitLevel}),30)
                                        do return end
                                    end
                                    showSetting()
                                elseif systemType=="awExplore" then--一神秘海域探索扫荡
                                    if base.alienWeaponSwitch~=1 then --开关没开
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage17000"),30)
                                        do return end
                                    end
                                    local permitLevel = alienWeaponSecretSeaCfg.unlockLevel[1]
                                    if playerVoApi:getPlayerLevel() < permitLevel then --等级不足
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{permitLevel}),30)
                                        do return end
                                    end
                                    showSetting()
                                elseif systemType=="alliance" then--军团科技
                                    local myAlliance = allianceVoApi:getSelfAlliance()
                                    if myAlliance == nil then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8012"),30)
                                        do return end
                                    end
                                    showSetting()
                                end

                                local noticeSp = tolua.cast(settingSp:getChildByTag(10),"CCSprite")
                                if noticeSp then
                                    noticeSp:removeFromParentAndCleanup(true)
                                    noticeSp = nil
                                end
                            end
                            settingSp = LuaCCSprite:createWithSpriteFrameName("playIntegrate_settingBtn.png",gotoSet)
                            settingSp:setPosition(ccp(btnX,btnY))
                            settingSp:setTouchPriority(-(self.layerNum-1)*20-4)
                            bgSp:addChild(settingSp)
                            btnX = btnX - 60
                            
                            if systemType=="expedition" and G_cache_getInt("play_set"..systemType) ~= 1 then--远征军
                                local dataKey="play"..systemType.."@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                                local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
                                -- print("~~~~~~~~~~dataValue: ", dataValue, dataKey)
                                if dataValue ~= "" then
                                    local dataArr = Split(dataValue,"_")
                                    if dataArr[1] ~= "" then
                                        local valueArr = Split(dataArr[1],",")
                                        if tonumber(valueArr[1]) == 1 then--只有之前设置过的需要提醒一下
                                            local noticeSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
                                            noticeSp:setAnchorPoint(ccp(1, 1))
                                            noticeSp:setPosition(ccp(settingSp:getContentSize().width, settingSp:getContentSize().height))
                                            settingSp:addChild(noticeSp)
                                            noticeSp:setTag(10)
                                        end
                                    end
                                end
                            end
                        end

                        local function enterCallBack(...)
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            if self.adjustFlag == true then
                                do return end
                            end
                            if self.doFlag == true then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("play_doing"..self.selectedTabIndex),30)
                                do return end
                            end
                            if systemType=="arena" then--军事演习
                                G_goToDialog("mb",self.layerNum+1,true)
                            elseif systemType=="expedition" then--远征军
                                G_goToDialog("eb",self.layerNum+1,true)
                            elseif systemType=="accessory" then--补给线
                                G_goToDialog("ab",self.layerNum+1,true)
                            elseif systemType=="challenge" then--关卡
                                G_goToDialog("cn",self.layerNum+1,true)
                            elseif systemType=="elite" then--剧情战役
                                G_goToDialog("jq",self.layerNum+1,true)
                            elseif systemType=="explore" then--装备探索
                                G_goToDialog("ht",self.layerNum+1,true)
                            elseif systemType=="medal" then--徽章副本
                                G_goToDialog("medalFuBen",self.layerNum+1,true)
                            elseif systemType=="alienTower" then--异能塔扫荡
                                G_goToDialog("yn",self.layerNum+1,true)
                            elseif systemType=="awExplore" then -- 神秘海域探索扫荡
                                G_goToDialog("explore",self.layerNum+1,true)
                            elseif systemType=="warTale" then -- 战争传记扫荡
                                G_goToDialog("zj1",self.layerNum+1,true)
                                -- warTaleVoApi:showLevelDialog(self.layerNum+1, self)
                            elseif systemType=="alliance" then -- 军团捐献
                                G_goToDialog("ad",self.layerNum+1,true)
                            end
                            self:closePanel()
                        end
                        local enterSp = LuaCCSprite:createWithSpriteFrameName("playIntegrate_enterBtn.png",enterCallBack)
                        enterSp:setPosition(ccp(btnX,btnY))
                        enterSp:setTouchPriority(-(self.layerNum-1)*20-4)
                        bgSp:addChild(enterSp)

                        if systemType=="alienTower" and alienArmsVoApi:checkCanReward() then
                            G_addRedPointSp(enterSp)
                        end

                        btnX = btnX - 60

                        --1 不扫荡 0扫荡
                        local raidStatus = G_cache_getInt("play_"..systemType)

                        if raidStatus==1 then
                            bgSp:setColor(G_ColorGray)
                            nameLb:setColor(G_ColorGray)
                        end

                        local raidSp
                        local function changeRaidStatus(...)
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            if self.adjustFlag == true then
                                do return end
                            end
                            if self.doFlag == true then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("play_doing"..self.selectedTabIndex),30)
                                do return end
                            end
                            local frame
                            if raidStatus == 0 then
                                raidStatus = 1
                                frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("playIntegrate_raidBtn.png")
                            else
                                raidStatus = 0
                                frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("playIntegrate_pauseBtn.png")
                            end
                            if frame then
                                raidSp:setDisplayFrame(frame)
                            end
                            bgSp:setColor(raidStatus==1 and G_ColorGray or G_ColorWhite)
                            nameLb:setColor(raidStatus==1 and G_ColorGray or G_ColorWhite)
                            G_cache_setInt("play_"..systemType,raidStatus)
                            self:updateByChangeRaidStatus()
                        end
                        raidSp = LuaCCSprite:createWithSpriteFrameName(raidStatus==1 and "playIntegrate_raidBtn.png" or "playIntegrate_pauseBtn.png",changeRaidStatus)
                        raidSp:setPosition(ccp(btnX,btnY))
                        raidSp:setTouchPriority(-(self.layerNum-1)*20-4)
                        bgSp:addChild(raidSp)
                        
                        if self.adjustFlag == true then
                            bgSp:setPositionX(46+(self.dialogWidth-46)*0.5)
                            local upSp,downSp
                            local function clickUp(...)
                                if G_checkClickEnable()==false then
                                    do
                                        return
                                    end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)
                                if self.adjustFlag == false then
                                    do return end
                                end
                                if self.doFlag == true then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("play_doing"..self.selectedTabIndex),30)
                                    do return end
                                end
                                if showIndex > 1 then
                                    self.typeTabs[self.selectedTabIndex][showIndex] = self.typeTabs[self.selectedTabIndex][showIndex-1]
                                    self.typeTabs[self.selectedTabIndex][showIndex-1] = systemType
                                    local recordPoint=self.tv:getRecordPoint()
                                    self.tv:reloadData()
                                    self.tv:recoverToRecordPoint(recordPoint)
                                end
                            end
                            upSp = LuaCCSprite:createWithSpriteFrameName(showIndex > 1 and "playIntegrate_upBtn1.png" or "playIntegrate_upBtn2.png",clickUp)
                            upSp:setAnchorPoint(ccp(0.5,0))
                            upSp:setPosition(ccp(23,cellH-bgSp:getContentSize().height*0.5+10))
                            upSp:setTouchPriority(-(self.layerNum-1)*20-4)
                            cell:addChild(upSp, 1)

                            local function clickDown(...)
                                if G_checkClickEnable()==false then
                                    do
                                        return
                                    end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)
                                if self.adjustFlag == false then
                                    do return end
                                end
                                if self.doFlag == true then
                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("play_doing"..self.selectedTabIndex),30)
                                    do return end
                                end
                                if showIndex < len then
                                    self.typeTabs[self.selectedTabIndex][showIndex] = self.typeTabs[self.selectedTabIndex][showIndex+1]
                                    self.typeTabs[self.selectedTabIndex][showIndex+1] = systemType
                                    local recordPoint=self.tv:getRecordPoint()
                                    self.tv:reloadData()
                                    self.tv:recoverToRecordPoint(recordPoint)
                                end
                            end
                            downSp = LuaCCSprite:createWithSpriteFrameName(showIndex < len and "playIntegrate_downBtn1.png" or "playIntegrate_downBtn2.png",clickDown)
                            downSp:setAnchorPoint(ccp(0.5,1))
                            downSp:setPosition(ccp(upSp:getPositionX(),upSp:getPositionY() - 20))
                            downSp:setTouchPriority(-(self.layerNum-1)*20-4)
                            cell:addChild(downSp, 1)
                        end

                        local permitLevel = 0
                        if systemType=="arena" then--军事演习
                            permitLevel = 10
                        elseif systemType=="expedition" then--远征军
                            permitLevel = base.expeditionOpenLv or 25
                        elseif systemType=="accessory" then--补给线
                            permitLevel = accessoryCfg.accessoryUnlockLv
                        elseif systemType=="challenge" then--关卡
                            permitLevel = 3
                        elseif systemType=="elite" then--剧情战役
                            permitLevel = 3
                        elseif systemType=="explore" then--装备探索
                            permitLevel = 3
                        elseif systemType=="medal" then--徽章副本
                            permitLevel = medalVoApi:getPermitLevel()
                        elseif systemType=="alienTower" then--异能塔扫荡
                            permitLevel = alienArmsVoApi:getPermitLevel()
                        end
                        if permitLevel and playerVoApi:getPlayerLevel() < permitLevel then
                            local function tmpFunc()
                            end
                            local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
                            maskSp:setTouchPriority(-(self.layerNum-1)*20-5)
                            maskSp:setIsSallow(true)
                            maskSp:setOpacity(255)
                            maskSp:setAnchorPoint(ccp(0.5,1))
                            maskSp:setContentSize(CCSizeMake(self.dialogWidth-10,bgSp:getContentSize().height))
                            maskSp:setPosition(self.dialogWidth*0.5,cellH)
                            cell:addChild(maskSp, 3)

                            local maskLb=GetTTFLabelWrap(getlocal("play_raid_openNeedlv",{permitLevel}),G_getLS(20,16),CCSizeMake(maskSp:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                            maskLb:setAnchorPoint(ccp(0.5,0.5))
                            maskLb:setPosition(ccp(maskSp:getContentSize().width*0.5,maskSp:getContentSize().height*0.5))
                            maskSp:addChild(maskLb)
                            maskLb:setColor(G_ColorRed)
                        end
                    end
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

--刷新设置
function playIntegrateDialog:resetNewIcon()
    local showFlag = false
    local len = SizeOfTable(self.typeTabs[1])
    if len > 0 then
        local systemType
        for i=1,len do
            systemType = self.typeTabs[1][i]
            if systemType=="armor" then--海兵方阵
                if playerVoApi:getPlayerLevel() >= armorMatrixVoApi:getPermitLevel() then
                    local _,freeFlag1,freeNum1,lastTime1=armorMatrixVoApi:getRecruitCost(1,1)
                    local _,freeFlag2,freeNum2,lastTime2=armorMatrixVoApi:getRecruitCost(2,1)
                    if freeNum1 > 0 or freeNum2 > 0 then
                        showFlag = true
                        break
                    end
                end
            elseif systemType=="se" then--超级装备
                if playerVoApi:getPlayerLevel() >= superEquipVoApi:getPermitLevel() then
                    if superEquipVoApi:getEquipCost(1,1) == 0 then
                        showFlag = true
                        break
                    end
                    if redEquipVoApi:isOpen()==true and redEquipVoApi:getEquipCost(1,1) == 0 then
                        showFlag = true
                        break
                    end
                end
            elseif systemType=="hero" then--将领招募
                if playerVoApi:getPlayerLevel()>=20 and heroVoApi:isFreeAdvancedLottery()==0 then
                    showFlag = true
                    break
                end
                local heroEquipOpenLv=base.heroEquipOpenLv or 30
                if base.he==1 and playerVoApi:getPlayerLevel()>=heroEquipOpenLv and heroEquipVoApi:checkIfHasFreeLottery() == true then
                    showFlag = true
                    break
                end
            elseif systemType=="plane" or systemType=="plane1" then--海军航空兵
                if playerVoApi:getPlayerLevel() >= planeVoApi:getOpenLevel() and planeVoApi:getPlaneLevel() >=1 and (planeVoApi:getSkillCost(1,1)==0 or planeOverLoadVoApi:getPartCost(1,1) == 0) then
                    showFlag = true
                    break
                end
            elseif systemType=="lottery" then--幸运抽奖
                if dailyVoApi:checkIfNeedUpgrade(1) == false then
                    local isFree,isVipFree=dailyVoApi:isFreeByType(1)
                    if isFree == true then
                        showFlag = true
                        break
                    end
                end
                if dailyVoApi:checkIfNeedUpgrade(2) == false then
                    local isFree,isVipFree=dailyVoApi:isFreeByType(2)
                    if isFree == true then
                        showFlag = true
                        break
                    end
                end
            elseif systemType=="alienArms" then--异星资源
                if alienArmsVoApi:isOpen() == true and alienArmsVoApi:getLotteryCost(1,1) <= 0 then
                    showFlag = true
                end
            elseif systemType=="tactical" then -- 战术组件
                local costOne=tacticalVoApi:getResourcesCost(1,1) -- 战术组件抽奖一次需要花费的钻石数量
                if tacticalVoApi:isOpen() == 1 and costOne <= 0 then
                    showFlag = true
                end
            elseif systemType=="adjutant" then -- 副官
                local heroList = heroVoApi:getHeroList()
                local heroCount = SizeOfTable(heroList)
                local tmp1,tmp2,isFree = heroAdjutantVoApi:getLotteryFreeStr()

                if heroAdjutantVoApi:isOpen() == true and heroCount > 0 and isFree == 1 then
                    showFlag = true
                end
            elseif systemType=="minister" then -- 内政官
                showFlag = false
            elseif systemType=="armyUniform" then -- 军装
                local tmp1,tmp2,isFree = armyUniformVoApi:getLotteryFreeStr()
                if armyUniformVoApi:checkOpen() == true and isFree == 1 then
                    showFlag = true
                end
            elseif systemType=="tacLottery" then -- 刺激探宝
                if tacticalVoApi:getCanLotteryTimesToday() > 0 then
                    showFlag = true
                end
            elseif systemType=="awTrade" then -- 贸易护航
                local tradeMaxNum = alienWeaponTradingCfg.taskNum
                local tradeLeftNum = tradeMaxNum - alienWeaponTradeVoApi:getCompleteTaskNum()
                local robLeftNum = alienWeaponTradeVoApi:getLeftRobNum()
                if tradeLeftNum > 0 or robLeftNum > 0 then
                    showFlag = true
                end
            elseif systemType=="heroAnneal" then
                if heroTrialVoApi:getLeftNum() > 0 then
                    showFlag = true
                end
            elseif systemType=="boatRace" then
                if boatRaceVoApi:checkTaskCanReward() == true then
                    showFlag = true
                end
            end
        end
        print("~~~~~~~~~~~可领奖模块: ", systemType)
    end
    self.noticeSp:setVisible(showFlag)
end

function playIntegrateDialog:closePanel()
    if self.dialogLayer:getPositionX() ~= G_VisibleSizeWidth then
        self.touchDialogBg:setPosition(ccp(0,0))
        local function updateInvaderShow()
            self.dialogLayer:stopAllActions()
        end
        local ccmoveTo=CCMoveTo:create(0.15,ccp(G_VisibleSizeWidth,0))
        local cceaseOut=CCEaseOut:create(ccmoveTo,3)
        local updateFun = CCCallFuncN:create(updateInvaderShow)
        local acArr=CCArray:create()
        acArr:addObject(cceaseOut)
        acArr:addObject(updateFun)
        local seq=CCSequence:create(acArr)        
        self.dialogLayer:runAction(seq)
    end
end

--海兵方阵
function playIntegrateDialog:add_hbfz(bkg)
    local lockStr--未开启描述
    local permitLevel = armorMatrixVoApi:getPermitLevel()
    if playerVoApi:getPlayerLevel() < permitLevel then
        lockStr = getlocal("elite_challenge_unlock_level",{permitLevel})
    end

    if lockStr then
        local stateLb=GetTTFLabelWrap(lockStr,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        do return false end
    end

    local ln1=self.info.armor.free[1][2]--低级剩余免费次数
    local ln2=self.info.armor.free[2][2]--高级剩余免费次数

    local maxN1=armorCfg.maxFreeNum1
    local maxN2=armorCfg.maxFreeNum2

    local curN1=maxN1-ln1
    local curN2=maxN2-ln2

    local stateLb1=GetTTFLabelWrap(getlocal("task_tab3_hjfz_lab1",{maxN1-curN1,maxN1}),G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    stateLb1:setAnchorPoint(ccp(0.5,0))
    stateLb1:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5+4))
    bkg:addChild(stateLb1)

    if curN1<maxN1 then
        stateLb1:setColor(G_ownedColor)
    end

    local stateLb2=GetTTFLabelWrap(getlocal("task_tab3_hjfz_lab2",{maxN2-curN2,maxN2}),G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    stateLb2:setAnchorPoint(ccp(0.5,1))
    stateLb2:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5-4))
    bkg:addChild(stateLb2)

    if curN2<maxN2 then
        stateLb2:setColor(G_ownedColor)
    end
    return true
end

function playIntegrateDialog:lottery_armor(lotteryCallBack)
    if armorMatrixVoApi:isOpenArmorMatrix() == true and playerVoApi:getPlayerLevel() >= armorMatrixVoApi:getPermitLevel() and self.info then
        local ln1=self.info.armor.free[1][2]--低级剩余免费次数
        local ln2=self.info.armor.free[2][2]--高级剩余免费次数
        local isAdd = 0
        if ln1 < 1 and ln2 < 1 then
            lotteryCallBack()
            do return end
        end
        local isOver,leftNum=armorMatrixVoApi:bagIsOver(1)
        if isOver then
            lotteryCallBack(getlocal("backstage9050"),nil)
            do return end
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            local finalAward
            local num1,num2 = 0,0
            if ret==true and sData and sData.data then
                if sData.data.reward then
                    finalAward = FormatItem(sData.data.reward)
                end
                if sData.data.lnum then
                    num1 = sData.data.lnum[1]
                    num2 = sData.data.lnum[2]
                end
                if sData.data.armor then
                    armorMatrixVoApi:setArmorMatrixInfo(sData.data.armor)
                end
                if sData.data.curgems then
                    playerVoApi:setValue("gems",tonumber(sData.data.curgems))
                end
                if sData.data.add then
                    isAdd = sData.data.add
                end
            end
            lotteryCallBack(getlocal("play_lottery_result1",{num1,num2}),finalAward,isAdd)
        end
        socketHelper:playArmorLottery(realSwitchSubTab)
        do return end
    end
    lotteryCallBack()
end

--超级武器
function playIntegrateDialog:add_cjwq(bkg)
    local permitLevel = superEquipVoApi:getPermitLevel()
    if playerVoApi:getPlayerLevel()<permitLevel then
        local stateLb=GetTTFLabelWrap(getlocal("elite_challenge_unlock_level",{permitLevel}),G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        return false
    end

    local isFree = false
    if superEquipVoApi:getEquipCost(1,1)==0 then
        isFree = true
    end

    local stateLb=GetTTFLabelWrap(getlocal("task_tab3_fb_lab16",{isFree==true and 1 or 0,1}),G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    stateLb:setAnchorPoint(ccp(0.5,0))
    stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5 - stateLb:getContentSize().height * 0.5))
    bkg:addChild(stateLb)
    if isFree == true then
        stateLb:setColor(G_ownedColor)
    end
    if redEquipVoApi:isOpen()==true then
        stateLb:setPositionY(bkg:getContentSize().height*0.5+4)
        local freeFlag = false
        if redEquipVoApi:getEquipCost(1,1) == 0 then---- 获取当前使用钻石抽取1次的消耗
            freeFlag = true
        end
        local stateLb2=GetTTFLabelWrap(getlocal("redEquip_lottery2")..G_getLS(""," ")..(freeFlag==true and 1 or 0).."/1",G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        stateLb2:setAnchorPoint(ccp(0.5,1))
        stateLb2:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5-4))
        bkg:addChild(stateLb2)
        if freeFlag == true then
            stateLb2:setColor(G_ownedColor)
        end
        if G_getCurChoseLanguage()=="es" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl" then
            stateLb2:setPosition(ccp(bkg:getContentSize().width*0.5,G_getLS(bkg:getContentSize().height*0.5-4,stateLb2:getContentSize().height+4)))
            stateLb:setPositionY(G_getLS(bkg:getContentSize().height*0.5+4,stateLb2:getPositionY()+4))
        end
    end

    return true
end

function playIntegrateDialog:lottery_equip(lotteryCallBack)
    local permitLevel = superEquipVoApi:getPermitLevel()
    if base.superEquipSwitch==1 and playerVoApi:getPlayerLevel() >= permitLevel then
        local finalAward = {}
        local numTb = {0,0}
        local function lottery_equip2()
            if redEquipVoApi:isOpen()==true and redEquipVoApi:getEquipCost(1,1) == 0 then
                --已满
                local num = superEquipVoApi:getEquipNumCfg(true)[1][1]
                local hadTotalNum = superEquipVoApi:getEquipTotalNum()
                if hadTotalNum + num > 150 then
                    return false
                end
                
                numTb[2] = num
                local function onRequestEnd(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.reward then
                            local rewardTb = {}
                            for k,v in pairs(sData.data.reward) do
                                local award = FormatItem(v)
                                award = award[1]
                                table.insert(rewardTb,award)
                            end
                            -- G_dayin(rewardTb)
                            for k,v in pairs(rewardTb) do
                                if v.type ~= "se" then
                                    G_addPlayerAward(v.type,v.key,v.id,v.num)
                                end
                                local had = false
                                for k1,v1 in pairs(finalAward) do
                                    if v1 and v1.type == v.type and v1.key == v.key then
                                        finalAward[k1].num = finalAward[k1].num + v.num
                                        had = true
                                        break
                                    end
                                end
                                if had == false then
                                    table.insert(finalAward,v)
                                end
                            end
                            if base.harmonyversion == 1 and sData.data.hReward then
                                local hReward = FormatItem(sData.data.hReward[1])[1]
                                G_addPlayerAward(hReward.type,hReward.key,hReward.id,hReward.num)
                                local had = false
                                for k1,v1 in pairs(finalAward) do
                                    if v1 and v1.type == hReward.type and v1.key == hReward.key then
                                        finalAward[k1].num = finalAward[k1].num + hReward.num
                                        had = true
                                        break
                                    end
                                end
                                if had == false then
                                    table.insert(finalAward,hReward)
                                end
                            end
                            redEquipVoApi:afterGetEquip(rewardTb,1,1)--刷新数据
                        end
                    end
                    if base.harmonyversion == 1 then
                        lotteryCallBack(getlocal("play_lottery_result4",{numTb[1]+numTb[2]}),finalAward)
                    else
                        lotteryCallBack(getlocal("play_lottery_result7",{numTb[1],numTb[2]}),finalAward)
                    end
                end
                socketHelper:redEquipLottery(onRequestEnd,1,num,0,1)
                return true
            end
            return false
        end
        if superEquipVoApi:getEquipCost(1,1) == 0 then
            local num = superEquipVoApi:getEquipNumCfg()[1][1]
            --已满
            if redEquipVoApi:isOpen()==true then
                local hadTotalNum = superEquipVoApi:getEquipTotalNum()
                if hadTotalNum + num > 150 then
                    if lottery_equip2() == false then
                        lotteryCallBack()
                    end
                    do return end
                end
            end

            numTb[1] = num
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData and sData.data and sData.data.reward then
                    finalAward=FormatItem(sData.data.reward)

                    if base.harmonyversion == 1 and sData.data.hReward then
                        local hReward = FormatItem(sData.data.hReward[1])[1]
                        G_addPlayerAward(hReward.type,hReward.key,hReward.id,hReward.num)
                        table.insert(finalAward,hReward)
                    end
                end
                if lottery_equip2() == false then
                    if base.harmonyversion == 1 then
                        lotteryCallBack(getlocal("play_lottery_result4",{numTb[1]}),finalAward)
                    else
                        lotteryCallBack(getlocal("play_lottery_result3",{numTb[1]}),finalAward)
                    end
                end
            end
            socketHelper:superEquipGet("gold",1,realSwitchSubTab)
        else
            if lottery_equip2() == false then
                lotteryCallBack()
            end
        end
        do return end
    end
    lotteryCallBack()
end

--将领招募
function playIntegrateDialog:add_jlzm(bkg)
    if playerVoApi:getPlayerLevel()<20 then
        local stateLb=GetTTFLabelWrap(getlocal("elite_challenge_unlock_level",{20}),G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        do return end
    end
    local maxN1=heroCfg.payTicketLimit
    local isFree,freeNum = heroVoApi:isHasFreeLottery()
    local stateLb1=GetTTFLabelWrap(getlocal("playIntegrate_jlzm",{freeNum,maxN1}),G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    stateLb1:setAnchorPoint(ccp(0.5,0))
    stateLb1:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5 + 4))
    bkg:addChild(stateLb1)

    if isFree==true then
        stateLb1:setColor(G_ownedColor)
    end
    
    -- local stateLb2=GetTTFLabelWrap(getlocal("task_tab3_hjfz_lab2",{maxN2-curN2,maxN2}),G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- stateLb2:setAnchorPoint(ccp(0.5,0.5))
    -- stateLb2:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5 - G_getLS(20,30)))
    -- bkg:addChild(stateLb2)

    -- if curN2 < maxN2 then
    --     stateLb2:setColor(G_ownedColor)
    -- end

    local heroEquipOpenLv=base.heroEquipOpenLv or 30
    if base.he==1 and playerVoApi:getPlayerLevel()>=heroEquipOpenLv then
        stateLb1:setPositionY(bkg:getContentSize().height*0.5 + 4)
        -- stateLb2:setPositionY(bkg:getContentSize().height*0.5)

        local curN3 = 0
        local maxN3 = 1
        if heroEquipVoApi:checkIfHasFreeLottery() == true then
            curN3 = 1
        end
        local stateLb3=GetTTFLabelWrap(getlocal("play_jlzm_lab3",{curN3,maxN3}),G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb3:setAnchorPoint(ccp(0.5,1))
        stateLb3:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5-4))
        bkg:addChild(stateLb3)

        if curN3>0 then
            stateLb3:setColor(G_ownedColor)
        end
    end
    return true
end

function playIntegrateDialog:lottery_hero(lotteryCallBack)
    if playerVoApi:getPlayerLevel()<20 then
        lotteryCallBack()
        do return end
    end
    local isFree,freeNum = heroVoApi:isHasFreeLottery()

    local numTb = {0,0,0}
    local finalAward = {}
    local function lottery_heroLab()
        local heroEquipOpenLv=base.heroEquipOpenLv or 30
        if base.he==1 and playerVoApi:getPlayerLevel()>=heroEquipOpenLv and heroEquipVoApi:checkIfHasFreeLottery() == true then
            numTb[3] = 1
            local function lotteryHandler(fn,data)
                local oldHeroList=heroVoApi:getHeroList()
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.equip and sData.data.equip.report then
                        local reward = sData.data.equip.report[1][1]
                        if reward then
                            local rewardTb=FormatItem(reward)
                            local award=rewardTb[1]
                            if award then
                                if award.type=="h" then
                                    local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(award,oldHeroList)

                                    if award.eType=="h" and heroIsExist==false then
                                        heroVoApi:getNewHeroChat(award.key)
                                    end

                                    if heroVoApi:heroHonorIsOpen()==true then
                                        local hid
                                        if award.eType=="h" then 
                                            hid=award.key
                                        elseif award.eType=="s" then
                                            hid=heroCfg.soul2hero[award.key]
                                        end 
                                        if hid and heroVoApi:getIsHonored(hid)==true then
                                            local pid=heroCfg.getSkillItem
                                            local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                            bagVoApi:addBag(id,addNum)
                                        end
                                    end
                                else
                                    G_addPlayerAward(award.type,award.key,award.id,award.num,false,true)
                                end
                                local had = false
                                for k1,v1 in pairs(finalAward) do
                                    if v1 and v1.type == award.type and v1.key == award.key then
                                        finalAward[k1].num = finalAward[k1].num + award.num
                                        had = true
                                        break
                                    end
                                end
                                if had == false then
                                    table.insert(finalAward,award)
                                end
                            end
                        end

                    end
                    local getid = tonumber(heroEquipAwakeShopCfg.buyitem) or tonumber(RemoveFirstChar(heroEquipAwakeShopCfg.buyitem))
                    
                    if sData and sData.data and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                    end

                    bagVoApi:addBag(getid,1)

                    local getTb = {}
                    getTb[getid] = 1
                    local getItem = FormatItem({p=getTb})[1]
                    local had = false
                    for k1,v1 in pairs(finalAward) do
                        if v1 and v1.type == getItem.type and v1.key == getItem.key then
                            finalAward[k1].num = finalAward[k1].num + getItem.num
                            had = true
                            break
                        end
                    end
                    if had == false then
                        table.insert(finalAward,getItem)
                    end
                end
                lotteryCallBack(getlocal("play_lottery_result2",numTb),finalAward)
            end
            socketHelper:equipLottery(1,nil,lotteryHandler)
        else
            if isFree==true or numTb[3] > 0 then
                lotteryCallBack(getlocal("play_lottery_result2",numTb),finalAward)
            else
                lotteryCallBack()
            end
        end
    end

    if isFree==true then
        numTb[1] = freeNum
        local function callback3(fn,data)
            local oldHeroList3=heroVoApi:getHeroList()
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data.reward then
                    local report=sData.data.reward or {}
                    if base.harmonyversion == 1 then
                        local haward = sData.data.hReward
                        if haward and haward[1] then
                            local hitem = FormatItem(haward[1])[1]
                            G_addPlayerAward(hitem.type,hitem.key,hitem.id,hitem.num,nil,true)
                            
                            local had = false
                            for k1,v1 in pairs(finalAward) do
                                if v1 and v1.type == hitem.type and v1.key == hitem.key then
                                    finalAward[k1].num = finalAward[k1].num + hitem.num
                                    had = true
                                    break
                                end
                            end
                            if had == false then
                                table.insert(finalAward,hitem)
                            end
                        end                                    
                    end
                    for k,v in pairs(report) do
                        local awardTb=FormatItem(v) or {}
                        local award=awardTb[1]

                        local had = false
                        for k1,v1 in pairs(finalAward) do
                            if v1 and v1.type == award.type and v1.key == award.key then
                                finalAward[k1].num = finalAward[k1].num + award.num
                                had = true
                                break
                            end
                        end
                        if had == false then
                            table.insert(finalAward,award)
                        end

                        local showStr=""
                        local existStr=""
                        if award.type=="h" and award.eType=="h" then
                            local type,heroIsExist,addNum=heroVoApi:getNewHeroData(award,oldHeroList3)
                            if heroIsExist==true then
                                if heroVoApi:heroHonorIsOpen()==true and heroVoApi:getIsHonored(award.key)==true then
                                    if addNum and addNum>0 then
                                        local pid=heroCfg.getSkillItem
                                        local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                        bagVoApi:addBag(id,addNum)
                                    end
                                end
                            elseif heroIsExist==false then
                                local vo = heroVo:new()
                                vo.hid=award.key
                                vo.level=1
                                vo.points=0
                                vo.productOrder=award.num
                                vo.skill={}
                                table.insert(oldHeroList3,vo)

                                heroVoApi:getNewHeroChat(award.key)
                            end
                        else
                            if award.type=="h" and award.eType=="s" then
                                local heroid=heroCfg.soul2hero[award.key]
                                if heroVoApi:heroHonorIsOpen()==true and  heroVoApi:getIsHonored(heroid)==true then
                                    local addNum=award.num
                                    if addNum and addNum>0 then
                                        local pid=heroCfg.getSkillItem
                                        local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                        bagVoApi:addBag(id,addNum)
                                    end
                                end
                            end
                        end
                        G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
                    end
                end
            end
            lottery_heroLab()
        end
        socketHelper:user_herolottery(callback3)
    else
        lottery_heroLab()
    end
end

--航空基地（战机技能）
function playIntegrateDialog:add_hkjd(bkg)
    local lockStr--未开启描述
    local permitLevel = planeVoApi:getOpenLevel()
    if playerVoApi:getPlayerLevel() < permitLevel then
        lockStr = getlocal("elite_challenge_unlock_level",{permitLevel})
    end

    if planeVoApi:getPlaneLevel() < 1 then
        lockStr = getlocal("play_upBuildFirst")
    end

    if lockStr then
        local stateLb=GetTTFLabelWrap(lockStr,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        do return false end
    end

    local maxN=1--最大免费次数
    local curN=(planeVoApi:getSkillCost(1,1)==0) and 1 or 0--当前免费次数

    local str = getlocal("play_plane_lab",{curN,maxN})
    local stateLb1=GetTTFLabelWrap(str,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    stateLb1:setAnchorPoint(ccp(0.5,0.5))
    stateLb1:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
    bkg:addChild(stateLb1)

    if curN>0 then
        stateLb1:setColor(G_ownedColor)
    end
    return true
end

function playIntegrateDialog:lottery_plane_old(lotteryCallBack)
    if planeVoApi:planeIsOpen() == false then
        lotteryCallBack()
        do return end
    end
    if planeVoApi:getPlaneLevel() < 1 then
        lotteryCallBack()
        do return end
    end
    if planeVoApi:getSkillCost(1,1) > 0 then
        --免费次数已用完
        lotteryCallBack()
        do return end
    end
    local num = 1
    local cost = 0
    local function callback(award,award2)
        local finalAward
        if award then
            finalAward = award
        end
        if award2 then
            local had = false
            for k,v in pairs(award2) do
                if v and v.num > 0 then
                    had = false
                    if finalAward then
                        for k1,v1 in pairs(finalAward) do
                            if v1 and v1.type == v.type and v1.key == v.key then
                                had = true
                                finalAward[k1].num = finalAward[k1].num + v.num
                                break
                            end
                        end
                    else
                        finalAward = {}
                    end
                    if had == false then
                        table.insert(finalAward, v)
                    end
                end
            end
        end
        if base.harmonyversion==1 then
            lotteryCallBack(getlocal("play_lottery_result4",{num}),finalAward)
        else
            lotteryCallBack(getlocal("play_lottery_result3",{num}),finalAward)
        end
    end
    planeVoApi:lotterySkill(1,num,cost,nil,callback)
end

-- 航空基地的战机技能抽奖（高级训练）
function playIntegrateDialog:lottery_plane(lotteryCallBack)
    if planeVoApi:planeIsOpen() == true and planeVoApi:getPlaneLevel() >= 1 then
        local finalAward = {}
        local numTb = 0
        if planeVoApi:getSkillCost(1,1) == 0 then -- 高级训练
            local num = 1
            local cost = 0
            numTb = 1
            local function callback(award,award2)
                if award then
                    finalAward = award
                end
                if award2 then
                    local had = false
                    for k,v in pairs(award2) do
                        if v and v.num > 0 then
                            had = false
                            if finalAward then
                                for k1,v1 in pairs(finalAward) do
                                    if v1 and v1.type == v.type and v1.key == v.key then
                                        had = true
                                        finalAward[k1].num = finalAward[k1].num + v.num
                                        break
                                    end
                                end
                            else
                                finalAward = {}
                            end
                            if had == false then
                                table.insert(finalAward, v)
                            end
                        end
                    end
                end

                lotteryCallBack(getlocal("play_lottery_result10",{numTb}),finalAward)
            end
            planeVoApi:lotterySkill(1,num,cost,nil,callback)
        else
            lotteryCallBack()
        end
        do return end
    end
    lotteryCallBack()
end

--航空基地（控制室）
function playIntegrateDialog:add_hkjd1(bkg)
    local lockStr--未开启描述
    local permitLevel = planeVoApi:getOpenLevel()
    if playerVoApi:getPlayerLevel() < permitLevel then
        lockStr = getlocal("elite_challenge_unlock_level",{permitLevel})
    end

    if planeVoApi:getPlaneLevel() < 1 then
        lockStr = getlocal("play_upBuildFirst")
    end

    if lockStr then
        local stateLb=GetTTFLabelWrap(lockStr,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        do return false end
    end


    -- 零件高级训练
    if planeOverLoadVoApi:checkIsOpen()~=-1 and planeVoApi:getPlaneLevel() >= 1 then -- 显示的限制条件
        local costOne = planeOverLoadVoApi:getPartCost(1,1)

        local componentsTrainCur = 0 -- 当前控制室零件高级训练免费次数
        if costOne <= 0 then
            componentsTrainCur = 1
        end

        local componentsTrainMax = 1 -- 控制室零件高级训练最大次数
        
        local str2 = getlocal("play_plane_lab2",{componentsTrainCur,componentsTrainMax})
        local stateLb2=GetTTFLabelWrap(str2,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb2:setAnchorPoint(ccp(0.5, 0.5))
        stateLb2:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb2)
    
        if componentsTrainCur>0 then
            stateLb2:setColor(G_ownedColor)
        end
    end
    return true
end

-- 航空基地的控制室抽奖（零件高级训练）
function playIntegrateDialog:lottery_plane1(lotteryCallBack)
    if planeVoApi:planeIsOpen() == true and planeVoApi:getPlaneLevel() >= 1 then
        local numTb = 0
        -- 有免费次数
        if planeOverLoadVoApi:checkIsOpen()~=-1 and planeOverLoadVoApi:getPartCost(1,1) == 0 then
            numTb = 1
            local finalAward = {}
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.reward then
                        local rewardTb = {}
                        for k,v in pairs(sData.data.reward) do
                            if v and type(v) == "table" then
                                for k1,v1 in pairs(v) do
                                    if rewardTb[k1] == nil then
                                        rewardTb[k1] = {}
                                    end
                                    if v1 and type(v1) == "table" then
                                        for k2,v2 in pairs(v1) do
                                            if rewardTb[k1][k2] then
                                                rewardTb[k1][k2] = rewardTb[k1][k2] + v2
                                            else
                                                rewardTb[k1][k2] = v2
                                            end
                                        end
                                    end
                                end
                            end
                        end

                        local award = FormatItem(rewardTb)
                        for k,v in pairs(award) do
                            if v.type ~= "overload" then
                                G_addPlayerAward(v.type,v.key,v.id,v.num)
                            end
                            
                            local had = false
                            for k1,v1 in pairs(finalAward) do
                                if v1 and v1.type == v.type and v1.key == v.key then
                                    finalAward[k1].num = finalAward[k1].num + v.num
                                    had = true
                                    break
                                end
                            end
                            if had == false then
                                table.insert(finalAward,v)
                            end
                        end
                        if base.harmonyversion == 1 and sData.data.hReward then
                            local hReward = FormatItem(sData.data.hReward[1])[1]
                            G_addPlayerAward(hReward.type,hReward.key,hReward.id,hReward.num)
                            local had = false
                            for k1,v1 in pairs(finalAward) do
                                if v1 and v1.type == hReward.type and v1.key == hReward.key then
                                    finalAward[k1].num = finalAward[k1].num + hReward.num
                                    had = true
                                    break
                                end
                            end
                            if had == false then
                                table.insert(finalAward,hReward)
                            end
                        end
                    end
                end
                lotteryCallBack(getlocal("play_lottery_result9",{numTb}),finalAward)
            end

            local costType = 1
            local numIndex = 1
            local cost = planeOverLoadVoApi:getPartCost(costType,numIndex)
            local param,action = planeOverLoadVoApi:getLotteryNum(costType,numIndex)
            socketHelper:planeOLLottery("plane.overload.lottery2",action,cost,onRequestEnd)
        else
            lotteryCallBack()

        end
        do return end
    end

    lotteryCallBack()
end

--幸运抽奖
function playIntegrateDialog:add_xycj(bkg)
    local stateStr1,stateStr2
    if base.harmonyversion == 1 then
        stateStr1 = getlocal("harmony_lotteryCommon")
        stateStr2 = getlocal("harmony_lotterySenior")
    elseif G_getBHVersion() ==2 or G_isKakao() == true then--版号版本或韩国平台直接是奖品兑换
        stateStr1 = getlocal("exchangePrimary")
        stateStr2 = getlocal("exchangeSenior")
    else
        stateStr1 = getlocal("lotteryCommon")
        stateStr2 = getlocal("lotterySenior")  
    end
    local maxN1 = 1
    local curN1 = 0
    if dailyVoApi:checkIfNeedUpgrade(1) == false then
        local isFree,isVipFree=dailyVoApi:isFreeByType(1)
        curN1= (isFree == true) and 1 or 0--当前可免费次数
        stateStr1 = stateStr1..G_getLS(""," ")..curN1.."/"..maxN1
    end

    local stateLb1= GetTTFLabelWrap(stateStr1,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    stateLb1:setAnchorPoint(ccp(0.5,0))
    stateLb1:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5 - stateLb1:getContentSize().height * 0.5))
    bkg:addChild(stateLb1)

    if curN1>0 then
        stateLb1:setColor(G_ownedColor)
    end

    local unlockLevel=dailyVoApi:getUnlockLevel()
    if unlockLevel and playerVoApi:getPlayerLevel()>=unlockLevel then
        stateLb1:setPositionY(bkg:getContentSize().height*0.5 + 4)
        local maxN2 = 1
        local curN2 = 0
        if dailyVoApi:checkIfNeedUpgrade(2) == false then
            local isFree,isVipFree=dailyVoApi:isFreeByType(2)
            curN2=(isFree==true) and 1 or 0--当前可免费次数
            stateStr2 = stateStr2..G_getLS(""," ")..curN2.."/"..maxN2
        end

        local stateLb2=GetTTFLabelWrap(stateStr2,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        stateLb2:setAnchorPoint(ccp(0.5,1))
        stateLb2:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5 - 4))
        bkg:addChild(stateLb2)

        if curN2>0 then
            stateLb2:setColor(G_ownedColor)
        end
    end
    return true
end

function playIntegrateDialog:lottery_luncky(lotteryCallBack)
    local numTb = {0,0}
    local finalAward = {}
    local requestIndex = 1
    local function callback(fn,data)
        local success,retTb=base:checkServerData(data)
        if success==true and retTb~=nil then
            local award=retTb.data.awards
            if award and SizeOfTable(award)>0 then
                if award.e ~= nil then-- 配件材料需要手动添加
                    local material = {}
                    material["e"] = award.e
                    local needAdd = FormatItem(material)
                    for k,v in pairs(needAdd) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                    end
                end
                local awardTab=FormatItem(award)

                if retTb.data.hReward then
                    local hReward = FormatItem(retTb.data.hReward)
                    for k,v in pairs(hReward) do
                        table.insert(awardTab,v)
                    end
                end
                local had = false
                for k,v in pairs(awardTab) do
                    if v and v.num > 0 then
                        had = false
                        for k1,v1 in pairs(finalAward) do
                            if v1 and v1.type == v.type and v1.key == v.key then
                                finalAward[k1].num = finalAward[k1].num+v.num
                                had = true
                                break
                            end
                        end
                        if had == false then
                            table.insert(finalAward,v)
                        end
                    end
                end
            end
        end
        if requestIndex == 2 then
            numTb[2] = 1
            if base.harmonyversion == 1 then
                lotteryCallBack(getlocal("play_lottery_result5",numTb),finalAward)
            else
                lotteryCallBack(getlocal("play_lottery_result6",numTb),finalAward)
            end
        elseif requestIndex == 1 then
            numTb[1] = 1
            if dailyVoApi:checkIfNeedUpgrade(2) == false then
                local isFree,isVipFree=dailyVoApi:isFreeByType(2)
                if isFree == true then
                    requestIndex = 2
                    socketHelper:luckygoods(2,callback)
                    do return end
                end
            end
            if base.harmonyversion == 1 then
                lotteryCallBack(getlocal("play_lottery_result5",numTb),finalAward)
            else
                lotteryCallBack(getlocal("play_lottery_result6",numTb),finalAward)
            end
        end
    end

    if dailyVoApi:checkIfNeedUpgrade(1) == false then
        local isFree,isVipFree=dailyVoApi:isFreeByType(1)
        if isFree == true then
            requestIndex = 1
            socketHelper:luckygoods(1,callback)
            do return end
        end
    end

    if dailyVoApi:checkIfNeedUpgrade(2) == false then
        local isFree,isVipFree=dailyVoApi:isFreeByType(2)
        if isFree == true then
            requestIndex = 2
            socketHelper:luckygoods(2,callback)
            do return end
        end
    end
    lotteryCallBack()
end

--异星资源
function playIntegrateDialog:add_yxzy(bkg)
    local lockStr--未开启描述
    local permitLevel = alienArmsVoApi:getPermitLevel()
    if playerVoApi:getPlayerLevel() < permitLevel then
        lockStr = getlocal("elite_challenge_unlock_level",{permitLevel})
    end

    if lockStr then
        local stateLb=GetTTFLabelWrap(lockStr,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        do return false end
    end

    local maxN=1--最大免费次数
    local curN=(alienArmsVoApi:getLotteryCost(1,1)==0) and 1 or 0--当前免费次数

    local str = getlocal("play_alienArms_lab",{curN,maxN})
    local stateLb1=GetTTFLabelWrap(str,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    stateLb1:setAnchorPoint(ccp(0.5,0.5))
    stateLb1:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
    bkg:addChild(stateLb1)

    if curN>0 then
        stateLb1:setColor(G_ownedColor)
    end
    return true
end

function playIntegrateDialog:lottery_alienArms(lotteryCallBack)
    if alienArmsVoApi:isOpen() == false then
        lotteryCallBack()
        do return end
    end

    if alienArmsVoApi:getLotteryCost(1,1) > 0 then
        --免费次数已用完
        lotteryCallBack()
        do return end
    end
    local num = 1
    local function callback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            local rewardTb = {}
            for k,v in pairs(sData.data.reward) do
                local award = FormatItem(v)
                award = award[1]
                table.insert(rewardTb,award)
            end
            eventDispatcher:dispatchEvent("alienArms.bag.refresh")
            if base.harmonyversion==1 then
                lotteryCallBack(getlocal("play_alienArms_lottery_result",{num}),rewardTb)
            else
                lotteryCallBack(getlocal("play_alienArms_lottery_result",{num}),rewardTb)
            end
        end
    end

    local param,action = alienArmsVoApi:getLotteryNum(1,1)
    socketHelper:alienArmsLottery(callback,2,action,0)
end

-- 战术组件
function playIntegrateDialog:add_tactical(bkg)
    local lockStr--未开启描述
    local permitLevel = tacticalVoApi:getPermitLevel()
    if playerVoApi:getPlayerLevel() < permitLevel then
        lockStr = getlocal("tactical_lvNotEnought",{permitLevel})
    end

    if lockStr then
        local stateLb=GetTTFLabelWrap(lockStr,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        do return false end
    end

    local freeTimes = 0 -- 当前战术组件免费抽奖次数
    local maxFreeTimes = 1 -- 战术组件免费抽奖最大次数
    local costOne=tacticalVoApi:getResourcesCost(1,1) -- 战术组件抽奖一次需要花费的钻石数量
    if costOne <= 0 then
        freeTimes = 1
    end
    local str = getlocal("play_tactical_lab1", {freeTimes, maxFreeTimes})
    local stateLb1=GetTTFLabelWrap(str,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    stateLb1:setAnchorPoint(ccp(0.5, 0.5))
    stateLb1:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
    bkg:addChild(stateLb1)
    if freeTimes>0 then
        stateLb1:setColor(G_ownedColor)
    end

    return true
end

-- 战术组件抽奖
function playIntegrateDialog:lottery_tactical(lotteryCallBack)
    -- 没开启
    if tacticalVoApi:isOpen() ~= 1 then
        lotteryCallBack()
        do return end
    end

    -- 没有免费次数
    if tacticalVoApi:getResourcesCost(1,1) > 0 then
        lotteryCallBack()
        do return end
    end

    local num = 1
    local finalAward = {}
    local function callback(award)
        for k,v in pairs(award) do
            if v and v.num > 0 then
                had = false
                for k1,v1 in pairs(finalAward) do
                    if v1 and v1.type == v.type and v1.key == v.key then
                        finalAward[k1].num = finalAward[k1].num+v.num
                        had = true
                        break
                    end
                end
                if had == false then
                    table.insert(finalAward,v)
                end
            end
        end
        if base.harmonyversion == 1 then
            lotteryCallBack(getlocal("play_lottery_result4",{num}),finalAward)
        else
            lotteryCallBack(getlocal("play_tactical_lottery_result",{num}),finalAward)
        end
    end
    tacticalVoApi:lotteryResources(1,1,0,callback)
end

-- 副官
function playIntegrateDialog:add_adjutant(bkg)
    local lockStr--未开启描述
    local permitLevel = heroAdjutantVoApi:getOpenLv()
    if playerVoApi:getPlayerLevel() < permitLevel then
        lockStr = getlocal("tactical_lvNotEnought",{permitLevel})
    end

    local heroList = heroVoApi:getHeroList()
    local heroCount = SizeOfTable(heroList)
    if heroCount <= 0 then
        lockStr = getlocal("noHero")
    end

    if lockStr then
        local stateLb=GetTTFLabelWrap(lockStr,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        do return false end
    end

    local maxFreeTimes = heroAdjutantVoApi:getAdjutantCfg()["maxFreeNum"] -- 免费抽奖最大次数
    local freeTimes = maxFreeTimes - heroAdjutantVoApi:getLotteryFree() -- 当前副官免费抽奖次数
    local tmp1,tmp2,isFree = heroAdjutantVoApi:getLotteryFreeStr()

    local str = getlocal("play_adjutant_lab1", {freeTimes, maxFreeTimes})
    local stateLb1=GetTTFLabelWrap(str,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    stateLb1:setAnchorPoint(ccp(0.5, 0.5))
    stateLb1:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
    bkg:addChild(stateLb1)
    if freeTimes > 0 then
        stateLb1:setColor(G_ownedColor)
    end


    return true
end

-- 副官抽奖
function playIntegrateDialog:lottery_adjutant(lotteryCallBack)    
    -- 没开启
    if heroAdjutantVoApi:isOpen() == false then
        lotteryCallBack()
        do return end
    end

    -- 没将领
    local heroList = heroVoApi:getHeroList()
    local heroCount = SizeOfTable(heroList)
    if heroCount <= 0 then
        lotteryCallBack()
        do return end
    end

    local isFree = 1

    -- 剩余免费抽奖次数
    local leftTimes = heroAdjutantVoApi:getAdjutantCfg().maxFreeNum - heroAdjutantVoApi:getLotteryFree()
    if leftTimes <= 0 then
        lotteryCallBack()
        do return end
    end

    local finalAward = {}
    local lotteryNum = 1

    local gemCostNum = heroAdjutantVoApi:getLotteryCost(lotteryNum)
    local propCostNum = 0

    local function callBack(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local rewardData = sData.data.report 
            if rewardData then
                for k,v in pairs(rewardData) do
                    local tmp = FormatItem(v)
                    for kk,vv in pairs(tmp) do
                        table.insert(finalAward,vv)
                    end
                end
            end
        end
        lotteryCallBack(getlocal("play_adjutant_lottery_result",{leftTimes}),finalAward)
    end
    socketHelper:adjLottery(callBack, isFree, lotteryNum, gemCostNum,propCostNum, true)

end

-- 内政官
function playIntegrateDialog:add_minister(bkg)
    local lockStr--未开启描述
    local permitLevel = ministerCfg.openLv
    if playerVoApi:getPlayerLevel() < permitLevel then
        lockStr = getlocal("tactical_lvNotEnought",{permitLevel})
    end

    if lockStr then
        local stateLb=GetTTFLabelWrap(lockStr,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        do return false end
    end

    local str = getlocal("play_minister_lab1")
    local stateLb1=GetTTFLabelWrap(str,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    stateLb1:setAnchorPoint(ccp(0.5, 0.5))
    stateLb1:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
    bkg:addChild(stateLb1)

    return false
end

-- 内政官抽奖
function playIntegrateDialog:lottery_minister(lotteryCallBack)
    lotteryCallBack()
    do return end
end

-- 军装
function playIntegrateDialog:add_armyUniform(bkg)
    local lockStr--未开启描述
    local permitLevel = armyUniformVoApi:getConfig()["openLv"]
    if playerVoApi:getPlayerLevel() < permitLevel then
        lockStr = getlocal("tactical_lvNotEnought",{permitLevel})
    end

    if lockStr then
        local stateLb=GetTTFLabelWrap(lockStr,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        stateLb:setAnchorPoint(ccp(0.5,0.5))
        stateLb:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
        bkg:addChild(stateLb)
        stateLb:setColor(G_ColorRed)
        do return false end
    end

    local maxFreeTimes = armyUniformVoApi:getConfig("dailyFree") -- 免费抽奖最大次数
    local freeTimes = maxFreeTimes - armyUniformVoApi:getFreeLotteryNum() -- 剩余免费抽奖次数

    local str = getlocal("play_armyUniform_lab1", {freeTimes, maxFreeTimes})
    local stateLb1=GetTTFLabelWrap(str,G_getLS(20,16),CCSizeMake(bkg:getContentSize().width-4,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    stateLb1:setAnchorPoint(ccp(0.5, 0.5))
    stateLb1:setPosition(ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5))
    bkg:addChild(stateLb1)

    if freeTimes > 0 then
        stateLb1:setColor(G_ownedColor)
    end

    return true

end

-- 军装抽奖
function playIntegrateDialog:lottery_armyUniform(lotteryCallBack)
    -- 没开启
    if armyUniformVoApi:checkOpen() == false then
        lotteryCallBack()
        do return end
    end

    local isFree = 1

    -- 剩余免费抽奖次数
    local leftTimes = armyUniformVoApi:getConfig("dailyFree") - armyUniformVoApi:getFreeLotteryNum()
    if leftTimes <= 0 then
        lotteryCallBack()
        do return end
    end

    local finalAward = {}
    local lotteryNum = 1

    local function callBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local rewardKeys = sData.data.reward.aum

            local rewardData = {}

            for i = 1, #rewardKeys do
                local key = rewardKeys[i]
                if sData.data.armyuniform.store and sData.data.armyuniform.store[key] then
                    local data = sData.data.armyuniform.store[key]
                    local key = data[1]
                    local name,pic,desc,id,index,eType,equipId,bgname = getItem(key,"aum", 1)
                    local award={type="aum",key=key,pic=pic,name=name,num=1,desc=desc,id=id,iconbg=bgname}
                    rewardData = {award}
                end
                for k,v in pairs(rewardData) do                
                    local had = false
                    for k1,v1 in pairs(finalAward) do
                        if v1 and v1.type == v.type and v1.key == v.key then
                            finalAward[k1].num = finalAward[k1].num + v.num
                            had = true
                            break
                        end
                    end
                    if had == false then
                        table.insert(finalAward,v)
                    end
                end
            end

            if sData.data.hReward and sData.data.hReward[1] then
                local hReward = FormatItem(sData.data.hReward[1])[1]
                local had = false
                for k1,v1 in pairs(finalAward) do
                    if v1 and v1.type == hReward.type and v1.key == hReward.key then
                        finalAward[k1].num = finalAward[k1].num + hReward.num
                        had = true
                        break
                    end
                end
                if had == false then
                    table.insert(finalAward,hReward)
                end
            end
        end
        if base.harmonyversion == 1 then
            lotteryCallBack(getlocal("play_lottery_result4",{leftTimes}),finalAward)
        else
            lotteryCallBack(getlocal("play_armyUniform_lottery_result",{leftTimes}),finalAward)
        end

    end
    socketHelper:armyUniformLottery(callBack, lotteryNum, isFree, gemCostNum, true)

end

function playIntegrateDialog:formatLotteryResult(systemType, lotteryCallBack)
        -- warTale={title="warTale_title",pic="play_enterIcon_warTale.png"}, -- 战争传记研究
        -- mechaGame={title="mecha_title",pic="play_enterIcon_mecha.png"}, -- 机甲小游戏
        -- strategyCenter={title="strategyCenter_text",pic="play_enterIcon_strategyCenter.png"}, -- 战略中心
        -- dockRefit={title="dockRefit_title",pic="play_enterIcon_dockRefit.png"}, -- 船坞改造厂
        -- towerDefence={title="td_build_name",pic="play_enterIcon_td.png"}, -- 塔防
        -- airShip={title="warAirShip_title",pic="play_enterIcon_as.png"}, -- 战争飞艇
        -- warDirector={title="warDirect_title",pic="play_enterIcon_warDirector.png"}, -- 战争指挥部
        -- aiTroops={title="aitroops_title",pic="play_enterIcon_aiTroops.png"}, -- AI部队
    if self.batchLotteryResult and next(self.batchLotteryResult) then
        local map = {
            warTale="memoirs", strategyCenter="strategy", dockRefit="dock", towerDefence="tower", airShip="airship", warDirector="warDirector", aiTroops="aitroop"
        }
        local sKey = map[systemType]
        if systemType and self.batchLotteryResult[sKey] then
            local moduleData = self.batchLotteryResult[sKey]
            local rd = moduleData.reward
            local rTitle = getlocal("playIntegrate_getRwd_"..systemType)

            -- 奖励
            local finalAward = {}
            local rewardTb = FormatItem(rd,nil,true)
            for k,v in pairs(rewardTb) do
                table.insert(finalAward,v)
            end
            -- ai部队
            if systemType == "aiTroops" then
                AITroopsFleetVoApi:updateVo(self.batchLotteryResult)

                if self.ai_makeExp and self.ai_makeExp > 0 then
                    local rd=aiTroopsCfg.produceProp[1].r
                    rd.at[1].exp=self.ai_makeExp
                    table.insert(finalAward,FormatItem(rd)[1])
                end

            elseif systemType == "airShip" then
                for k, v in pairs(rd) do
                    local temp = FormatItem(v)
                    for kk, vv in pairs(temp) do
                        table.insert(finalAward, vv)
                    end
                end
                local airShipData = moduleData.userairship 
                warAirShipVoApi:initData(airShipData)
            elseif systemType == "strategyCenter" then
                if moduleData.exp then
                    local cfg = strategyCenterVoApi:getStrategyCenterCfg()
                    local addNum = moduleData.exp
                    local rTb = FormatItem(cfg.strategy1.jcLvProp)
		            rTb[1].num = addNum
                    table.insert(finalAward, rTb[1])
                end
                if rd then
                    rTitle = getlocal("playIntegrate_getRwd_strategy1")
                else
                    rTitle = getlocal("playIntegrate_getRwd_strategy2")
                end
                if moduleData.strategy then
                    strategyCenterVoApi:initData(moduleData)
                end
            elseif systemType == "dockRefit" then
                if moduleData.dockRefit then
                    dockRefitVoApi:initData(moduleData.dockRefit)
                end
            elseif systemType == "warDirector" then
                warDirectorVoApi:initData(moduleData)
            end

            lotteryCallBack(rTitle,finalAward)
        else
            lotteryCallBack()
        end
    else
        lotteryCallBack()
    end
end
function playIntegrateDialog:getParam_strategy()
    local heroList = heroVoApi:getHeroList()
    
    local everydayHeroTb = strategyCenterVoApi:getHeroPool()
    if everydayHeroTb == nil then
        do return end
    end

    local openNum = strategyCenterVoApi:openExHeroListNum() + 1
    --清空已经选择的
    local tmpHeroList = strategyCenterVoApi:getSHeroList()

    local dic = {} --已经上阵的
    for kkkk, vvvv in pairs(tmpHeroList) do
        if next(vvvv) then
            for _, val in pairs(vvvv) do
                dic[val] = true
            end
        end
    end

    local recommend = { {}, {}, {} } --推荐里仍然可以选择的
    for index, arr in pairs(everydayHeroTb) do
        local subR = recommend[index]
        for __, vvv in pairs(arr) do
            if not dic[vvv] then
                subR[vvv] = true
            end
        end
    end

    local canDic = {} --这里是可以选择上阵将领
    for kkk, vvv in pairs(heroList) do
        if not dic[vvv.hid] then
            canDic[vvv.hid] = true
        end
    end
    for iii = 1, openNum do
        if tmpHeroList[iii] and next(tmpHeroList[iii]) then
            --这行已经上阵了
        else
            tmpHeroList[iii] = {}
            local heroInfo = tmpHeroList[iii]
            local subR = recommend[iii]
            for jjj = 1, 3 do --找三个最优将领
                for rHid, flag in pairs(subR) do
                    if flag and canDic[rHid] then
                        heroInfo[jjj] = rHid
                        canDic[rHid] = nil
                        subR[rHid] = nil
                        break
                    end
                end
            end
        end
    end

    --填空位
    for iii = 1, openNum do
        local heroInfo = tmpHeroList[iii]
        for jjj = 1, 3 do
            if not heroInfo[jjj] then
                for hid, flag in pairs(canDic) do
                    if flag then
                        heroInfo[jjj] = hid
                        canDic[hid] = nil
                        break
                    end
                end
            end
        end
    end

    for i, fruit in pairs(tmpHeroList) do -- 清空不成队伍的
        if SizeOfTable(fruit) < 3 then
            tmpHeroList[i] = {}
        end
    end
    return tmpHeroList
end

-- 批量抽奖领奖（很多个模块的抽奖、领奖整合到一起）
function playIntegrateDialog:getOtherAllReward(systemType, lotteryCallBack)
    local finalAward = {}
    local lotteryNum = 1

    -- 请求参数
    local heroTb -- 战略中心武将派遣
    local strategyStatue = strategyCenterVoApi:getHeroDispatchState()
    self.strategyRewardTb = {}
    if strategyStatue == 0 then
        heroTb = self:getParam_strategy()
        self.strategyRewardTb = strategyCenterVoApi:getHeroDispatchReward()
    end

    local function callBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            self.batchLotteryResult = sData.data or {}

            self:formatLotteryResult(systemType, lotteryCallBack)
        end
    end
    -- 战略中心需要派遣的武将数据
    socketHelper:collectfunc_lottery(callBack, heroTb)
end

-- 一键领取奖励 包含：刺激探宝、航海锦标赛任务、军旅宿舍出航、补给舰科技合成
function playIntegrateDialog:getReward_oneKey(lotteryCallBack,playType)
    -- 没开启
    if (playType == "tacLottery" and tacticalVoApi:isOpen() == false) or 
        (playType == "boatRace" and boatRaceVoApi:isOpen() == false) or 
        (playType == "dormitory" and dormitoryVoApi:checkSysOpen() == false) or
        (playType == "tenderTech" and tenderTechVoApi:checkOpen() == false) then

        lotteryCallBack()
        do return end
    end

    local finalAward = {}

    local function callBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local rewardTb = FormatItem(sData.data.reward,nil,true)
            for k,v in pairs(rewardTb) do
                table.insert(finalAward,v)
            end
        end
        lotteryCallBack(getlocal("playIntegrate_getRwd_"..playType),finalAward)
    end
    if playType == "tacLottery" then
        socketHelper:playIntegrate_tacLottery(callBack)
    elseif playType == "boatRace" then
        socketHelper:boatRaceTaskReward(callBack,nil,nil,nil,1)
    elseif playType == "dormitory" then
        socketHelper:dormitory_pqReward(nil,callBack,1)
    elseif playType == "tenderTech" then
        socketHelper:tenderTech_getReward(callBack, nil, 1)
    end  
end

--军事演习 开始扫荡
function playIntegrateDialog:raid_jsyx(raidCallBack)
    local limitLv=10
    if playerVoApi:getPlayerLevel()<limitLv then
        raidCallBack(getlocal("arena_limit",{limitLv}))
        do return end
    end

    local curNum=arenaVoApi:getAttack_count()--self.info.userarena.attack_count--已经使用次数
    local maxNum=arenaVoApi:getAttack_num()--self.info.userarena.attack_num--最大次数
    local lastTime=arenaVoApi:getCDTime()--self.info.userarena.cdtime_at-base.serverTime--等待时间
    local canUseNum=maxNum-curNum--当前可用次数

    local stateStr
    local stateNum=1
    if canUseNum>0 then
        if lastTime>0 then
            stateNum=4
            stateStr=getlocal("task_tab3_jsyx_lab2")--倒计时未结束
        else
            local num=0
            local tab = tankVoApi:getTanksTbByType(5)
            for k,v in pairs(tab) do
                if SizeOfTable(v)==0 then
                    num=num+1
                end
            end
            if num==6 then
                stateNum=1
                stateStr=getlocal("task_tab3_fb_lab14")--未设置部队
            else
                stateNum=3
            end
        end
    else
        local hasBuy = arenaVoApi:isCanBuyChallengeTimes()--true-- 是否还能购买挑战次数
        if hasBuy==true then
            stateNum=2--次数已经用完，购买
        else
            stateNum=1--今日次数已用尽
        end
    end

    local autoBuy = 0--是否自动购买次数
    local autoNum = 0--自动扫荡次数
    local dataKey="playarena@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    -- print("~~~~~~~~~~dataValue: ", dataValue, dataKey) 1__9,0,0
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            if valueArr[1] ~= "" then
                autoBuy = tonumber(valueArr[1])
            end
        end
        if dataArr[3] ~= "" then
            local valueArr = Split(dataArr[3],",")
            if valueArr[1] ~= "" then
                autoNum = tonumber(valueArr[1] or 1)
            end
        end
    end

    local attackList=arenaVoApi:getAttacklist()--self.info.userarena.attacklist
    if autoBuy == 1 and (stateNum == 3 or stateNum == 2) then
        local function callback(fn,data)
            local cresult,retTb=base:checkServerData(data)
            local reward
            local sweepnum = canUseNum
            if cresult==true then
                if retTb and retTb.data then
                    if retTb.data.sweepnum then
                        sweepnum = retTb.data.sweepnum
                    end
                    if retTb.data.reward then
                        reward =FormatItem(retTb.data.reward)
                    end
                    if retTb.data.preward then
                        local preward = FormatItem(retTb.data.preward)
                        if reward == nil then
                            reward = preward
                        else
                            local had
                            for k,v in pairs(preward) do
                                if v then
                                    had = false
                                    for k1,v1 in pairs(reward) do
                                        if v1 and v1.type == v.type and v1.key == v.key then
                                            v1.num = v1.num + v.num
                                            had = true
                                            break
                                        end
                                    end
                                    if had == false then
                                        table.insert(reward,v)
                                    end
                                end
                            end
                        end
                    end

                    if retTb.data.curgems then
                        playerVoApi:setValue("gems",tonumber(retTb.data.curgems))
                    end
                end
            end
            if raidCallBack then
                raidCallBack(getlocal("play_raid_result1",{sweepnum})..getlocal("raid_noReport_desc"),reward)
            end
        end
        socketHelper:playMilitaryBattle(attackList[5][1],autoNum*5,callback)
    elseif autoBuy == 0 and stateNum == 3 then
        local function callback(fn,data)
            local cresult,retTb=base:checkServerData(data)
            local reward
            local sweepnum = canUseNum
            if cresult==true then
                if retTb and retTb.data and retTb.data.reward then
                    sweepnum = SizeOfTable(retTb.data.reward)
                    local oneRe --单次扫荡的奖励
                    for k,v in pairs(retTb.data.reward) do
                        if v and v.r then
                            oneRe = FormatItem(v.r)
                            if reward == nil then
                                reward = oneRe
                            else
                                local had = false
                                for k1,v1 in pairs(oneRe) do
                                    if v1 and v1.num > 0 then
                                        had = false
                                        for k2,v2 in pairs(reward) do
                                            if v2 and v2.type == v1.type and v2.key == v1.key then
                                                reward[k1].num = reward[k1].num + v1.num
                                                had = true
                                                break
                                            end
                                        end
                                        if had == false then
                                            table.insert(reward,v1)
                                        end
                                    end
                                end
                            end
                        end
                    end

                    if retTb.data.preward then
                        local preward = FormatItem(retTb.data.preward)
                        if reward == nil then
                            reward = preward
                        else
                            local had
                            for k,v in pairs(preward) do
                                if v then
                                    had = false
                                    for k1,v1 in pairs(reward) do
                                        if v1 and v1.type == v.type and v1.key == v.key then
                                            v1.num = v1.num + v.num
                                            had = true
                                            break
                                        end
                                    end
                                    if had == false then
                                        table.insert(reward,v)
                                    end
                                end
                            end
                        end
                    end
                end

            end
            if raidCallBack then
                raidCallBack(getlocal("play_raid_result1",{canUseNum})..getlocal("raid_noReport_desc"),reward)
            end
        end
        socketHelper:militaryBattleMany(attackList[5][1],canUseNum,callback,true)
    else
        raidCallBack(stateStr)
    end
end

--远征军
function playIntegrateDialog:raid_yzj(raidCallBack)
    local expeditionOpenLv=base.expeditionOpenLv or 25
    if playerVoApi:getPlayerLevel()<expeditionOpenLv then
        raidCallBack(getlocal("expeditionNotEnough"))
        do return end
    end

    require "luascript/script/config/gameconfig/expeditionCfg"

    --是否可以扫荡，可以扫到第几关
    local isCan,canNum=false,0
    --当前点亮几颗星星
    local acount = expeditionVoApi:getAcount()
    --新版扫荡可以扫到第几关
    local canCN=expeditionVoApi:getRaidgrade()
    --当前第几关
    local curCN=expeditionVoApi:getEid()
    --是否通关了
    local isWin=expeditionVoApi:getWin()
    if isWin or acount<expeditionCfg.acount  then
        if curCN and canCN and curCN<canCN then
            isCan = true
            canNum = canCN
        end
    else
        isCan = true
        canNum=expeditionVoApi:getChallengeNum()
    end

    if isCan == false and expeditionVoApi:getLeftNum()<1 then
        raidCallBack()
        do return end
    end

    local autoBuy = 0--是否自动重置扫荡次数
    local dataKey="playexpedition@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            if valueArr[1] ~= "" then
                autoBuy = tonumber(valueArr[1])
            end
        end
    end
    if autoBuy == 1 then
        local count = expeditionVoApi:getRfc()
        local function reCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            local reward
            local num1,num2 = 0,0--扫荡{1}个据点，重置{2}次
            if ret==true and sData.data then
                if sData.data.reward then
                    reward=FormatItem(sData.data.reward)
                    for k,v in pairs(reward) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                    end
                end
                if sData.data.sweepnum then
                    num1 = sData.data.sweepnum
                end

                if sData.data.resetnum then
                    num2 = sData.data.resetnum
                end
                if sData.data.curgems then
                    playerVoApi:setValue("gems",tonumber(sData.data.curgems))
                end

                if sData.data.p then--远征获得的积分
                    if reward then
                        table.insert(reward,FormatItem({n={p=sData.data.p}})[1])
                    else
                        reward = FormatItem({n={p=sData.data.p}})
                    end
                end
            end
            if num1 + num2 > 0 then
                raidCallBack(getlocal("play_raid_result2",{num1,num2}),reward)
            else
                raidCallBack()
            end
        end
        socketHelper:playExpeditionBattle(reCallback)
        do return end
    elseif isCan == true then
        local function reCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            local reward
            local num1,num2 = canNum,0--扫荡{1}个据点，重置{2}次
            if ret==true and sData.data and sData.data.reward then
                reward=FormatItem(sData.data.reward)
                for k,v in pairs(reward) do
                    G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                end
                if sData.data.p then--远征获得的积分
                    if reward then
                        table.insert(reward,FormatItem({n={p=sData.data.p}})[1])
                    else
                        reward = FormatItem({n={p=sData.data.p}})
                    end
                end
            end
            raidCallBack(getlocal("play_raid_result2",{num1,num2}),reward)
        end
        socketHelper:user_expedraid(reCallback)
        do return end
    end
    raidCallBack(stateStr)
end

--补给线
function playIntegrateDialog:raid_bjx(raidCallBack)
    -- print("~~~~~~~补给线扫荡")
    if playerVoApi:getPlayerLevel()<accessoryCfg.accessoryUnlockLv then
        raidCallBack(getlocal("elite_challenge_unlock_level",{accessoryCfg.accessoryUnlockLv}))
        do return end
    end

    local autoReset = 0--是否自动重置继续扫荡
    local autoBuy = 0--体力不足是否自动购买

    local startNum=0
    local endNum=0

    local dataKey="playaccessory@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            if valueArr[1] ~= "" then
                autoReset = tonumber(valueArr[1])
            end
            if valueArr[2] ~= "" then
                autoBuy = tonumber(valueArr[2])
            end
        end

        if dataArr[3] ~= "" then
            local valueArr = Split(dataArr[3],",")
            if valueArr[1] ~= "" then
                startNum = tonumber(valueArr[1])
            end
            if valueArr[2] ~= "" then
                endNum = tonumber(valueArr[2])
            end
        end
    end

    if startNum == 0 or endNum == 0 then
        local len=SizeOfTable(accessoryVoApi:getECCfg())
        local minIndex,maxIndex
        for ii=1,len do
            local cstNum=accessoryVoApi:canAttack(ii)
            if cstNum~=4 then
                if self.info.echallenge and self.info.echallenge.echallenge and self.info.echallenge.echallenge.info and self.info.echallenge.echallenge.info[ii] and self.info.echallenge.echallenge.info[ii]==3 then
                    if minIndex == nil then
                        minIndex = ii
                    end
                    if maxIndex == nil or maxIndex < ii then
                        maxIndex = ii
                    end
                end
            end
        end
        if startNum == 0 and minIndex then
            startNum = minIndex
        end

        if endNum == 0 and maxIndex then
            endNum = maxIndex
        end
    end
    if startNum == 0 or endNum == 0 then
        raidCallBack()
        do return end
    end

    local stateStr=""
    --是否能扫荡关卡 0：可以，1：vip等级不够，2：没有剩余的3星关卡(3星关卡已全部被击杀)，3：仓库不足，4：能量不足
    local stateNum,needVipLevel=accessoryVoApi:canRaid()
    if stateNum==1 then
        stateStr=getlocal("task_tab3_fb_lab11",{needVipLevel})
    elseif stateNum==2 then
        -- stateStr=getlocal("task_tab3_bjx_lab1")--"无可扫关卡"
    elseif stateNum==3 then
        stateStr=getlocal("task_tab3_bjx_lab2")
    elseif stateNum==4 then
        stateStr=getlocal("backstage2001")
    end
    
    --3星关卡全部被击杀且当前没有可重置次数
    if stateNum == 2 and accessoryVoApi:getLeftResetNum() <= 0 then
        raidCallBack()
        do return end
    end

    if autoReset == 1 or autoBuy == 1 then
        if stateNum == 0 or (stateNum == 4 and autoBuy == 1) or (stateNum==2 and autoReset==1) then
            --扫荡
            local function raidBackFun(fn,data)
                local ret,sData=base:checkServerData(data)
                local num1,num2 = 0,0
                local reward
                if ret==true then
                    if sData and sData.data then
                        if sData.data.sweepnum then
                            num1 = sData.data.sweepnum
                        end
                        if sData.data.resetnum then
                            num2 = sData.data.resetnum
                        end
                        if sData.data.reward then
                            reward = FormatItem(sData.data.reward)
                            for k,v in pairs(reward) do
                                G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                            end
                        end
                        if sData.data.curgems then
                            playerVoApi:setValue("gems",tonumber(sData.data.curgems))
                        end
                        if chapterTaskVoApi then
                            chapterTaskVoApi:addTaskProgressByType("jq16",num1)
                        end
                    end
                end
                raidCallBack(getlocal("play_raid_result3",{num1,num2}),reward)
            end
            socketHelper:playAccessoryBattle(autoReset,autoBuy,startNum,endNum,raidBackFun)
            do return end
        end
    elseif stateNum == 0 then
        --扫荡
        local function raidBackFun(fn,data)
            local ret,sData=base:checkServerData(data)
            local num1,num2 = 0,0
            local reward
            if ret==true then
                if sData.data and sData.data.echallengeraid and sData.data.echallengeraid.report then
                    local raidReward=sData.data.echallengeraid.report
                    if raidReward and SizeOfTable(raidReward)==1 then
                        for k,v in pairs(raidReward) do
                            if tonumber(v) and tonumber(v)<0 then
                                raidCallBack(getlocal("accessory_bag_full"),nil)
                                do return end
                            end
                        end
                    end

                    local rewardTab,eIsEnough,isFull=accessoryVoApi:raidUpdate(raidReward)
                    num1 = SizeOfTable(rewardTab)
                    for k,v in pairs(rewardTab) do
                        if v and v.awardTab then
                            if reward == nil then
                                reward = v.awardTab
                            else
                                local had = false
                                for m,n in pairs(v.awardTab) do
                                    if n and n.num > 0 then
                                        had = false
                                        for k2,v2 in pairs(reward) do
                                            if v2 and v2.type == n.type and v2.key == n.key then
                                                had = true
                                                reward[k2].num = reward[k2].num + n.num
                                                break
                                            end
                                        end
                                        if had == false then
                                            table.insert(reward,n)
                                        end
                                    end
                                end
                            end
                        end
                    end
                    --添加配件和碎片、原材料
                    if sData.data and sData.data.echallengeraid and sData.data.echallengeraid.reward then
                        local accessory=sData.data.echallengeraid.reward
                        accessoryVoApi:addNewData(accessory)
                    end
                    if chapterTaskVoApi then
                        chapterTaskVoApi:addTaskProgressByType("jq16",num1)
                    end
                end
            end
            raidCallBack(getlocal("play_raid_result3",{num1,num2}),reward)
        end
        socketHelper:user_echallengeraid(startNum,endNum,raidBackFun)
        do return end
    end
    raidCallBack(stateStr)
end

function playIntegrateDialog:raid_fb(raidCallBack)
    -- print("~~~~~~~~关卡扫荡~~~~~~~~")
    if playerVoApi:getVipLevel()<3 then
        raidCallBack(getlocal("challenge_raid_VipLimit",{3}),nil)
        do return end 
    end

    local autoBuy = 0--体力不足是否自动购买
    local zNum=0
    local gNum=0
    local raidNum = 0
    local dataKey="playchallenge@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            if valueArr[1] ~= "" then
                autoBuy = tonumber(valueArr[1])
            end
        end
        if dataArr[3] ~= "" then
            local valueArr = Split(dataArr[3],",")
            if valueArr[1] ~= "" then
                zNum = tonumber(valueArr[1])
            end
            if valueArr[2] ~= "" then
                gNum = tonumber(valueArr[2])
            end
            if valueArr[3] ~= "" then
                raidNum = tonumber(valueArr[3])
            end
        end
    end

    if zNum == 0 then
        zNum = 1
    end

    if gNum == 0 then
        gNum = 1
    end

    local zHasNum=checkPointVoApi:getChapterNum()
    local stid=(zNum-1)*zHasNum+gNum
    -- print("~~~~~~~~~stid: ", stid, zNum, gNum)

    local maxStarNum = 3
    local starNumber = self.info.challenge[stid] or 0
    if starNumber < maxStarNum then
        raidCallBack(getlocal("play_raid_error1",{maxStarNum}),nil)
        do return end
    end

    local currentEnery = playerVoApi:getEnergy()

    -- 关卡扫荡： 
    -- 若勾选自动购买体力，则扫荡次数=所选扫荡次数
    -- 若不勾选，则扫荡次数=math.min(当前可扫荡次数,所选扫荡次数)
    local raidNumCfg = G_clone(self.raidNumCfg)
    raidNumCfg[SizeOfTable(raidNumCfg)] = currentEnery
    if raidNum == 0 then
        raidNum = 1--默认扫荡5次
    end
    local times = raidNumCfg[raidNum]
    if autoBuy == 0 then
        times = math.min(times,currentEnery)
        if times == 0 then
            raidCallBack(getlocal("backstage2001"),nil)
            do return end
        end
    end

    local t1={defender=stid, num=times,}
    
    if autoBuy == 1 then
        t1.b = 1
        local function serverResponse(fn,data)
            local cresult,sData=base:checkServerData(data)
            local reward
            local sweepnum = 0
            if cresult==true and sData.data then
                if sData.data.sweepnum then
                    sweepnum = sData.data.sweepnum
                end
                if sData.data.reward then
                    reward = FormatItem(sData.data.reward)
                    if reward then
                        for k1,v1 in pairs(reward) do
                            -- 海兵经验需要特殊处理
                            if v1.type=="am" and v1.key=="exp" then
                                G_addPlayerAward(v1.type,v1.key,v1.id,v1.num)
                            end
                        end
                    end
                    if sData.data.curgems then
                        playerVoApi:setValue("gems",tonumber(sData.data.curgems))
                    end
                end
            end
            if sweepnum > 0 then
                raidCallBack(getlocal("play_raid_result1",{sweepnum}),reward)
            else
                raidCallBack()
            end
        end
        socketHelper:playChallengeBattle(t1,serverResponse)
    else
        local function serverResponse(fn,data)
            local cresult,sData=base:checkServerData(data)
            local reward
            local sweepnum = 0
            if cresult==true and sData.data and sData.data.reports then
                local rewardTab = sData.data.reports
                if rewardTab then
                    sweepnum = SizeOfTable(rewardTab)
                    for k,v in pairs(rewardTab) do
                        if v and v.r then
                            if type(v.r) == "table" then
                                local awardTab=FormatItem(v.r)
                                for k1,v1 in pairs(awardTab) do
                                    -- 海兵经验需要特殊处理
                                    if v1.type=="am" and v1.key=="exp" then
                                        G_addPlayerAward(v1.type,v1.key,v1.id,v1.num)
                                    end
                                end

                                if v.acaward and type(v.acaward)=="table" then
                                    for kk,vv in pairs(v.acaward) do
                                        local typeAndKey = Split(kk,"_")
                                        if typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "zongzizuozhan" then
                                            local mKey = typeAndKey[2]
                                            if mKey == "z1" or mKey == "z2" or mKey == "z3" or mKey == "z4" then
                                                local acDragonBFVo = activityVoApi:getActivityVo("zongzizuozhan")
                                                if acDragonBFVo ~= nil and activityVoApi:isStart(acDragonBFVo) == true then
                                                    table.insert(awardTab,{name=getlocal("activity_dragonBF_"..mKey),num=tonumber(vv),pic="acDragonBF_"..mKey..".png",desc="activity_dragonBF_"..mKey,type="zongzizuozhan",index=SizeOfTable(awardTab)+1})
                                                end
                                            end
                                        elseif acAutumnCarnivalVoApi then
                                            local cfg = acAutumnCarnivalVoApi:getGiftCfgForShow()
                                            if cfg then
                                                local acCfg = cfg[kk]
                                                if acCfg then
                                                    table.insert(awardTab,{name=getlocal(acCfg.name),num=vv,pic=acCfg.icon,desc=acCfg.des,id=nil,type=nil,index=SizeOfTable(awardTab)+1,key=nil,eType=nil,equipId=nil})
                                                end
                                            end
                                        end
                                    end
                                end

                                if v.acaward and v.acaward.egg2 then
                                    table.insert(awardTab,{name=getlocal("activity_searchEasterEgg_egg2"),num=v.acaward.egg2,pic="searchEasterEgg2.png",desc=getlocal("activity_searchEasterEgg_egg2"),type="egg",index=SizeOfTable(awardTab)+1})
                                end

                                if reward == nil then
                                    reward = awardTab
                                else
                                    local had = false
                                    for k1,v1 in pairs(awardTab) do
                                        had = false
                                        for k2,v2 in pairs(reward) do
                                            if v1.type==v2.type and v1.key==v2.key then
                                                reward[k2].num = reward[k2].num + v1.num
                                                had = true
                                                break
                                            end
                                        end
                                        if had == false then
                                            table.insert(reward,v1)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if sweepnum > 0 then
                raidCallBack(getlocal("play_raid_result1",{sweepnum}),reward)
            else
                raidCallBack()
            end
        end
        socketHelper:challageRaid(t1,serverResponse)
    end
end

function playIntegrateDialog:raid_jqzy(raidCallBack)
    -- print("~~~~~~~~剧情战役扫荡~~~~~~~~")
    if playerVoApi:getVipLevel()<3 then
        raidCallBack(getlocal("challenge_raid_VipLimit",{3}),nil)
        do return end 
    end
    
    local autoBuyTime = 0--自动购买挑战次数
    local autoBuyEnery = 0--是否自动购买体力
    local repairType = 0--修理方式
    local zNum=0
    local gNum=0
    local dataKey="playelite@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            if valueArr[1] ~= "" then
                autoBuyTime = tonumber(valueArr[1])
            end
            if valueArr[2] ~= "" then
                autoBuyEnery = tonumber(valueArr[2])
            end
        end

        if dataArr[2] ~= "" then
            repairType = tonumber(dataArr[2])
        end

        if dataArr[3] ~= "" then
            local valueArr = Split(dataArr[3],",")
            if valueArr[1] ~= "" then
                zNum = tonumber(valueArr[1])
            end
            if valueArr[2] ~= "" then
                gNum = tonumber(valueArr[2])
            end
        end
    end

    if zNum == 0 or gNum == 0 then
        zNum = 1
        gNum = 1
    end
    
    local cpInfo=elitePointVoApi:getUnlockChapterVo()
    local checkCanRaidFlag = false
    -- if cpInfo[zNum] == nil or cpInfo[zNum] and cpInfo[zNum].chapterTab and cpInfo[zNum].chapterTab[gNum] and cpInfo[zNum].chapterTab[gNum].starNum < 3 then
    if cpInfo[zNum] == nil then
        checkCanRaidFlag = true
    elseif  cpInfo[zNum] and cpInfo[zNum].chapterTab then
        if cpInfo[zNum].chapterTab[gNum] == nil then
            checkCanRaidFlag = true
        elseif cpInfo[zNum].chapterTab[gNum].starNum < 3 then
            checkCanRaidFlag = true
        end
    end
    if checkCanRaidFlag == true then
        raidCallBack(getlocal("play_raid_error1",{3}),nil)
        do return end
    end

    local chapterCfg = elitePointVoApi:getCfgBySid(zNum)
    -- 所有小关卡的列表
    local checkPointList = Split(chapterCfg.checkPointList,",")
    local stid=tonumber(checkPointList[tonumber(gNum)])-10000

    local currentEnery = playerVoApi:getEnergy()
    local needEnergy = 2
    local canRaidNum = 0
    require "luascript/script/config/gameconfig/elitePointCfg"
    if elitePointCfg and elitePointCfg.commonCfg and elitePointCfg.commonCfg.consumeEnergy then
        needEnergy = elitePointCfg.commonCfg.consumeEnergy
    end

    if currentEnery > 0 then
        canRaidNum = math.floor(currentEnery/needEnergy)
    end

    --剩余攻击次数
    local raidNum = elitePointVoApi:getEliteBattleNum()

    -- 剧情副本扫荡： 
    -- 若勾选自动购买挑战次数或自动购买体力，则扫荡次数就是玩家所选扫荡次数，
    -- 若勾选自动购买体力，则扫荡次数就是玩家所选扫荡次数，
    -- 若勾选自动购买挑战次数，则扫荡次数就是玩家所选扫荡次数，
    -- 若都不勾选，则扫荡次数=math.min(剩余攻击次数，体力可攻击次数)
    local times
    if autoBuyTime == 1 and autoBuyEnery == 1 then
        if playerVoApi:getGems() <= 0 then
            raidCallBack()
            do return end
        end
    else
        if autoBuyTime == 0 and autoBuyEnery == 0 then
            times = math.min(raidNum,canRaidNum)
        elseif autoBuyTime == 1 and autoBuyEnery == 0 then
            times = canRaidNum
        elseif autoBuyTime == 0 and autoBuyEnery == 1 then
            times = raidNum
        end
        if times == 0 then
            raidCallBack()
            do return end
        end
    end

    local t1={defender=stid}

    if autoBuyTime == 1 or autoBuyEnery == 1 then
        t1.r = autoBuyTime
        t1.b = autoBuyEnery
        local function serverResponse(fn,data)
            local cresult,sData=base:checkServerData(data)
            local reward
            local sweepnum = 0
            if cresult==true and sData.data then
                if sData.data.sweepnum then
                    sweepnum = sData.data.sweepnum
                end
                if sData.data.reward then
                    reward = FormatItem(sData.data.reward)
                    if reward then
                        for k1,v1 in pairs(reward) do
                            -- 海兵经验需要特殊处理
                            if v1.type=="am" and v1.key=="exp" then
                                G_addPlayerAward(v1.type,v1.key,v1.id,v1.num)
                            end
                        end
                    end
                end
                if sData.data.curgems then
                    playerVoApi:setValue("gems",tonumber(sData.data.curgems))
                end
            end
            if sweepnum > 0 then
                raidCallBack(getlocal("play_raid_result1",{sweepnum}),reward)
            else
                raidCallBack()
            end
        end
        socketHelper:playEliteBattle(t1,serverResponse)
    else
        t1.num = times      
        local function serverResponse(fn,data)
            local cresult,sData=base:checkServerData(data)
            local reward
            local sweepnum = 0
            if cresult==true and sData.data and sData.data.reports then
                local rewardTab = sData.data.reports
                if rewardTab then
                    sweepnum = SizeOfTable(rewardTab)
                    for k,v in pairs(rewardTab) do
                        if v and v.r then
                            if type(v.r) == "table" then
                                local awardTab=FormatItem(v.r)
                                for k1,v1 in pairs(awardTab) do
                                    -- 海兵经验需要特殊处理
                                    if v1.type=="am" and v1.key=="exp" then
                                        G_addPlayerAward(v1.type,v1.key,v1.id,v1.num)
                                    end
                                end

                                if v.acaward and type(v.acaward)=="table" then
                                    for kk,vv in pairs(v.acaward) do
                                        local typeAndKey = Split(kk,"_")
                                        if typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "zongzizuozhan" then
                                            local mKey = typeAndKey[2]
                                            if mKey == "z1" or mKey == "z2" or mKey == "z3" or mKey == "z4" then
                                                local acDragonBFVo = activityVoApi:getActivityVo("zongzizuozhan")
                                                if acDragonBFVo ~= nil and activityVoApi:isStart(acDragonBFVo) == true then
                                                    table.insert(awardTab,{name=getlocal("activity_dragonBF_"..mKey),num=tonumber(vv),pic="acDragonBF_"..mKey..".png",desc="activity_dragonBF_"..mKey,type="zongzizuozhan",index=SizeOfTable(awardTab)+1})
                                                end
                                            end
                                        elseif acAutumnCarnivalVoApi then
                                            local cfg = acAutumnCarnivalVoApi:getGiftCfgForShow()
                                            if cfg then
                                                local acCfg = cfg[kk]
                                                if acCfg then
                                                    table.insert(awardTab,{name=getlocal(acCfg.name),num=vv,pic=acCfg.icon,desc=acCfg.des,id=nil,type=nil,index=SizeOfTable(awardTab)+1,key=nil,eType=nil,equipId=nil})
                                                end
                                            end
                                        end
                                    end
                                end

                                if v.acaward and v.acaward.egg2 then
                                    table.insert(awardTab,{name=getlocal("activity_searchEasterEgg_egg2"),num=v.acaward.egg2,pic="searchEasterEgg2.png",desc=getlocal("activity_searchEasterEgg_egg2"),type="egg",index=SizeOfTable(awardTab)+1})
                                end

                                if reward == nil then
                                    reward = awardTab
                                else
                                    local had = false
                                    for k1,v1 in pairs(awardTab) do
                                        had = false
                                        for k2,v2 in pairs(reward) do
                                            if v1.type==v2.type and v1.key==v2.key then
                                                reward[k2].num = reward[k2].num + v1.num
                                                had = true
                                                break
                                            end
                                        end
                                        if had == false then
                                            table.insert(reward,v1)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if sweepnum > 0 then
                raidCallBack(getlocal("play_raid_result1",{sweepnum}),reward)
            else
                raidCallBack()
            end
        end
        socketHelper:schallageRaid(t1,serverResponse)
    end
end

function playIntegrateDialog:raid_zbts(raidCallBack)
    -- print("~~~~~~~~装备探索扫荡扫荡~~~~~~~~")
    if playerVoApi:getVipLevel()<3 then
        raidCallBack(getlocal("challenge_raid_VipLimit",{3}),nil)
        do return end 
    end

    local autoReset = 0--体力不足是否自动购买
    local autoBuy = 0
    local repairType = 0--修理方式
    local zNum=0
    local gNum=0
    local dataKey="playexplore@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            if valueArr[1] ~= "" then
                autoReset = tonumber(valueArr[1])
            end
            if valueArr[2] ~= "" then
                autoBuy = tonumber(valueArr[2])
            end
        end

        if dataArr[2] ~= "" then
            repairType = tonumber(dataArr[2])
        end

        if dataArr[3] ~= "" then
            local valueArr = Split(dataArr[3],",")
            if valueArr[1] ~= "" then
                zNum = tonumber(valueArr[1])
            end
            if valueArr[2] ~= "" then
                gNum = tonumber(valueArr[2])
            end
        end
    end
    
    if zNum == 0 or gNum == 0 then
        zNum = 1
        gNum = 1
    end

    local heroEquipExploreId=heroEquipChallengeVoApi:getPointIdByChapterIdAndIndex(zNum,gNum)
    local maxStarNum= heroEquipChallengeVoApi:getPointMaxStarNum()
    local starNumber = self.info.challenge2[heroEquipExploreId] or 0
    if starNumber < maxStarNum then
        raidCallBack(getlocal("play_raid_error1",{maxStarNum}),nil)
        do return end
    end

    local curNum,maxNum = heroEquipChallengeVoApi:getPointAttackNum(zNum,gNum)

    local currentEnery = playerVoApi:getEnergy()
    local needEnergy = 2
    local canRaidNum = 0--能量最多可扫荡次数
    if hChallengeCfg and hChallengeCfg.useEnergy then
        needEnergy = hChallengeCfg.useEnergy
    end

    if currentEnery > 0 then
        canRaidNum = math.floor(currentEnery/needEnergy)
    end

    if canRaidNum == 0 and autoReset == 0 then
        raidCallBack(getlocal("backstage2001"),nil)
        do return end
    end

    -- 装备探索扫荡： 
    -- 若勾选自动重置和自动购买体力，则扫荡次数就是一直扫荡至重置次数达上限或体力购买达上限，
    -- 若只勾选自动重置，则扫荡次数=体力完全消耗可扫荡的次数，
    -- 若只勾选自动购买体力，则扫荡次数=当前关卡剩余可扫荡次数。
    -- 若都不勾选，则扫荡次数=math.min(剩余可扫荡次数，体力可扫荡次数)
    
    local times
    if autoReset == 1 and autoBuy == 1 then
        times = 0--后端计算
    else
        if autoReset == 1 and autoBuy == 0 then
            times = canRaidNum--体力消耗完为止
        elseif autoReset == 0 and autoBuy == 1 then
            times = curNum
        else
            times = math.min(curNum,canRaidNum)
        end
        if times == 0 then
            raidCallBack()
            do return end
        end
    end
    
    local t1={sid=heroEquipExploreId,num=times}                    
    if autoReset == 1 or autoBuy == 1 then
        t1.r = autoReset
        t1.b = autoBuy
        local function serverResponse(fn,data)
            local cresult,sData=base:checkServerData(data)
            local reward
            local sweepnum = 0
            local resetnum = 0
            if cresult==true and sData.data then
                if sData.data.sweepnum then
                    sweepnum = sData.data.sweepnum
                end
                if sData.data.resetnum then
                    resetnum = sData.data.resetnum
                end
                if sData and sData.data and sData.data.hchallenge then
                    heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                end
                if sData and sData.data and sData.data.equip then
                    heroEquipVoApi:formatData(sData.data.equip)
                end
                if sData.data.reward then
                    reward = FormatItem(sData.data.reward)
                    if reward then
                        for k1,v1 in pairs(reward) do
                            local addBag = false
                            -- 海兵经验需要特殊处理
                            if v1.type=="am" and v1.key=="exp" then
                                addBag = true
                            elseif v1.type == "f" then
                                addBag = true
                            end
                            if addBag == true then
                                G_addPlayerAward(v1.type,v1.key,v1.id,v1.num)
                            end
                        end
                    end
                end
                if sData.data.curgems then
                    playerVoApi:setValue("gems",tonumber(sData.data.curgems))
                end
            end
            if sweepnum > 0 then
                raidCallBack(getlocal("play_raid_result3",{sweepnum,resetnum}),reward)
            else
                raidCallBack()
            end
        end
        socketHelper:playExploreBattle(t1,serverResponse)
    else  
        local function serverResponse(fn,data)
            local cresult,sData=base:checkServerData(data)
            local reward
            local sweepnum = 0
            if cresult==true and sData.data and sData.data.reports then
                local rewardTab = sData.data.reports

                if sData and sData.data and sData.data.hchallenge then
                    heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                end
                if sData and sData.data and sData.data.equip then
                    heroEquipVoApi:formatData(sData.data.equip)
                end
                if rewardTab then
                    sweepnum = SizeOfTable(rewardTab)
                    for k,v in pairs(rewardTab) do
                        if v and v.r then
                            if type(v.r) == "table" then
                                local awardTab=FormatItem(v.r)
                                for k1,v1 in pairs(awardTab) do
                                    local addBag = false
                                    -- 海兵经验需要特殊处理
                                    if v1.type=="am" and v1.key=="exp" then
                                        addBag = true
                                    elseif v1.type == "f" then
                                        addBag = true
                                    end
                                    if addBag == true then
                                        G_addPlayerAward(v1.type,v1.key,v1.id,v1.num)
                                    end
                                end

                                if v.acaward and type(v.acaward)=="table" then
                                    for kk,vv in pairs(v.acaward) do
                                        local typeAndKey = Split(kk,"_")
                                        if typeAndKey and SizeOfTable(typeAndKey) == 2 and typeAndKey[1] == "zongzizuozhan" then
                                            local mKey = typeAndKey[2]
                                            if mKey == "z1" or mKey == "z2" or mKey == "z3" or mKey == "z4" then
                                                local acDragonBFVo = activityVoApi:getActivityVo("zongzizuozhan")
                                                if acDragonBFVo ~= nil and activityVoApi:isStart(acDragonBFVo) == true then
                                                    table.insert(awardTab,{name=getlocal("activity_dragonBF_"..mKey),num=tonumber(vv),pic="acDragonBF_"..mKey..".png",desc="activity_dragonBF_"..mKey,type="zongzizuozhan",index=SizeOfTable(awardTab)+1})
                                                end
                                            end
                                        elseif acAutumnCarnivalVoApi then
                                            local cfg = acAutumnCarnivalVoApi:getGiftCfgForShow()
                                            if cfg then
                                                local acCfg = cfg[kk]
                                                if acCfg then
                                                    table.insert(awardTab,{name=getlocal(acCfg.name),num=vv,pic=acCfg.icon,desc=acCfg.des,id=nil,type=nil,index=SizeOfTable(awardTab)+1,key=nil,eType=nil,equipId=nil})
                                                end
                                            end
                                        end
                                    end
                                end

                                if v.acaward and v.acaward.egg2 then
                                    table.insert(awardTab,{name=getlocal("activity_searchEasterEgg_egg2"),num=v.acaward.egg2,pic="searchEasterEgg2.png",desc=getlocal("activity_searchEasterEgg_egg2"),type="egg",index=SizeOfTable(awardTab)+1})
                                end

                                if reward == nil then
                                    reward = awardTab
                                else
                                    local had = false
                                    for k1,v1 in pairs(awardTab) do
                                        had = false
                                        for k2,v2 in pairs(reward) do
                                            if v1.type==v2.type and v1.key==v2.key then
                                                reward[k2].num = reward[k2].num + v1.num
                                                had = true
                                                break
                                            end
                                        end
                                        if had == false then
                                            table.insert(reward,v1)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if sweepnum > 0 then
                raidCallBack(getlocal("play_raid_result1",{sweepnum}),reward)
            else
                raidCallBack()
            end
        end
        socketHelper:equipMultiplebattle(t1,serverResponse)
    end
end

function playIntegrateDialog:raid_hzxt(raidCallBack)
    print("~~~~~~~~徽章副本扫荡~~~~~~~~")
    if base.medalSwitch==0 then
        raidCallBack()
        do return end
    end

    local permitLevel = medalVoApi:getPermitLevel()
    if playerVoApi:getPlayerLevel()<permitLevel then
        raidCallBack(getlocal("elite_challenge_unlock_level",{permitLevel}),nil)
        do return end 
    end

    local autoBuy = 0
    local repairType = 0--修理方式
    local gNum=0
    local raidNum = 0
    local dataKey="playmedal@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            if valueArr[1] ~= "" then
                autoBuy = tonumber(valueArr[1])
            end
        end

        if dataArr[2] ~= "" then
            repairType = tonumber(dataArr[2])
        end

        if dataArr[3] ~= "" then
            local valueArr = Split(dataArr[3],",")
            if valueArr[1] ~= "" then
                gNum = tonumber(valueArr[1])
            end
            if valueArr[2] ~= "" then
                raidNum = tonumber(valueArr[2])
            end
        end
    end

    local chapterIndex = medalVoApi:getFuBenActiveChapterIndex()
    local chapterCfg = medalVoApi:getFubenCfgByIndex(chapterIndex,0)
    local needPassNum = medalVoApi:getFuBenRaidNeedPassNum()
    local passNum
    local maxIndex = 0--最大解锁关卡
    for i=1,SizeOfTable(chapterCfg) do
        passNum = medalVoApi:getFuBenPassNum(chapterIndex,i)
        if passNum >= needPassNum then
            maxIndex = i
        end
    end
    if maxIndex == 0 then--没有可扫荡关卡
        raidCallBack()
        do return end
    end

    local curNum = medalVoApi:getLeftFuBenNum()
    if autoBuy == 0 and curNum == 0 then
        raidCallBack()
        do return end
    end

    if gNum < 1 or gNum > maxIndex then
        gNum = maxIndex
    end

    -- 徽章副本扫荡： 
    -- 若勾选自动购买挑战次数，则扫荡次数=所选扫荡次数
    -- 若不勾选，则扫荡次数=math.min(当前可扫荡次数,所选扫荡次数)
    local raidNumCfg = G_clone(self.raidNumCfg)
    raidNumCfg[SizeOfTable(raidNumCfg)] = curNum--curNum代表扫荡所有次数
    if raidNum==0 then
        raidNum=1--默认选择扫荡5次
    end
    local times = raidNumCfg[raidNum]
    if autoBuy == 0 then
        times = math.min(times,curNum)
    end

    --params: action 次数  sid 关卡id  repair 修复类型 equip 超级装备id hero将领 fleetinfo舰队信息
    local t1 = {cid="c"..chapterIndex, defender=gNum, num=times}
    if autoBuy == 1 then
        local hasBuyNum = medalVoApi:getBuyNum()
        local canBuyNum = medalVoApi:getFuBenMaxBuyNum()
        if (canBuyNum-hasBuyNum)>0 then -- 可以购买
            t1.r = 1
            local function serverResponse(fn,data)
                local cresult,sData=base:checkServerData(data)
                local reward
                local sweepnum = 0
                local resetnum = 0
                if cresult==true and sData.data then
                    if sData.data.sweepnum then
                        sweepnum = sData.data.sweepnum
                    end
                    if sData.data.resetnum then
                        resetnum = sData.data.resetnum
                    end
                    if sData.data.reward then
                        reward = FormatItem(sData.data.reward)
                        for k,v in pairs(reward) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                        end
                    end
                    if sData.data.curgems then
                        playerVoApi:setValue("gems",tonumber(sData.data.curgems))
                    end
                end
                if sweepnum > 0 then
                    raidCallBack(getlocal("play_raid_result4",{sweepnum,resetnum}),reward)
                else
                    raidCallBack()
                end
            end
            socketHelper:playMedalBattle(t1,serverResponse)
        else
            raidCallBack()
        end
    else  
        local function serverResponse(fn,data)
            local cresult,sData=base:checkServerData(data)
            local reward
            local sweepnum = 0
            if cresult==true and sData and sData.data and sData.data.report then
                local rewardTab = sData.data.report
                if rewardTab and SizeOfTable(rewardTab)>0 then
                    for k,v in pairs(rewardTab) do
                        if v and v.r and type(v.r) == "table"  then
                            sweepnum = sweepnum + 1
                            local awardTab=FormatItem(v.r)
                            if reward == nil then
                                reward = awardTab
                            else
                                local had = false
                                for k1,v1 in pairs(awardTab) do
                                    if v1 and v1.num > 0 then
                                        had = false
                                        for k2,v2 in pairs(reward) do
                                            if v2 and v2.type == v1.type and v2.key == v1.key then
                                                reward[k2].num = reward[k2].num + v1.num
                                                had = true
                                                break
                                            end
                                        end
                                        if had == false then
                                            table.insert(reward,v1)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
            if sweepnum > 0 then
                raidCallBack(getlocal("play_raid_result1",{sweepnum}),reward)
            else
                raidCallBack()
            end
        end
        socketHelper:medalStartRaid(t1,serverResponse)
    end
end

--异能塔扫荡
function playIntegrateDialog:raid_ynt(raidCallBack)
    -- 等级不足
    if playerVoApi:getPlayerLevel() < alienArmsVoApi:getPermitLevel() then
        raidCallBack(getlocal("joinNeedLv",{alienArmsVoApi:getPermitLevel()}))
        do return end
    end
    -- 维护中
    local checkFlag = alienArmsVoApi:checkCanFight()
    if checkFlag==false then
        raidCallBack(getlocal("alienTower_fightClose_prompt"))
        do return end
    end
    --挑战次数不足
    local canLoseTimes = alienArmsVoApi:getCanLoseTimes()<0 and 0 or alienArmsVoApi:getCanLoseTimes()
    if canLoseTimes < 1 then
        raidCallBack(getlocal("backstage30019"))
        do return end
    end

    local troopsType = 44
    local num=0
    local tab=tankVoApi:getTanksTbByType(troopsType)
    for k,v in pairs(tab) do
        if SizeOfTable(v)==0 then
            num=num+1
        end
    end

    local autoBuy = 0--是否花费钻石自动购买奖励宝箱

    local startNum=0
    local endNum=0

    local dataKey="playalienTower@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            if valueArr[1] ~= "" then
                autoBuy = tonumber(valueArr[1])
            end
        end

        if dataArr[3] ~= "" then
            local valueArr = Split(dataArr[3],",")
            if valueArr[1] ~= "" then
                startNum = tonumber(valueArr[1])
            end
            if valueArr[2] ~= "" then
                endNum = tonumber(valueArr[2])
            end
        end
    end

    if startNum == 0 then
        startNum = 1
    end
    if  endNum == 0 then
        endNum = alienArmsVoApi:getMaxRaidLayerNum()/5
    end
    if startNum == 0 or endNum == 0 then
        raidCallBack()
        do return end
    end

    --是否能扫荡 0：可以
    local stateNum = 0
    if stateNum == 0 then
        -- do
        --     return
        -- end
        local function raidBackFun(fn,data)
            local ret,sData=base:checkServerData(data)
            local num1,num2,num3 = 0,0,0 -- 扫荡层数、免费礼包个数、购买礼包个数
            local reward
            if ret==true then
                if sData and sData.data then
                    if sData.data.raidnum then
                        num1 = sData.data.raidnum
                    end
                    if sData.data.gnum then
                        num2 = sData.data.gnum
                    end
                    if sData.data.bnum then
                        num3 = sData.data.bnum
                    end
                    
                    if sData.data.reward then
                        reward = FormatItem(sData.data.reward)
                        for k,v in pairs(reward) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                        end
                    end
                    if sData.data.curgems then
                        playerVoApi:setValue("gems",tonumber(sData.data.curgems))
                    end

                    if sData.data.alienarms then -- 刷新异能塔模块数据
                        alienArmsVoApi:formatData(sData.data.alienarms)
                    end
                end
            end
            raidCallBack(getlocal("play_raid_result5",{num1,num2,num3}),reward)
        end
        socketHelper:playAlienTowerBattle(autoBuy,startNum * 5,endNum * 5,raidBackFun)
    end
end

--神秘海域探索扫荡
function playIntegrateDialog:raid_hyts(raidCallBack)
    if base.alienWeaponSwitch ~= 1 then
        raidCallBack()
        do return end
    end

    local costGemsFlag, raidNumLv = 0, 1
    local dataKey="playawExplore@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
    if dataValue ~= "" then
        local dataArr = Split(dataValue,"_")
        if dataArr[1] ~= "" then
            local valueArr = Split(dataArr[1],",")
            if valueArr[1] ~= "" then -- 是否自动花费钻石购买次数
                costGemsFlag = tonumber(valueArr[1])
            end
        end
        if dataArr[3] ~= "" then
            local valueArr = Split(dataArr[3],",")
            if valueArr[1] ~= "" then -- 扫荡次数档位
                raidNumLv = tonumber(valueArr[1])
            end
        end
    end

    local raidNum = raidNumLv * 5
    if raidNum > 0 then
        local function raidBackFun(fn,data)
            local ret,sData=base:checkServerData(data)
            local reward
            local expNum,buyNum,raidNum = 0,0,0
            if ret==true then
                if sData and sData.data then
                    if sData.data.rewards then
                        reward = FormatItem(sData.data.rewards)
                        for k,v in pairs(reward) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                        end
                    end
                    expNum = sData.data.addexp or 0
                    buyNum = sData.data.buyNum or 0
                    raidNum = sData.data.free or 0
                end
            end
            raidCallBack(getlocal("play_raid_result6",{raidNum,buyNum,FormatNumber(expNum)}),reward)
        end
        socketHelper:playIntegrate_raid_awExplore(raidBackFun,raidNum,costGemsFlag)
    else
        raidCallBack()
    end
end

-- 批量扫荡
function playIntegrateDialog:formatRaidResult(systemType, raidCallBack)
    if self.batchRaidResult and next(self.batchRaidResult) then
        local map = {
            warTale="memoir", alliance="alldonate"
        }
        local sKey = map[systemType]
        if systemType and self.batchRaidResult[sKey] then
            local moduleData = self.batchRaidResult[sKey]
            local rd = moduleData.reward

            if systemType == "warTale" then -- 战争传记
                local raidNum = #rd
                local reward = {}
                if rd then
                    for k, v in pairs(rd) do
                        local fmt = FormatItem(v)
                        for kk,vv in pairs(fmt) do
                            table.insert(reward, vv)
                            G_addPlayerAward(vv.type,vv.key,vv.id,vv.num,nil,true)
                        end
                    end                   
                end
                raidCallBack(getlocal("play_raid_result_"..systemType,{raidNum}),reward)
            elseif systemType == "alliance" then
                local param = self.raidAllianceInfo
                local raidNum = 0
                if moduleData.execnt then
                    raidNum = moduleData.execnt
                end
                local costStr = ""
                local nameMap = {r1=getlocal("award_1"), r2=getlocal("award_2"), r3=getlocal("award_3"), r4=getlocal("award_4"), gold=getlocal("award_5")}
                if moduleData and moduleData.usedResource then
                    local idx = 1
                    for k, v in pairs(moduleData.usedResource) do
                        if v > 0 then
                            local resKey = k
                            costStr = costStr..nameMap[resKey].." "..FormatNumber(v)
                            if idx < 5 then
                                costStr = costStr.."，"
                            end
                        end
                        idx = idx + 1
                    end
                end
                
                -- 奖励处理
                local rewardStr = ""
                if raidNum > 0 and moduleData.alliacne~=nil then
                    local retData = moduleData.alliacne
                    -- local donateCount = retData.execnt -- 捐献次数
                    -- local exitCode = tonumber(retData.exitcode) -- 中途停止的错误码
                    -- -- 中途停止并且一次也没有执行 则提示错误码
                    -- if exitCode~=0 and donateCount<=0 then
                    --     raidCallBack(getlocal("backstage"..(0-exitCode)))
                    --     do return end
                    -- end
                    local alliance=allianceVoApi:getSelfAlliance()
                    local lastDonateTime=alliance.lastDonateTime -- 最近捐献时间
                    local sid = param.sid -- 科技id
                    local point = 0 -- 军团资金总量
                    if rd and retData.point then
                        point = tonumber(retData.point)
                    end
                    local getPoint = 0 -- 军团资金变化量
                    if rd and rd.point then
                        getPoint = tonumber(rd.point)
                    end
                    local donateTime=retData.raising_at
                    local totalDonate=retData.raising
                    local weekDonate=retData.weekraising
                    local level=0
                    local exp=0
                    local skill={}
                    if retData.alliance then
                        if retData.alliance.skills then
                            skill=retData.alliance.skills
                            for m,n in pairs(skill) do
                                sid=tonumber(m) or tonumber(RemoveFirstChar(m))
                                level=tonumber(n[1]) or 0
                                exp=tonumber(n[2]) or 0
                            end
                        else
                            skill=retData.alliance
                            level=tonumber(skill.level) or 0
                            exp=tonumber(skill.level_point) or 0
                        end
                    end

                    local oldLevel
                    local selfAlliance=allianceVoApi:getSelfAlliance()
                    local oldMaxnum=selfAlliance.maxnum
                    if sid==0 then 
                        oldLevel=selfAlliance.level
                    else
                        oldLevel=allianceSkillVoApi:getSkillLevel(sid)
                    end


                    -- 捐献数据更新
                    local params={}
                    local uid=playerVoApi:getUid()
                    params[1]=uid
                    params[2]=totalDonate -- 全部贡献
                    params[3]=weekDonate -- 周贡献
                    params[4]=sid -- 科技id
                    params[5]=level -- 科技等级
                    params[6]=exp -- 科技当前经验
                    params[7]=donateTime -- 捐献时间
                    if point then
                        params[8]=point
                        local updateData={point=point}
                        allianceVoApi:formatSelfAllianceData(updateData)
                    end

                    -- 获得奖励的字符串
                    -- 奖励名称
                    local name = ""
                    -- 奖励种类数
                    local rewardCount = 0
                    -- 第一种奖励字符串前面不需要加逗号，之后的需要加逗号
                    local markStr = ","
                    -- 更新科技等级
                    if sid==0 then
                        allianceVoApi:setAllianceLevel(level)
                        allianceVoApi:setAllianceExp(exp)
                    else
                        allianceSkillVoApi:setSkillLevel(sid,level)
                        allianceSkillVoApi:setSkillExp(sid,exp)
                    end
                    if getPoint and getPoint>0 then
                        name=getlocal("alliance_skill")
                        rewardStr = rewardStr..name.." x"..getPoint
                        rewardCount = rewardCount + 1 
                    end

                    -- 更新全部贡献和周贡献
                    allianceMemberVoApi:setDonate(uid,totalDonate)
                    allianceMemberVoApi:setWeekDonate(uid,donateTime,weekDonate)
                    if getPoint and getPoint>0 then
                        name = getlocal("alliance_contribution")
                        -- 不是第一个奖励，需要加逗号隔开
                        if rewardCount~=0 then
                            rewardStr = rewardStr..markStr
                        end
                        rewardStr = rewardStr..name.." x"..getPoint
                        rewardCount = rewardCount + 1 
                    end

                    -- 更新声望
                    local honors = 0
                    if rd and rd.honor then
                        honors = tonumber(rd.honor)
                    end
                    if honors and honors>0 then
                        playerVoApi:setValue("honors",playerVoApi:getHonors()+honors)
                        name=getItem("honors","u")
                        if rewardCount~=0 then
                            rewardStr = rewardStr..markStr
                        end
                        rewardStr = rewardStr..name.." x"..honors
                        rewardCount = rewardCount + 1 
                    end

                    -- 更新荣誉勋章
                    local honourMedal = 0
                    if rd and rd["p19"] then
                        honourMedal = tonumber(rd["p19"])
                    end
                    if honourMedal and honourMedal>0 then
                        -- 加入背包
                        bagVoApi:addBag(19,honourMedal)
                        name = getItem("p19","p")
                        if rewardCount~=0 then
                            rewardStr = rewardStr..markStr
                        end
                        rewardStr = rewardStr..name.." x"..honourMedal
                        rewardCount = rewardCount + 1 
                    end

                    -- 军团资金
                    local allianceCapital = 0
                    if getPoint and getPoint>0 then
                        name = getlocal("alliance_funds")
                        if rewardCount~=0 then
                            rewardStr = rewardStr..markStr
                        end
                        rewardStr = rewardStr..name.." x"..getPoint
                        rewardCount = rewardCount + 1 
                    end

                    if moduleData.rc then
                        for k,v in pairs(moduleData.rc) do
                            -- 更新捐献时间与次数
                            allianceVoApi:donateRefreshData(donateTime,k,v)
                        end
                    end

                    allianceVoApi:apointRefreshData(1,retData)
                    -- 更新数据
                    chatVoApi:sendUpdateMessage(9,params,playerVoApi:getPlayerAid()+1)

                    G_isRefreshAllianceMemberTb=true
                end

                if moduleData.exitCode and moduleData.exitCode < 0 then
                    raidCallBack(getlocal("backstage"..RemoveFirstChar(moduleData.exitCode)))
                elseif raidNum == 0 then
                    raidCallBack(getlocal("play_raid_result_alliance1"))
                else
                    raidCallBack(getlocal("play_raid_result_"..systemType,{raidNum, costStr, rewardStr}))
                end
            else
                raidCallBack()
            end
        else
            raidCallBack()
        end
    elseif systemType == "warTale" and warTaleVoApi:isOpen() == true then
        local cfg = warTaleVoApi:getCfg()
        local vo = warTaleVoApi:getVo()
        local nClearNum = vo.stage and #vo.stage or 0
        local lClearNum = vo.clearNum
        if math.ceil(lClearNum*cfg.fastCNum) <= nClearNum then
            raidCallBack(getlocal("play_raid_result_"..systemType,{0}))
        else
            raidCallBack()
        end
    elseif systemType == "alliance" then
        raidCallBack(getlocal("play_raid_result_alliance1"))
    else
        raidCallBack(getlocal("play_raid_result_"..systemType,{0, ""}))
    end
end

function playIntegrateDialog:raidOther(systemType, raidCallBack)
    local raidStatus_w = G_cache_getInt("play_warTale") == 0 and 1 or 0
    local resIdTb_alliance = {"gold", "r1", "r2", "r3", "r4"}

    local dona
    local dataKey="playalliance@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
    local dataValue_a = CCUserDefault:sharedUserDefault():getStringForKey(dataKey)

    if G_cache_getInt("play_alliance") == 0 and dataValue_a ~= "" then
        dona = {aid = playerVoApi:getPlayerAid(), resource={}}

        local dataArr = Split(dataValue_a,"_")
        if playerVoApi:getPlayerAid() > 0 then -- 军团捐献的的参数
            dona.aid = playerVoApi:getPlayerAid()

            local temp1
            if dataArr[1] ~= "" then -- 资源类型
                temp1 = Split(dataArr[1],",")
            end
            if dataArr[3] ~= "" then -- 科技id，捐献次数
                local valueArr = Split(dataArr[3],",")
                if valueArr[1] ~= "" and tonumber(valueArr[1]) > 0 then
                    local ssid = tonumber(valueArr[1])
                    if allianceSkillVoApi:getSillIsLock(ssid)==1 then -- 锁住的
                        dona = {}
                    else
                        if ssid==0 then
                            ssid="alliance"
                        else
                            if ssid==16 then
                                ssid=99
                            end
                            ssid="s"..ssid
                        end
                        dona.sid = ssid
                        
                        -- 资源
                        for i = 2, 6, 1 do
                            local resIdx = i - 1
                            local resKey = resIdTb_alliance[resIdx]
                            -- 对应种类资源可捐献的次数
                            if temp1 and temp1[resIdx] and tonumber(temp1[resIdx]) > 0 then
                                local timeCfg = tonumber(valueArr[i]) or 0
                                local donateNum=allianceVoApi:getDonateCount(resIdx)
                                local donateMaxNum=allianceVoApi:getDonateMaxNum()
                                local canDonateNum=0
                                local needRes = 0
                                local hasRes=0
                                    
                                if playerVo[resKey] and tonumber(playerVo[resKey]) then
                                    hasRes=tonumber(playerVo[resKey])
                                end
                                for dIndex = donateNum + 1, donateMaxNum, 1 do
                                    needRes= needRes + playerCfg.allianceDonateResources[dIndex]
                                    if hasRes >= needRes then
                                        canDonateNum = canDonateNum + 1
                                    end
                                end
                                local dNum = math.min(timeCfg, canDonateNum)
                                if dNum > 0 then
                                    dona.resource[resKey] = {donateNum, donateNum+dNum}
                                end
                            end
                            
                        end
                    end

                end

            end
        end
        
    end

    self.raidAllianceInfo = {}
    local function raidBackFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData and sData.data then
                self.batchRaidResult = sData.data or {}
                local sid
                if dona then
                    sid = dona.sid
                end
                self.raidAllianceInfo = {sid=sid, dona=dona}
                self:formatRaidResult(systemType, raidCallBack)
            end
        end
    end
    socketHelper:collectfunc_raid(raidBackFun, dona, raidStatus_w)
end

--公共部分
function playIntegrateDialog:updataUI()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if sData and sData.data then
            self.info=sData.data
            if self.info.armor then
                armorMatrixVoApi:setArmorMatrixInfo(self.info.armor)
            end
            if self.info.badgechallenge then
                medalVoApi:initFuBenData(self.info.badgechallenge)
            end

            if self.info.echallenge and self.info.accessory then
                accessoryVoApi:onRefreshData(self.info.accessory)
                accessoryVoApi:formatECData(self.info.echallenge)
                accessoryVoApi:setFlag(1)
            end

            if self.info.equiplastat then--装备研究所
                heroEquipVoApi:setLastTime(self.info.equiplastat)
            end

            if self.info.hchallenge then
                heroEquipChallengeVoApi:formatData(self.info.hchallenge)
            end

            if self.info.schallenge and self.info.schallenge.info then
                elitePointVoApi:formatData(self.info.schallenge.info)
            end

            if self.info.alienarmslottery then
                alienArmsVoApi:updateLotteryData(self.info.alienarmslottery)
            end

            if self.info.towerDefence then
                TDSelectChapterVoApi:update(self.info.towerDefence)
            end

            if G_checkCanRrefreshAfterRequest(self) == false then
                do return end
            end

            -- 军装数据初始化
            if armyUniformVoApi:checkOpen() == true then
                local function initCallBack()
                    self:refresh()
                    self:resetNewIcon()
                end
                armyUniformVoApi:requestInit(initCallBack, true)
            else
                self:refresh()
                self:resetNewIcon()
            end
            G_SyncData()--同步数据
        end
    end
    socketHelper:user_funmerge(realSwitchSubTab)
end

function playIntegrateDialog:refresh(isSelectedTabIndexChanged)
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if isSelectedTabIndexChanged == true then
        if self.confirmMenu and tolua.cast(self.confirmMenu, "CCMenu") and self.confirmMenu:getChildByTag(101) then
            local confirmItem = tolua.cast(self.confirmMenu:getChildByTag(101),"CCMenuItemSprite")
            if confirmItem then
                confirmItem:setEnabled(self.selectedTabIndex == 1)
            end
            self.confirmMenu:setVisible(self.selectedTabIndex == 1)
        end

        if self.adjustMenu and tolua.cast(self.adjustMenu, "CCMenu") and self.adjustMenu:getChildByTag(101) then
            local adjustItem = tolua.cast(self.adjustMenu:getChildByTag(101),"CCMenuItemSprite")
            if adjustItem then
                adjustItem:setEnabled(self.selectedTabIndex == 2)
            end
            self.adjustMenu:setVisible(self.selectedTabIndex == 2)
        end

        if self.raidMenu and tolua.cast(self.raidMenu, "CCMenu") and self.raidMenu:getChildByTag(101) then
            local raidItem = tolua.cast(self.raidMenu:getChildByTag(101),"CCMenuItemSprite")
            if raidItem then
                raidItem:setEnabled(self.selectedTabIndex == 2)
            end
            self.raidMenu:setVisible(self.selectedTabIndex == 2)
        end
        self:updateByChangeRaidStatus()

        local descStr = getlocal("play_draw_desc")
        if self.selectedTabIndex == 2 then
            descStr = getlocal("play_raid_desc")
        end
        self.descLb:setString(descStr)
        self.touchBlock:setPositionY(self.descLb:getPositionY() + G_getH(self.descLb))
    end

    if self.tv then
        if isSelectedTabIndexChanged == true then
            local tvY = self.descLb:getPositionY() + self.descLb:getContentSize().height + 10
            local tvH = self.dialogHeight-210-tvY
            self.tv:setPositionY(tvY)
            self.tv:setViewSize(CCSizeMake(self.dialogWidth,tvH))
        end
        -- local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        -- self.tv:recoverToRecordPoint(recordPoint)
    else
        self:initTableView()
    end
end

--所有模块都不参与扫荡后扫荡按钮置灰
function playIntegrateDialog:updateByChangeRaidStatus()
    if self.selectedTabIndex == 2 then
        local noOneRaid = true
        for k,v in pairs(self.typeTabs[2]) do
            --1 不扫荡 0扫荡
            if v then
                local raidStatus = G_cache_getInt("play_"..v)
                if raidStatus == 0 then
                    noOneRaid = false
                    break
                end
            end
        end
            

        if self.raidMenu then
            local raidItem = tolua.cast(self.raidMenu:getChildByTag(101),"CCMenuItemSprite")
            if raidItem then
                if noOneRaid == true then
                    raidItem:setEnabled(false)
                else
                    raidItem:setEnabled(true)
                end
            end
        end
    end
end

    
--开始抽奖
function playIntegrateDialog:gotoLottery(rewardEndCallBack)
    self.doFlag = true
    local lotteryIndex = 0
    local lotteryMaxIndex = SizeOfTable(self.typeTabs[1])
    local lotteryResult = {}--抽奖结果
    local function lotteryNext(str,reward,armorYh)
        -- print("~~~~~~~lotteryIndex: ", str, reward)
        if lotteryIndex > 0 and str and str ~= "" then
            local systemType = self.typeTabs[1][lotteryIndex]
            -- print("~~~~~~~systemType: ", systemType)
            if systemType then
                if self.lotteryCfg[systemType].title =="armorMatrix" then
                    local result = {msg=str,contect=reward,title=self.lotteryCfg[systemType].title,armorYh=armorYh}
                    table.insert(lotteryResult,result)
                else
                    local result = {msg=str,contect=reward,title=self.lotteryCfg[systemType].title}
                    table.insert(lotteryResult,result)
                end
            end
        end
        lotteryIndex = lotteryIndex + 1
        if lotteryIndex > lotteryMaxIndex then--结束
            rewardEndCallBack(lotteryResult)
            self:updataUI()
            self.doFlag = false
        else
            local systemType = self.typeTabs[1][lotteryIndex]
            if systemType=="armor" then--海兵方阵
                self:lottery_armor(lotteryNext)
            elseif systemType=="se" then--超级装备
                self:lottery_equip(lotteryNext)
            elseif systemType=="hero" then--将领招募
                self:lottery_hero(lotteryNext)
            elseif systemType=="plane" then--海军航空兵（战机技能）
                self:lottery_plane(lotteryNext)
            elseif systemType=="plane1" then--海军航空兵（控制室）
                self:lottery_plane1(lotteryNext)
            elseif systemType=="lottery" then--幸运抽奖
                self:lottery_luncky(lotteryNext)
            elseif systemType=="alienArms" then--异星资源
                self:lottery_alienArms(lotteryNext)
            elseif systemType=="tactical" then -- 战术组件
                self:lottery_tactical(lotteryNext)
            elseif systemType=="adjutant" then -- 副官
                self:lottery_adjutant(lotteryNext)
            elseif systemType=="minister" then -- 内政官
                self:lottery_minister(lotteryNext)
            elseif systemType=="armyUniform" then -- 军装
                self:lottery_armyUniform(lotteryNext)
            elseif systemType=="tacLottery" or systemType=="boatRace" or systemType=="dormitory" or systemType=="tenderTech" then -- 一键领取奖励
                self:getReward_oneKey(lotteryNext,systemType)
            elseif (systemType == "aiTroops" or systemType == "warDirector" or systemType == "warTale" or systemType == "mechaGame" or systemType == "strategyCenter" or systemType == "dockRefit" or systemType == "towerDefence" or systemType == "airShip") then
                if self.batchLotteryResult then
                    self:formatLotteryResult(systemType, lotteryNext)
                else
                    self:getOtherAllReward(systemType, lotteryNext)
                end
            else
                lotteryNext()
            end
        end
    end
    lotteryNext()--开始
end

--开始扫荡
function playIntegrateDialog:gotoRaid(raidEndCallBack)
    self.doFlag = true
    local raidIndex = 0
    local raidMaxIndex = SizeOfTable(self.typeTabs[2])
    local raidResult = {}--扫荡结果
    local function raidNext(str,reward)
        if raidIndex > 0 and str then
            local result = {msg=str,contect=reward,title=self.raidCfg[self.typeTabs[2][raidIndex]].title}
            table.insert(raidResult,result)
        end
        raidIndex = raidIndex + 1
        if raidIndex > raidMaxIndex then--结束
            raidEndCallBack(raidResult)
            self:updataUI()
            self.doFlag = false
        else
            local systemType = self.typeTabs[2][raidIndex]
            --1 不扫荡 0扫荡
            local raidStatus = G_cache_getInt("play_"..systemType)
            if raidStatus == 0 then
                if systemType=="arena" then--军事演习
                    self:raid_jsyx(raidNext)
                elseif systemType=="expedition" then--远征军
                    self:raid_yzj(raidNext)
                elseif systemType=="accessory" then--补给线
                    self:raid_bjx(raidNext)
                elseif systemType=="challenge" then--关卡
                    self:raid_fb(raidNext)
                elseif systemType=="elite" then--剧情战役
                    self:raid_jqzy(raidNext)
                elseif systemType=="explore" then--装备探索
                    self:raid_zbts(raidNext)
                elseif systemType=="medal" then--徽章副本
                    self:raid_hzxt(raidNext)
                elseif systemType=="alienTower" then--异能塔扫荡
                    self:raid_ynt(raidNext)
                elseif systemType=="awExplore" then -- 神秘海域探索扫荡
                    self:raid_hyts(raidNext)
                elseif systemType=="warTale" or systemType=="alliance" then -- 战争传记扫荡、军团捐献
                    if self.batchRaidResult then
                        self:formatRaidResult(systemType, raidNext)
                    else
                        self:raidOther(systemType, raidNext)
                    end
                else
                    raidNext()
                end
            else
                raidNext()--不扫荡
            end
        end
    end
    raidNext()--开始
end

function playIntegrateDialog:add_common(bkg,openLv,str,strColor,str2,strColor2,str3,strColor3)
    local lockStr--未开启描述
    local permitLevel = openLv
    if playerVoApi:getPlayerLevel() < permitLevel then
        lockStr = getlocal("tactical_lvNotEnought",{permitLevel})
    end

    if lockStr then
        G_addWrapLb(bkg, ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5), lockStr, G_getLS(20,16), bkg:getContentSize().width-4,{anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center", fColor=G_ColorRed})
        do return false end
    end
    
    local lb1 = G_addWrapLb(bkg, ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5), str, G_getLS(20,16), bkg:getContentSize().width-4,{anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center", fColor=strColor or G_ColorWhite})

    local lb2
    if str2 then
        lb1:setPositionY(bkg:getContentSize().height*0.74)
        lb2 = G_addWrapLb(bkg, ccp(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.26), str2, G_getLS(20,16), bkg:getContentSize().width-4,{anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center", fColor=strColor2 or G_ColorWhite})
    end

    local lb3
    if str3 then
        lb1:setPositionY(100)
        lb2:setPositionY(60)
        lb2 = G_addWrapLb(bkg, ccp(bkg:getContentSize().width*0.5, 20), str3, G_getLS(20,16), bkg:getContentSize().width-4,{anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center", fColor=strColor3 or G_ColorWhite})
    end

    return true
end

function playIntegrateDialog:dispose()
    if self.resetListener then
        eventDispatcher:removeEventListener("playIntegrate.resetIcon",self.resetListener)
        self.resetListener = nil
    end

    G_rp("public/killRace/killRaceImage")
    G_rp("public/allianceDomain/allianceDomainMiniMap")
    G_rp("public/playIntegrateImage", 1)

    G_rp("public/plane/planeOLImages2")
    G_rp("public/armyUniform/armyUniformImage")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceDomain/allianceDomainActive.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/allianceDomainActive.pvr.ccz")
    --基础层
    if self.dialogLayer then
        self.dialogLayer:removeAllChildrenWithCleanup(true)
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self.touchDialogBg = nil--遮罩层
    self.bgLayer = nil--内容层
    self.noticeSp = nil
    self.touchBlock = nil

    self.layerNum = nil
    self.dialogWidth = nil--内容层宽度
    self.dialogHeight = nil--内容层高度
    
    self.raidCfg = nil--扫荡配置
    self.raidNumCfg = nil--扫荡次数配置
    self.lotteryCfg = nil--抽奖配置

    --页签集合
    for k,v in pairs(self.allTabs) do
        self.allTabs[k]=nil
    end
    self.allTabs=nil
    self.selectedTabIndex = nil--所选页签
    self.typeTabs = nil--显示系统集合
    self.info = nil--模块数据
    self.confirmMenu = nil--抽奖或扫荡按钮
    self.raidMenu = nil
    self.adjustMenu = nil
    self.doFlag = nil--是否正在抽奖或扫荡
    self.raidResult = nil--扫荡结果
    self.adjustFlag = nil
end
