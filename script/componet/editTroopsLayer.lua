--- 已废弃，请使用 editTroopsLayerForPlane.lua
editTroopsLayer={}

function editTroopsLayer:new()
	local nc={
      clayer=nil,            --背景sprite
      layerNum=nil,
      type = 0,
      parentLayer=nil,
      isShowTank=nil,
      touchRect=CCRect(0,200,G_VisibleSizeWidth,G_VisibleSizeHeight-400),
      iconTab={},
      posTab={},
      -- queueNumTab={},
      touchArr={},
      multTouch=false,
      isMoved=false,
      firstOldPos=nil,
      secondOldPos=nil,
      touchedIcon=nil,
      touchedId=0,
      movedType=0, --0 原始 1 准备动  2正在动  3点在空白了
      iconLength=0,
      --移动到的
      movedIcon=nil,
      movedId=0,
      touchedScaleX=1,
      touchedScaleY=1,
      isShowTank=1,

      superEquipTroopsAdd = 0,

      tHeight = G_VisibleSizeHeight/2+240,
      notTouch = false,
      nullTankTb = {},
      nullHeroTb = {},
	  -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("newImage/soldier/soldierType1.plist"),
   --    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("newImage/soldier/soldierType2.plist"),
   --    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("newImage/soldier/soldierType4.plist"),
   --    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("newImage/soldier/soldierType8.plist"),
    }
    setmetatable(nc,self)
    self.__index=self

    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("newImage/soldier/soldierTypeSpecial1.plist")
    return nc
end

function editTroopsLayer:initLayer(type,layer,layerNum,callback,isLandTab,btnNum,notTouch,tPosY)

    self.layerNum=layerNum
    self.type=type
    self.parentLayer=layer

	self.clayer=CCLayer:create()
	layer:addChild(self.clayer,layerNum*20)

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    self.clayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.clayer:setTouchEnabled(true)

    -- 清理临时的超级装备
    superEquipVoApi:setTmpEquip(nil,type)

    if tPosY~=nil then
        self.tHeight = tPosY
    elseif type==2 then
        self.tHeight = G_VisibleSize.height/2+210
    elseif type==5 then
        if base.ma==1 then
            self.tHeight = G_VisibleSize.height-180
        else
            self.tHeight = G_VisibleSize.height-240
        end
    elseif type==7 or type==8 or type==9 then
        self.tHeight = G_VisibleSize.height-300
    elseif type==13 or type==14 or type==15 then
        self.tHeight = G_VisibleSize.height-280
    elseif type==17 or type==18 or type==31 or type==32 then
        self.tHeight = G_VisibleSize.height-220
    elseif type==33 then
        self.tHeight = G_VisibleSize.height/2+330
    elseif type==34 then
        self.tHeight = G_VisibleSize.height-180
    end

    local tHeight = self.tHeight
    
    local troopsBg = LuaCCScale9Sprite:createWithSpriteFrameName("troops_content_bg.png",CCRect(10, 10, 1, 1),function ()end)
    troopsBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-42,480))
    troopsBg:setTag(4534)
    troopsBg:setAnchorPoint(ccp(0.5,1))
    troopsBg:setPosition(ccp(G_VisibleSizeWidth/2,tHeight))
    layer:addChild(troopsBg)

    if notTouch == true then 
        self.notTouch = notTouch
        local grayBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
        grayBgSp:setOpacity(0)
        grayBgSp:setAnchorPoint(ccp(0.5,1))
        grayBgSp:setTouchPriority(-(self.layerNum-1)*20-10)
        grayBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,490))
        grayBgSp:setPosition(ccp(G_VisibleSizeWidth/2,tHeight))
        layer:addChild(grayBgSp)

        -- 禁止触摸
        self.clayer:setTouchEnabled(false) 
    end

    -- 统御提升带兵量
    local posX = 35
    local posY = tHeight+5
    local fontSize = G_textSize
    posY = posY + 5

    local function tipTouch()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tipsSize=25
        if G_isLongLanguage()==true then
            tipsSize=20
        end
        -- 提示文字
        local str1 = getlocal("superEquip_troops_add")
        local str2 = ""
        if base.warStatueSwitch == 1 then
            str1 = str1.."+"..getlocal("warStatue_title")
        end
        if G_getCurChoseLanguage()~="ar" then
            str1 = str1 .. ")"
        end
        if base.superEquipSwitch==1 then
            str1 = str1.."+"..getlocal("superEquip_infoAttup")
            str2 = getlocal("superEquip_player_troops_tip")
        end
        local infoTb = {" ",str2,str1," "}
        local tabColor = {nil,G_ColorYellowPro,nil,nil}
        -- 个人跨服战提示
        if type==7 or type==8 or type==9 then
            local str3 = getlocal("server_war_personal_troops_str1")
            local str4 = getlocal("server_war_personal_troops_str2",{serverWarPersonalCfg.tankeTransRate})
            local str5 = getlocal("server_war_personal_troops_str3")
            infoTb = {" ",str2,str1," ",str5," ",str4," ",str3," "}
            tabColor = {nil,G_ColorYellowPro,nil,nil,nil,nil,nil,nil,nil,nil}
        elseif type==10 then
            infoTb = {" ",str2,str1," ",getlocal("serverwarteam_tanks_tip5")," ",getlocal("serverwarteam_tanks_tip4")," ",getlocal("serverwarteam_tanks_tip3",{serverWarTeamCfg.tankeTransRate})," ",getlocal("serverwarteam_tanks_tip2",{math.floor(serverWarTeamCfg.setTroopsLimit/60)})," ",getlocal("serverwarteam_tanks_tip1")," "}
            tabColor = {nil,G_ColorYellowPro,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil}
        end
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum+1,infoTb,tipsSize,tabColor)
        sceneGame:addChild(dialogLayer,layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local tipItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",tipTouch,11,nil,nil)
    tipItem:setScale(0.86)
    tipItem:setAnchorPoint(ccp(0.5,0.5))
    tipItem:setPosition(ccp(tipItem:getContentSize().width/2+15,posY+15))
    local tipMenu = CCMenu:createWithItem(tipItem)
    tipMenu:setAnchorPoint(ccp(0,0))
    tipMenu:setPosition(ccp(0,0))
    tipMenu:setTouchPriority(-(layerNum-1)*20-3)
    layer:addChild(tipMenu,1)
    posX = tipItem:getPositionX() + tipItem:getContentSize().width/2*0.86

    -- 出征界面的载重和行军时间
    if type==2 then
        local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
        local fleetLb=GetTTFLabel(getlocal("fleetload",{fleetload}),fontSize)
        fleetLb:setAnchorPoint(ccp(0,0))
        fleetLb:setPosition(ccp(posX,posY))
        layer:addChild(fleetLb,2)
        fleetLb:setTag(19)
        posY = posY + fontSize + 5

        local help=false
        if isLandTab.type and isLandTab.type == 6 and isLandTab.allianceName and allianceVoApi:isSameAlliance(isLandTab.allianceName) then
            help=true
        end
        local selfCoord={playerVoApi:getMapX(),playerVoApi:getMapY()}
        local targetCoord={isLandTab.x,isLandTab.y}
        local moveTime=GetTimeStr(MarchTimeConsume(selfCoord,targetCoord,help))
        local moveTimeLb=GetTTFLabel(getlocal("costTime2",{moveTime}),fontSize)
        moveTimeLb:setAnchorPoint(ccp(0,0))
        moveTimeLb:setPosition(ccp(posX,posY))
        layer:addChild(moveTimeLb,2)
        posY = posY + fontSize + 5

        tipItem:setPosition(ccp(tipItem:getContentSize().width/2+15,posY+15))
    end
    -- 带兵总量
    local soldiersLb = GetTTFLabel(getlocal("player_leader_troop_num",{playerVoApi:getTotalTroops(self.type)}),fontSize)
    soldiersLb:setAnchorPoint(ccp(1,0))
    soldiersLb:setPosition(ccp(posX+soldiersLb:getContentSize().width,posY))
    layer:addChild(soldiersLb,2)
    soldiersLb:setTag(11055)
    soldiersLb:setColor(G_textColor2)
    posX = posX + soldiersLb:getContentSize().width
    -- 基础带兵量
    local soldiersLbNum1 = GetTTFLabel("("..playerVoApi:getTroopsLvNum(),fontSize)
    soldiersLbNum1:setAnchorPoint(ccp(0,0))
    soldiersLbNum1:setPosition(ccp(posX,posY))
    layer:addChild(soldiersLbNum1,2) 
    soldiersLbNum1:setColor(G_textColor2)
    posX = posX + soldiersLbNum1:getContentSize().width
    -- 军衔提升
    local soldiersLbNum2 = GetTTFLabel("+"..playerVoApi:getRankTroops(),fontSize)
    soldiersLbNum2:setColor(G_ColorYellow)
    soldiersLbNum2:setAnchorPoint(ccp(0,0))
    soldiersLbNum2:setPosition(ccp(posX,posY))
    layer:addChild(soldiersLbNum2,2)
    posX = posX + soldiersLbNum2:getContentSize().width
    -- 统率提升
    local soldiersLbNum3 = GetTTFLabel("+"..playerVoApi:getTroopsNum(),fontSize)
    soldiersLbNum3:setColor(G_ColorGreen)
    soldiersLbNum3:setAnchorPoint(ccp(0,0))
    soldiersLbNum3:setPosition(ccp(posX,posY))
    layer:addChild(soldiersLbNum3,2)
    posX = posX + soldiersLbNum3:getContentSize().width
    -- 繁荣度提升
    if base.switchBoom==1 and base.boomTroops==1 then
        local soldiersLbNum4 = GetTTFLabel("+"..boomVoApi:getTroopsAdd(),fontSize)
        soldiersLbNum4:setColor(G_ColorGreenNew)
        soldiersLbNum4:setAnchorPoint(ccp(0,0))
        soldiersLbNum4:setPosition(ccp(posX,posY))
        layer:addChild(soldiersLbNum4,2)
        soldiersLbNum4:setTag(11056)
        posX = posX + soldiersLbNum4:getContentSize().width
    end

    if base.warStatueSwitch==1 then
        local troopsAdd = warStatueVoApi:getTroopsAdd()
        local soldiersLbNum5 = GetTTFLabel("+"..troopsAdd,fontSize)
        soldiersLbNum5:setColor(G_ColorYellow2)
        soldiersLbNum5:setAnchorPoint(ccp(0,0))
        soldiersLbNum5:setPosition(ccp(posX,posY))
        soldiersLbNum5:setTag(11058)
        layer:addChild(soldiersLbNum5,2)
        posX = posX + soldiersLbNum5:getContentSize().width
    end

    local soldiersLbNum6 = GetTTFLabel(")",fontSize)
    soldiersLbNum6:setAnchorPoint(ccp(0,0))
    soldiersLbNum6:setPosition(ccp(posX,posY))
    layer:addChild(soldiersLbNum6,2)
    soldiersLbNum6:setColor(G_textColor2)
    posX = posX + soldiersLbNum6:getContentSize().width

    -- 超级装备加带兵量
    if base.superEquipSwitch==1 then
        local equipId = superEquipVoApi:getBattleEquip(self.type)
        -- 获取此类型的超级装备id
        local troopsAdd = superEquipVoApi:getTroopsAddById(equipId)
        local soldiersLbNum5 = GetTTFLabel("+"..troopsAdd,fontSize)
        soldiersLbNum5:setColor(G_ColorEquipPurple)
        soldiersLbNum5:setAnchorPoint(ccp(0,0))
        soldiersLbNum5:setPosition(ccp(posX+3,posY))
        soldiersLbNum5:setTag(11057)
        layer:addChild(soldiersLbNum5,2)
    end
    

    --最大战力
    local function touchBestFight()
        if newGuidMgr:checkIfTouchBestFight() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)
        local function bestFightFunc()
            -- 获取最大战力
            local maxTb,heroTb,maxSuperEquipId=tankVoApi:getBestTanks(type)
            -- 先选择最大强度的装备
            if maxSuperEquipId~=nil then
                self:showSuperEquipBtn(troopsBg,maxSuperEquipId,true)
            end
            for i=1,6,1 do
                local spA = layer:getChildByTag(i):getChildByTag(2)
                if spA~=nil then
                    tankVoApi:deleteTanksTbByType(type,i)
                    spA:removeFromParentAndCleanup(true)
                end
                --将领文字变成无
                heroVoApi:deletTroopsByPos(i,type)
                -- local tankSp=tolua.cast(layer:getChildByTag(i),"LuaCCSprite")
            end
            for k,v in pairs(maxTb) do
                local sp=layer:getChildByTag(k)
                tankVoApi:setTanksByType(type,k,v[1],v[2])
                self:addTouchSp(type,sp,v[1],v[2],layerNum,layer,1)    
            end
            -- 重置数量
            self:resetQueueNum()
            local hVo
            local nameBg
            local heroLb
            --将领文字变更
            for k,v in pairs(heroTb) do
                heroVoApi:setTroopsByPos(k,v,type)
                hVo=heroVoApi:getHeroByHid(v)
                nameBg=layer:getChildByTag(65760+k)
                heroLb=tolua.cast(nameBg:getChildByTag(12),"CCLabelTTF")
                if hVo then
                    local heroName=""
                    if heroListCfg[hVo.hid] then
                        heroName=getlocal(heroListCfg[hVo.hid].heroName)
                    end
                    local level=hVo.level or 1
                    local productOrder=hVo.productOrder or 1
                    if heroName and heroName~="" and heroLb then
                        local heroStr="Lv."..level.." "..heroName
                        heroStr=G_getPointStr(heroStr,nameBg:getContentSize().width,20)
                        heroLb:setString(heroStr)
                    end 
                    -- 将领星星
                    local star=productOrder
                    local starSize=13
                    local starSp
                    local px
                    local py
                    for i=1,star do
                        starSp=tolua.cast(nameBg:getChildByTag(200+i),"CCSprite")
                        if starSp then
                            px=nameBg:getContentSize().width/2-starSize/2*(star-1)+starSize*(i-1)
                            py=nameBg:getContentSize().height
                            starSp:setPosition(ccp(px,py))
                            starSp:setVisible(true)
                        end
                    end
                else
                    if heroLb then
                        heroLb:setString(getlocal("fight_content_null"))
                    end
                    for i=1,5 do
                        local starSp = tolua.cast(nameBg:getChildByTag(200+i),"CCSprite")
                        if starSp then
                            starSp:setVisible(false)
                        end
                    end
                end
            end

            if type==2 then
                local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
                local temLayer=tolua.cast(layer,"CCLayer")
                local fleetLb=temLayer:getChildByTag(19)
                fleetLb=tolua.cast(fleetLb,"CCLabelTTF")
                fleetLb:setString(getlocal("fleetload",{fleetload}))
            end
            newGuidMgr:toNextAfterDone()
        end

        local function onGetTech()
            local techFlag=checkPointVoApi:getTechFlag()
            if techFlag==-1 then
                local function challengeRewardlistCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        bestFightFunc()
                        checkPointVoApi:setTechFlag(1)
                    end
                end
                socketHelper:challengeRewardlist(challengeRewardlistCallback)            
            else
                bestFightFunc()
            end
        end
        local function onGetAccessory()
            local alienTechOpenLv=base.alienTechOpenLv or alienTechCfg.openlevel
            if base.alien==1 and base.richMineOpen==1 and alienTechVoApi and alienTechVoApi.getTechData and playerVoApi:getPlayerLevel()>=alienTechOpenLv then
                alienTechVoApi:getTechData(onGetTech)
            else
                onGetTech()
            end
        end
        if base.ifAccessoryOpen==1 and accessoryVoApi.dataNeedRefresh==true then
            accessoryVoApi:refreshData(onGetAccessory)
        else
            onGetAccessory()
        end
    end
    local bestItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",touchBestFight,nil,getlocal("autoMaxPower"),G_midBtnSize)
    local bestMenu
    if type==2 and isLandTab and isLandTab.type and isLandTab.type > 0 and (isLandTab.type < 7 or isLandTab.type == 9) then
        --最大载重
        local function touchMaxCarry()
            PlayEffect(audioCfg.mouseClick)
            -- 获取最大载重
            local maxTb,heroTb=tankVoApi:getMaxCarryTanks(type)
            if maxTb == nil then
                return
            end

            for i=1,6,1 do
                local spA = layer:getChildByTag(i):getChildByTag(2)
                if spA~=nil then
                    tankVoApi:deleteTanksTbByType(type,i)
                    spA:removeFromParentAndCleanup(true)
                end
                --将领文字变成无
                heroVoApi:deletTroopsByPos(i,type)
            end
            for k,v in pairs(maxTb) do
                local sp=layer:getChildByTag(k)
                tankVoApi:setTanksByType(type,k,v[1],v[2])
                self:addTouchSp(type,sp,v[1],v[2],layerNum,layer,1)    
            end
            -- 重置数量
            self:resetQueueNum()
            local hVo
            local nameBg
            local heroLb
            --将领文字变更
            for k,v in pairs(heroTb) do
                heroVoApi:setTroopsByPos(k,v,type)
                hVo=heroVoApi:getHeroByHid(v)
                nameBg=layer:getChildByTag(65760+k)
                heroLb=tolua.cast(nameBg:getChildByTag(12),"CCLabelTTF")
                if hVo then
                    local heroName=""
                    if heroListCfg[hVo.hid] then
                        heroName=getlocal(heroListCfg[hVo.hid].heroName)
                    end
                    local level=hVo.level or 1
                    local productOrder=hVo.productOrder or 1
                    if heroName and heroName~="" and heroLb then
                        local heroStr="Lv."..level.." "..heroName
                        heroStr=G_getPointStr(heroStr,nameBg:getContentSize().width,20)
                        heroLb:setString(heroStr)
                    end 
                    -- 将领星星
                    local star=productOrder
                    local starSize=13
                    local starSp
                    local px
                    local py
                    for i=1,star do
                        starSp=tolua.cast(nameBg:getChildByTag(200+i),"CCSprite")
                        if starSp then
                            px=nameBg:getContentSize().width/2-starSize/2*(star-1)+starSize*(i-1)
                            py=nameBg:getContentSize().height
                            starSp:setPosition(ccp(px,py))
                            starSp:setVisible(true)
                        end
                    end
                else
                    if heroLb then
                        heroLb:setString(getlocal("fight_content_null"))
                    end
                    for i=1,5 do
                        local starSp = tolua.cast(nameBg:getChildByTag(200+i),"CCSprite")
                        if starSp then
                            starSp:setVisible(false)
                        end
                    end
                end
            end

            if type==2 then
                local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
                local temLayer=tolua.cast(layer,"CCLayer")
                local fleetLb=temLayer:getChildByTag(19)
                fleetLb=tolua.cast(fleetLb,"CCLabelTTF")
                fleetLb:setString(getlocal("fleetload",{fleetload}))
            end
        end

        local maxCarryItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",touchMaxCarry,nil,getlocal("editTroops_maxCarry"),G_midBtnSize)
        local maxCarryMenu = CCMenuItemToggle:create(bestItem)
        maxCarryMenu:addSubItem(maxCarryItem)
        local function changeHandler()
            if maxCarryMenu:getSelectedIndex()==0 then
                touchMaxCarry()
            else
                touchBestFight()
            end
        end
        maxCarryMenu:registerScriptTapHandler(changeHandler)
        bestMenu=CCMenu:createWithItem(maxCarryMenu)
    else
        bestMenu=CCMenu:createWithItem(bestItem)
    end
    bestMenu:setPosition(ccp(520,80))
    bestMenu:setTouchPriority((-(layerNum-1)*20-5));
    layer:addChild(bestMenu)
    if type==3 then
        if btnNum==4 then
            bestMenu:setPosition(ccp(393,80)) 
            bestItem:setScale(0.85)
        else
            bestMenu:setPosition(ccp(320,80)) 
        end
    elseif type==1 or type==2 or type==5 or type==10 or type==12 or type==13 or type==14 or type==15 or type==17 or type==30 or type==32 or (type>=35 and type<=39) then
        bestMenu:setPosition(ccp(320,80))  
    elseif type==7 or type==8 or type==9 or type==24 or type==25 or type==26 then
        bestMenu:setPosition(ccp(320,70))
    elseif type==33 then
        if notTouch==nil then
            bestMenu:setPosition(ccp(180,75))
        else
            bestMenu:setPosition(ccp(9999,9999))
            bestMenu:setVisible(false)
        end
    elseif type==34 or type==27 or type==28 or type==29 then
        bestMenu:setPosition(ccp(9999,9999))
        bestMenu:setVisible(false)
    elseif type==11 then
        bestItem:setScale(0.8)
        bestMenu:setPosition(ccp(393,80))
    end
    -- 推荐将领
    local function bestHero()
        PlayEffect(audioCfg.mouseClick)
        local maxTb=heroVoApi:bestHero(type,tankTb)
        for i=1,6,1 do
            local spA=layer:getChildByTag(i):getChildByTag(2)
            if spA~=nil then
                heroVoApi:deletTroopsByPos(i,type)
                spA:removeFromParentAndCleanup(true)
            end
        
        end
        for k,v in pairs(maxTb) do
            local sp=layer:getChildByTag(k)
            heroVoApi:setTroopsByPos(k,v,type)
            local hvo=heroVoApi:getHeroByHid(v) 
            if hvo then
                self:addHeroTouchSp(type,sp,hvo.hid,hvo.productOrder,layerNum,layer,2)  
            else
                local sp = tolua.cast(layer:getChildByTag(k),"CCSprite")
                if sp then
                    sp:setOpacity(0)
                end
            end
        end
    end
    local bestHeroItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnCancleSmall.png",bestHero,nil,getlocal("bestHero"),25)
    local bestHeroMenu=CCMenu:createWithItem(bestHeroItem);
    bestHeroMenu:setPosition(ccp(520,80))
    bestHeroMenu:setTouchPriority((-(layerNum-1)*20-5));
    layer:addChild(bestHeroMenu)
    if type==3 then
        if btnNum==4 then
            bestHeroMenu:setPosition(ccp(393,80)) 
            bestHeroItem:setScale(0.85)
        else
            bestHeroMenu:setPosition(ccp(320,80)) 
        end
    elseif type==1 or type==2 or type==5 or type==10 or type==12 or type==13 or type==14 or type==15 or type==17 or type==30 or type==32 or (type>=35 and type<=39) then
        bestHeroMenu:setPosition(ccp(320,80))
    elseif type==7 or type==8 or type==9 or type==24 or type==25 or type==26 then
        bestHeroMenu:setPosition(ccp(320,70))
    elseif type==33 then
        if notTouch==nil then
            bestHeroMenu:setPosition(ccp(180,75))
        else
            bestHeroMenu:setPosition(ccp(9999,9999))
            bestHeroMenu:setVisible(false)
        end
    elseif type==34 or type==27 or type==28 or type==29 then
        bestHeroMenu:setPosition(ccp(9999,9999))
        bestHeroMenu:setVisible(false)
    elseif type==11 then
        bestHeroItem:setScale(0.8)
        bestHeroMenu:setPosition(ccp(393,80))
    end
    bestHeroMenu:setVisible(false)

    local changeMenu=CCMenu:create()

    -- 显示舰队时的按钮
    local switchSp1 = CCSprite:createWithSpriteFrameName("troops_show_fleet.png")
    local switchSp2 = CCSprite:createWithSpriteFrameName("troops_show_fleet.png")
    switchSp2:setScale(0.97)
    local menuItemSp1 = CCMenuItemSprite:create(switchSp1,switchSp2)

    -- 显示将领时的按钮
    local switchSp3 = CCSprite:createWithSpriteFrameName("troops_show_hero.png")
    local switchSp4 = CCSprite:createWithSpriteFrameName("troops_show_hero.png")
    switchSp4:setScale(0.97)
    local menuItemSp2 = CCMenuItemSprite:create(switchSp3,switchSp4)
    local changeItem = CCMenuItemToggle:create(menuItemSp1)
    changeItem:addSubItem(menuItemSp2)
    changeItem:setAnchorPoint(CCPointMake(0,0))
    changeItem:setPosition(ccp(troopsBg:getContentSize().width-changeItem:getContentSize().width-4,troopsBg:getContentSize().height-changeItem:getContentSize().height-4))
    local function changeHandler()
        print("点击更换按钮了",changeItem:getSelectedIndex())
        if changeItem:getSelectedIndex()==0 then
            self:changeHeroOrTank(type,1,layer,layerNum,1)
            bestHeroMenu:setVisible(false)
            bestMenu:setVisible(true)
        else
            self:changeHeroOrTank(type,2,layer,layerNum,1)
            bestHeroMenu:setVisible(true)
            bestMenu:setVisible(false)
        end
        if callback then
            callback(changeItem:getSelectedIndex())
        end
    end
    changeItem:registerScriptTapHandler(changeHandler)
    changeMenu:addChild(changeItem)
    changeMenu:setAnchorPoint(ccp(0,0))
    changeMenu:setPosition(ccp(0,0))
    if type==33 and notTouch~=nil then
        changeMenu:setTouchPriority(-(layerNum-1)*20-11)
    elseif type==18 or type==31 or type==34 then
        changeMenu:setTouchPriority(-(layerNum-1)*20-11)
    elseif ((type>=35 and type<=37) or type==27) and notTouch==true then
        changeMenu:setTouchPriority(-(layerNum-1)*20-11)
    else
        changeMenu:setTouchPriority(-(layerNum-1)*20-5)
    end
    changeItem:setSelectedIndex(0)
    troopsBg:addChild(changeMenu,1)
    
    self:changeHeroOrTank(type,1,layer,layerNum,0)

    if newGuidMgr.checkIfAutoSelectBestFight and newGuidMgr:checkIfAutoSelectBestFight() == true then
        touchBestFight()
    end

    -- 是否显示英雄按钮
    local showHeroFlag = false
    -- 将领开关没开
    if base.heroSwitch==1 then
        -- 远征军判断是否还有未阵亡将领
        if type==11 then
            if SizeOfTable(heroVoApi:getCanSetBestHeroListExpedition())>0 then
                showHeroFlag = true
            end
        else
            if heroVoApi:isHaveHero()==true then
                showHeroFlag = true
            end
        end
    end
    -- 不显示将领按钮
    if showHeroFlag==false then
        changeItem:setVisible(false)
        changeItem:setPosition(ccp(10000,0))

        local heroSp = CCSprite:createWithSpriteFrameName("troops_no_hero.png")
        heroSp:setAnchorPoint(ccp(1,1))
        heroSp:setPosition(ccp(troopsBg:getContentSize().width-4,troopsBg:getContentSize().height-4))
        troopsBg:addChild(heroSp)
    end

    -- 是否显示超级武器
    local showSuperEquipFlag = superEquipVoApi:checkIfHadEquip()
    if showSuperEquipFlag==true then
        -- 获取此类型的超级装备id
        local battleEquip = superEquipVoApi:getBattleEquip(self.type)
        -- print("battleEquip",battleEquip)
        local showEmptyEquipFlag = false
        if self.type==11 then
            showEmptyEquipFlag = true
        end
        if battleEquip==nil or showEmptyEquipFlag==true then
            self:showEmptyEquipBtn(troopsBg)
        else
            self:showSuperEquipBtn(troopsBg,battleEquip,nil,0)
        end
    else
        local equipSp = CCSprite:createWithSpriteFrameName("troops_no_equip.png")
        equipSp:setAnchorPoint(ccp(0,0))
        equipSp:setPosition(ccp(4,4))
        troopsBg:addChild(equipSp)
    end

    -- 不显示最大战力与推荐将领按钮
    if (type==18 or type==31) or (type>=35 and type<=39 and notTouch==true) then
        bestMenu:setVisible(false)
        bestMenu:setPosition(ccp(10000,0))
        bestHeroMenu:setVisible(false)
        bestHeroMenu:setPosition(ccp(10000,0))
    end

end

function editTroopsLayer:touchBlank(tag,isShowTank)
    -- print("点击添加",tag,isShowTank)
    if G_checkClickEnable()==false then
        do
            return
        end
    end
    if self.type==18 or type==31 then
        do return end
    end

    if isShowTank==1 then
        --士兵
        if self.type==4 and allianceWarVoApi:getSelfOid()>0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4008"),30)
            do
                return
            end
        end
        
        local function callBack(id,num)
            local sp=self.parentLayer:getChildByTag(tag)
            tankVoApi:setTanksByType(self.type,tag,id,num)
            self:addTouchSp(self.type,sp,id,num,self.layerNum,self.parentLayer,isShowTank)
        end
        G_showSelectFleetDialog(self.type,self.layerNum+1,callBack)
        
        PlayEffect(audioCfg.mouseClick)

        if type==2 then
            local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
            local temLayer=tolua.cast(self.parentLayer,"CCLayer")
            local fleetLb=temLayer:getChildByTag(19)
            fleetLb=tolua.cast(fleetLb,"CCLabelTTF")
            fleetLb:setString(getlocal("fleetload",{fleetload}))
        end
    else
        --将领
        local function callBack(hid,productOrder)
        local sp=self.parentLayer:getChildByTag(tag)
        heroVoApi:setTroopsByPos(tag,hid,self.type)
        self:addHeroTouchSp(self.type,sp,hid,productOrder,self.layerNum,self.parentLayer,2)
        end
        require "luascript/script/game/scene/gamedialog/heroDialog/selectHeroDialog"
        selectHeroDialog:showselectHeroDialog(self.type,self.layerNum+1,callBack)
        PlayEffect(audioCfg.mouseClick)
    end
end


function editTroopsLayer:changeHeroOrTank(type,isShowTank,layer,layerNum,isFirst,tankTb,heroTb,equipId)

    local tHeight = self.tHeight
    -- 刷新超级装备
    if isFirst==2 then
        if superEquipVoApi:checkIfHadEquip() == true then    
            battleEquip = superEquipVoApi:getBattleEquip(type)
            if equipId then
                battleEquip = equipId
                if battleEquip=="0" then
                    battleEquip = nil
                end
            end
            local troopsBg = tolua.cast(layer:getChildByTag(4534),"CCSprite")
            if battleEquip==nil then
                self:showEmptyEquipBtn(troopsBg)
            else
                self:showSuperEquipBtn(troopsBg,battleEquip,nil,isFirst)
            end
        end
    end

    local tanksTb=tankVoApi:getTanksTbByType(type)
    if tankTb then
        tanksTb = tankTb
    end
    -- if type==5 then--军演时如果装备大师发生了变化，这里显示的部队数量也要重新检查
    --     -- 检查当前最大带兵量
    --     local maxTroopsNum = playerVoApi:getTotalTroops(type)
    --     for k,v in pairs(tanksTb) do
    --         if v[1] and v[2] then
    --             if v[2]>maxTroopsNum then
    --                 v[2] = maxTroopsNum
    --             end
    --         end
    --     end
    -- end

    -- if type==4 then
    --     if allianceWarVoApi:getSelfOid()>0 then
    --        tanksTb=tankVoApi:getTanksTbByType(6)
    --     end
    -- end

    self.isShowTank=isShowTank
    
    -- 排列按钮
    for i=0,1,1 do
        for j=0,2,1 do
            local tag=((j+1)+(i*3))
            local bgSp = tolua.cast(layer:getChildByTag(tag),"CCSprite")
            if bgSp ==nil then
                -- 有舰队或者将领才显示
                bgSp=CCSprite:createWithSpriteFrameName("troops_item_bg.png")
                bgSp:setTag(tag)
                bgSp:setOpacity(0)
                local tankX = 441
                local tankY = 98
                local yOff = 35
                -- 第一行需要向左移
                if j==0 then
                    tankX = 397
                elseif j==2 then -- 第二行需要向右移
                    tankX = 483
                end
                bgSp:setPosition(tankX-(bgSp:getContentSize().width-24)*i,tHeight-tankY-bgSp:getContentSize().height*j-yOff*j)
                layer:addChild(bgSp,2)

                local bgSp1 = CCSprite:createWithSpriteFrameName("troops_item_bg.png")
                bgSp1:setPosition(bgSp:getPositionX(),bgSp:getPositionY())
                layer:addChild(bgSp1,1)

                -- 舰队为空时显示
                local nullTankSp = CCSprite:createWithSpriteFrameName("troops_null_tank.png")
                nullTankSp:setAnchorPoint(ccp(0.5,0.5))
                nullTankSp:setPosition(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height/2))
                nullTankSp:setVisible(false)
                bgSp1:addChild(nullTankSp,1)
                self.nullTankTb[tag] = nullTankSp

                -- 英雄为空时显示
                local nullHeroSp = CCSprite:createWithSpriteFrameName("troops_null_hero.png")
                nullHeroSp:setAnchorPoint(ccp(0.5,0.5))
                nullHeroSp:setPosition(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height/2))
                nullHeroSp:setVisible(false)
                bgSp1:addChild(nullHeroSp,1)
                self.nullHeroTb[tag] = nullHeroSp

                local queueNum=CCSprite:createWithSpriteFrameName("troops_pos_"..tag..".png")
                queueNum:setAnchorPoint(ccp(1,0))
                queueNum:setPosition(ccp(bgSp1:getContentSize().width-8,8))   --(ccp(bgSp1:getContentSize().width/2,bgSp1:getContentSize().height/2))
                bgSp1:addChild(queueNum,1)

                self.posTab[tag] = ccp(bgSp:getPositionX(),bgSp:getPositionY())
                self.iconTab[tag] = bgSp

                -- 头顶文字背景
                local headNameBg=CCSprite:createWithSpriteFrameName("troops_name_bg.png")
                headNameBg:setAnchorPoint(ccp(0.5,0.5))
                headNameBg:setPosition(ccp(bgSp:getPositionX()-15,bgSp:getPositionY()+bgSp:getContentSize().height/2+headNameBg:getContentSize().height/2))
                headNameBg:setTag(65760+tag)
                layer:addChild(headNameBg,3)

                local gsize = 20
                if G_getCurChoseLanguage()=="en" then
                    gsize = 16
                end

                -- 头顶显示文字
                local headNameLb=GetTTFLabel(getlocal("fight_content_null"),gsize)
                headNameLb:setAnchorPoint(ccp(0.5,0.5))
                headNameLb:setPosition(ccp(headNameBg:getContentSize().width/2,headNameBg:getContentSize().height/2))
                headNameLb:setTag(12)
                headNameBg:addChild(headNameLb,1)

                -- 头顶显示将领的时候显示品质星级
                local star = 5
                local px = 0
                local py = 0
                local starSize = 13
                local starSp
                for i=1,star do
                    starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
                    starSp:setScale(starSize/starSp:getContentSize().width)
                    px = headNameBg:getContentSize().width/2-starSize/2*(star-1)+starSize*(i-1)
                    py = headNameBg:getContentSize().height
                    starSp:setPosition(ccp(px,py))
                    starSp:setTag(200+i)
                    headNameBg:addChild(starSp,1)
                    starSp:setVisible(false)
                end
            end

            -- 每次切换需要刷新背景
            bgSp:setOpacity(0)
            -- 移除掉之前add的touchSp,准备添加新的舰队或将领
            if bgSp:getChildByTag(2) then
                local sp2=bgSp:getChildByTag(2)
                if sp2 then
                    sp2:removeFromParentAndCleanup(true)
                end
            end

            local htb = {0,0,0,0,0,0}
            local isSetHeroTroops=false
            -- 初始化
            if isFirst==0 then
                if type==1 then
                    htb=heroVoApi:getDefHeroList()
                    isSetHeroTroops=true
                elseif type==3 then
                    htb=heroVoApi:getStoryHeroList()
                    isSetHeroTroops=true
                elseif type==5 then
                    htb=heroVoApi:getArenaHeroList()
                    isSetHeroTroops=true
                elseif type==4 then
                    htb=heroVoApi:getAllianceHeroList()
                    isSetHeroTroops=true
                elseif type==7 or type==8 or type==9 then
                    htb=heroVoApi:getServerWarHeroList(type-6)
                    isSetHeroTroops=true
                elseif type==10 then
                    htb=heroVoApi:getServerWarTeamHeroList()
                    isSetHeroTroops=true
                elseif type==12 then
                    htb=heroVoApi:getBossHeroList()
                   isSetHeroTroops=true
                elseif type==13 or type==14 or type==15 then
                    htb=heroVoApi:getWorldWarHeroList(type-12)
                    isSetHeroTroops=true
                elseif type==17 then
                    htb=heroVoApi:getLocalWarHeroList()
                    isSetHeroTroops=true
                elseif type==18 then
                    htb=heroVoApi:getLocalWarCurHeroList()
                    isSetHeroTroops=true
                elseif type==24 or type==25 or type==26 then
                    htb=heroVoApi:getServerWarLocalHeroList(type-23)
                    isSetHeroTroops=true
                elseif type==27 or type==28 or type==29 then
                    htb=heroVoApi:getServerWarLocalCurHeroList(type-26)
                    isSetHeroTroops=true
                elseif type==30 then
                    htb=heroVoApi:getNewYearBossHeroList()
                    isSetHeroTroops=true
                elseif type==31 then
                    htb=heroVoApi:getAllianceWar2CurHeroList()
                    isSetHeroTroops=true
                elseif type==32 then
                    htb=heroVoApi:getAllianceWar2HeroList()
                    isSetHeroTroops=true
                elseif type==33 then
                    htb=heroVoApi:getDimensionalWarHeroList()
                    isSetHeroTroops=true
                elseif type==34 then
                    htb=heroVoApi:getServerWarTeamCurHeroList()
                    isSetHeroTroops=true
                elseif type==35 or type==36 or type==37 then
                    htb=heroVoApi:getAlienWeaponHeroList(type-34)
                    isSetHeroTroops=true
                elseif type==38 then
                    htb=heroVoApi:getAlienWeaponRobHeroList()
                    isSetHeroTroops=true
                elseif type==39 then
                    htb=heroVoApi:getAlienWeaponExploreHeroList()
                    isSetHeroTroops=true
                end
                if isSetHeroTroops==true then
                    heroVoApi:setTroopsByTb(htb)
                end
            elseif isFirst==2 then
                if heroTb then
                    htb=heroTb
                elseif type==7 or type==8 or type==9 then
                    htb=heroVoApi:getServerWarHeroList(type-6)
                elseif type==13 or type==14 or type==15 then
                    htb=heroVoApi:getWorldWarHeroList(type-12)
                elseif type==17 then
                    htb=heroVoApi:getLocalWarHeroList()
                elseif type==18 then
                    htb=heroVoApi:getLocalWarCurHeroList()
                elseif type==24 or type==25 or type==26 then
                    htb=heroVoApi:getServerWarLocalHeroList(type-23)
                elseif type==27 or type==28 or type==29 then
                    htb=heroVoApi:getServerWarLocalCurHeroList(type-26)
                elseif type==31 then
                    htb=heroVoApi:getAllianceWar2CurHeroList()
                elseif type==32 then
                    htb=heroVoApi:getAllianceWar2HeroList()
                elseif type==33 then
                    htb=heroVoApi:getDimensionalWarHeroList()
                elseif type==34 then
                    htb=heroVoApi:getServerWarTeamCurHeroList()
                elseif type==35 or type==36 or type==37 then
                    htb=heroVoApi:getAlienWeaponHeroList(type-34)
                elseif type==38 then
                    htb=heroVoApi:getAlienWeaponRobHeroList()
                elseif type==39 then
                    htb=heroVoApi:getAlienWeaponExploreHeroList()
                end
                heroVoApi:setTroopsByTb(htb)
            end

            -- 获取将领数据
            local hVo
            local productOrder
            if heroVoApi:isHaveTroops() then
                if heroVoApi:getTroopsHeroList()[tag]~=nil and heroVoApi:getTroopsHeroList()[tag]~=0 then
                    local hid = heroVoApi:getTroopsHeroList()[tag]
                    if hid and hid~=0 then
                        local hidArr=Split(hid,"-")
                        if hidArr and hidArr[1] then --and hidArr[2] and hidArr[3] then
                            hid = hidArr[1] --,tonumber(hidArr[2]) or 1,tonumber(hidArr[3]) or 1
                        end
                        hVo=heroVoApi:getHeroByHid(hid)
                        if hVo then
                            productOrder = hVo.productOrder
                            heroVoApi:setTroopsByPos(tag,hid,type)
                        end
                    end
                end
            end
            --显示舰队
            if isShowTank==1 then
                -- 显示舰队空时的底图
                self.nullTankTb[tag]:setVisible(true)
                self.nullHeroTb[tag]:setVisible(false)
                --底部将领信息
                local headNameBg = layer:getChildByTag(65760+tag)
                local headNameLb = tolua.cast(headNameBg:getChildByTag(12),"CCLabelTTF")
                if hVo then
                    local heroName=""
                    if heroListCfg[hVo.hid] then
                        heroName=getlocal(heroListCfg[hVo.hid].heroName)
                    end

                    local level=hVo.level or 1
                    local productOrder=hVo.productOrder or 1
                    if heroName and heroName~="" then
                        local heroStr="Lv."..level.." "..heroName
                        heroStr=G_getPointStr(heroStr,bgSp:getContentSize().width,18)
                        headNameLb:setString(heroStr)
                    end
                    local star=productOrder
                    for i=1,star do
                        local starSize=13
                        local starSpace=starSize
                        local starSp=tolua.cast(headNameBg:getChildByTag(200+i),"CCSprite")
                        if starSp then
                            local px=headNameBg:getContentSize().width/2-starSpace/2*(star-1)+starSpace*(i-1)
                            local py=headNameBg:getContentSize().height
                            starSp:setPosition(ccp(px,py))
                            starSp:setVisible(true)
                        end
                    end
                else
                    headNameLb:setString(getlocal("fight_content_null"))
                    local starSp
                    for i=1,5 do
                        starSp=tolua.cast(headNameBg:getChildByTag(200+i),"CCSprite")
                        if starSp then
                            starSp:setVisible(false)
                        end
                    end
                end

                -- 舰队图像
                if tanksTb~=nil and SizeOfTable(tanksTb)>0 then
                    if tanksTb[tag]~=nil and SizeOfTable(tanksTb[tag])>0 then
                        local id=tanksTb[tag][1]
                        local num=tanksTb[tag][2]
                        if id~=0 then
                            self:addTouchSp(type,bgSp,id,num,layerNum,layer,isShowTank)
                            bgSp:setOpacity(255)
                        end                
                    end
                end
            else --显示将领
                -- 显示将领空时的底图
                self.nullTankTb[tag]:setVisible(false)
                self.nullHeroTb[tag]:setVisible(true)
                --底部将领信息
                local headNameBg = layer:getChildByTag(65760+tag)
                local headNameLb = tolua.cast(headNameBg:getChildByTag(12),"CCLabelTTF")
                if tanksTb~=nil and SizeOfTable(tanksTb)>0 then
                    -- print("tanksTb[tag]",tanksTb[tag][1],tanksTb[tag][2])
                    if tanksTb[tag]~=nil and SizeOfTable(tanksTb[tag])>0 then
                        local id=tanksTb[tag][1]
                        local num=tanksTb[tag][2]
                        local tId=(tonumber(id) or tonumber(RemoveFirstChar(id)))
                        local tankStr=getlocal("item_type_number",{getlocal(tankCfg[tId].name),num})
                        tankStr=G_getPointStr(tankStr,bgSp:getContentSize().width,20)
                        headNameLb:setString(tankStr)
                    else
                        headNameLb:setString(getlocal("fight_content_null"))
                    end
                else
                    headNameLb:setString(getlocal("fight_content_null"))

                end
                -- 隐藏星星
                local starSp
                for i=1,5 do
                    starSp=tolua.cast(headNameBg:getChildByTag(200+i),"CCSprite")
                    if starSp then
                        starSp:setVisible(false)
                    end
                end
                if hVo then
                    bgSp:setOpacity(255)
                    self:addHeroTouchSp(type,bgSp,hVo.hid,hVo.productOrder,layerNum,layer,isShowTank)
                end
            end
        end
    end
end

function editTroopsLayer:touchSoldier(tag,isShowTank)
    if isShowTank~=1 then
        do return end
    end
    PlayEffect(audioCfg.mouseClick)
    if self.type==18 or self.type==31 or self.type==34 then
        do return end
    end
    if self.type==4 and allianceWarVoApi:getSelfOid()>0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4008"),30)
        do return end
    end

    local parent = self.iconTab[tag]
    parent:setOpacity(0)

    tankVoApi:deleteTanksTbByType(self.type,tag)
    local spA=parent:getChildByTag(2)
    spA:removeFromParentAndCleanup(true)

    if self.type==2 then
        local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
        local temLayer=tolua.cast(self.parentLayer,"CCLayer")
        local fleetLb=temLayer:getChildByTag(19)
        fleetLb=tolua.cast(fleetLb,"CCLabelTTF")
        fleetLb:setString(getlocal("fleetload",{fleetload}))
    end
        
end

function editTroopsLayer:addTouchSp(type,parent,id,num,layerNum,layer,isShowTank)

    local addLayer=CCLayer:create()
    parent:addChild(addLayer)
    addLayer:setTag(2)

    -- 显示背景
    parent:setOpacity(255)

    --士兵图像
    local touchSp= CCSprite:createWithSpriteFrameName(tankCfg[id].icon)
    touchSp:setPosition(ccp(33+touchSp:getContentSize().width*0.5/2,parent:getContentSize().height/2+5))
    touchSp:setScale(0.5)
    touchSp:setTag(9000+self.isShowTank)
    addLayer:addChild(touchSp,3)

    if isShowTank and isShowTank~=1 then
    end
    -- local cnOrDeXheightPos = nil
    -- local cnOrDeTheightPos = nil
    -- local cnOrDeXWidPos = nil
    -- local cnOrDeTNumheiPos = nil
    -- if G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" then
    --     cnOrDeXheightPos=25
    --     cnOrDeXWidPos=25
    --     cnOrDeTheightPos=55
    --     cnOrDeTNumheiPos=40
    -- else
    --     cnOrDeXheightPos=40
    --     cnOrDeXWidPos=40
    --     cnOrDeTheightPos=50
    --     cnOrDeTNumheiPos=30
    -- end
    -- 没设置部队时预设部队显示空图片，则需要在这里添加部队的类型
    if type~=18 and type~=31 and self.notTouch~=true then
        local spDelect=CCSprite:createWithSpriteFrameName("IconFault.png")
        spDelect:setAnchorPoint(ccp(1,0))
        spDelect:setScale(0.7)
        spDelect:setPosition(ccp(parent:getContentSize().width-8,8))
        addLayer:addChild(spDelect,5)
    end
    
    local nls = 20
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ja" then
        nls = 16
    end
    local soldiersLbName = GetTTFLabelWrap(getlocal(tankCfg[id].name),nls,CCSizeMake(130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    soldiersLbName:setAnchorPoint(ccp(0,0.5))
    soldiersLbName:setPosition(ccp(touchSp:getPositionX()+touchSp:getContentSize().width*0.5/2+3,touchSp:getPositionY()+touchSp:getContentSize().height*0.5/2-13))
    addLayer:addChild(soldiersLbName,2)
    
    local soldiersLbNum = GetTTFLabel(num,20)
    soldiersLbNum:setAnchorPoint(ccp(0,0.5))
    soldiersLbNum:setPosition(ccp(touchSp:getPositionX()+touchSp:getContentSize().width*0.5/2+3,touchSp:getPositionY()-touchSp:getContentSize().height*0.5/2+10))
    addLayer:addChild(soldiersLbNum,2)

    if type==2 then
        local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
        local temLayer=tolua.cast(layer,"CCLayer")
        local fleetLb=temLayer:getChildByTag(19)
        fleetLb=tolua.cast(fleetLb,"CCLabelTTF")
        fleetLb:setString(getlocal("fleetload",{fleetload}))
    end

end

function editTroopsLayer:touchHeroDelete(tag)
    if self.isShowTank==1 then
        do
            return
        end
    end
    PlayEffect(audioCfg.mouseClick)
    local type=self.type
    local parent = self.iconTab[tag]
    parent:setOpacity(0)
    if type==18 or type==31 or type==34 then
        do return end
    end
    if type==4 and allianceWarVoApi:getSelfOid()>0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4008"),30)

        do
            return
        end
    end
    heroVoApi:deletTroopsByPos(parent:getTag(),type)
    local spA=parent:getChildByTag(2)
    spA:removeFromParentAndCleanup(true)

    if type==2 then
        local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
        local temLayer=tolua.cast(layer,"CCLayer")
        if temLayer then
            local fleetLb=temLayer:getChildByTag(19)
            if fleetLb then
                fleetLb=tolua.cast(fleetLb,"CCLabelTTF")
                fleetLb:setString(getlocal("fleetload",{fleetload}))
            end
        end
    end
    
end
function editTroopsLayer:addHeroTouchSp(type,parent,hid,productOrder,layerNum,layer,isShowTank,isGary)
    local addLayer=CCLayer:create();
    parent:addChild(addLayer)
    addLayer:setTag(2)

    -- 显示背景
    parent:setOpacity(255)

    local spAdd=heroVoApi:getHeroIcon(hid,productOrder,isGary)
    spAdd:setScale(0.4)
    spAdd:setTag(9000+self.isShowTank)
    spAdd:setPosition(ccp(45+spAdd:getContentSize().width*0.4/2,parent:getContentSize().height/2+5))
    addLayer:addChild(spAdd)

    if isShowTank and isShowTank~=2 then
        -- touchSp:setTouchPriority(-(layerNum-1)*20-3)
        -- spAdd:setTouchPriority(-(layerNum-1)*20-3)
    end
    
    if type~=18 and type~=31 and self.notTouch~=true then
        local spDelect=CCSprite:createWithSpriteFrameName("IconFault.png")
        spDelect:setAnchorPoint(ccp(1,0))
        spDelect:setScale(0.7)
        spDelect:setPosition(ccp(parent:getContentSize().width-8,8))
        addLayer:addChild(spDelect,5)
    end
    local heroNameLb = GetTTFLabelWrap(heroVoApi:getHeroName(hid),G_t6,CCSizeMake(130,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    heroNameLb:setAnchorPoint(ccp(0,0.5))
    heroNameLb:setPosition(ccp(spAdd:getPositionX()+spAdd:getContentSize().width*0.4/2+8,spAdd:getPositionY()+spAdd:getContentSize().height*0.4/2-13))
    addLayer:addChild(heroNameLb,2)
    local color=heroVoApi:getHeroColor(productOrder)
    heroNameLb:setColor(color)

    local heroLvLb = GetTTFLabel("LV."..heroVoApi:getHeroByHid(hid).level,20)
    heroLvLb:setAnchorPoint(ccp(0,0.5))
    heroLvLb:setPosition(ccp(spAdd:getPositionX()+spAdd:getContentSize().width*0.4/2+10,spAdd:getPositionY()-spAdd:getContentSize().height*0.4/2+10))
    addLayer:addChild(heroLvLb,2)

end

function editTroopsLayer:isHasIconWithPos(x,y,isMoveEnd)
    local tIcon = nil
    local idx = 0


    if isMoveEnd==true then
        for i=1,6 do


            local tempIcon = self.iconTab[i]

            local tPos = self.posTab[i]
            local tRect = CCRect(tPos.x-100,tPos.y-tempIcon:getContentSize().height/2,200,tempIcon:getContentSize().height)

            if tRect:containsPoint(ccp(x,y))==true then

                local isTouchedSoldier = false
                if tempIcon:getChildByTag(2) then
                    isTouchedSoldier=true
                end

                return tempIcon,i,isTouchedSoldier


            end
        end
    else
        for i=1,6 do

            local tempIcon = self.iconTab[i]

            local tPos = self.posTab[i]        
            local tRect = CCRect(tPos.x-tempIcon:getContentSize().width/2,tPos.y-tempIcon:getContentSize().height/2,tempIcon:getContentSize().width,tempIcon:getContentSize().height)

            -- print("touch pos",tPos.x,tPos.y,tPos.x-tempIcon:getContentSize().width/2,tPos.y-tempIcon:getContentSize().height/2,tempIcon:getContentSize().width,tempIcon:getContentSize().height)

            if tRect:containsPoint(ccp(x,y))==true then

                local isTouchedSoldier = false
                if tempIcon:getChildByTag(2) then
                    isTouchedSoldier=true
                end

                return tempIcon,i,isTouchedSoldier
            end
        end
    end

    return tIcon,idx
end

function editTroopsLayer:beginSwitch()
    if self.isMoved==false and self.movedType==1 then
        if self.touchedIcon~=nil then
            print("beginSwitch")
            self.movedType=2
            self.touchedIcon:setScale(1.15)
            self.parentLayer:reorderChild(self.touchedIcon,8)
        end
    end
end

function editTroopsLayer:touchEvent(fn,x,y,touch)
    -- print("touchEvent",fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=1 or self.touchRect:containsPoint(ccp(x,y))==false then
            return 0
        end

        if self.parentLayer:isVisible()==false then
            return 0
        end

        local tIcon,tId,isTouchedSoldier = self:isHasIconWithPos(x,y)
        print("touch event",self.type,tId,isTouchedSoldier)
        if tIcon==nil or tId==0 then
            return 0
        end

        self.touchedIcon=tIcon
        self.touchedId=tId

        if isTouchedSoldier==true then
            local function startMove()
                self:beginSwitch()
            end
            local callFuncS = CCCallFunc:create(startMove)
            local delayAction=CCDelayTime:create(1.0)
            local seq=CCSequence:createWithTwoActions(delayAction,callFuncS)
            self.touchedIcon:runAction(seq)
            self.movedType=1

        else
            self.movedType=3

        end

        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            local temTouch= tolua.cast(v,"CCTouch")
            if self and temTouch then
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex=touchIndex+1
        end
        if touchIndex==1 then
            self.secondOldPos=nil
            self.lastTouchDownPoint=self.firstOldPos
        end
        if SizeOfTable(self.touchArr)>1 then
            self.multTouch=true
        else
            self.multTouch=false
        end
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
             do
                return
             end
        end

        if self.movedType==3 then
             do
                return
             end
        end

        self.isMoved=true
        if self.multTouch==true then --双点触摸

        else --单点触摸

            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos=ccpSub(curPos,self.firstOldPos)
            -- 部分安卓设备可能存在灵敏度问题
            local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
            if G_isIOS()==false then
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<13 then
                    self.isMoved=false
                    do return end
                end
            else
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<50 then
                    self.isMoved=false
                    do return end
                end
            end
            if self.movedType==1 then
                self.touchedIcon:stopAllActions()
                self.movedType=2
                self.touchedIcon:setScale(1.2)
                self.parentLayer:reorderChild(self.touchedIcon,8)
            end

            if self.movedType==2 then
                self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
                local tmpPos=ccpAdd(ccp(self.touchedIcon:getPosition()),ccp(moveDisPos.x,moveDisPos.y))
                self.touchedIcon:setPosition(tmpPos)
                self.firstOldPos=curPos
                self.isMoving=true

                -- 移动到的
                local tIcon,tId,isTouchedSoldier  = self:isHasIconWithPos(self.touchedIcon:getPositionX(),self.touchedIcon:getPositionY(),true)
                if tId~=self.movedId and self.movedIcon then

                    local tempSp = nil
                    if self.movedIcon and self.movedIcon:getChildByTag(2) then
                        tempSp = tolua.cast(self.movedIcon:getChildByTag(2):getChildByTag(12),"CCSprite")
                    end
                    if tempSp then
                        tempSp:setOpacity(255)
                    end
                    self.movedIcon=nil
                    self.movedId=0
                    
                end

                if tIcon~=nil and tId~=0 and isTouchedSoldier and tId~=self.movedId and tId~=self.touchedId then
                    self.movedIcon=tIcon
                    local tempSp = nil
                    if tIcon:getChildByTag(2) then
                        tempSp = tolua.cast(tIcon:getChildByTag(2):getChildByTag(12),"CCSprite")
                    end
                    if tempSp then
                        tempSp:setOpacity(100)
                    end
                    self.movedId=tId
                end
            end
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
             do
                return
             end
        end
        if self.touchArr[touch]~=nil then
           self.touchArr[touch]=nil
           local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex=touchIndex+1
            end
            if touchIndex==1 then
                self.secondOldPos=nil
            end
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
        end
        if self.isMoving==true then
            self.isMoving=false

            local tmpToPos=ccp(self.touchedIcon:getPosition())

            local positionY = G_VisibleSizeHeight/2-10-32+5

            local positionX=120+(self.touchedId-1)*200

            local XL = 0

            --优化拖动
            if (x-positionX > 30 and x-positionX <100) then
                XL=100
            end
            if (x-positionX > -100 and x-positionX < -30) then
                XL=-100
            end

            -- local tIcon,tId = self:isHasIconWithPos(x+XL,y,true)
            local tIcon,tId = self:isHasIconWithPos(self.touchedIcon:getPositionX(),self.touchedIcon:getPositionY(),true)

            local iconPos = nil


            if tIcon~=nil and tId~=0 and tId~=self.touchedId then

                tIcon:setPosition(self.posTab[self.touchedId])
                self:shakeIt(tIcon)
                self.iconTab[self.touchedId]=tIcon
                self.iconTab[tId]=self.touchedIcon

                tIcon:setTag(self.touchedId)
                self.touchedIcon:setTag(tId)

                iconPos=self.posTab[tId]

                if self.isShowTank==1 then
                    tankVoApi:exchangeTanksByType(self.type,self.touchedId,tId)
                else
                    heroVoApi:exchangeHerosByType(self.type,self.touchedId,tId)
                end
                
                self:checkButtomName(self.touchedId)
                self:checkButtomName(tId)
            end

            if iconPos then
                self.touchedIcon:setPosition(iconPos)
                self:shakeIt(self.touchedIcon)
            else 
                self.touchedIcon:setPosition(self.posTab[self.touchedId])
            end

            local function endMove()
                -- self.touchedIcon:setScale(self.touchedScaleX)
                -- self.touchedIcon:setScale(self.touchedScaleY)
                -- self.touchedIcon:setOpacity(0)
                self.touchedIcon:setScale(1)
                self.parentLayer:reorderChild(self.touchedIcon,5)

                self.touchedIcon=nil
                self.touchedId=0
                self.movedType=0

                if self.movedIcon and self.movedIcon:getChildByTag(2) and self.movedIcon:getChildByTag(2):getChildByTag(12) then
                    local tempSp = tolua.cast(self.movedIcon:getChildByTag(2):getChildByTag(12),"CCSprite")
                    if tempSp then
                        tempSp:setOpacity(255)
                    end
                    
                    self.movedIcon=nil
                    self.movedId=0
                end

            end
            endMove()

            self:resetQueueNum()
        else

            if self.touchedIcon~=nil and self.touchedId~=0 and (self.movedType==1 or self.movedType==3)then
                self:touchConfig(self.touchedId)
            elseif self.touchedIcon~=nil and self.touchedId~=0 and self.movedType==2 then
                -- self.touchedIcon:setOpacity(0)
                self.touchedIcon:setScale(1)
                self.parentLayer:reorderChild(self.touchedIcon,5)
            end
            self.touchedIcon:stopAllActions()
            self.movedType=0
        end
    else

        if self.touchedIcon then
            self.touchedIcon:setPosition(self.posTab[self.touchedId])
            -- self.touchedIcon:setOpacity(0)
            self.touchedIcon:setScale(1)
            self.parentLayer:reorderChild(self.touchedIcon,5)
        end

        self.touchedIcon=nil
        self.touchedId=0
        self.movedType=0

        if self.movedIcon then
            local tempSp = tolua.cast(self.movedIcon:getChildByTag(2):getChildByTag(12),"CCSprite")
             if tempSp then
                tempSp:setOpacity(255)
            end
            self.movedIcon=nil
            self.movedId=0
        end
        self.touchArr=nil
        self.touchArr={}
    end
end

function editTroopsLayer:touchConfig(tId)

    if self.iconTab[tId]:getChildByTag(2) then
        if self.isShowTank==1 then
            self:touchSoldier(tId,1)
        else
            self:touchHeroDelete(tId)
        end
    else
        self:touchBlank(tId,self.isShowTank)
    end
end


function editTroopsLayer:shakeIt(icon)

    local scaleToBig =  CCScaleTo:create(0.1,1.05)
    local scaleToNormal =  CCScaleTo:create(0.1,1)

    local acArr=CCArray:create()
    acArr:addObject(scaleToBig)
    acArr:addObject(scaleToNormal)
    -- acArr:addObject(scaleToBig)
    -- acArr:addObject(scaleToNormal)
    
    local seq=CCSequence:create(acArr)
    icon:stopAllActions()
    icon:runAction(seq)

end 


function editTroopsLayer:resetQueueNum()

    for k,v in pairs(self.iconTab) do
        if v:getChildByTag(2)~=nil and v:getChildByTag(2):getChildByTag(9000+self.isShowTank) then
            v:setOpacity(255)
        else
            v:setOpacity(0)
        end
    end
end

function editTroopsLayer:checkButtomName(tag)
    local hVo
    if heroVoApi:isHaveTroops()  then
        if heroVoApi:getTroopsHeroList()[tag]~=nil and heroVoApi:getTroopsHeroList()[tag]~=0 then
            local hid = heroVoApi:getTroopsHeroList()[tag]
            hVo=heroVoApi:getHeroByHid(hid)
        end
    end
    --显示士兵
    local bgSp = self.parentLayer:getChildByTag(tag)
    local headNameBg = self.parentLayer:getChildByTag(65760+tag)
    local headNameLb = tolua.cast(headNameBg:getChildByTag(12),"CCLabelTTF")
    if self.isShowTank==1 then
        --底部将领信息
        if hVo then
            local heroName=""
            if heroListCfg[hVo.hid] then
                heroName=getlocal(heroListCfg[hVo.hid].heroName)
            end

            local level=hVo.level or 1
            local productOrder=hVo.productOrder or 1
            if heroName and heroName~="" then
                local heroStr="Lv."..level.." "..heroName
                heroStr=G_getPointStr(heroStr,bgSp:getContentSize().width,18)
                headNameLb:setString(heroStr)
            end
        end
    else --显示将领
        --底部将领信息
        local tanksTb=tankVoApi:getTanksTbByType(self.type)
        if self.type==4 then
            if allianceWarVoApi:getSelfOid()>0 then
               tanksTb=tankVoApi:getTanksTbByType(6)
            end
        end
        if tanksTb~=nil and SizeOfTable(tanksTb)>0 then
            if tanksTb[tag]~=nil and SizeOfTable(tanksTb[tag])>0 then
                local id=tanksTb[tag][1]
                local num=tanksTb[tag][2]
                local tId=(tonumber(id) or tonumber(RemoveFirstChar(id)))
                local tankStr=getlocal("item_type_number",{getlocal(tankCfg[tId].name),num})
                tankStr=G_getPointStr(tankStr,bgSp:getContentSize().width,20)
                headNameLb:setString(tankStr)
            end
        end
    end
end

function editTroopsLayer:updateSelect(type,layer,layerNum,isShowTank,tankTb,heroTb,equipId)
    self:changeHeroOrTank(type,isShowTank,layer,layerNum,2,tankTb,heroTb,equipId)
    self:resetQueueNum()
    do return end
    -- for i=1,6,1 do
    --     local spA=layer:getChildByTag(i):getChildByTag(2)
    --     if spA~=nil then
    --         spA:removeFromParentAndCleanup(true)
    --     end
    -- end

    -- local tankTab=tankVoApi:getTanksTbByType(self.type)
    -- if tankTb then
    --     tankTab=tankTb
    -- end

    -- for k,v in pairs(tankTab) do

    --     local heroSp=layer:getChildByTag(k)
    --     local tankLb=tolua.cast(heroSp:getChildByTag(100+k),"CCLabelTTF")
    --     if tankLb then
    --         tankLb:setString(getlocal("fight_content_null"))
    --     end

    --     local sp= layer:getChildByTag(k)
    --     if v[1]~=nil and v[2]~=nil then
    --         self:addTouchSp(type,sp,v[1],v[2],layerNum,layer,self.isShowTank)
            
    --         if tankLb then
    --             local id=v[1]
    --             local num=v[2]
    --             local tId=(tonumber(id) or tonumber(RemoveFirstChar(id)))
    --             local tankStr=getlocal("item_type_number",{getlocal(tankCfg[tId].name),num})
    --             tankStr=G_getPointStr(tankStr,heroSp:getContentSize().width*0.9,20)
    --             tankLb:setString(tankStr)
    --         end
    --     end
    -- end 
    -- if self.type==7 or self.type==8 or self.type==9 or self.type==17 or self.type==18 or self.type==31 or self.type==32 or heroTb then
    --     if heroTb then
    --         heroTab=heroTb
    --     elseif type==7 or type==8 or type==9 then
    --         heroTab=heroVoApi:getServerWarHeroList(type-6)
    --     elseif type==13 or type==14 or type==15 then
    --         heroTab=heroVoApi:getWorldWarHeroList(type-12)
    --     elseif type==17 or type==18 then
    --         heroTab=heroVoApi:getLocalWarHeroList()
    --     elseif type==32 or type==31 then
    --         heroTab=heroVoApi:getAllianceWar2HeroList()
    --     end
    --     heroVoApi:setTroopsByTb(heroTab)
    --     for k,v in pairs(heroTab) do
    --         local tankSp=layer:getChildByTag(k)
    --         print("tankSp",k,tankSp)
    --         local heroLb=tolua.cast(tankSp:getChildByTag(100+k),"CCLabelTTF")
    --         if heroLb then
    --             heroLb:setString(getlocal("fight_content_null"))
    --         end
    --         local star=5
    --         for i=1,star do
    --             local starSize=15
    --             local starSpace=starSize
    --             local starSp=tolua.cast(tankSp:getChildByTag(200+i),"CCSprite")
    --             if starSp then
    --                 starSp:setVisible(false)
    --             end
    --         end

    --         local sp=layer:getChildByTag(k)--*10)
    --         if sp==nil then 
    --             print("sp没有值",k)
    --         end
    --         local hid=v
    --         if hid and hid~=0 then
    --             local hero=heroVoApi:getHeroByHid(hid)
    --             if hero then
    --                 self:addHeroTouchSp(type,sp,hid,hero.productOrder,layerNum,layer,self.isShowTank)
                
    --                 if heroLb then
    --                     local heroName=""
    --                     if heroListCfg[hero.hid] then
    --                         heroName=getlocal(heroListCfg[hero.hid].heroName)
    --                     end
    --                     local level=hero.level or 1
    --                     if heroName and heroName~="" then
    --                         local heroStr="Lv."..level.." "..heroName
    --                         heroStr=G_getPointStr(heroStr,tankSp:getContentSize().width*0.9,20)
    --                         heroLb:setString(heroStr)
    --                     end 
    --                 end

    --                 local productOrder=hero.productOrder or 1
    --                 local star=productOrder
    --                 for i=1,star do
    --                     local starSize=15
    --                     local starSpace=starSize
    --                     local starSp=tolua.cast(tankSp:getChildByTag(200+i),"CCSprite")
    --                     if starSp then
    --                         local px=tankSp:getContentSize().width/2-starSpace/2*(star-1)+starSpace*(i-1)
    --                         local py=tankSp:getContentSize().height+28+starSize/2
    --                         starSp:setPosition(ccp(px,py))
    --                         starSp:setVisible(true)
    --                     end
    --                 end
    --             end
    --         end
    --     end 
    -- end

    -- if self.isShowTank==1 then

    -- else
    --     -- for k=1,6 do
    --     --     local sp=layer:getChildByTag(k)
    --     --     local star=5
    --     --     for i=1,star do
    --     --         local starSize=15
    --     --         local starSpace=starSize
    --     --         local starSp=tolua.cast(sp:getChildByTag(200+i),"CCSprite")
    --     --         if starSp then
    --     --             starSp:setVisible(false)
    --     --         end
    --     --     end
    --     -- end
    -- end
    -- 
end

-- 超级武器更换后，带兵量变化，重新按最大带兵量部署舰队
function editTroopsLayer:troopsChangedRefresh(type,layer,layerNum)
    -- 获取舰队
    local tankTb = tankVoApi:getTanksTbByType(type)
    if tankTb==nil then
        do return end
    end
    -- -- 检查当前最大带兵量
    local maxTroopsNum = playerVoApi:getTotalTroops(type)
    -- for k,v in pairs(tankTb) do
    --     if v[1] and v[2] then
    --         if v[2]>maxTroopsNum then
    --             v[2] = maxTroopsNum
    --         end
    --     end
    -- end
    local function getShipNum(shipKey)
        local keyTable,shipTb
        if (type==1) then
            keyTable, shipTb = tankVoApi:getAllTanksInByType(3)
        elseif (type==2) then
            keyTable, shipTb = tankVoApi:getAllTanksInByType(1)
        elseif (type==3) then
            keyTable, shipTb = tankVoApi:getAllTanksInByType(2)
        else
            keyTable, shipTb = tankVoApi:getAllTanksInByType(type)
        end
        if shipTb and shipTb[shipKey] then
            return shipTb[shipKey][1]
        end
        return 0 
    end
    
    local cloneTb = G_clone(tankTb)
    
    --先清掉，因为有可能用已选的来补充增加的带兵量
    for k,v in pairs(tankTb) do
        if v[1] and v[2] then
            tankVoApi:setTanksByType(type,k,v[1],0)
        end
    end
    
    for k,v in pairs(cloneTb) do
        if v[1] and v[2] then
            local hadNum = getShipNum(v[1])
            if v[2]>=maxTroopsNum then
                self.maxTankFlag[k] = 1
            end
            if self.maxTankFlag[k] == 1 then
                v[2] = math.min(maxTroopsNum,hadNum)
            end

            if v[2] > hadNum then
                v[2]= hadNum
            end
            tankVoApi:setTanksByType(type,k,v[1],v[2])
        end
    end
    -- 重新设置舰队
    for k,v in pairs(tankTb) do
        if v[1] and v[2] then
            tankVoApi:setTanksByType(type,k,v[1],v[2])
        end
    end
    self:changeHeroOrTank(type,self.isShowTank,layer,layerNum,1)
end

-- 检测超级装备是否增加带兵量，如果带，刷新
function editTroopsLayer:checkEquipTroopsNum(equipId,refresh,isFirst)
    local totalTroopsNum = playerVoApi:getTotalTroops(self.type)
    local troopsAdd = 0
    local equipColor = 1
    if equipId~=nil then
        -- totalTroopsNum = playerVoApi:getTotalTroops(self.type)
        troopsAdd,equipColor = superEquipVoApi:getTroopsAddById(equipId)
    end
    -- print("TroopsNum",totalTroopsNum,troopsAdd,equipId)
    -- 更新总带兵量
    local totalTroopsLb = tolua.cast(self.parentLayer:getChildByTag(11055),"CCLabelTTF")
    if totalTroopsLb then
        totalTroopsLb:setString(getlocal("player_leader_troop_num",{totalTroopsNum}))
    end
    -- 更新超级武器加带兵
    local equipTroopsLb = tolua.cast(self.parentLayer:getChildByTag(11057),"CCLabelTTF")
    if equipTroopsLb then
        equipTroopsLb:setString("+"..troopsAdd)
        if troopsAdd<=0 then
            equipTroopsLb:setVisible(false)
        else
            equipTroopsLb:setVisible(true)
        end
        local colorTb = {G_ColorWhite,G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple,G_ColorEquipOrange}
        equipTroopsLb:setColor(colorTb[equipColor])
    end
    -- 是否刷新部队
    if refresh==nil then
        self:troopsChangedRefresh(self.type,self.parentLayer,self.layerNum)
    end
    if isFirst and isFirst~=0 and isFirst~=2 then
        -- 带兵量变化，增加，则提示玩家
        if troopsAdd>self.superEquipTroopsAdd then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("superEquip_troops_add_prompt"),30)
        end
    end
    self.superEquipTroopsAdd = troopsAdd
end

-- 显示空超级装备的按钮
function editTroopsLayer:showEmptyEquipBtn(parent)

    local equipMenu = tolua.cast(parent:getChildByTag(5645),"CCMenu")
    if equipMenu~=nil then
        equipMenu:removeFromParentAndCleanup(true)
        equipMenu = nil
    end
    -- 清空超级装备
    -- superEquipVoApi:setBattleEquip(self.type,nil)
    superEquipVoApi:setTmpEquip(nil,self.type)
    -- 刷新带兵量
    self:checkEquipTroopsNum()
    -- 普通状态
    local equipSp1 = CCSprite:createWithSpriteFrameName("troops_switch_bg_2.png")
    local showEquipSp1 = CCSprite:createWithSpriteFrameName("troops_equip_shadow.png")
    showEquipSp1:setPosition(ccp(equipSp1:getContentSize().width/2-15,equipSp1:getContentSize().height/2))
    showEquipSp1:setScale(0.9)
    equipSp1:addChild(showEquipSp1)
    -- 加号
    local addSp = CCSprite:createWithSpriteFrameName("troops_equip_add.png")
    addSp:setPosition(getCenterPoint(showEquipSp1))
    showEquipSp1:addChild(addSp,1)
    -- 忽隐忽现
    local fade1 = CCFadeTo:create(1,55)
    local fade2 = CCFadeTo:create(1,255)
    local seq = CCSequence:createWithTwoActions(fade1,fade2)
    local repeatEver = CCRepeatForever:create(seq)
    if self.notTouch==true then
        addSp:setVisible(false)
    else
        addSp:runAction(repeatEver)
    end

    -- 按下状态
    local equipSp2 = CCSprite:createWithSpriteFrameName("troops_switch_bg_2.png")
    local showEquipSp2 = CCSprite:createWithSpriteFrameName("troops_equip_shadow.png")
    showEquipSp2:setPosition(ccp(equipSp2:getContentSize().width/2-15,equipSp2:getContentSize().height/2))
    showEquipSp2:setScale(0.9)
    equipSp2:addChild(showEquipSp2)
    equipSp2:setScale(0.97)
    -- 加号
    addSp = CCSprite:createWithSpriteFrameName("troops_equip_add.png")
    addSp:setPosition(getCenterPoint(showEquipSp2))
    showEquipSp2:addChild(addSp,1)
    -- 忽隐忽现
    fade1 = CCFadeTo:create(1,55)
    fade2 = CCFadeTo:create(1,255)
    seq = CCSequence:createWithTwoActions(fade1,fade2)
    repeatEver = CCRepeatForever:create(seq)
    if self.notTouch==true then
        addSp:setVisible(false)
    else
        addSp:runAction(repeatEver)
    end

    local function showEquipBtn()
        if base.superEquipSwitch ==0 then
            do return end
        end
        if self.type==18 or self.type==31 or self.type==34 then
            do return end
        end
        local function showEquipDialog(equipId)
            self:showSuperEquipBtn(parent,equipId)
        end
        -- require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipDialog"
        -- local td=superEquipDialog:new(3,showEquipDialog,self.type)
        -- local tbArr={getlocal("superEquip_tab_title_0"),getlocal("superEquip_tab_title_2"),getlocal("superEquip_tab_title_3"),getlocal("superEquip_tab_title_4"),getlocal("superEquip_tab_title_5")}
        -- local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("superEquip_title"),true,self.layerNum+1)
        -- sceneGame:addChild(dialog,self.layerNum+1)

        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/superEquipDialog/selectEquipDialog"
        selectEquipDialog:showSelectEquipDialog(nil,self.layerNum+1,showEquipDialog,3,self.type)
        
    end
    local equipItem = CCMenuItemSprite:create(equipSp1,equipSp2)
    equipItem:registerScriptTapHandler(showEquipBtn)
    equipItem:setAnchorPoint(ccp(0,0))
    equipItem:setPosition(ccp(4,4))
    
    equipMenu = CCMenu:createWithItem(equipItem)
    equipMenu:setTag(5645)
    equipMenu:setAnchorPoint(ccp(0,0))
    equipMenu:setPosition(ccp(0,0))
    equipMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    parent:addChild(equipMenu,1)
end

-- 显示带有超级装备的按钮
function editTroopsLayer:showSuperEquipBtn(parent,equipId,noCheck,isFirst)
    -- 移除原有的按钮
    local equipMenu = tolua.cast(parent:getChildByTag(5645),"CCMenu")
    if equipMenu~=nil then
        equipMenu:removeFromParentAndCleanup(true)
        equipMenu = nil
    end
    -- 判断是否还有可用装备
    local isMaster,equipArr = superEquipVoApi:checkIfIsMasterById(equipId)
    local equipCfg
    local iconAndNameId
    local masterData
    local iconStr  = superEquipVoApi:getSuperEquipPicNameById(equipId)
    if isMaster == true then
        if equipArr then
            equipCfg = superEquipVoApi:getEquipCfgById(equipArr[1])
            iconAndNameId = equipArr[1]
        else
            masterData = superEquipVoApi:getSEMasterData(equipId)
            if masterData == nil then
               do return end
            end
            equipCfg = superEquipVoApi:getEquipCfgById(masterData.type)
            iconAndNameId = masterData.type           
        end
    else
        equipCfg = superEquipVoApi:getEquipCfgById(equipId)
        iconAndNameId = equipId
        -- 如果有等级，那么取此装备的基础数据
        if equipCfg and equipCfg.lv>0 then
            local start = string.find(iconAndNameId,"_")
            if start and start>1 then
                iconAndNameId = string.sub(iconAndNameId,1,start-1)
            end
        end
    end
    if equipCfg==nil then
        print("null equipcfg",equipId)
        do return end
    end
    -- 显示超级装备
    -- superEquipVoApi:setBattleEquip(self.type,equipId)
    superEquipVoApi:setTmpEquip(equipId,self.type)
    -- 更改超级装备之后，是否需要刷新带兵部队，只有最大战力的时候才会传true，不刷新
    self:checkEquipTroopsNum(equipId,noCheck,isFirst)
    
    -- 带有超级装备的按钮1
    local equipSp1 = CCSprite:createWithSpriteFrameName("troops_switch_bg_2.png")
    local showEquipSp1 = CCSprite:createWithSpriteFrameName(iconStr)
    showEquipSp1:setScale(0.7)
    showEquipSp1:setPosition(ccp(equipSp1:getContentSize().width/2-15,equipSp1:getContentSize().height/2-9))
    equipSp1:addChild(showEquipSp1)
    -- 装备名称
    local nameStr = superEquipVoApi:getEquipName(iconAndNameId)
    if equipCfg.lv>0 then
        nameStr = nameStr.."+"..equipCfg.lv
    end

    local gsize = 18
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        gsize = 15
    end

    -- 显示名字
    local nameLb = GetTTFLabelWrap(nameStr,gsize,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    nameLb:setAnchorPoint(ccp(0.5,0))
    nameLb:setPosition(ccp(equipSp1:getContentSize().width/2-7,5))
    equipSp1:addChild(nameLb)
    local starSp,starPosX
    local starSize = 15
    local colorTab
    if isMaster == true then
        if equipArr then
           colorTab = superEquipVoApi:getMasterPosEquipColorTbByPosTb({equipArr[2],equipArr[3],equipArr[4]})
        else
           colorTab = masterData:getPosEquipColorTb()
        end
        local len = SizeOfTable(colorTab)
        -- 装配位
        for k=1,len do
            starSp = CCSprite:createWithSpriteFrameName("seMaster_posColor_"..colorTab[k]..".png")
            starSp:setScale(starSize/starSp:getContentSize().width)
            starPosX = equipSp1:getContentSize().width/2-19-starSize/2*(len-1)+starSize*(k-1)
            starSp:setPosition(ccp(starPosX,equipSp1:getContentSize().height-12))
            equipSp1:addChild(starSp)
        end
    else
        -- 文字变色
        if equipCfg.color==2 then
            nameLb:setColor(G_ColorEquipGreen)
        elseif equipCfg.color==3 then
            nameLb:setColor(G_ColorEquipBlue)
        elseif equipCfg.color==4 then
            nameLb:setColor(G_ColorEquipPurple)
        elseif equipCfg.color==5 then
            nameLb:setColor(G_ColorEquipOrange)
        end
        -- 星星
        starPosX = equipSp1:getContentSize().width/2
        for k=1,equipCfg.color do
            starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
            starSp:setScale(starSize/starSp:getContentSize().width)
            starPosX = equipSp1:getContentSize().width/2-19-starSize/2*(equipCfg.color-1)+starSize*(k-1)
            starSp:setPosition(ccp(starPosX,equipSp1:getContentSize().height-12))
            equipSp1:addChild(starSp)
        end
    end

    local equipSp2 = CCSprite:createWithSpriteFrameName("troops_switch_bg_2.png")
    local showEquipSp2 = CCSprite:createWithSpriteFrameName(iconStr)
    showEquipSp2:setScale(0.7)
    showEquipSp2:setPosition(ccp(equipSp2:getContentSize().width/2-15,equipSp2:getContentSize().height/2-9))
    equipSp2:addChild(showEquipSp2)
    equipSp2:setScale(0.97)
    -- 显示名字
    nameLb = GetTTFLabelWrap(nameStr,18,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    nameLb:setAnchorPoint(ccp(0.5,0))
    nameLb:setPosition(ccp(equipSp2:getContentSize().width/2-7,5))
    equipSp2:addChild(nameLb)
    if isMaster == true then
        local len = SizeOfTable(colorTab)
        -- 装配位
        for k=1,len do
            starSp = CCSprite:createWithSpriteFrameName("seMaster_posColor_"..colorTab[k]..".png")
            starSp:setScale(starSize/starSp:getContentSize().width)
            starPosX = equipSp2:getContentSize().width/2-19-starSize/2*(len-1)+starSize*(k-1)
            starSp:setPosition(ccp(starPosX,equipSp2:getContentSize().height-12))
            equipSp2:addChild(starSp)
        end
    else
        -- 文字变色
        if equipCfg.color==2 then
            nameLb:setColor(G_ColorEquipGreen)
        elseif equipCfg.color==3 then
            nameLb:setColor(G_ColorEquipBlue)
        elseif equipCfg.color==4 then
            nameLb:setColor(G_ColorEquipPurple)
        elseif equipCfg.color==5 then
            nameLb:setColor(G_ColorEquipOrange)
        end
        -- 改变星星位置
        for k=1,equipCfg.color do
            starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
            starSp:setScale(starSize/starSp:getContentSize().width)
            starPosX = equipSp2:getContentSize().width/2-19-starSize/2*(equipCfg.color-1)+starSize*(k-1)
            starSp:setPosition(ccp(starPosX,equipSp2:getContentSize().height-12))
            equipSp2:addChild(starSp)
        end
    end
    -- 已选择超级装备的时候，点击会移除掉超级装备，显示空按钮
    local function showEmptyBtn()
        if self.type==18 or self.type==31 or self.type==34 then
            do return end
        end
        self:showEmptyEquipBtn(parent)
    end
    local equipItem = CCMenuItemSprite:create(equipSp1,equipSp2)
    equipItem:registerScriptTapHandler(showEmptyBtn)
    equipItem:setAnchorPoint(ccp(0,0))
    equipItem:setPosition(ccp(4,4))
    
    equipMenu=CCMenu:createWithItem(equipItem)
    equipMenu:setTag(5645)
    equipMenu:setAnchorPoint(ccp(0,0))
    equipMenu:setPosition(ccp(0,0))
    equipMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    parent:addChild(equipMenu,1)
end

function editTroopsLayer:tick()

end

function editTroopsLayer:dispose()

    self.iconTab={}
    self.posTab={}
    G_editLayer[self.type] = nil
end 
