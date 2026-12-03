editTroopsLayer={}

function editTroopsLayer:new()
    local nc={
      clayer=nil,            --背景sprite
      layerNum=nil,
      type = 0,
      parentLayer=nil,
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
      cIdx=1,--当前显示的类型 1舰队 2将领 3AI部队

      superEquipTroopsAdd = 0,

      notTouch = false,
      nullSpTb = {},

      forbidCellTb = nil, -- 屏蔽几号位，无法这只舰队，0=不屏蔽 1=屏蔽

      maxTankFlag = {0,0,0,0,0,0},--部队数量=最大带兵量标识集合 1 等于 0 不等于
      aiTroopsTb={0,0,0,0,0,0}, --ai部队
      listTb={{},{},{},{},{},{}}, --所有的船皮肤
      forbidSystem = {},
    }
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/troopAddAnimate.plist")
    spriteController:addTexture("public/troopAddAnimate.pvr.ccz")

    G_ap("public/tradeWar/tradeWarSetTroopImage")
    G_ap("public/aiTroops/aiTroops_ship_new2", 1, true)
    return nc
end

function editTroopsLayer:checkGuid(ptb)

    --判断是否可以上阵
    self.paramsForSet = ptb and ptb.paramsForSet or {}

    self.planeCanotSet = (self.paramsForSet.plane and self.paramsForSet.plane.disable) and true or false
    self.AITroopsCanotSet = (self.paramsForSet.aitroops and self.paramsForSet.aitroops.disable) and true or false
    self.airshipCanotSet = (self.paramsForSet.airship and self.paramsForSet.airship.disable) and true or false
    self.heroCanotSet = (self.paramsForSet.hero and self.paramsForSet.hero.disable) and true or false
    self.superEquipCanotSet = (self.paramsForSet.superEquip and self.paramsForSet.superEquip.disable) and true or false
    -- 是否可以上阵机甲
    self.mehcaCanotSet = (self.paramsForSet.mecha and self.paramsForSet.mecha.disable) and true or false
    if ptb and ptb.guide == true and ptb.idx and ptb.idx < 10010 and ptb.idx > 10000 then
        chapterTaskVoApi:setCurIdx("otherStep")
        chapterTaskGuide:toNextStep({index=2},nil,ptb.idx-10000,nil)
    end
end

-- 清理临时的
function editTroopsLayer:cleanTroops(type)
    -- 清理临时的超级装备
    superEquipVoApi:setTmpEquip(nil,type)
    -- 清理临时飞机
    planeVoApi:setTmpEquip(nil,type)
    redEquipVoApi:setTmpEquipSkill(nil)

    local airShipId=warAirShipTroopsVoApi:getAirShipId(type)
    warAirShipTroopsVoApi:setTempAirShipId(type, airShipId)

    local mechaId=mechaTroopsVoApi:getMechaId(type)
    mechaTroopsVoApi:setTempMechaId(type,mechaId)
end

function editTroopsLayer:initTabBtn(isLandTab, showBtnTb)
    self.tab1, self.tab2, self.tab3, self.tab11, self.tab22, self.tab33 = nil, nil, nil, nil, nil, nil
    local function tabFun(a,b,tag)
        if self.heroCanotSet and tag==2 then
            do return end
        end

        if self.AITroopsCanotSet and tag==3 then
            do return end
        end

        for k,v in pairs(showBtnTb) do
            v:setVisible(k==tag)
        end
        self:changeTab(tag)
    end
    local tabBkg=G_addSp(self.layer, ccp(0,self.topY), "troops_tabBkg.png", {anchorCcp=ccp(0,0)})
    local midY=G_getH(tabBkg)*0.5
    self.tab1=G_addSp(tabBkg, ccp(10,midY), "troops_tab1.png", {tag=1, anchorCcp=ccp(0,0.5), layerNum=self.layerNum, callFun=tabFun})
    self.tab2=G_addSp(tabBkg, ccp(170,midY), "troops_tab2.png", {tag=2, anchorCcp=ccp(0,0.5), layerNum=self.layerNum, callFun=tabFun})
    self.tab3=G_addSp(tabBkg, ccp(330,midY), "troops_tab3.png", {tag=3, anchorCcp=ccp(0,0.5), layerNum=self.layerNum, callFun=tabFun})
    self.tab11=G_addSp(tabBkg, ccp(10,midY), "troops_tab11.png", {anchorCcp=ccp(0,0.5)})
    self.tab22=G_addSp(tabBkg, ccp(170,midY), "troops_tab22.png", {anchorCcp=ccp(0,0.5)})
    self.tab33=G_addSp(tabBkg, ccp(330,midY), "troops_tab33.png", {anchorCcp=ccp(0,0.5),noTouch=true})
    self.tab22:setVisible(false)
    self.tab33:setVisible(false)

    self.tabLb1=G_addLb(tabBkg, ccp(G_getPx(self.tab1)+108,midY), getlocal("newUI_troops_tab1"), self.btnFontSize, {anchorCcp=ccp(0.5,0.5), childNum=5})
    self.tabLb2=G_addLb(tabBkg, ccp(G_getPx(self.tab2)+108,midY), getlocal("newUI_troops_tab2"), self.btnFontSize, {anchorCcp=ccp(0.5,0.5), childNum=5})
    self.tabLb3=G_addLb(tabBkg, ccp(G_getPx(self.tab3)+108,midY), getlocal("newUI_troops_tab3"), self.btnFontSize, {anchorCcp=ccp(0.5,0.5), childNum=5})
    self.tabLb2:setColor(G_ColorGray2)
    self.tabLb3:setColor(G_ColorGray2)

    local addZstzBtn = false
    if self.type and self.type < 1000 then
        if playerCfg and playerCfg.troopAdjustOpenLv and playerVoApi:getPlayerLevel() >= playerCfg.troopAdjustOpenLv then
            addZstzBtn = true
        end
        if (self.type == G_FIGHT_TYPE_ServerSea1 or self.type == G_FIGHT_TYPE_ServerSea2) and serverSeaWarTeamVoApi:checkCanSetTroops(true) == false then
            addZstzBtn = false
        end
        if (self.type == G_FIGHT_TYPE_kingBattle1 or self.type == G_FIGHT_TYPE_kingBattle2) and kingBattleVoApi:checkCanSetTroops(true) == false then
            addZstzBtn = false
        end
        if (self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0) then
            addZstzBtn = false
        end
        if (self.type == G_FIGHT_TYPE_hhzfb1 or self.type == G_FIGHT_TYPE_hhzfb2 or self.type == G_FIGHT_TYPE_hhzfb3) then
            addZstzBtn = false
        end
    end
    if addZstzBtn == true then
        -- 战术调整按钮
        local function showPrepareSD()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function callBack()
            end
            smallDialog:showPrepareForBattleSD("aD_smallBg.png",CCSizeMake(532,660),CCRect(0, 0, 400, 350),CCRect(134,100,2,1),true,self.layerNum + 1,getlocal("prepareForBattle_lb1"), callBack)
        end
        G_addBtn(tabBkg, self.layerNum, ccp(G_SW-60, midY), "", "troops_zstzBtn.png", "troops_zstzBtn.png", showPrepareSD, {anchorCcp=ccp(0.5,0.5), touchNum=3})
    end

    if self.type<1000 and self.type~=G_warDirector_fleetType then
        self:initTroopsNum(isLandTab)
    end

    if ((self.type == G_FIGHT_TYPE_ServerSea1 or self.type == G_FIGHT_TYPE_ServerSea2) and serverSeaWarTeamVoApi:checkCanSetTroops(true) == false)
        or ((self.type == G_FIGHT_TYPE_kingBattle1 or self.type == G_FIGHT_TYPE_kingBattle2) and kingBattleVoApi:checkCanSetTroops(true) == false) then
        for k,v in pairs(showBtnTb) do
            v:removeFromParentAndCleanup(true)
        end
        showBtnTb = {}
    end
end

function editTroopsLayer:resetFleetLb()
    if self.type==2 then 
        if self.fleetLb then
            local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
            self.fleetLb:setString(getlocal("fleetload",{fleetload}))
        end
    end
end

function editTroopsLayer:resetTroopsLb()
    if self.soldiersLb then
        local totalTroopsNum = playerVoApi:getTotalTroops(self.type)
        self.soldiersLb:setString(getlocal("player_leader_troop_num",{totalTroopsNum}))
    end
end

-- 刷新行军时间
function editTroopsLayer:refreshTroopMoveTime()
    if G_isNull(self.moveTimeLb) == false then
        local help=false
        if self.isLandTab.type and self.isLandTab.type == 6 and self.isLandTab.allianceName and allianceVoApi:isSameAlliance(self.isLandTab.allianceName) then
            help=true
        end
        local selfCoord={playerVoApi:getMapX(),playerVoApi:getMapY()}
        local targetCoord={self.isLandTab.x,self.isLandTab.y}
        local gatherCaptainFlag = nil
        if self.isLandTab.gatherCaptainPos then 
            if self.isLandTab.gatherCaptainPos==1 then -- 目标是火焰岛
                gatherCaptainFlag = self.isLandTab.gatherCaptainPos
            elseif self.isLandTab.gatherCaptainPos[1] and self.isLandTab.gatherCaptainPos[2] then -- 军团集结队列加入时，目的地特殊化处理，计算时间时也得处理
                targetCoord={self.isLandTab.gatherCaptainPos[1],self.isLandTab.gatherCaptainPos[2]}
                gatherCaptainFlag = 2 -- 队员舰队集结到队长基地
            end
        end
        local moveTime=GetTimeStr(MarchTimeConsume(selfCoord,targetCoord,help,gatherCaptainFlag,self.isLandTab.type,self.type))
        self.moveTimeLb:setString(getlocal("costTime2",{moveTime}))
        local buffData22 = G_findBuffData("b22")
        if buffData22 then
            self.moveTimeLb:setColor(G_ColorEquipGreen)
        else
            self.moveTimeLb:setColor(G_ColorWhite)
        end
    end
end

function editTroopsLayer:initTroopsNum(isLandTab)
    local function tipTouch()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local tipsSize=G_getLS(22,20)
        -- 提示文字
        local str1 = getlocal("superEquip_troops_add")
        local str2 = ""
        if base.warStatueSwitch == 1 then
            str1 = str1.."+"..getlocal("warStatue_title")
        end
        if armorMatrixVoApi:checkArmorShopOpen()==true then
            str1 = str1.."+"..getlocal("armorMatrix")
        end
        if alienArmsVoApi:isOpen()==true then
            str1 = str1.."+"..getlocal("alienArms_name")
        end
        if tacticalVoApi:isShow() == 1 then
            str1 = str1.."+"..getlocal("tactical_title")
        end
        -- vip等级加成
        if playerVoApi:getVipLevel() >= 14 and playerVoApi:getVipAddTroopNum() > 0 then
            str1 = str1.."+"..getlocal("vipLevel_addTroopNum")
        end
        if G_getCurChoseLanguage()~="ar" then
            str1 = str1 .. ")"
        end
        if base.superEquipSwitch==1 then
            str1 = str1.."+"..getlocal("superEquip_infoAttup")
            str2 = getlocal("superEquip_player_troops_tip")
        end
        if planeZjgxVoApi:isSkillTreeSystemOpen() == true then
            str2 = str2.."+"..getlocal("plane2_sub_title3")
        end

        if warAirShipVoApi:checkSysOpen() == true then
            str2 = str2.."+"..getlocal("warAirShip_title")
        end

        if armyFormationVoApi:checkSysOpen() == true then
            str2 = str2.."+"..getlocal("armyFormation_lb_title1")
        end

        if mechaVoApi:checkOpen() == true then
            str2 = str2.."+"..getlocal("mecha_partUp_skillDesc_paramType4")
        end

        -- 天梯科技
        if warTechVoApi:checkOpen(false) == true then
            str2 = str2.."+"..getlocal("sample_build_name_123")
        end

        -- 舰队编制
        if shipFormationVoApi:isCanEnter(false) == true then
            str2 = str2.."+"..getlocal("shipformation_info_des1")
        end
        
        -- 军装形象
        if armyUniformVoApi:checkOpen(false) then
            str2 = str2.."+"..getlocal("player_army_tabLb")
        end

        if base.zjtz==1 then
            str2 = str2.."+"..getlocal("zjtz_title") --zjtzVoApi:getQd_gz()
        end

        if base.baseSkinSwitch2 == 1 then
            str2 = str2.."+"..getlocal("base_skin_tab")
        end

        if base.baseWallSwitch == 1 then
            str2 = str2.."+"..getlocal("base_wall_tab")
        end

        if reactorVoApi:isOpen() == true then
            str2 = str2.."+"..getlocal("reactor_name")
        end

        -- 带兵量文字
        local troopNumStr = playerVoApi:getTotalTroops(self.type,true)+self.superEquipTroopsAdd.."=("..playerVoApi:getTroopsLvNum()
        troopNumStr = troopNumStr.."+<raycolor><coloryellow>"..playerVoApi:getRankTroops().."<raycolor>"
        troopNumStr = troopNumStr.."+<raycolor><colorblue>"..playerVoApi:getTroopsNum().."<raycolor>"
        if base.boomTroops==1 then
            troopNumStr = troopNumStr.."+<raycolor><colorgreen>"..boomVoApi:getTroopsAdd().."<raycolor>"
        end
        if base.warStatueSwitch == 1 then
            troopNumStr = troopNumStr.."+<raycolor><colorgold>"..warStatueVoApi:getTroopsAdd().."<raycolor>"
        end
        if armorMatrixVoApi:checkArmorShopOpen()==true then
            troopNumStr = troopNumStr.."+<raycolor><colorpurple>"..armorMatrixVoApi:getSuitAddTroopNum().."<raycolor>"
        end
        -- 异星战略加带兵量
        if alienArmsVoApi:isOpen()==true then
            troopNumStr = troopNumStr.."+<raycolor><colorred>"..alienArmsVoApi:getAddTroopsNum().."<raycolor>"
        end
        if tacticalVoApi:isShow() == 1 then
            troopNumStr = troopNumStr.."+<raycolor><colorpink>"..tacticalVoApi:getTroopsAdd().."<raycolor>"
        end

        -- vip等级加成
        if playerVoApi:getVipLevel() >= 14 then
            troopNumStr = troopNumStr .. "+" .. playerVoApi:getVipAddTroopNum()
        end

        troopNumStr = troopNumStr..")"

        -- 超级装备加带兵量
        if base.superEquipSwitch==1 then
            local tempAdd = 0
            -- 更新超级武器加带兵
            local equipTroopsLb = tolua.cast(self.parentLayer:getChildByTag(11057),"CCLabelTTF")
            if equipTroopsLb then
                local str = equipTroopsLb:getString()
                if str and string.len(str) > 1 then
                    tempAdd = tonumber(string.sub(str,2,i))
                end
            end
            local equipId = superEquipVoApi:getTmpEquip(self.type)
            local troopsAdd = tempAdd
            if troopsAdd == 0 and equipId then
                troopsAdd = superEquipVoApi:getTroopsAddById(equipId)
            end
            troopNumStr = troopNumStr.."+<raycolor><colorpurple>"..troopsAdd.."<raycolor>"
        end

        -- 战机革新临时增加的带兵量
        if planeZjgxVoApi:isSkillTreeSystemOpen() == true then
            local troopsAddNum = planeZjgxVoApi:getZjgxAddTroops()
            troopNumStr = troopNumStr.."+<raycolor><coloryellow>"..troopsAddNum.."<raycolor>"
        end

        -- 飞艇临时增加的带兵量
        if warAirShipVoApi:checkSysOpen() == true then
            local airshipID = warAirShipTroopsVoApi:getTempAirShipId(self.type)
            local troopsAddNum = warAirShipVoApi:getTroopsAddById(airshipID, "add")
            troopNumStr = troopNumStr.."+<raycolor><colorgold>"..troopsAddNum.."<raycolor>"
        end

        -- 军阵增加的带兵量
        if armyFormationVoApi:checkSysOpen() == true then
            local troopsAddNum = armyFormationVoApi:getAddTroopsNum()
            troopNumStr = troopNumStr.."+<raycolor><colorpink>"..troopsAddNum.."<raycolor>"
        end

        -- 机甲增加的带兵量
        if mechaVoApi:checkOpen() == true then
            local mechaId = mechaTroopsVoApi:getTempMechaId(self.type)
            local mechaAddTroops = mechaVoApi:getMechaAddTroopNum(mechaId)
            troopNumStr = troopNumStr.."+<raycolor><colorblue>"..mechaAddTroops.."<raycolor>"
        end

        -- 天梯科技增加的带兵量
        if warTechVoApi:checkOpen(false) == true then
            local attTb, addN = warTechVoApi:getAttTb(self.type, true)
            troopNumStr = troopNumStr.."+<raycolor><colorpurple>"..addN.."<raycolor>"
        end

        -- 舰队编制
        if shipFormationVoApi:isCanEnter(false) == true then
            local sfAddNum = shipFormationVoApi:getTroopsAdd()
            troopNumStr = troopNumStr.."+<raycolor><colorpink>"..sfAddNum.."<raycolor>"
        end

        -- 军装形象
        if armyUniformVoApi:checkOpen(false) then
            local attTb=armyUniformVoApi:getPlayerPhotoAttr() or {}
            local an = attTb.add or 0
            troopNumStr = troopNumStr.."+<raycolor><colorgold>"..an.."<raycolor>"
        end

        if base.zjtz == 1 then
            local x, x2, x3, addNum = zjtzVoApi:getQd_gz()
            troopNumStr = troopNumStr.."+<raycolor><colorred>"..addNum.."<raycolor>"
        end

        if base.baseSkinSwitch2 == 1 then
            local addNum = baseSkinVoApi:getTroopsAdd()
            troopNumStr = troopNumStr.."+<raycolor><colorgreen>"..addNum.."<raycolor>"
        end

        if base.baseWallSwitch == 1 then
            local addNum = baseWallVoApi:getTroopsAdd()
            troopNumStr = troopNumStr.."+<raycolor><coloryellow>"..addNum.."<raycolor>"
        end

        if reactorVoApi:isOpen() == true then
            local addNum = reactorVoApi:getShakeAddTroops()
            troopNumStr = troopNumStr.."+<raycolor><colorgold>"..addNum.."<raycolor>"
        end

        local infoTb = {" ",troopNumStr," ",str1,str2," "}
        local tabColor = {G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorYellowPro,G_ColorWhite}
        -- 个人跨服战提示
        if type==7 or type==8 or type==9 then
            local str3 = getlocal("server_war_personal_troops_str1")
            local str4 = getlocal("server_war_personal_troops_str2",{serverWarPersonalCfg.tankeTransRate})
            local str5 = getlocal("server_war_personal_troops_str3")
            -- infoTb = {" ",str2,str1," ",str5," ",str4," ",str3," "}
            infoTb = {" ",str3," ",str4," ",str5," ",troopNumStr," ",str1,str2," "}
            tabColor = {G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorYellowPro,G_ColorWhite}
        elseif type==10 then
            local tmpStr1 = getlocal("serverwarteam_tanks_tip1")
            local tmpStr2 = getlocal("serverwarteam_tanks_tip2",{math.floor(serverWarTeamCfg.setTroopsLimit/60)})
            local tmpStr3 = getlocal("serverwarteam_tanks_tip3",{serverWarTeamCfg.tankeTransRate})
            local tmpStr4 = getlocal("serverwarteam_tanks_tip4")
            local tmpStr5 = getlocal("serverwarteam_tanks_tip5")
            -- infoTb = {" ",str2,str1," ",tmpStr5," ",tmpStr4," ",tmpStr3," ",tmpStr2," ",tmpStr1," "}
            infoTb = {" ",tmpStr1," ",tmpStr2," ",tmpStr3," ",tmpStr4," ",tmpStr5," ",troopNumStr," ",str1,str2," "}
            tabColor = {G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorWhite,G_ColorYellowPro,G_ColorWhite}
        end
        if base.tenderSwitch==1 then
            local str6 = getlocal("tender_buff_serverwar_prompt_1")
            table.insert(infoTb,str6)
            table.insert(infoTb," ")
            table.insert(tabColor,G_ColorRedFlower)
            table.insert(tabColor,G_ColorWhite)
        end
        infoTb = G_reverseTable(infoTb)
        tabColor = G_reverseTable(tabColor)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,infoTb,tipsSize,tabColor,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local sx=G_SW-60
    local sy=self.topY-30
    local tipMenu=G_addSp(self.layer, ccp(sx,sy), "new_info_btn.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, callFun=tipTouch})

    if self.type==G_FIGHT_TYPE_LLDJ or self.type==G_FIGHT_TYPE_ServerSea1 or self.type==G_FIGHT_TYPE_ServerSea2 or self.type==G_FIGHT_TYPE_kingBattle1 or self.type==G_FIGHT_TYPE_kingBattle2 or self.type == G_FIGHT_TYPE_hhzfb1 or self.type == G_FIGHT_TYPE_hhzfb2 or self.type == G_FIGHT_TYPE_hhzfb3 then
        tipMenu:setPosition(ccp(99999,0))
    end

    local function getStrHandler(idx)
        if idx=="a1" then -- 基础带兵量
            return "("..playerVoApi:getTroopsLvNum()
        elseif idx=="a2" then -- 军衔提升
            return "+"..playerVoApi:getRankTroops()
        elseif idx=="a3" then -- 统率提升
            return "+"..playerVoApi:getTroopsNum()
        elseif idx=="a4" then -- 繁荣度提升
            return "+"..boomVoApi:getTroopsAdd()
        elseif idx=="a5" then
            return "+"..warStatueVoApi:getTroopsAdd()
        elseif idx=="a6" then
            return "+"..armorMatrixVoApi:getSuitAddTroopNum()
        elseif idx=="a7" then
            return "+"..alienArmsVoApi:getAddTroopsNum()
        elseif idx=="a8" then
            return "+"..tacticalVoApi:getTroopsAdd()
        elseif idx=="a9" then
            return ")"
        elseif idx=="a10" then --超级装备加带兵量
            local equipId = superEquipVoApi:getBattleEquip(self.type)
            return "+"..superEquipVoApi:getTroopsAddById(equipId)
        elseif idx=="a11" then -- 战机革新临时增加带兵量
            return "+"..planeZjgxVoApi:getZjgxAddTroops()
        elseif idx=="a12" then -- 飞艇临时增加的带兵量
            local airshipID = warAirShipTroopsVoApi:getTempAirShipId(self.type)
            return "+"..warAirShipVoApi:getTroopsAddById(airshipID, "add")
        elseif idx=="a13" then -- 军阵增加的带兵量
            return "+"..armyFormationVoApi:getAddTroopsNum()
        elseif idx=="a14" then -- 机甲增加的带兵量
            local mechaId = mechaTroopsVoApi:getTempMechaId(self.type)
            return "+"..mechaVoApi:getMechaAddTroopNum(mechaId)
        end
    end

    sx=sx-G_getLS(200,220)-80
    sy=sy+5
    local function showLb()
        -- 出征界面的载重和行军时间
        if self.type==2 then
            
            self.moveTimeLb=G_addLb(self.layer, ccp(sx,sy), "", G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
            self:refreshTroopMoveTime()

            sy=sy-25
            local fleetload=FormatNumber(tankVoApi:getAttackTanksCarryResource(tankVoApi:getTanksTbByType(2)))
            self.fleetLb=G_addLb(self.layer, ccp(sx,sy), getlocal("fleetload",{fleetload}), G_getLS(20,18), {anchorCcp=ccp(0,0.5)})

            sy=sy-25
        end
        
        -- 带兵总量
        local totalTroops = playerVoApi:getTotalTroops(self.type)
        self.soldiersLb=G_addLb(self.layer, ccp(sx,sy), getlocal("player_leader_troop_num",{totalTroops}), G_getLS(20,18), {anchorCcp=ccp(0,0.5), tag=11055})
    end

    if self.type == G_FIGHT_TYPE_hhzfb1 or self.type == G_FIGHT_TYPE_hhzfb2 or self.type == G_FIGHT_TYPE_hhzfb3 then
    else
        showLb()
    end
end

function editTroopsLayer:initOtherTroops(iconBkg)
    -- 是否显示飞机
    if self:checkShowPlane()==true then
        -- 获取此类型的飞机id
        local battlePlane = planeVoApi:getBattleEquip(self.type)
        local showEmptyPlaneFlag = false
        if self.type==11 then
            showEmptyPlaneFlag = true
        end
        if battlePlane==nil or showEmptyPlaneFlag==true then
            self:showEmptyPlaneBtn(iconBkg)
        else
            self:showPlaneBtn(iconBkg,battlePlane,nil,0)
        end
    else
        G_addSp(iconBkg, ccp(20,0), "troops_default.png", {anchorCcp=ccp(0,0)})
    end

    

    -- 是否显示超级武器
    if self:checkShowSuperEquip()==true then
        -- 获取此类型的超级装备id
        local battleEquip = superEquipVoApi:getBattleEquip(self.type)
        local equipSkillStr = nil
        if redEquipVoApi:techTreeOpen()==true then
            equipSkillStr = redEquipVoApi:getBattleEquipSkill(self.type)
        end
        local showEmptyEquipFlag = false
        if self.type==11 then
            showEmptyEquipFlag = true
        end
        if battleEquip==nil or showEmptyEquipFlag==true then
            self:showEmptyEquipBtn(iconBkg)
        else
            self:showSuperEquipBtn(iconBkg,battleEquip,nil,0,equipSkillStr)
        end
    else
        G_addSp(iconBkg, ccp(135,0), "troops_default.png", {anchorCcp=ccp(0,0)})
    end

    if self.type and self:checkOtherSysOpen() == true then
        local airShipId=warAirShipTroopsVoApi:getAirShipId(self.type)
        if airShipId==nil or type(airShipId) ~= "string" then
            self:showEmptyAirBtn(iconBkg)
        else
            self:showAirBtn(iconBkg, airShipId)
        end
    else
        G_addSp(iconBkg, ccp(250,0), "troops_default.png", {anchorCcp=ccp(0,0)})
    end

    -- 灭世机甲
    if self:checkShowMecha() == true then
        self:initMechaBtn(iconBkg)
        local mechaId=mechaTroopsVoApi:getMechaId(self.type)
        if mechaId and type(mechaId) == "string" then
            self:refreshMechaBtn(mechaId)
        end
    end
end

function editTroopsLayer:checkShowMecha()
    if self.mehcaCanotSet then
        return false
    end
    return mechaVoApi:checkOpen()
end

function editTroopsLayer:changeTab(tag)
    self.tab11:setVisible(false)
    self.tab22:setVisible(false)
    self.tab33:setVisible(false)
    self.tabLb1:setColor(G_ColorGray2)
    self.tabLb2:setColor(G_ColorGray2)
    self.tabLb3:setColor(G_ColorGray2)
    if self["tab"..tag..tag] then
        self["tab"..tag..tag]:setVisible(true)
        self["tabLb"..tag]:setColor(G_ColorWhite)
    end

    self:changeHeroOrTank(self.type,tag,self.layer,self.layerNum,1)

    if self.callback then
        self.callback(tag-1)
    end
end

function editTroopsLayer:initLayer(type,layer,layerNum,callback,isLandTab,btnNum,notTouch,tPosY,ptb)

    -- print(a.b.c)
    print("editTroopsLayer:initLayer.....type....", type)
    local airShipId = ptb and ptb.airShipId
    self.layerNum=layerNum
    self.type=type
    self.parentLayer=layer
    self.isLandTab=isLandTab
    self.callback=callback
    self.notTouch=notTouch
    self.layer=layer

    self:checkGuid(ptb)
    self:cleanTroops(type)

    self.btnFontSize = G_getLS(22,18)

    if type==44 or type==1003 then
        self.forbidCellTb = alienArmsVoApi:getForbidPosTb()
    end

    -- self.topY=G_SH-230
    self.topY = tPosY
    if self.topY == nil then
        self.topY=G_SH-230
    end
    local typeTb={7,8,9,13,14,15}
    for k,v in pairs(typeTb) do
        if v==type then
            self.topY=G_SH-270
        end
    end
    if type==53 then
        self.topY=G_SH-290
    end

    if type==54 or type==55 then
        self.mehcaCanotSet=true
    end

    local bkgSp=G_addSp_noPlist(layer, "public/newUI_troops/troops_bkg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})
    bkgSp:setOpacity(180)

    if type>=1000 then
        self.topY=tPosY
        bkgSp:setVisible(false)
    end

    if ptb and ptb.isTradeWarShow == true then
        bkgSp:setVisible(true)
    end

    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    
    self.clayer=CCLayer:create()
    layer:addChild(self.clayer,layerNum*20)
    self.clayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-3,true)
    self.clayer:setTouchPriority(-(self.layerNum-1)*20-3)
    self.clayer:setTouchEnabled(true)

    if notTouch == true then 
        self.notTouch = notTouch
        local grayBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function ()end)
        grayBgSp:setOpacity(0)
        grayBgSp:setAnchorPoint(ccp(0.5,1))
        grayBgSp:setTouchPriority(-(self.layerNum-1)*20-10)
        grayBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,490))
        grayBgSp:setPosition(ccp(G_getW(layer)/2,self.topY-70))
        layer:addChild(grayBgSp)

        -- 禁止触摸
        self.clayer:setTouchEnabled(false) 
    end
    
    local iconBkg=G_addScale9Sp(self.layer, ccp(0, self.topY-570), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(500, 100), {anchorCcp=ccp(0,0), tag=4538, opacity=0} )
    self.iconBkg=iconBkg
    self:initOtherTroops(iconBkg)
    

    --最大战力
    local function touchBestFight()
        if newGuidMgr:checkIfTouchBestFight() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)
        local function bestFightFunc()

            if mechaVoApi:checkOpen() == true and self:checkSystemIsForbid("mecha") == false then
                -- 最大战力机甲
                local bestMechaId = mechaTroopsVoApi:getBestMechaId(self.type)
                -- print("最强机甲id = ", bestMechaId, self:checkShowMecha())
                if bestMechaId then
                    if self.type and self:checkShowMecha() == true then
                        self:refreshMechaBtn(bestMechaId)
                    end
                end
            end

            -- 最大战力飞艇
            local warAirShipId = warAirShipTroopsVoApi:getBestAirShipId(type)
            -- print("最强飞艇 == ", warAirShipId, self.type and self.type < 1000 and self:checkOtherSysOpen() == true)
            if warAirShipId and self:checkSystemIsForbid("airship") == false then
                if self.type and self.type < 1000 and self:checkOtherSysOpen() == true then
                    self:showAirBtn(iconBkg, warAirShipId)
                    self:updateTotalAddNum()
                end
            end

            -- 获取最大战力
            local maxTb,heroTb,maxSuperEquipId,maxPlanePos,maxEquipSkillStr,AITroops=tankVoApi:getBestTanks(type,G_getTroopNumForSelectFleetDialog(type))
            -- 先选择最大强度的装备
            if maxSuperEquipId~=nil and self:checkSystemIsForbid("sequip") == false then
                self:showSuperEquipBtn(iconBkg,maxSuperEquipId,true,nil,maxEquipSkillStr)
            end

            -- 先选择最大强度的飞机
            if base.plane==1 and self:checkSystemIsForbid("plane") == false then
                local permitLevel = planeVoApi:getOpenLevel()
                if (permitLevel and playerVoApi:getPlayerLevel()>=permitLevel) or (planeVoApi:getPlaneTotalNum()>0) then
                    if maxPlanePos~=nil then
                        self:showPlaneBtn(iconBkg,maxPlanePos,true)
                    else
                        self:showEmptyPlaneBtn(iconBkg)
                    end
                end
            end
            self:changeTab(1)
            for i=1,6,1 do
                self:removeTouchSp(layer:getChildByTag(i), i, "tank")
                --将领文字变成无
                heroVoApi:deletTroopsByPos(i,type)
                AITroopsFleetVoApi:deleteAITroopsByPos(i,type)
            end
            for k,v in pairs(maxTb) do
                local fleetId,fleetNum = self:getTroopInfoForbid(k,maxTb)
                if fleetNum>0 then
                    local sp=layer:getChildByTag(k)
                    tankVoApi:setTanksByType(type,k,fleetId,fleetNum)
                    self:addTouchSp(type,sp,fleetId,fleetNum,layerNum,layer,1,k)
                end
            end
            if self.type ==42 then
                eventDispatcher:dispatchEvent("medal.troops.change")
            end
            --将领文字变更
            if self:checkSystemIsForbid("hero") == false then
                for k,v in pairs(heroTb) do
                    local HeroId = self:getTroopInfoForbid(k,heroTb)
                    if HeroId~=0 then
                        -- print(k, HeroId, type, ".....")
                        heroVoApi:setTroopsByPos(k,HeroId,type)
                    end
                end
            end

            self:resetFleetLb()
            newGuidMgr:toNextAfterDone()

            --AI部队布置
            -- print("....x.x.x.x.")
            -- G_dayin(AITroops)
            if self:checkSystemIsForbid("aitroops") == false then
                for k,v in pairs(AITroops) do
                    local atid=self:getTroopInfoForbid(k,AITroops)
                    if atid and atid~=0 and atid~="" then
                        -- print(k, atid, type)
                        AITroopsFleetVoApi:setAITroopsByPos(k,atid,type)
                    end
                end
            end

            if G_getCache("hcgc_task_guid11")=="true" then
                hcgcGuide:toNextStep(11, 6, "hcgc_task_guid11")
            end
        end

        local function onGetWarTale() -- 战争传记的数据
            if warTaleVoApi:isOpen() == true then
                warTaleVoApi:refreshData(bestFightFunc)
            else
                bestFightFunc()
            end
        end

        local function onGetCheckTech() -- 关卡科技，奖励
            if checkPointVoApi:getTechFlag() == -1 then
                local function challengeRewardlistCallback(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        checkPointVoApi:setTechFlag(1)
                        onGetWarTale()
                    end
                end
                socketHelper:challengeRewardlist(challengeRewardlistCallback)
            else
                onGetWarTale()
            end
        end

        local function getArmorDataHandler() -- 海兵方阵
            if armorMatrixVoApi:checkOpen() == true and armorMatrixVoApi:getInitFlag() == false then
                armorMatrixVoApi:armorGetData(onGetCheckTech)
            else
                onGetCheckTech()
            end
        end

        local function getAlienArmsHandler() -- 异星战略
            if alienArmsVoApi:isOpen() == true then
                alienArmsVoApi:checkInitData(getArmorDataHandler)
            else
                getArmorDataHandler()
            end
        end
        
        local function getMechaDataHandler() -- 灭世机甲
            if mechaVoApi:checkOpen() == true then
                mechaVoApi:requestInitData(getAlienArmsHandler)
            else
                getAlienArmsHandler()
            end
        end
        local function onGetAccessory() -- 配件
            local alienTechOpenLv=base.alienTechOpenLv or alienTechCfg.openlevel
            if base.alien==1 and base.richMineOpen==1 and alienTechVoApi and alienTechVoApi.getTechData and playerVoApi:getPlayerLevel()>=alienTechOpenLv then
                alienTechVoApi:getTechData(getMechaDataHandler)
            else
                getMechaDataHandler()
            end
        end
        local function onGetPlane() -- 大飞机
            if base.ifAccessoryOpen==1 and accessoryVoApi.dataNeedRefresh==true then
                accessoryVoApi:refreshData(onGetAccessory)
            else
                onGetAccessory()
            end
        end
        if planeVoApi:needInitData()==true then
            planeVoApi:planeGet(onGetPlane)
        else
            onGetPlane()
        end
    end

    local bestItem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,touchBestFight,nil,getlocal("autoMaxPower"),self.btnFontSize)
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
            self:changeTab(1)
            for i=1,6,1 do
                self:removeTouchSp(layer:getChildByTag(i), i, "tank")
                --将领文字变成无
                heroVoApi:deletTroopsByPos(i,type)
            end
            for k,v in pairs(maxTb) do
                local sp=layer:getChildByTag(k)
                tankVoApi:setTanksByType(type,k,v[1],v[2])
                self:addTouchSp(type,sp,v[1],v[2],layerNum,layer,1,k)    
            end
            if self.type ==42 then
                eventDispatcher:dispatchEvent("medal.troops.change")
            end
            --将领文字变更
            for k,v in pairs(heroTb) do
                heroVoApi:setTroopsByPos(k,v,type)
            end

            self:resetFleetLb()
        end

        local maxCarryItem=GetButtonItem(G_UI_Btn5,G_UI_Btn5,G_UI_Btn5,touchMaxCarry,nil,getlocal("editTroops_maxCarry"),self.btnFontSize)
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
    bestMenu:setPosition(ccp(520,G_troopsBtnY))
    bestMenu:setTouchPriority((-(layerNum-1)*20-5));
    layer:addChild(bestMenu)

    local ptb=G_getBtnState(type, {btnNum=btnNum, notTouch=notTouch})

    if (self.type == G_FIGHT_TYPE_narrowBattle and narrowBattleVoApi:getStatus() ~= 1) or (self.type >= G_FIGHT_TYPE_trioWar1 and self.type <= G_FIGHT_TYPE_trioWar3 and trioWarVoApi:getStatus() ~= 1) then
        ptb.pos = ccp(-9999,-9999)
        ptb.visible = false
    end

    bestItem:setScale(ptb.scale or 1)
    bestMenu:setPosition(ptb.pos or ccp(0,0))
    bestMenu:setVisible(ptb.visible or true)

    -- 推荐将领
    local function bestHero()
        PlayEffect(audioCfg.mouseClick)
        local maxTb=heroVoApi:bestHero(type,tankTb)
        for i=1,6,1 do
            self:removeTouchSp(layer:getChildByTag(i), i, "hero")
        end
        for k,v in pairs(maxTb) do
            local sp=layer:getChildByTag(k)
            heroVoApi:setTroopsByPos(k,v,type)
            local hvo=heroVoApi:getHeroByHid(v) 
            if hvo then
                self:addHeroTouchSp(type,sp,hvo.hid,hvo.productOrder,layerNum,layer,2)
            end
        end
    end
    local btnItem,bestHeroMenu=G_addBtn(layer, layerNum, ccp(520,G_troopsBtnY), getlocal("bestHero"), G_UI_Btn5, G_UI_Btn5, bestHero, {touchNum=5, fsize=self.btnFontSize, scale=ptb.scale, anchorCcp=ccp(0.5,0.5)})
    bestHeroMenu:setPosition(ptb.pos or ccp(0,0))
    bestHeroMenu:setVisible(false)

    -- 推荐AI
    local function bestAi()
        -- ai
        local aiTroopsTb=AITroopsFleetVoApi:bestAITroops(type)
        AITroopsFleetVoApi:setAITroopsTb(aiTroopsTb)

        self:checkMaxAi()
    end
    local btnItem,bestAITroopsMenu=G_addBtn(layer, layerNum, ccp(520,G_troopsBtnY), getlocal("best_ai"), G_UI_Btn5, G_UI_Btn5, bestAi, {touchNum=5, fsize=G_getLS(self.btnFontSize,16), scale=ptb.scale, anchorCcp=ccp(0.5,0.5)})
    
    bestAITroopsMenu:setPosition(ptb.pos or ccp(0,0))
    bestAITroopsMenu:setVisible(false)
    
    if type>1000 or (type==18 or type==31) or (type>=35 and type<=39 and notTouch==true) or (type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0) then
        bestMenu:removeFromParentAndCleanup(true)
        bestMenu = nil
        bestHeroMenu:removeFromParentAndCleanup(true)
        bestHeroMenu = nil
        bestAITroopsMenu:removeFromParentAndCleanup(true)
        bestAITroopsMenu = nil
    end


    local showBtnTb={bestMenu, bestHeroMenu, bestAITroopsMenu}

    self:initTabBtn(isLandTab, showBtnTb, sy)
    self:changeHeroOrTank(type,1,layer,layerNum,0,nil,nil,nil,nil,nil,nil,airShipId)


    -- 获取舰队
    local tankTb = tankVoApi:getTanksTbByType(type)
    self.maxTankFlag = {0,0,0,0,0,0}--标识6个部队位置上哪个位置上设置的部队数量=最大带兵量
    if tankTb then
        -- 当前最大带兵量
        local maxTroopsNum = playerVoApi:getTotalTroops(type)
        for k,v in pairs(tankTb) do
            if v[1] and v[2] then
                if v[2]>=maxTroopsNum then
                    self.maxTankFlag[k] = 1
                end
            end
        end
    end
    
    if newGuidMgr.checkIfAutoSelectBestFight and newGuidMgr:checkIfAutoSelectBestFight() == true then
        touchBestFight()
    end

    -- -- 不显示最大战力与推荐将领按钮
    if (type==18 or type==31) or (type>=35 and type<=39 and notTouch==true) or type==G_FIGHT_TYPE_LLDJ or self.type == G_FIGHT_TYPE_hhzfb1 or self.type == G_FIGHT_TYPE_hhzfb2 or self.type == G_FIGHT_TYPE_hhzfb3 then
        if bestHeroMenu then
            bestHeroMenu:setVisible(false)
            bestHeroMenu:setPosition(ccp(10000,0))
        end
        if bestMenu then
            bestMenu:setVisible(false)
            bestMenu:setPosition(ccp(10000,0))
        end
        if bestAITroopsMenu then
            bestAITroopsMenu:setVisible(false)
            bestAITroopsMenu:setPosition(ccp(10000,0))
        end
    end

    self:checkAI()
end

function editTroopsLayer:touchBlank(tag,cIdx)
    if G_checkClickEnable()==false then
        do return end
    end
    if self.type==18 or type==31 then
        do return end
    end

    -- 此位置已经被屏蔽，不能设置舰船
    if self.forbidCellTb and self.forbidCellTb[tag]==1 then
        do return end
    end

    if cIdx==1 then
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
            self:addTouchSp(self.type,sp,id,num,self.layerNum,self.parentLayer,cIdx,tag)
            if self.type ==42 or self.type == G_FIGHT_TYPE_hhzfb1 or self.type == G_FIGHT_TYPE_hhzfb2 or self.type == G_FIGHT_TYPE_hhzfb3 then
                eventDispatcher:dispatchEvent("medal.troops.change")
            end
        end

        local paramTb = {}
        local workHeroId = nil --当前战斗位上阵的将领id
        local workHeros = heroVoApi:getTroopsHeroList()            
        if workHeros and workHeros[tag] then
            workHeroId = workHeros[tag]
        end
        paramTb.workHeroId = workHeroId
        if self.type == G_FIGHT_TYPE_LLDJ then
            local keyTb,shipTb=G_getAllShipByLeveUp( acLldjVoApi:getTroopsLevel() )
            for k,v in pairs(shipTb) do
                -- print(k, v, acLldjVoApi:getCfg().exchange, shipTb[k][1])
                shipTb[k][1]=shipTb[k][1]*(acLldjVoApi:getCfg().exchange or 1)
            end

            G_showSelectFleetDialog(self.type,self.layerNum+1,callBack,keyTb,shipTb,acLldjVoApi:getTotalTroops(),paramTb)
        elseif self.type == G_FIGHT_TYPE_hhzf1 or self.type == G_FIGHT_TYPE_hhzf2 or self.type == G_FIGHT_TYPE_hhzf3 then
            local vo = acHhzfVoApi:getAcVo()
            local cfg = acHhzfVoApi:getCfg()
            local keyTb,shipTb=G_getAllShipByLeveUp( cfg.troopLevel )
            for k,v in pairs(shipTb) do
                shipTb[k][1]=shipTb[k][1]*(cfg.exchangeRate or 1)
            end

            G_showSelectFleetDialog(self.type,self.layerNum+1,callBack,keyTb,shipTb,G_getTroopNumForSelectFleetDialog(self.type),paramTb)
        elseif self.type == G_FIGHT_TYPE_hhzfb1 or self.type == G_FIGHT_TYPE_hhzfb2 or self.type == G_FIGHT_TYPE_hhzfb3 then
            local vo = acHhzfVoApi:getAcVo()
            local cfg = acHhzfVoApi:getCfg()
            local fightType = self.type-G_FIGHT_TYPE_hhzfb1+1
            local shipInfo = vo.tinfo.troops[fightType][tag]
            local shipId = tonumber(RemoveFirstChar(shipInfo[1]))
            local shipNum = acHhzfVoApi:getLastShipNumById(self.type, shipId)
            local keyTb = {{key=shipId}}
            local shipTb = {}
            shipTb[shipId] = {shipNum, nil, 0}

            local maxShipNum = G_getTroopNumForSelectFleetDialog(self.type)
            local mtroops = vo.mtroops[self.type-G_FIGHT_TYPE_hhzfb1+1]
            if mtroops and mtroops[tag] then
                maxShipNum = mtroops[tag][2]
            end
            print("maxShipNum....", maxShipNum, shipNum)
            if maxShipNum<1 or shipNum<1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughNow"),30)
            else
                G_showSelectFleetDialog(self.type,self.layerNum+1,callBack,keyTb,shipTb,maxShipNum,paramTb)
            end
        else
            G_showSelectFleetDialog(self.type,self.layerNum+1,callBack,nil,nil,G_getTroopNumForSelectFleetDialog(self.type),paramTb)
        end
        
        PlayEffect(audioCfg.mouseClick)

        self:resetFleetLb()
    elseif cIdx==2 then
        if self:checkSystemIsForbid("hero") == true then
            do return end
        end
        --将领
        local function callBack(hid,productOrder)
            local sp=self.parentLayer:getChildByTag(tag)
            heroVoApi:setTroopsByPos(tag,hid,self.type)
            self:addHeroTouchSp(self.type,sp,hid,productOrder,self.layerNum,self.parentLayer,2)
        end
        require "luascript/script/game/scene/gamedialog/heroDialog/selectHeroDialog"
        selectHeroDialog:showselectHeroDialog(self.type,self.layerNum+1,callBack)
        PlayEffect(audioCfg.mouseClick)
    elseif cIdx==3 then
        if self:checkSystemIsForbid("aitroops") == true then
            do return end
        end
        --AI
        PlayEffect(audioCfg.mouseClick)
        local function callBack(aiVo)
            if aiVo then
                AITroopsFleetVoApi:setAITroopsByPos(tag,aiVo.aid,self.type)
                -- 最多设置3个
                self:checkMaxAi()
            end
        end
        AITroopsFleetVoApi:showSelectAiDialog(self.type, self.layerNum+1, callBack)
    end
end

-- 更新总带兵量数字显示
function editTroopsLayer:updateTotalAddNum()
    self:resetTroopsLb()
end

function editTroopsLayer:checkMaxAi()
    local useNum=0
    local aiTroopsTb=AITroopsFleetVoApi:getAITroopsTb()

    for k,v in pairs(aiTroopsTb) do
        if v and v~=0 then
            useNum=useNum+1
        end
    end

    for i=1,6 do
        local v=aiTroopsTb[i]
        local sp=self.parentLayer:getChildByTag(i)
        if v and v~=0 then
            local avo=nil
            -- print("sdklfjdslkfjldsjf", self.type, v)
            if self.type>1000 then
                local aidArr=Split(v,"-")
                if #aidArr>1 then
                    avo=aiVo:new(aidArr[1], {aidArr[2], aidArr[4], aidArr[3]})
                end
            else
                avo=aiTroopsVoApi:getAiVoByAid(v)
            end
            self:addAiTouchSp(sp, i, avo, avo==nil)
        elseif useNum>=3 then
            self:addAiTouchSp(sp, i)
        else
            self:addAiTouchSp(sp, i, nil, true)
        end
    end
end

-- 飞艇等其他战斗系统是不是有开着的
function editTroopsLayer:checkOtherSysOpen()
    if self.airshipCanotSet then
        return false
    end
    local isOpen = false
    if warAirShipVoApi:checkSysOpen(false) == true then
        isOpen = true
    end
    return isOpen
end

-- 检查ai是否存在，防止出现保存的ai已经突破了id变化的情况
function editTroopsLayer:checkAI()
    if base.AITroopsSwitch==1 then
        local aiTroopsTb=AITroopsFleetVoApi:getAITroopsTb()
        for k,v in pairs(aiTroopsTb) do
            if self.type>1000 then
            else
                local avo=aiTroopsVoApi:getAiVoByAid(v)
                if avo==nil and aiTroopsTb[k] then
                    aiTroopsTb[k]=0
                    AITroopsFleetVoApi:setAITroopsTb(aiTroopsTb)
                end
            end
        end
    end
end

function editTroopsLayer:refreshFleetAndHero(cIdx,layer,layerNum,isFirst,tankTb,heroTb,aitroops)
    if self.type > 1000 then -- 用于展示部队
        if tankTb then
            self.displayFleet = tankTb
        else
            tankTb = self.displayFleet
        end
        if heroTb then
            self.displayHero = heroTb
        else
            heroTb = self.displayHero
        end
    end
    local tanksTb = nil
    if tankTb then
        tanksTb = tankTb
    else
        tanksTb = tankVoApi:getTanksTbByType(self.type)
    end

    self.cIdx=cIdx
    
    local ty=self.topY+170
    local posTb={ccp(175,ty-285), ccp(352,ty-372), ccp(526,ty-454), ccp(122,ty-469), ccp(298,ty-555), ccp(472,ty-636)}
    
    -- 排列按钮
    for i=0,1,1 do
        for j=0,2,1 do
            local tag=((j+1)+(i*3))
            local bgSp = tolua.cast(layer:getChildByTag(tag),"CCSprite")
            if bgSp ==nil then
                local pos=posTb[tag]
                self.posTab[tag]=pos
                bgSp=G_addSp(layer, pos, "troops_boatBkg.png", {anchorCcp=ccp(0.5,0.5),childNum=5, tag=tag, opacity=0})
                local lSp=G_addSp(layer, pos, "troops_boatBkg.png", {noTouch=true,childNum=0,anchorCcp=ccp(0.5,0.5)})
                G_addSp(lSp, G_getC(lSp), "troops_num"..tag..".png", {noTouch=true,anchorCcp=ccp(0.5,0.5)})
                self.iconTab[tag] = bgSp
            end

            self:removeTouchSp(bgSp, tag)

            if isFirst==0 or isFirst==2 then
                G_getHeroTb(self.type, heroTb, isFirst, aitroops)
            end

            --显示舰队
            if cIdx==1 then
                -- 舰队图像
                if tanksTb~=nil and SizeOfTable(tanksTb)>0 then
                    if tanksTb[tag]~=nil and SizeOfTable(tanksTb[tag])>0 then
                        local id=tanksTb[tag][1]
                        local num=tanksTb[tag][2]
                        if id~=0 then
                            self:addTouchSp(self.type,bgSp,id,num,layerNum,layer,cIdx,tag)
                        end                
                    end
                end
            elseif cIdx==2 and self:checkSystemIsForbid("hero") == false then --显示将领
                -- 获取将领数据
                local hVo,productOrder=heroVoApi:getHeroTb(tag, self.type)
                if hVo then
                    self:addHeroTouchSp(self.type,bgSp,hVo.hid,hVo.productOrder,layerNum,layer,cIdx)
                end
            end
        end
    end

    if self:checkSystemIsForbid("aitroops") == false then
        if cIdx==3 then --显示AI部队
            self:checkMaxAi()
            self:showAiTjBtn()
        else
            self:hideAiTjBtn()
        end
        self:checkAI()
    end
end

function editTroopsLayer:changeHeroOrTank(bType,cIdx,layer,layerNum,isFirst,tankTb,heroTb,equipId,planePos,equipSkillStr,aitroops,airShipId,mechaId)
    -- print("bType....", bType)
    -- G_dayin(aiTroops)
    if bType>1000 then -- 用于展示部队
        if tankTb then
            self.displayFleet = tankTb
        else
            tankTb = self.displayFleet
        end
        if heroTb then
            self.displayHero = heroTb
        else
            heroTb = self.displayHero
        end
        if equipId then
            self.displayEquip = equipId
        else
            equipId = self.displayEquip
        end
        if planePos then
            self.displayPlane = planePos
        else
            planePos = self.displayPlane
        end
        if equipSkillStr then
            self.displayEquipSkill = equipSkillStr
        else
            equipSkillStr = self.displayEquipSkill
        end
        if aitroops then
            self.displayAI = aitroops
        else
            aitroops = self.displayAI
        end
    end

    -- 刷新超级装备
    if isFirst==2 then
        if self:checkShowSuperEquip()==true and self:checkSystemIsForbid("sequip") == false then    
            local battleEquip = superEquipVoApi:getBattleEquip(bType)
            if equipId then
                battleEquip = equipId
                if tostring(battleEquip)=="0" then
                    battleEquip = nil
                end
            end
            local equipSkillStrTmp = redEquipVoApi:getBattleEquipSkill(bType)
            if equipSkillStr then
                equipSkillStrTmp = equipSkillStr
            end
            local iconBkg = tolua.cast(layer:getChildByTag(4538),"CCSprite")
            if battleEquip==nil then
                self:showEmptyEquipBtn(iconBkg)
            else
                self:showSuperEquipBtn(iconBkg,battleEquip,nil,isFirst,equipSkillStrTmp)
            end
        end
        -- 刷新飞机
        if self:checkShowPlane()==true and self:checkSystemIsForbid("plane") == false then
            local battlePlane = nil
            if planePos then
                if tostring(planePos)~="0" then
                    battlePlane = planePos
                end
            else
                battlePlane = planeVoApi:getBattleEquip(bType)
            end
            local iconBkg = tolua.cast(layer:getChildByTag(4538),"CCSprite")
            if battlePlane==nil then
                self:showEmptyPlaneBtn(iconBkg)
            else
                self:showPlaneBtn(iconBkg,battlePlane,nil,isFirst)
            end
        end
    end

    self:refreshFleetAndHero(cIdx,layer,layerNum,isFirst,tankTb,heroTb,aitroops)

    if self:checkSystemIsForbid("airship") == false then
        local tempShipID = warAirShipTroopsVoApi:getTempAirShipId(self.type)

        if airShipId == nil and tempShipID ~= nil and type(tempShipID) == "string" then
            airShipId = tempShipID
        end

        if airShipId then
            warAirShipTroopsVoApi:setTempAirShipId(bType, airShipId)
        else
            warAirShipTroopsVoApi:setTempAirShipId(bType, nil)
        end
        if self.iconBkg and self.type and self:checkOtherSysOpen() == true then
            self:showAirBtn(self.iconBkg, airShipId)
        end
    else
        warAirShipTroopsVoApi:setTempAirShipId(bType, nil)
    end

    if self:checkSystemIsForbid("mecha") == false then
        if bType>1000 then
            mechaId = mechaTroopsVoApi:getMechaId(bType)
        end
        -- 参数mechaId非空才会走刷新机甲的逻辑，因为refreshMechaBtn方法里也会调用本方法，为防止死循环，则只有mechaId非空的情况才能刷新
        self:refreshMechaBtn(mechaId)
    end

    if ((self.type == G_FIGHT_TYPE_ServerSea1 or self.type == G_FIGHT_TYPE_ServerSea2) and serverSeaWarTeamVoApi:checkCanSetTroops(true) == false)
        or ((self.type == G_FIGHT_TYPE_kingBattle1 or self.type == G_FIGHT_TYPE_kingBattle2) and kingBattleVoApi:checkCanSetTroops(true) == false) then
        self:hideAiTjBtn()
    end
end

function editTroopsLayer:hideAiTjBtn()
    if self.tjBtn and G_isNull(self.tjBtn) == false then
        self.tjBtn:removeFromParentAndCleanup(true)
        self.tjBtn=nil
    end
end

function editTroopsLayer:showAiTjBtn()
    if self.type==24 or self.type==27 or self.type==34 or self.type==35 or self.type==36 or self.type==41 or self.type==43 or self.type==45 or self.type==46 or self.type==47 or self.type==48 or self.type==49 or self.type==50 or self.type==56 or self.type==57 or self.type>1000 or self.type==69 then
        do return end
    end
    if ((self.type == G_FIGHT_TYPE_ServerSea1 or self.type == G_FIGHT_TYPE_ServerSea2) and serverSeaWarTeamVoApi:checkCanSetTroops(true) == false)
        or ((self.type == G_FIGHT_TYPE_kingBattle1 or self.type == G_FIGHT_TYPE_kingBattle2) and kingBattleVoApi:checkCanSetTroops(true) == false) then
        do return end
    end

    if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
        do return end
    end

    if self.type == G_FIGHT_TYPE_hhzfb1 or self.type == G_FIGHT_TYPE_hhzfb2 or self.type == G_FIGHT_TYPE_hhzfb3 then
        return
    end

    local function xxFun(tb)
        tb=AITroopsFleetVoApi:filterAiTb(self.type, nil, tb)
        AITroopsFleetVoApi:setAITroopsTb(tb)
        self:checkMaxAi()
    end
    local function tjFun()
        require "luascript/script/game/module/aiTroops/view/aiTroopsAiTJDialog"

        local sd=aiTroopsAiTJDialog:new(self.type)
        sd:init(self.layerNum, xxFun)
    end

    local cp=G_is5x(ccp(530, 250), ccp(530, 190))
    local scale=0.7
    if self.type==5 or self.type==33 then
        cp=ccp(120, G_troopsBtnY)
    elseif self.type==32 or self.type==G_FIGHT_TYPE_LLDJ then
        cp=ccp(cp.x, cp.y+60)
    elseif self.type==31 then
        cp=ccp(99999, 0)
    end

    self:hideAiTjBtn()

    self.tjBtn=G_addBtn(self.parentLayer, self.layerNum, cp, getlocal("aiTroops_lb57"), G_UI_Btn5, G_UI_Btn5, tjFun, {anchorCcp=ccp(0.5, 0.5)})
end

function editTroopsLayer:touchSoldier(tag,cIdx)
    if cIdx~=1 then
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

    self:removeTouchSp(self.iconTab[tag], tag, "tank")

    self:resetFleetLb()
        
end

function editTroopsLayer:removeTouchSp(parent, idx, type)
    local spA=parent:getChildByTag(2)
    if spA then
        spA:removeFromParentAndCleanup(true)
    end

    if self.listTb and self.listTb[idx] and self.listTb[idx].plist then
        spriteController:removePlist(self.listTb[idx].plist)
        spriteController:removeTexture(self.listTb[idx].png)
        -- print("remove plist....", idx, self.listTb[idx].plist)
        self.listTb[idx]={}
    end

    if type=="tank" then
        tankVoApi:deleteTanksTbByType(self.type,idx)
    elseif type=="hero" then
        heroVoApi:deletTroopsByPos(idx,self.type)
    end
end

function editTroopsLayer:addTouchSp(type,parent,id,num,layerNum,layer,cIdx,pos)

    if self.forbidCellTb and self.forbidCellTb[parent:getTag()]==1 then
        do return end
    end

    local addLayer=CCLayer:create()
    parent:addChild(addLayer)
    addLayer:setTag(2)

    id = tonumber(id) or tonumber(RemoveFirstChar(id))
    --士兵图像
    local touchSp, plist = tankVoApi:getFleetPicSp2(id)
    local cx=G_getW(parent)*0.5
    local cy=G_getH(parent)*0.5
    touchSp:setPosition(cx,cy)
    touchSp:setTag(9000+self.cIdx)
    addLayer:addChild(touchSp,3)

    -- print("add plist....", id, pos, plist and plist.plist)

    if pos then
        if self.listTb[pos] and self.listTb[pos].plist then
            print("error!!!\nerror!!!\nerror!!!\nerror!!!\nerror!!!\nerror!!!\n")
        end
        self.listTb[pos]=plist
    end

    
    local cy2=cy-35
    local tzg=G_addSp(addLayer, ccp(cx,cy2), "troops_boatNameBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=4, scale=1.2})
    G_addWrapLb(addLayer, ccp(cx,cy2), getlocal(tankCfg[id].name), G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center"})
    local soldiersLbNum = G_addLb(addLayer, ccp(cx,cy2), num, 18, {anchorCcp=ccp(0.5,1), childNum=5, tag=37})

    if pos then -- 现有数量/初始数量
        if type >= G_troopType_defenceEnemy_troop1 and type <= G_troopType_defenceEnemy_troop3 and defenceEnemyVoApi:getAcOpenFlag() == 1 then            
            local totalNum = defenceEnemyVoApi:getTroopsOriginNum(type, pos)
            if totalNum then
                if G_isNull(soldiersLbNum) == false then
                    soldiersLbNum:setString(num.."/"..totalNum)
                    if num <= 0 then
                        soldiersLbNum:setColor(G_ColorRed)
                    end
                end
            end
        end
    end

    self:resetFleetLb()

end

function editTroopsLayer:touchHeroDelete(tag)
    if self.cIdx~=2 then
        do return end
    end
    PlayEffect(audioCfg.mouseClick)
    local type=self.type
    local parent = self.iconTab[tag]
    if type==18 or type==31 or type==34 then
        do return end
    end
    if type==4 and allianceWarVoApi:getSelfOid()>0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4008"),30)

        do
            return
        end
    end

    -- 删之前先记录旧将领
    local heroTmpTb = heroVoApi:getTroopsHeroList()
    local oldHid = heroTmpTb == nil and 0 or heroTmpTb[tag]

    self:removeTouchSp(parent, parent:getTag(), "hero")

    self:resetFleetLb()

    -- 判断旧将领是否增加带兵量，如果增加，需要刷新该位置船的数量
    if oldHid and oldHid ~= 0 then
        local ret, add = heroVoApi:isHeroHasAddTroopsSkill(oldHid)
        if ret == true and add > 0 then
            tankVoApi:exchangeTanksByType(type,tag,nil,true) 
        end
    end
end
function editTroopsLayer:addHeroTouchSp(type,parent,hid,productOrder,layerNum,layer,cIdx,isGary)
    local addLayer=CCLayer:create();
    parent:addChild(addLayer)
    addLayer:setTag(2)

    local heroBkg=heroVoApi:getHeroIcon2(hid,productOrder,addLayer,type)
    heroBkg:setScale(0.8)
    heroBkg:setTag(9000+self.cIdx)
    heroBkg:setPosition(G_getW(parent)*0.5, G_getH(parent)*0.5+28)
end

function editTroopsLayer:addAiTouchSp(parent, pos, aiVo, isDel)
    self:removeTouchSp(parent, pos)

    if isDel==true then
        do return end
    end


    if aiVo==nil then
        local addLayer=CCLayer:create();
        parent:addChild(addLayer)
        addLayer:setTag(2)

        local spDelect=CCSprite:createWithSpriteFrameName("ai_lock.png")
        spDelect:setAnchorPoint(ccp(0.5,0.5))
        spDelect:setPosition(G_getW(parent)*0.5, G_getH(parent)*0.5)
        addLayer:addChild(spDelect,5)

        return
    end

    local addLayer=CCLayer:create();
    parent:addChild(addLayer)
    addLayer:setTag(2)

    local cx=G_getW(parent)*0.5
    local cy=G_getH(parent)*0.5

    local aSp=G_addSp(addLayer, ccp(cx,cy), aiVo.tIcon1 , {anchorCcp=ccp(0.5,0.5), scale=1})
    aSp:setFlipX(true)
    
    local cy2=cy-35
    local tzg=G_addSp(addLayer, ccp(cx,cy2), "troops_boatNameBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=4, scale=1.2})
    local fColor=G_ColorAiTb[aiVo.aiCfg and aiVo.aiCfg.quality or 1]
    G_addWrapLb(addLayer, ccp(cx,cy2), aiVo.name, G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center",fColor=fColor})
    G_addLb(addLayer, ccp(cx,cy2), G_LV()..aiVo.lv, 18, {anchorCcp=ccp(0.5,1), childNum=5})

    -- G_addSp(addLayer, ccp(25,midY+20), "ai_redBkg.png" , {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=2})
    -- G_addLb(addLayer, ccp(25,midY+20), aiVo.qhLv, 18, {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=3})

end

function editTroopsLayer:touchAiDelete(tag)
    if self.cIdx~=3 then
        do return end
    end

    AITroopsFleetVoApi:deleteAITroopsByPos(tag, self.type)

    local parent = self.iconTab[tag]
    self:removeTouchSp(parent, tag)

    self:checkMaxAi()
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
            -- print("beginSwitch")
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

        if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 and self.cIdx ~= 1 then
            return 0
        end

        local tIcon,tId,isTouchedSoldier = self:isHasIconWithPos(x,y)
        if (self.type == G_FIGHT_TYPE_hhzfb1 or self.type == G_FIGHT_TYPE_hhzfb2 or self.type == G_FIGHT_TYPE_hhzfb3) then
            isTouchedSoldier = false
        end
        -- print("touch event",self.type,tId,isTouchedSoldier)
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

        if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 and self.cIdx ~= 1 then
            do return end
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

                    self.movedIcon=nil
                    self.movedId=0
                    
                end

                if tIcon~=nil and tId~=0 and isTouchedSoldier and tId~=self.movedId and tId~=self.touchedId then
                    self.movedIcon=tIcon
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

        if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 and self.cIdx ~= 1 then
            do return end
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

                -- 海底蓝洞开始闯关之后，只能更换部位位置，并且船、将领、AI部队位置是绑定的，所以需要一起交换
                if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
                    blueCaveVoApi:exchangeTroopFleetLine(self.touchedId,tId)
                    heroVoApi:exchangeHerosByType(self.type,self.touchedId,tId)
                    tankVoApi:exchangeTanksByType(self.type,self.touchedId,tId)
                    AITroopsFleetVoApi:exchangeByMid(self.touchedId,tId)
                else
                    if self.cIdx==1 then
                        tankVoApi:exchangeTanksByType(self.type,self.touchedId,tId)
                    elseif self.cIdx==2 then
                        heroVoApi:exchangeHerosByType(self.type,self.touchedId,tId)
                        tankVoApi:exchangeTanksByType(self.type,self.touchedId,tId,true)
                    elseif self.cIdx==3 then
                        AITroopsFleetVoApi:exchangeByMid(self.touchedId,tId)
                    end
                end
                local idTb = {self.touchedId,tId}
                self:refreshFleetNum(idTb)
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

                if self.movedIcon and self.movedIcon:getChildByTag(2) then
                   
                    self.movedIcon=nil
                    self.movedId=0
                end

            end
            endMove()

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
            self.movedIcon=nil
            self.movedId=0
        end
        self.touchArr=nil
        self.touchArr={}
    end
end

function editTroopsLayer:touchConfig(tId)
    if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
        do return end
    end
    if self.iconTab[tId]:getChildByTag(2) then
        if self.cIdx==1 then
            self:touchSoldier(tId,1)
            if self.type ==42 then
                eventDispatcher:dispatchEvent("medal.troops.change")
            end
        elseif self.cIdx==2 then
            self:touchHeroDelete(tId)
        elseif self.cIdx==3 then
            self:touchAiDelete(tId)
        end
    else
        self:touchBlank(tId,self.cIdx)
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


function editTroopsLayer:updateSelect(type,layer,layerNum,cIdx,tankTb,heroTb,equipId,planePos,equipSkillStr,aitroops,airShipId,mechaId)
    self:changeHeroOrTank(type,cIdx,layer,layerNum,2,tankTb,heroTb,equipId,planePos,equipSkillStr,aitroops,airShipId,mechaId)
    
end

-- 超级武器更换后，带兵量变化，重新按最大带兵量部署舰队
function editTroopsLayer:troopsChangedRefresh(type,layer,layerNum)
    -- 海域争霸 战斗期不能设置部队 所以不用刷新 刷新会有bug
    if self.type == G_FIGHT_TYPE_ServerSea1 and serverSeaWarTeamVoApi:checkCanSetTroops(true) == false then
        do return end
    end
    if self.type == G_FIGHT_TYPE_kingBattle1 and kingBattleVoApi:checkCanSetTroops(true) == false then
        do return end
    end
    -- 获取舰队
    local tankTb = tankVoApi:getTanksTbByType(type)
    if tankTb==nil then
        do return end
    end
    -- 检查当前最大带兵量
    local maxTroopsNum = playerVoApi:getTotalTroops(type)
    for k,v in pairs(tankTb) do
        if v[1] and v[2] then
            if v[2]>maxTroopsNum then
                v[2] = maxTroopsNum
            end
        end
    end

    -- 判断将领增加带兵量
    local heroTb = heroVoApi:getTroopsHeroList()
    local heroAddTroopsTb = heroVoApi:getHeroAddTroops(heroTb, tankTb)
    for k, v in pairs(tankTb) do
        if v[1] and v[2] then
            if v[2] >= maxTroopsNum then
                v[2] = maxTroopsNum
                if heroAddTroopsTb[k] and heroAddTroopsTb[k] > 0 then
                    v[2] = v[2] + heroAddTroopsTb[k]
                end
            end
        end
    end

    -- 重新设置舰队
    for k,v in pairs(tankTb) do
        if v[1] and v[2] then
            tankVoApi:setTanksByType(type,k,v[1],v[2])
        end
    end

    if self.type ==42 then
        eventDispatcher:dispatchEvent("medal.troops.change")
    end

    -- 刷新船的数量
    self:refreshFleetAndHero(self.cIdx,layer,layerNum,1)
end

-- 检测超级装备是否增加带兵量，如果带，刷新
function editTroopsLayer:checkEquipTroopsNum(equipId,refresh,isFirst)
    local troopsAdd = 0
    local equipColor = 1
    if equipId~=nil then
        -- totalTroopsNum = playerVoApi:getTotalTroops(self.type)
        troopsAdd,equipColor = superEquipVoApi:getTroopsAddById(equipId)
    end
    self:resetTroopsLb()
    -- 更新超级武器加带兵
    local equipTroopsLb = tolua.cast(self.parentLayer:getChildByTag(11057),"CCLabelTTF")
    if equipTroopsLb then
        equipTroopsLb:setString("+"..troopsAdd)
        -- if troopsAdd<=0 then
        --     equipTroopsLb:setVisible(false)
        -- else
        --     equipTroopsLb:setVisible(true)
        -- end
        equipTroopsLb:setVisible(false)
        local colorTb = {G_ColorWhite,G_ColorEquipGreen,G_ColorEquipBlue,G_ColorEquipPurple,G_ColorEquipOrange,G_ColorRedFlower}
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

    local sp = tolua.cast(parent:getChildByTag(5645),"CCSprite")
    if sp~=nil then
        sp:removeFromParentAndCleanup(true)
        sp = nil
    end
    -- 清空超级装备
    -- superEquipVoApi:setBattleEquip(self.type,nil)
    superEquipVoApi:setTmpEquip(nil,self.type)
    redEquipVoApi:setTmpEquipSkill(nil)
    -- 刷新带兵量
    self:checkEquipTroopsNum()
    

    local function showEquipBtn()
        if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
            do return end
        end
        if base.superEquipSwitch ==0 then
            do return end
        end
        if self.type==18 or self.type==31 or self.type==34 then
            do return end
        end
        if self:checkSystemIsForbid("sequip") == true then
            do return end
        end
        local function showEquipDialog(equipId,skillStr)
            self:showSuperEquipBtn(parent,equipId,nil,nil,skillStr)
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/superEquipDialog/selectEquipDialog"
        selectEquipDialog:showSelectEquipDialog(nil,self.layerNum+1,showEquipDialog,3,self.type)
    end

    local equipBtn = G_addSp(parent, ccp(135, 0), "troops_icon2.png", {tag=5645, anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showEquipBtn, touchNum=5})

    if self:checkSystemIsForbid("sequip") == true then
        G_addSp(equipBtn, ccp(G_getW(equipBtn)/2, G_getH(equipBtn)/2), "tradeWar_troop_forbid1.png", {anchorCcp=ccp(0.5,0.5), childNum=10, noTouch=true})
    end
end

-- 显示带有超级装备的按钮
function editTroopsLayer:showSuperEquipBtn(parent,equipId,noCheck,isFirst,skillStr)
    -- 移除原有的按钮
    local equipMenu = tolua.cast(parent:getChildByTag(5645),"CCSprite")
    if equipMenu~=nil then
        equipMenu:removeFromParentAndCleanup(true)
        equipMenu = nil
    end
    -- 判断是否还有可用装备
    local isMaster,equipArr = superEquipVoApi:checkIfIsMasterById(equipId)
    local equipCfg
    local iconAndNameId
    local masterData
    local equipVo = nil
    if isMaster == true then
        if equipArr then
            equipCfg = superEquipVoApi:getEquipCfgById(equipArr[1])
            iconAndNameId = equipArr[12] or equipArr[1]
        else
            masterData = superEquipVoApi:getSEMasterData(equipId)
            if masterData == nil then
               do return end
            end
            equipCfg = superEquipVoApi:getEquipCfgById(masterData.type)
            iconAndNameId = masterData.id
        end
    else
        equipCfg,equipVo = superEquipVoApi:getEquipCfgById(equipId)
        iconAndNameId = equipId
        if equipVo==nil then
            equipVo = redEquipVoApi:getEquipDataById(iconAndNameId)
        end
        if equipCfg and equipCfg.redKey then
            iconAndNameId = equipCfg.redKey
        end
    end
    local iconStr = superEquipVoApi:getSuperEquipPicNameById(iconAndNameId)

    if equipCfg==nil then
        self:showEmptyEquipBtn(parent)
        do return end
    end
    -- 显示超级装备
    -- superEquipVoApi:setBattleEquip(self.type,equipId)
    superEquipVoApi:setTmpEquip(equipId,self.type)
    redEquipVoApi:setTmpEquipSkill(skillStr)
    -- 更改超级装备之后，是否需要刷新带兵部队，只有最大战力的时候才会传true，不刷新
    self:checkEquipTroopsNum(equipId,noCheck,isFirst)
    -- 装备名称
    local nameStr = superEquipVoApi:getEquipName(iconAndNameId,equipVo)
    local gsize = G_getLS(18, 15)

    -- 已选择超级装备的时候，点击会移除掉超级装备，显示空按钮
    local function showEmptyBtn()
        if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
            do return end
        end
        if self.type==18 or self.type==31 or self.type==34 then
            do return end
        end
        self:showEmptyEquipBtn(parent)
    end
    local btnSp=G_addSp(parent, ccp(135, 0), "troops_icon4.png", {tag=5645, anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showEmptyBtn, touchNum=5})

    -- 带有超级装备的按钮1
    local showEquipSp1 = CCSprite:createWithSpriteFrameName(iconStr)
    showEquipSp1:setScale(0.6)
    showEquipSp1:setPosition(G_getC(btnSp))
    btnSp:addChild(showEquipSp1)

    -- 添加装备技能图标
    if redEquipVoApi:techTreeOpen()==true and skillStr then
        local classId,skillId = redEquipVoApi:getClassAndSkillId(skillStr)
        local cfg = redEquipVoApi:getTreeSkillCfg(classId,skillId)
        if cfg then
            local skillIconSp1 = CCSprite:createWithSpriteFrameName(cfg.icon)
            skillIconSp1:setAnchorPoint(ccp(0.5,0.5))
            skillIconSp1:setPosition(25,25)
            skillIconSp1:setScale(50/skillIconSp1:getContentSize().height)
            btnSp:addChild(skillIconSp1,10)
        end
    end

    -- 显示名字
    local nameLb = GetTTFLabelWrap(nameStr,gsize,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
    nameLb:setAnchorPoint(ccp(0.5,1))
    nameLb:setPosition(ccp(btnSp:getContentSize().width/2,-5))
    btnSp:addChild(nameLb)
    nameLb:setVisible(G_is5x(true, false))
    
    local starSp,starPosX
    local starSize = 15
    local colorTab
    local starPosXTb = G_getIconSequencePosx(1,starSize,5+starSize/2,equipCfg.color)
    if isMaster == true then
        if equipArr then
            local _,__,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(equipArr)
            colorTab = superEquipVoApi:getMasterPosEquipColorTbByPosTb(posTb)
        else
           colorTab = masterData:getPosEquipColorTb()
        end
        local len = superEquipVoApi:getSEMasterMaxPos()
        -- 装配位
        for k=1,len do
            starSp = CCSprite:createWithSpriteFrameName("seMaster_posColor_"..(colorTab[k] or 0)..".png")
            starSp:setScale(starSize/starSp:getContentSize().width)
            starPosX = btnSp:getContentSize().width/2-starSize/2*(len-1)+starSize*(k-1)
            starSp:setPosition(ccp(starPosX,btnSp:getContentSize().height-12))
            btnSp:addChild(starSp)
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
        elseif equipCfg.color==6 then
            nameLb:setColor(G_ColorRedFlower)
        end
        -- 星星
        starPosX = btnSp:getContentSize().width/2
        for k=1,equipCfg.color do
            starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
            starSp:setScale(starSize/starSp:getContentSize().width)
            starPosX = starPosXTb[k] --equipSp1:getContentSize().width/2-19-starSize/2*(equipCfg.color-1)+starSize*(k-1)
            starSp:setPosition(ccp(starPosX,btnSp:getContentSize().height-12))
            btnSp:addChild(starSp)
        end
    end
end

-- 显示空飞机的按钮
function editTroopsLayer:showEmptyPlaneBtn(parent)

    local planeMenu = tolua.cast(parent:getChildByTag(5646),"CCSprite")
    if planeMenu~=nil then
        planeMenu:removeFromParentAndCleanup(true)
        planeMenu = nil
    end
    -- 清空飞机
    -- planeVoApi:setBattleEquip(self.type,nil)
    planeVoApi:setTmpEquip(nil,self.type)

    local function showPlaneBtn()
        if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
            do return end
        end
        if base.plane ==0 then
            do return end
        end
        if self.type==18 or (self.type>=27 and self.type<=29) or self.type==31 or self.type==34 then
            do return end
        end
        if self:checkSystemIsForbid("plane") == true then
            do return end
        end
        local function showPlaneDialog(planePos)
            self:showPlaneBtn(parent,planePos)
        end

        local tb=planeVoApi:getEquipCanNotUse(self.type) or {}
        local canNotUsePlaneTb=G_clone(tb)
        planeVoApi:showSelectPlaneDialog(nil,2,self.layerNum+1,showPlaneDialog,nil,canNotUsePlaneTb,self.type,self.cid)
    end
    local planeBtn = G_addSp(parent, ccp(20, 0), "troops_icon1.png", {tag=5646, anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showPlaneBtn, touchNum=5})

    if self:checkSystemIsForbid("plane") == true then
        G_addSp(planeBtn, ccp(G_getW(planeBtn)/2, G_getH(planeBtn)/2), "tradeWar_troop_forbid1.png", {anchorCcp=ccp(0.5,0.5), childNum=10, noTouch=true})
    end
end

-- 显示带有飞机的按钮
function editTroopsLayer:showPlaneBtn(parent,planePos)
    -- 移除原有的按钮
    local planeMenu = tolua.cast(parent:getChildByTag(5646),"CCSprite")
    if planeMenu~=nil then
        planeMenu:removeFromParentAndCleanup(true)
        planeMenu = nil
    end
    local pid = nil
    -- 判断是否解锁飞机
    local planeVo=planeVoApi:getPlaneVoByPos(planePos)
    if planeVo then
        pid = planeVo.pid
    elseif self.type>1000 and planePos and planePos~=0 then
        pid = "p"..planePos
    end
    if pid==nil then
        do return end
    end
    -- 显示飞机
    -- planeVoApi:setBattleEquip(self.type,planePos)
    planeVoApi:setTmpEquip(planePos,self.type)

    -- 已选择飞机的时候，点击会移除掉飞机，显示空按钮
    local function showPlaneBtn()
        if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
            do return end
        end
        if self.type==18 or (self.type>=27 and self.type<=29) or self.type==31 or self.type==34 then
            do return end
        end
        self:showEmptyPlaneBtn(parent)
    end

    local btnMenu=G_addSp(parent, ccp(20, 0), "troops_icon4.png", {tag=5646, anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showPlaneBtn, touchNum=5})

    -- 带有飞机的按钮1
    local showPlaneSp1,showNameLb1 = planeVoApi:getPlaneIconNoBg(btnMenu,pid,18)
    showPlaneSp1:setPosition(ccp(btnMenu:getContentSize().width/2,btnMenu:getContentSize().height/2-5))
    btnMenu:addChild(showPlaneSp1)

    showNameLb1:setAnchorPoint(ccp(0.5,1))
    showNameLb1:setPosition(G_getW(btnMenu)*0.5, -5)
    showNameLb1:setVisible(G_is5x(true, false))
end

-- 显示空飞艇的按钮
function editTroopsLayer:showEmptyAirBtn(parent)

    local planeMenu = tolua.cast(parent:getChildByTag(5647),"CCSprite")
    if planeMenu~=nil then
        planeMenu:removeFromParentAndCleanup(true)
        planeMenu = nil
    end
    warAirShipTroopsVoApi:setTempAirShipId(self.type, nil)

    self:updateTotalAddNum()
    -- 刷新每支部队的带兵量
    self:troopsChangedRefresh(self.type,self.parentLayer,self.layerNum)

    local function showOtherPanel()

        if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
            do return end
        end

        -- 等级不足的处理
        if warAirShipVoApi:checkSysOpen(true) == false then
            do return end
        end

        -- 没解锁任何能出战的飞艇
        local allShipTb = warAirShipTroopsVoApi:getAllFightAirShip()
        if SizeOfTable(allShipTb) <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("warAirShip_fight_noShipTips"),30)
            do return end
        end

        if self:checkSystemIsForbid("airship") == true then
            do return end
        end

        local function refreshTotoalAddNum(airShipId) -- 刷新带兵量
            local setAid = nil
            if airShipId and type(airShipId) == "string" then
                setAid = airShipId
            end
            warAirShipTroopsVoApi:setTempAirShipId(self.type, setAid)

            self:updateTotalAddNum()
            -- 刷新每支部队的带兵量
            self:troopsChangedRefresh(self.type,self.parentLayer,self.layerNum)
            if airShipId and type(airShipId) == "string" then
                self:showAirBtn(parent, airShipId)
            else
                self:showEmptyAirBtn(parent)
            end
        end
        require "luascript/script/game/scene/gamedialog/warAirShip/warAirShipTroopsPanel"
        warAirShipTroopsPanel:initMainPanel(self.parentLayer, self.layerNum, self.type, refreshTotoalAddNum, self.notTouch)
    end

    local airShipBtn = G_addSp(parent, ccp(250, 0), "troops_icon3.png", {tag=5647, anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showOtherPanel, touchNum=5, childNum=2})

    if self:checkSystemIsForbid("airship") == true then
        G_addSp(airShipBtn, ccp(G_getW(airShipBtn)/2, G_getH(airShipBtn)/2), "tradeWar_troop_forbid1.png", {anchorCcp=ccp(0.5,0.5), childNum=10, noTouch=true})
    end
end

-- 显示带有飞艇的按钮
function editTroopsLayer:showAirBtn(parent, airShipId)
    -- 移除原有的按钮
    local planeMenu = tolua.cast(parent:getChildByTag(5647),"CCSprite")
    if planeMenu~=nil then
        planeMenu:removeFromParentAndCleanup(true)
        planeMenu = nil
    end

    warAirShipTroopsVoApi:setTempAirShipId(self.type, airShipId)

    -- 已选择飞机的时候，点击会移除掉飞机，显示空按钮
    local function showFun()
        if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
            do return end
        end
        self:showEmptyAirBtn(parent)
    end

    if airShipId then
        local btnMenu=G_addSp(parent, ccp(250, 0), "troops_icon4.png", {tag=5647, anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showFun, touchNum=5, childNum=3})        
        -- local aSp = G_showAirShip(airShipId, nil, true)
        -- aSp:setScale(G_getW(btnMenu)/G_getW(aSp))
        -- aSp:setAnchorPoint(ccp(0.5,0.5))
        -- aSp:setPosition(getCenterPoint(btnMenu))
        -- btnMenu:addChild(aSp)
        local iconStr = "airship_prop_"..airShipId..".png"
        local useSkinId = warAirShipVoApi:getSkinIdByAid(airShipId)
        if useSkinId then
            iconStr = "airship_skinIcon_"..useSkinId..".png"
        end
        G_addSp(btnMenu, getCenterPoint(btnMenu), iconStr, {anchorCcp=ccp(0.5,0.5)})

        -- 显示名字
        local nameStr=warAirShipStrengApi:getInfoById(airShipId).airShipName
        local nameLb = GetTTFLabelWrap(nameStr,G_getLS(18,15),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0.5,1))
        nameLb:setPosition(ccp(btnMenu:getContentSize().width/2,-5))
        btnMenu:addChild(nameLb)

        nameLb:setVisible(G_is5x(true, false))
    else
        G_addSp(parent, ccp(250, 0), "troops_icon3.png", {tag=5647, anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showFun, touchNum=5, childNum=2})
    end
end

-- 有屏蔽阵型序号的时候，需要移位数据
function editTroopsLayer:getTroopInfoForbid(index,maxTb)
    local fleetId,fleetNum = 0,0
    local num = index -- 当前应该提取的舰队数据
    if self.forbidCellTb~=nil then -- 如果有屏蔽的位置，则需要重新获取当前位置对应的舰队数据
        if self.forbidCellTb[index]==1 then
            return fleetId,fleetNum
        end
        num = 0
        for k,v in pairs(self.forbidCellTb) do
            if v~=1 then -- 不屏蔽，则代表此处有舰队数据
                num = num + 1
            end
            if k==index then -- 遇到当前位置了，统计出此位置对应的舰队数据
                do break end
            end
        end
    end
    if num>0 then
        local troopData = maxTb[num]
        if type(troopData)=="table" then
            fleetId = troopData[1]
            fleetNum = troopData[2]
        else
            fleetId = troopData
        end
    end
    return fleetId,fleetNum
end

function editTroopsLayer:tick()

end

function editTroopsLayer:checkShowSuperEquip()
    if self.superEquipCanotSet then
        return false
    end
    local bRet = superEquipVoApi:checkIfHadEquip()
    if self.type>1000 then
        bRet = true
        if self.type==1004 or self.type==1007 then
            bRet = false
        end
    end
    return bRet
end

-- 判断是否显示战术调整按钮
function editTroopsLayer:checkShowPrepareForBattle()
    local show = false
    local funcKeys = {"armyUniform", "domainTechPerson", "eliteShip", "warDirector", "alienWeapon"}
    for k, v in pairs(funcKeys) do
        if v == "armyUniform" and base.armyUniformSwitch == 1 then
            show = true
        elseif v == "domainTechPerson" and base.domainTechSwitch == 1 then
            show = true
        elseif v == "eliteShip" and base.eliteShipSwitch == 1 then
            show = true
        elseif v == "warDirector" and base.warDirectorSwitch == 1 then
            show = true
        elseif v == "alienWeapon" and base.alienWeaponSwitch == 1 then
            show = true
        end
        if show == true then
            do break end
        end
    end
    return show
end


function editTroopsLayer:checkShowPlane()
    if self.planeCanotSet then
        return false
    end

    local bRet = false
    -- 显示飞机按钮
    if base.plane==1 then
        local permitLevel = planeVoApi:getOpenLevel()
        if (permitLevel and playerVoApi:getPlayerLevel() >= permitLevel) or (planeVoApi:getPlaneTotalNum()>0) then
            bRet = true
        end
    end
    if self.type>1000 then
        bRet = true
        if self.type==1004 or self.type==1007 then
            bRet = false
        end
    end
    return bRet
end

-- 初始化机甲选择按钮,此方法只调用一次
function editTroopsLayer:initMechaBtn(parent)
    if self.mechaBtnSp == nil then
        local function showOtherPanel()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if mechaVoApi:checkOpen() == false  then
                do return end
            end

            if self.type == G_FIGHT_TYPE_YLBD then
                G_showTipsDialog(getlocal("ac_ylbd_tips_noMecha"))
                do return end
            end

            if self.type == G_FIGHT_TYPE_ETJTB then
                do return end
            end

            if self.type == G_FIGHT_TYPE_blueCave and blueCaveVoApi:getTurnAttackNum() > 0 then
                do return end
            end

            if G_isNull(self.mechaBtnSp) == false then
                local sp = tolua.cast(self.mechaBtnSp:getChildByTag(11),"CCSprite")
                if sp ~= nil then
                    -- 已经有选择的，则移除掉
                    self:refreshMechaBtn(nil, true)
                else
                    if self:checkSystemIsForbid("mecha") == true then
                        do return end
                    end
                    -- 没有选择呢，则弹出选择界面
                    local function selectCallBack(mechaId)
                        if mechaId and type(mechaId) == "string" then
                            self:refreshMechaBtn(mechaId)
                        else
                            self:refreshMechaBtn()
                        end
                    end
                    mechaVoApi:showFightSelectSD(self.layerNum+1,self,self.type,selectCallBack,self.notTouch)
                end
            end
        end
        self.mechaBtnSp = G_addSp(parent, ccp(10, 106), "mecha_fight_btnBg1.png", {tag=5648, anchorCcp=ccp(0,0), noTouch=true, chilNum=2})
        local touchSp = G_addSp(parent, ccp(10, 106), "mecha_fight_btnBg1.png", {anchorCcp=ccp(0,0), layerNum=self.layerNum, callFun=showOtherPanel, touchNum=5})
        touchSp:setVisible(false)
    end
end

-- 检测当前机甲按钮展示的与数据是否一样，如果一样则不需要刷新了
function editTroopsLayer:checkMechaIsDisplayed(mechaId)
    if G_isNull(self.mechaBtnSp) == false then
        if mechaId ~= nil then -- 需要显示新的机甲
            -- 获取当前机甲精灵
            local curShowMechaSp = tolua.cast(self.mechaBtnSp:getChildByTag(11),"CCSprite")
            if curShowMechaSp then -- 存在
                -- 检测机甲精灵的frame是否相同
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("mecha_fight_btn_"..mechaId..".png")
                -- 相同，返回true无需刷新
                if curShowMechaSp:isFrameDisplayed(frame) == true then
                    return true
                end
            end
        else
            -- 需要移除当前选择的机甲
            local curShowMechaSp = tolua.cast(self.mechaBtnSp:getChildByTag(11),"CCSprite")
            -- 如果当前没有显示机甲，则返回true无需刷新
            if curShowMechaSp == nil then
                return true
            end
        end
    end
    -- 不相同，需要刷新
    return false
end

function editTroopsLayer:refreshMechaBtn(mechaId, removeFlag)
    if self:checkShowMecha() == false or self.type == G_FIGHT_TYPE_YLBD then
        do return end
    end
    -- print("refreshMechaBtn == 111 ",mechaId)
    if mechaId ~= nil then
        if G_isNull(self.mechaBtnSp) == false and self:checkMechaIsDisplayed(mechaId) == false then
            -- 刷新临时选择的机甲
            mechaTroopsVoApi:setTempMechaId(self.type, mechaId)
        end
    else
        mechaId = mechaTroopsVoApi:getTempMechaId(self.type)
    end
    if removeFlag == true or self.type == G_FIGHT_TYPE_ETJTB then
        mechaId = nil
        mechaTroopsVoApi:setTempMechaId(self.type, nil)
    end
    -- print("refreshMechaBtn == 222 ",mechaId)
    -- 刷新带兵量文字显示
    self:updateTotalAddNum()
    -- 刷新每支部队的带兵量
    self:troopsChangedRefresh(self.type,self.parentLayer,self.layerNum)
    -- 刷新行军时间显示
    self:refreshTroopMoveTime()
    -- 移除之前选择的机甲精灵
    self.mechaBtnSp:removeAllChildrenWithCleanup(true)
    -- 有机甲id，则装备上
    if mechaId and type(mechaId) == "string" and mechaId ~= "" and (self.type ~= G_FIGHT_TYPE_ETJTB) then
        G_changeSprite(self.mechaBtnSp, "mecha_fight_btnBg2.png")
        G_addSp(self.mechaBtnSp, ccp(10, 0), "mecha_fight_btn_"..mechaId..".png", {tag=11, anchorCcp=ccp(0,0), noTouch=true, chilNum=3})
    else
        -- 显示空的
        G_changeSprite(self.mechaBtnSp, "mecha_fight_btnBg1.png")
    end
    if self:checkSystemIsForbid("mecha") == true or self.type == G_FIGHT_TYPE_ETJTB then
        G_addSp(self.mechaBtnSp, ccp(60, 40), "tradeWar_troop_forbid1.png", {anchorCcp=ccp(0.5,0.5), childNum=100, noTouch=true})
    end
end

-- 屏蔽模块系统处理
function editTroopsLayer:forbidSystemHandler(forbidSystem)
   self.forbidSystem = forbidSystem
    -- -- 存储系统被屏蔽的key
    -- for k, v in pairs(sysTb) do
    --     local sysKey = tradeWarVoApi:getCfg("sys")[v]
    --     if v then
    --         self.forbidSystem[k] = sysKey
    --     end
    -- end
    if self.type < 1000 then
        -- 清除所有模块数据
        tankVoApi:clearTanksTbByType(self.type)
    end
    heroVoApi:clearTroops()
    AITroopsFleetVoApi:clearAITroops()
    warAirShipTroopsVoApi:setTempAirShipId(self.type,nil)
    mechaTroopsVoApi:setTempMechaId(self.type, nil)

    local airShip, mechaId
    if self.type > 1000 then
        airShip = warAirShipTroopsVoApi:getAirShipId(self.type)
        mechaId = mechaTroopsVoApi:getMechaId(self.type)
    end

    self:updateSelect(self.type,self.parentLayer,self.layerNum,self.cIdx,nil,nil,nil,nil,nil,nil,airShip,mechaId)

    if self:checkSystemIsForbid("sequip") == true then
        self:showEmptyEquipBtn(self.iconBkg)
    end

    if self:checkSystemIsForbid("plane") == true then
        self:showEmptyPlaneBtn(self.iconBkg)
    end

    if self:checkSystemIsForbid("airship") == true then
        self:showEmptyAirBtn(self.iconBkg)
    end

    if G_isNull(self.tab33) == false and self.tab33:getParent() ~= nil then
        if self:checkSystemIsForbid("aitroops") == true then
            if self.tab33:getParent():getChildByTag(101) == nil then
                G_addSp(self.tab33:getParent(), ccp(G_getPx(self.tab33)+G_getW(self.tab33)/2,G_getPy(self.tab33)), "tradeWar_troop_forbid1.png", {anchorCcp=ccp(0.5,0.5), childNum=100, noTouch=true, tag=101})
            end
        else
            if self.tab33:getParent():getChildByTag(101) ~= nil then
                self.tab33:getParent():getChildByTag(101):removeFromParentAndCleanup(true)
            end
        end
    end

    if self:checkSystemIsForbid("mecha") == true then
        self:refreshMechaBtn()
    end
    if G_isNull(self.tab22) == false and self.tab22:getParent() ~= nil then
        if self:checkSystemIsForbid("hero") == true then
            if self.tab22:getParent():getChildByTag(102) == nil then
                G_addSp(self.tab22:getParent(), ccp(G_getPx(self.tab22)+G_getW(self.tab22)/2,G_getPy(self.tab22)), "tradeWar_troop_forbid1.png", {anchorCcp=ccp(0.5,0.5), childNum=100, noTouch=true, tag=102})
            end
        else
            if self.tab22:getParent():getChildByTag(102) ~= nil then
                self.tab22:getParent():getChildByTag(102):removeFromParentAndCleanup(true)
            end
        end
    end
end

-- 检测该模块系统是否被屏蔽
function editTroopsLayer:checkSystemIsForbid(key)
    if self.forbidSystem then
        for k, v in pairs(self.forbidSystem) do
            if G_checkIsSameString(v, key) == true then
                return true
            end
        end
    end
    return false
end

function editTroopsLayer:refreshFleetNum(idTb)
    if self.cIdx == 1 and G_isNull(self.clayer) == false then
        local tb = tankVoApi:getTanksTbByType(self.type)
        for k, v in pairs(idTb) do
            local sp = self.layer:getChildByTag(v)
            if sp then
                local addLayer = sp:getChildByTag(2)
                if addLayer then
                    local numLb = tolua.cast(addLayer:getChildByTag(37), "CCLabelTTF")
                    if numLb then
                        if tb[v] and tb[v][2] then
                            numLb:setString(tb[v][2])
                        end
                    end
                end
            end
        end
    end
end

function editTroopsLayer:dispose()
    tankVoApi:clearOtherWarTempTanks()
    redEquipVoApi:clearTmpEquipSkill()
    warAirShipTroopsVoApi:setTempAirShipId(self.type, nil)
    mechaTroopsVoApi:setTempMechaId(self.type, nil)
    for k,v in pairs(self.listTb) do
        if v and v.plist then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
    self.listTb={{},{},{},{},{},{}};
    self.forbidSystem = {}
    self.iconTab={}
    self.posTab={}
    self.maxTankFlag = nil
    G_editLayer[self.type] = nil
    spriteController:removePlist("public/troopAddAnimate.plist")
    spriteController:removeTexture("public/troopAddAnimate.pvr.ccz")
    spriteController:removeTexture("public/newUI_troops/troops_bkg.jpg")
    G_rp("public/tradeWar/tradeWarSetTroopImage")
    G_rp("public/aiTroops/aiTroops_ship_new2")
end 
