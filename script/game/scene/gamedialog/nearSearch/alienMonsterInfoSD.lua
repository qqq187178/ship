
-- 异星巨兽 巨兽列表小面板
alienMonsterInfoSD=smallDialog:new()
function alienMonsterInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 508
    nc.dialogHeight = 495


    -- spriteController:addPlist("public/acjtczyl.plist")
    -- spriteController:addTexture("public/acjtczyl.png")

    spriteController:addPlist("public/alienMonster/alienMonsterImage.plist")
    spriteController:addTexture("public/alienMonster/alienMonsterImage.pvr.ccz")

    -- G_ap("public/alienMonster/alienMonsterEffImage1")

    G_ap("public/newNearSearchImage")
	G_ap("boatImage/worldMap/worldMapBtn")
    G_ap("boatImage/worldMap/richMineAndLandForm2")
    spriteController:addPlist("boatImage/worldMap/richMineAndLandForm.plist")
    spriteController:addTexture("boatImage/worldMap/richMineAndLandForm.png")

    return nc
end

function alienMonsterInfoSD:init(layerNum,parent,landVo,targetData)

    self.layerNum=layerNum
    self.parent = parent
    self.landVo = landVo
    self.infoData = targetData.alienmonster
        
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("nnsImage_bg4.png",CCRect(268, 50, 1, 1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
        spriteController:removePlist("public/alienMonster/alienMonsterImage.plist")
        spriteController:removeTexture("public/alienMonster/alienMonsterImage.png")
    end
    
    local titleLb=GetTTFLabel(getlocal("alienMonster_title"),G_getLS(25,20))
    titleLb:setAnchorPoint(ccp(1,0.5))
    titleLb:setPosition(ccp(self.dialogWidth-40,self.dialogHeight-35))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("alienMonster_info1"),
            getlocal("alienMonster_info2"),
            getlocal("alienMonster_info3"),
            getlocal("alienMonster_info4"),
        }
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("world_scene_info"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(55,320)

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-7)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu)

    -- 图标
    local iconSp = CCSprite:createWithSpriteFrameName("nnsTabIcon_i1.png")
    iconSp:setAnchorPoint(ccp(0.5,0.5))
    iconSp:setPosition(130,self.dialogHeight-70)
    dialogBg:addChild(iconSp)

    -- if string.sub(landVo.name, 1, 1) == "k" then
    --     G_addOneEff(iconSp, ccp(G_getW(iconSp)/2-10, G_getH(iconSp)/2-5), 10, "alienMonster_eff_2_", {delay = 0.1, childNum=1, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- end

    -- 坐标  
    -- local posLb = GetTTFLabel(getlocal("search_base_report_desc_4",{landVo.x,landVo.y}),G_getLS(22,18))
    -- posLb:setAnchorPoint(ccp(0.5,1))
    -- posLb:setPosition(400,self.dialogHeight-90)
    -- dialogBg:addChild(posLb)

    -- 坐标文字
    local fontSize = G_getLS(20,18)
	local posFontLb = GetTTFLabel(getlocal("city_info_coordinate"),fontSize)
	posFontLb:setAnchorPoint(ccp(1,0.5))
	posFontLb:setPosition(ccp(self.dialogWidth-125,self.dialogHeight-90))
	dialogBg:addChild(posFontLb)
	-- 坐标数值
	local posLb=GetTTFLabel(getlocal("city_info_coordinate_style",{landVo.x,landVo.y}),fontSize)
	posLb:setAnchorPoint(ccp(1,0.5))
	posLb:setPosition(ccp(self.dialogWidth-30,self.dialogHeight-90))
	dialogBg:addChild(posLb)

    local level = landVo.level
	local levelLb = GetTTFLabel(G_LV()..level,fontSize)
	levelLb:setAnchorPoint(ccp(1,0.5))
	levelLb:setPosition(ccp(self.dialogWidth-30,self.dialogHeight-120))
	dialogBg:addChild(levelLb,1)
	local levelLb2 = GetTTFLabel(getlocal("RankScene_level"),fontSize)
	levelLb2:setAnchorPoint(ccp(1,0.5))
	levelLb2:setPosition(ccp(self.dialogWidth-125,self.dialogHeight-120))
	dialogBg:addChild(levelLb2,1)

    local function addPowerHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if alienMonsterVoApi:checkOpen(true)==false then
            do return end
        end
        local price = alienMonsterVoApi:getBuyEnergyPrice(self.infoData.buy)
        if price>0 then
            if price>playerVoApi:getGems() then --金币不足
                GemsNotEnoughDialog(nil,nil,price-playerVoApi:getGems(),self.layerNum+2,price)
            else
                local function confirm()
                    local function requestBuyEnergy(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            playerVoApi:setGems(playerVoApi:getGems()-price)
                            self.infoData = sData.data.alienmonster
                            self:tick()
                            if self.attackTimeLb ~= nil then
                                local buffData93 = G_findBuffData("b93")
                                if buffData93 ~= nil then
                                    local times = buffData93.rate
                                    local point = alienMonsterVoApi:getEnergyNowAndCdTime(self.infoData)
                                    if point < alienMonsterVoApi:getConfig()["attackSpNeed"]*times then
                                        times = math.floor(point/alienMonsterVoApi:getConfig()["attackSpNeed"])
                                        if times == 0 then
                                            times = 1
                                        end
                                    end
                                    self.attackTimeLb:setString(getlocal("tankAtk2",{times}))
                                end
                            end
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("vip_tequanlibao_goumai_success"), 28)
                        end
                    end
                    socketHelper:alienMonsterBuy(requestBuyEnergy,price)
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("acYcy_buyGiftPrompt",{price,alienMonsterVoApi:getConfig()["buySpNums"],getlocal("alienMonster_power")}),nil,self.layerNum+1)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienMonster_prompt3"),28)
        end
    end

    local powerBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),addPowerHandler)
    powerBgSp:setContentSize(CCSize(160,40))
    powerBgSp:setAnchorPoint(ccp(0.5,0.5))
    powerBgSp:setPosition(self.dialogWidth/2+20,55)
    powerBgSp:setTouchPriority(-(self.layerNum-1)*20-7)
    powerBgSp:setOpacity(0)
    dialogBg:addChild(powerBgSp)

    self.powercdLb = GetTTFLabelWrap(" ",18,CCSizeMake(G_SW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.powercdLb:setAnchorPoint(ccp(0.5,0.5))
    self.powercdLb:setPosition(60,powerBgSp:getContentSize().height/2 + 25)
    powerBgSp:addChild(self.powercdLb)
    -- 体力 
    self.powerLb = GetTTFLabelWrap(" ",G_getLS(20,16),CCSizeMake(powerBgSp:getContentSize().width-65,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.powerLb:setAnchorPoint(ccp(0,0.5))
    self.powerLb:setPosition(15,powerBgSp:getContentSize().height/2)
    powerBgSp:addChild(self.powerLb)

    local powerAddSp = CCSprite:createWithSpriteFrameName("newUI_plusBtn.png")
    powerAddSp:setAnchorPoint(ccp(0,0.5))
    powerAddSp:setPosition(self.powerLb:getPositionX()+self.powerLb:getContentSize().width+5,self.powerLb:getPositionY())
    powerBgSp:addChild(powerAddSp)

    local powerIconSp = CCSprite:createWithSpriteFrameName("nnsImage_power.png")
    powerIconSp:setAnchorPoint(ccp(1,0.5))
    powerIconSp:setPosition(15,self.powerLb:getPositionY())
    powerBgSp:addChild(powerIconSp)
    powerIconSp:setScale(0.4)

    self:tick()

    local groundType = worldBaseVoApi:getGroundType(landVo.x,landVo.y)
    local function showSeaHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- worldBaseVoApi:showGroundTypeDetail(self.layerNum+1,groundType,landVo.x,landVo.y)
        self:showLandType()
    end

    local seaBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),showSeaHandler)
    seaBgSp:setContentSize(CCSize(90,75))
    seaBgSp:setAnchorPoint(ccp(0.5,0.5))
    seaBgSp:setPosition(self.dialogWidth-60,self.dialogHeight-180)
    seaBgSp:setTouchPriority(-(self.layerNum-1)*20-7)
    seaBgSp:setOpacity(0)
    dialogBg:addChild(seaBgSp)

    local seaInfoSp = CCSprite:createWithSpriteFrameName("nns_world_ground_"..groundType..".png")
    seaInfoSp:setAnchorPoint(ccp(0.5,0.5))
    seaInfoSp:setPosition(seaBgSp:getContentSize().width/2,seaBgSp:getContentSize().height/2)
    seaInfoSp:setScale(1)
    seaBgSp:addChild(seaInfoSp)

    -- local seaNameLb = GetTTFLabelWrap(getlocal("world_ground_name_"..worldBaseVoApi:getGroundType(landVo.x,landVo.y)),G_getLS(22,16),CCSizeMake(seaInfoSp:getPositionX()-seaInfoSp:getContentSize().width*seaInfoSp:getScale()-10,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
    -- seaNameLb:setAnchorPoint(ccp(0,0.5))
    -- seaNameLb:setPosition(0,seaInfoSp:getPositionY())
    -- seaBgSp:addChild(seaNameLb)
    
    local titleBgSp = CCSprite:createWithSpriteFrameName("nnsImage_rewardbg2.png")
    titleBgSp:setAnchorPoint(ccp(0.5,1))
    titleBgSp:setPosition(self.dialogWidth/2,self.dialogHeight-209)
    dialogBg:addChild(titleBgSp)

    -- 可能掉落
    local rewardLb = GetTTFLabelWrap(getlocal("alienMonster_reward"),G_getLS(20,16),CCSizeMake(titleBgSp:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardLb:setAnchorPoint(ccp(0.5,0.5))
    rewardLb:setPosition(titleBgSp:getContentSize().width/2,titleBgSp:getContentSize().height/2)
    rewardLb:setColor(ccc3(255,216,151))
    titleBgSp:addChild(rewardLb)

    local rewardTb = alienMonsterVoApi:getRewardList(landVo.name,landVo.level)
    local cellWidth,cellHeight = 90,100
    local cellNum = SizeOfTable(rewardTb)
    local listTv
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            local iconSp = G_getItemIcon(rewardTb[idx+1],65,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,nil,85)
            iconSp:setAnchorPoint(ccp(0.5,0))
            iconSp:setPosition(cellWidth/2,10)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(iconSp)

            local numLb = GetTTFLabelWrap("x"..FormatNumber(rewardTb[idx+1].num),20,CCSizeMake(85,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(iconSp:getPositionX()+85/2-5,iconSp:getPositionY()-85/2+3)
            cell:addChild(numLb)

            if rewardTb[idx+1].monsterFirstRwd==true then
                local firstKillBg = G_addSp(cell, ccp(G_getPx(iconSp), 10), "alienMonster_firstKill.png", {anchorCcp=ccp(0.5,0)})
                G_addWrapLb(firstKillBg, getCenterPoint(firstKillBg), getlocal("alienMonster_firstKill"), G_getLS(20,16), G_getW(firstKillBg), {anchorCcp=ccp(0.5,0.5),lbType="center"})
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(self.dialogWidth-40,cellHeight),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(15,160)
    listTv:setMaxDisToBottomOrTop(10)
    dialogBg:addChild(listTv)

    local btnMenu=CCMenu:create()

    local canAttackLevel = string.sub(landVo.name, 1, 1) == "k" and alienMonsterVoApi:getCanAttackMonsterLv_kbhs() or alienMonsterVoApi:getCanAttackMonsterLevel()
    if landVo.level <= canAttackLevel then 
        local function attackHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if alienMonsterVoApi:checkOpen(true)==false then
                do return end
            end
            local point = alienMonsterVoApi:getEnergyNowAndCdTime(self.infoData)
            if point < alienMonsterVoApi:getConfig()["attackSpNeed"] then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienMonster_prompt4"),28)
                do return end
            end
            close()
            worldBaseVoApi:showAttackDialog(3,landVo.type,landVo)
        end
        local function attackHandler2()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if alienMonsterVoApi:checkOpen(true)==false then
                do return end
            end
            local buffData93 = G_findBuffData("b93")
            local times = buffData93.rate
            local point = alienMonsterVoApi:getEnergyNowAndCdTime(self.infoData)
            if point < alienMonsterVoApi:getConfig()["attackSpNeed"]*times then
                times = math.floor(point/alienMonsterVoApi:getConfig()["attackSpNeed"])
            end
            if times == 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienMonster_prompt4"),28)
                do return end
            end
            -- local point = alienMonsterVoApi:getEnergyNowAndCdTime(self.infoData)
            -- if point < alienMonsterVoApi:getConfig()["attackSpNeed"] then
            --     smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienMonster_prompt4"),28)
            --     do return end
            -- end
            close()
            worldBaseVoApi:showAttackDialog(3,landVo.type,landVo,nil,nil,{atkTimes = times})
        end

        local attackItem=GetButtonItem("newBtn_att.png","newBtn_att.png","newBtn_att.png",attackHandler,nil,"",G_getLS(22,16))
        attackItem:setAnchorPoint(ccp(0.5,0.5))
        attackItem:setPosition(self.dialogWidth/2,0)
        btnMenu:addChild(attackItem)

        local buffData93 = G_findBuffData("b93")
        -- G_dayin(buffData93)
        if buffData93 == nil then
            if base.dybjj==1 then
                G_addWrapLb(dialogBg,ccp(self.dialogWidth/2,115),getlocal("alien_monster_bjjDesc"),G_getLS(20,16),self.dialogWidth-40,{fColor=ccc3(168,168,168),anchorCcp=ccp(0.5,0.5),lbType="center"})
            end
        else
            attackItem:setPosition(self.dialogWidth/2-100,0)
            local times = buffData93.rate
            local point = alienMonsterVoApi:getEnergyNowAndCdTime(self.infoData)
            if point < alienMonsterVoApi:getConfig()["attackSpNeed"]*times then
                times = math.floor(point/alienMonsterVoApi:getConfig()["attackSpNeed"])
                if times == 0 then
                    times = 1
                end
            end
            local attackItem2,attack2Lb=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",attackHandler2,nil,getlocal("tankAtk2",{times}),G_getLS(22,16))
            attackItem2:setAnchorPoint(ccp(0.5,0.5))
            attackItem2:setPosition(self.dialogWidth/2+100,0)
            btnMenu:addChild(attackItem2)
            self.attackTimeLb = attack2Lb
        end

    else
        local function searchHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if alienMonsterVoApi:checkOpen(true)==false then
                do return end
            end
            alienMonsterVoApi:showMonsterListSmallDialog(self.layerNum+1,nil,nil,canAttackLevel)
            self:close()
        end
        local searchItem=GetButtonItem6("nnsImage_search.png",searchHandler,"",G_getLS(22,16))
        searchItem:setAnchorPoint(ccp(0.5,0.5))
        searchItem:setPosition(self.dialogWidth/2,0)
        btnMenu:addChild(searchItem)

        local monsterNameStr = string.sub(landVo.name, 1, 1) == "k" and getlocal("activity_kbhs_title") or getlocal("alienMonster_title")
        -- 请先击败lv怪兽
        local promptLb = GetTTFLabelWrap(getlocal("alienMonster_prompt1",{G_LV()..canAttackLevel,monsterNameStr}),G_getLS(20,16),CCSizeMake(self.dialogWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        promptLb:setAnchorPoint(ccp(0.5,0))
        promptLb:setPosition(searchItem:getPositionX(),searchItem:getPositionY()+searchItem:getContentSize().height/2+40)
        promptLb:setColor(ccc3(168,168,168))
        dialogBg:addChild(promptLb)
        powerBgSp:setPosition(ccp(9999,9999))
    end

    btnMenu:setTouchPriority(-(self.layerNum-1)*20-7)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    base:addNeedRefresh(self)
end

function alienMonsterInfoSD:tick()
    if self.infoData then
        local point,time = alienMonsterVoApi:getEnergyNowAndCdTime(self.infoData)
        local str = getlocal("ac_redbagback_lb3",{point,alienMonsterVoApi:getEnergyMax()})
        if time>0 then
            self.powercdLb:setString("("..GetTimeStrForFleetSlot(time)..")")
        else
            self.powercdLb:setString(" ")
        end
        self.powerLb:setString(str)
    end
end

function alienMonsterInfoSD:dispose()

    base:removeFromNeedRefresh(self)

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil


    

    -- spriteController:removePlist("public/acjtczyl.plist")
    -- spriteController:removeTexture("public/acjtczyl.png")

    -- G_rp("public/alienMonster/alienMonsterEffImage1")

    G_rp("public/newNearSearchImage")
    G_rp("boatImage/worldMap/worldMapBtn")
    G_rp("boatImage/worldMap/richMineAndLandForm2")
    spriteController:removePlist("boatImage/worldMap/richMineAndLandForm.plist")
    spriteController:removeTexture("boatImage/worldMap/richMineAndLandForm.png")
end

function alienMonsterInfoSD:showLandType()
	if(self.landTypeLayer)then
		do return end
	end
	local layerNum=self.layerNum + 1
	local function onClose()
		if(self.landTypeLayer)then
			self.landTypeLayer:removeFromParentAndCleanup(true)
			self.landTypeLayer=nil
		end
	end
	self.landTypeLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),onClose)
	self.landTypeLayer:setTouchPriority(-(layerNum-1)*20-1)
	self.landTypeLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
	self.landTypeLayer:setOpacity(120)
	self.landTypeLayer:setAnchorPoint(ccp(0.5,0.5))
	self.landTypeLayer:setPosition(getCenterPoint(self.dialogLayer))
	self.dialogLayer:addChild(self.landTypeLayer,5)
	local bgHeight,tmpLb
	tmpLb=GetTTFLabelWrap(getlocal("world_ground_buff_title"),25,CCSizeMake(410,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	if(tmpLb:getContentSize().height>40)then
		bgHeight=400
	else
		bgHeight=375
	end
	local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),onClose)
	dialogBg:setContentSize(CCSizeMake(450,bgHeight))
	dialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
	self.landTypeLayer:addChild(dialogBg)
	local function getPositionByIndex(index)
		local groundX,groundY
		if(index==1)then
			groundX=self.landVo.x-1
			groundY=self.landVo.y-1
		elseif(index==2)then
			groundX=self.landVo.x
			groundY=self.landVo.y-1
		elseif(index==3)then
			groundX=self.landVo.x+1
			groundY=self.landVo.y-1
		elseif(index==4)then
			groundX=self.landVo.x-1
			groundY=self.landVo.y
		elseif(index==5)then
			groundX=self.landVo.x
			groundY=self.landVo.y
		elseif(index==6)then
			groundX=self.landVo.x+1
			groundY=self.landVo.y
		elseif(index==7)then
			groundX=self.landVo.x-1
			groundY=self.landVo.y+1
		elseif(index==8)then
			groundX=self.landVo.x
			groundY=self.landVo.y+1
		elseif(index==9)then
			groundX=self.landVo.x+1
			groundY=self.landVo.y+1
		end
		return groundX,groundY
	end
	local groundList={}
	for i=1,9 do
		local groundX,groundY=getPositionByIndex(i)
		local gType=worldBaseVoApi:getGroundType(groundX,groundY)
		local function showGroundDetail()
			if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			if(gType)then
				local tabStr={}
				local tabColor={}
				local td=smallDialog:new()
				local attackCfg=worldGroundCfg[gType]
				for k,v in pairs(attackCfg.attType) do
					local valueStr
					if(attackCfg.attValue[k]>0)then
						valueStr="+"..attackCfg.attValue[k]
						table.insert(tabColor,1,G_ColorGreen)
					else
						valueStr=attackCfg.attValue[k]
						table.insert(tabColor,1,G_ColorRed)
					end
					table.insert(tabColor,1,G_ColorWhite)
					table.insert(tabStr,1,getlocal("world_ground_effect_"..v).." "..valueStr.."%")
					table.insert(tabStr,1,"\n")
				end
				local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,tabStr,25,tabColor,getlocal("world_ground_name_"..gType).." ("..groundX..","..groundY..")")
				sceneGame:addChild(dialog,layerNum+1)
			else
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("world_ground_no_ground"),30)
			end
		end
		local groundBg
		if(i==5)then
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("rank1ItemBg.png",CCRect(20,20,10,10),showGroundDetail)
		else
			groundBg=LuaCCScale9Sprite:createWithSpriteFrameName("TeamTankNumBg.png",CCRect(20,20,10,10),showGroundDetail)
		end
		groundBg:setTouchPriority(-(layerNum-1)*20-2)
		groundBg:setContentSize(CCSizeMake(120,65))
		local tmpX=(i - 1)%3*125 + 95
		local tmpY=bgHeight - 70 - math.floor((i - 1)/3)*70
		groundBg:setPosition(ccp(tmpX,tmpY))

		local groundIcon
		if(gType==nil)then
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_0.png")
		else
			groundIcon=CCSprite:createWithSpriteFrameName("world_ground_"..gType..".png")
		end
		groundIcon:setPosition(ccp(groundBg:getContentSize().width/2,groundBg:getContentSize().height/2-5))
		groundBg:addChild(groundIcon)
		dialogBg:addChild(groundBg)
		groundList[i]=groundBg
	end
	local direction=worldBaseVoApi:getAttackDirection(self.landVo.x,self.landVo.y,playerVoApi:getMapX(),playerVoApi:getMapY())
	if(direction==nil)then
		do return end
	end
	local arrowSP=G_getDirectionSp(direction)
	local bgPosX,bgPosY=groundList[direction]:getPosition()
	local bgSize=groundList[direction]:getContentSize()
	local posX,posY
	if(direction==1)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY - bgSize.height/2
	elseif(direction==2)then
		posX=bgPosX
		posY=bgPosY - bgSize.height/2
	elseif(direction==3)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY - bgSize.height/2
	elseif(direction==4)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY
	elseif(direction==5)then
		posX=bgPosX
		posY=bgPosY
	elseif(direction==6)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY
	elseif(direction==7)then
		posX=bgPosX + bgSize.width/2
		posY=bgPosY + bgSize.height/2
	elseif(direction==8)then
		posX=bgPosX
		posY=bgPosY + bgSize.height/2
	elseif(direction==9)then
		posX=bgPosX - bgSize.width/2
		posY=bgPosY + bgSize.height/2
	end
	arrowSP:setPosition(ccp(posX,posY))
	dialogBg:addChild(arrowSP)
	local buffDescLb=GetTTFLabelWrap(getlocal("world_ground_buff_title"),25,CCSizeMake(410,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
	buffDescLb:setAnchorPoint(ccp(0,1))
	buffDescLb:setPosition(ccp(20,bgHeight - 250))
	dialogBg:addChild(buffDescLb)
	local posY=bgHeight - 250 - buffDescLb:getContentSize().height
	local attackCfg=worldBaseVoApi:getAttackGroundCfg(self.landVo.x,self.landVo.y)
	for k,v in pairs(attackCfg.attType) do
		local buffLb=GetTTFLabel(getlocal("world_ground_effect_"..v),23)
		buffLb:setAnchorPoint(ccp(0,1))
		buffLb:setPosition(ccp(20,posY))
		dialogBg:addChild(buffLb)

		local buffValue=attackCfg.attValue[k].."%"
		if(attackCfg.attValue[k]>=0)then
			buffValue="+"..buffValue
		end
		local buffValueLb=GetTTFLabel(buffValue,25)
		if(attackCfg.attValue[k]>0)then
			buffValueLb:setColor(G_ColorGreen)
		elseif(attackCfg.attValue[k]<0)then
			buffValueLb:setColor(G_ColorRed)
		end
		buffValueLb:setAnchorPoint(ccp(0,1))
		buffValueLb:setPosition(ccp(35 + buffLb:getContentSize().width,posY))
		dialogBg:addChild(buffValueLb)
		posY=posY-30
	end
end


