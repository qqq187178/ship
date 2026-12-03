-- 活动 幻海争锋
acHhzfVoApi = {
    vo = nil,
    checkRankCd = 0, --每次打开排行榜时看这个cd大于300秒就先通知下服务器更新排行榜积分
}

function acHhzfVoApi:clearAll()
    if self.fightVoApi then
        self.fightVoApi:dispose()
    end
    self.fightVoApi = nil
    self.checkRankCd = 0
    if self.vo then
        self.vo = nil
    end
end

function acHhzfVoApi:dispose()
    self:clearAll()
end

function acHhzfVoApi:setFightVoApi(fightVoApi)
    if self.fightVoApi then
        self.fightVoApi:dispose()
    end
    self.fightVoApi = fightVoApi
end

function acHhzfVoApi:getFightVoApi()
    return self.fightVoApi
end

function acHhzfVoApi:checkMove(xIdx, yIdx)
    if self.fightVoApi then
        self.fightVoApi:checkMove(xIdx, yIdx)
    end
end

function acHhzfVoApi:checkMove2(xIdx, yIdx)
    if self.fightVoApi then
        self.fightVoApi:checkMove2(xIdx, yIdx)
    end
end

function acHhzfVoApi:refreshMap(rect)
    if self.fightVoApi then
        self.fightVoApi:refreshMap(rect)
    end
end

function acHhzfVoApi:getMapCellVo()
    if self.fightVoApi then
        return self.fightVoApi:getMapCellVo()
    end
end

function acHhzfVoApi:messagePush(pushInfo)
    if self.fightVoApi then
        self.fightVoApi:messagePush(pushInfo)
    end
end

function acHhzfVoApi:fightVoApiTick()
    if self.fightVoApi then
        self.fightVoApi:tick()
    end
    if self.checkRankCd then
        self.checkRankCd = self.checkRankCd + 1

        local vo = acHhzfVoApi:getAcVo()
        if self.checkRankCd>120 then
            self.checkRankCd = 0
            local vo = acHhzfVoApi:getAcVo()
            if vo.win and vo.win>0 then
                local function realSwitchSubTab2(fn,data)
                    local ret,sData=base:checkServerData2(data)
                    if ret==true and sData.data then
                        print("同步排行榜")
                    end
                end
                socketHelper2:seawarserver_updatewtime(realSwitchSubTab2)
            end
        end
    end
end

function acHhzfVoApi:getVo()
    if not self.vo then
        self.vo = activityVoApi:getActivityVo("hhzf")
    end
    return self.vo
end

function acHhzfVoApi:getAcVo()
    return self:getVo()
end

function acHhzfVoApi:getCfg(key)
    local vo = self:getVo()
    local cfg = nil
    if vo and vo.acCfg then
        cfg = vo.acCfg
    end
    if key then
        return cfg[key]
    else
        return cfg
    end
end

-- 根据行军线，找到自己对应的队列
function acHhzfVoApi:getTroopInfoByLine(lineInfo)
    local vo = acHhzfVoApi:getAcVo()
    for k,v in pairs(vo.attack) do
        if tonumber(v.cid) == tonumber(lineInfo.cid) then
            return k,v
        end
    end
    return nil
end

-- 根据队列找行军线信息
function acHhzfVoApi:getLineInfoByTroop(attack)
    local vo = acHhzfVoApi:getAcVo()
    for k,v in pairs(vo.lines) do
        if tonumber(v.cid) == tonumber(attack.cid) and tonumber(v.uid)==playerVoApi:getUid() then
            return v
        end
    end
    return nil
end

function acHhzfVoApi:getVersion()
    local vo = self:getVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acHhzfVoApi:canReward()
    return false
end

function acHhzfVoApi:updateSpecialData(data)
    local vo = self:getVo()
    if vo then
        vo:updateSpecialData(data)
    end
    if data.scrossinfo and data.scrossinfo.tinfo then
        self:formatTroopInfo(data.scrossinfo.tinfo)
        self:formatTroopInfo2(data.scrossinfo.tinfo)
    end
end

function acHhzfVoApi:clearTroopInfo(troopType)
    tankVoApi:clearOtherTroops(troopType)
    heroVoApi:clearOtherHeroTroops(troopType)
    superEquipVoApi:clearOtherEquipTroops(troopType)
    redEquipVoApi:clearBattleEquipSkill(troopType)
    planeVoApi:clearOtherPlaneTroops(troopType)
    AITroopsFleetVoApi:clearAITroops()
    warAirShipTroopsVoApi:setAirShipId(troopType, nil)
end

function acHhzfVoApi:formatTroopInfo(data)
    local troopType = G_FIGHT_TYPE_hhzf1
    local troopTb = { airship={}, mecha={} }
    for tIdx = 1, 3, 1 do
        acHhzfVoApi:clearTroopInfo(troopType+tIdx-1)
        local tmpTroop = data
        if tmpTroop then 
            if tmpTroop.troops then
                for k, v in pairs(tmpTroop.troops[tIdx]) do
                    if v and v[1] and v[2] then
                        local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                        local num=tonumber(v[2])
                        tankVoApi:setTanksByType(troopType+tIdx-1,k,tid,num)
                    else
                        tankVoApi:deleteTanksTbByType(troopType+tIdx-1,k)
                    end
                end
            end
            if tmpTroop.hero then
                for k, v in pairs(tmpTroop.hero[tIdx]) do
                    heroVoApi:setTroopsByPos(k,v,troopType+tIdx-1)
                end
            end
            if tmpTroop.heroList then
                heroVoApi:setHeroListForDisplay(troopType+tIdx-1,tmpTroop.heroList[tIdx])
            end
            if tmpTroop.equip then
                superEquipVoApi:setBattleEquip(troopType+tIdx-1,tmpTroop.equip[tIdx])
            end
            if tmpTroop.plane then
                planeVoApi:setBattleEquip(troopType+tIdx-1,tmpTroop.plane[tIdx])
            end
            if tmpTroop.sequipSkill and tmpTroop.sequipSkill[tIdx]~=0 then
                redEquipVoApi:setBattleEquipSkill(troopType+tIdx-1,tmpTroop.sequipSkill[tIdx])
            end
            if tmpTroop.aitroops then
                AITroopsFleetVoApi:setAITroopsByType(troopType+tIdx-1, tmpTroop.aitroops[tIdx])
            end
            if tmpTroop.airship then
                troopTb.airship[tIdx] = tmpTroop.airship[tIdx]
            end
            if tmpTroop.mecha then
                troopTb.mecha[tIdx] = tmpTroop.mecha[tIdx]
            else
                mechaTroopsVoApi:setMechaId(troopType+tIdx-1, nil)
            end
        end
    end
    GF_setTroops(troopType-1, troopTb, true)
end

function acHhzfVoApi:formatTroopInfo2(data)
    local troopType = G_FIGHT_TYPE_hhzfb1
    local troopTb = { airship={}, mecha={} }
    for tIdx = 1, 3, 1 do
        acHhzfVoApi:clearTroopInfo(troopType+tIdx-1)
        local tmpTroop = data
        if tmpTroop then 
            if tmpTroop.troops then
                for k, v in pairs(tmpTroop.troops[tIdx]) do
                    if v and v[1] and v[2] then
                        local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                        local num=tonumber(v[2])
                        tankVoApi:setTanksByType(troopType+tIdx-1,k,tid,num)
                    else
                        tankVoApi:deleteTanksTbByType(troopType+tIdx-1,k)
                    end
                end
            end
            if tmpTroop.hero then
                for k, v in pairs(tmpTroop.hero[tIdx]) do
                    heroVoApi:setTroopsByPos(k,v,troopType+tIdx-1)
                end
            end
            if tmpTroop.heroList then
                heroVoApi:setHeroListForDisplay(troopType+tIdx-1,tmpTroop.heroList[tIdx])
            end
            if tmpTroop.equip then
                superEquipVoApi:setBattleEquip(troopType+tIdx-1,tmpTroop.equip[tIdx])
            end
            if tmpTroop.plane then
                planeVoApi:setBattleEquip(troopType+tIdx-1,tmpTroop.plane[tIdx])
            end
            if tmpTroop.sequipSkill and tmpTroop.sequipSkill[tIdx]~=0 then
                redEquipVoApi:setBattleEquipSkill(troopType+tIdx-1,tmpTroop.sequipSkill[tIdx])
            end
            if tmpTroop.aitroops then
                AITroopsFleetVoApi:setAITroopsByType(troopType+tIdx-1, tmpTroop.aitroops[tIdx])
            end
            if tmpTroop.airship then
                troopTb.airship[tIdx] = tmpTroop.airship[tIdx]
            end
            if tmpTroop.mecha then
                troopTb.mecha[tIdx] = tmpTroop.mecha[tIdx]
            else
                mechaTroopsVoApi:setMechaId(troopType+tIdx-1, nil)
            end
        end
    end
    GF_setTroops(troopType-1, troopTb, true)
end

function acHhzfVoApi:isOpen()
    local vo = self:getVo()
    if vo and vo.st and vo.et and base.serverTime >= vo.st and base.serverTime < vo.et then
        return true
    end
    return false
end

function acHhzfVoApi:isEnd()
    local vo = self:getVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

-- 获取活动的剩余时间
function acHhzfVoApi:getAcLeftTime()
    local et = base.serverTime
    if self:getVo() and self:getVo().et then
        et = self:getVo().et
    end 
    return et - base.serverTime
end

-- 是否是领奖时间
function acHhzfVoApi:acIsDrawTime()
    local vo = self:getVo()
    return vo and base.serverTime > (vo.et-3600*24)
end

function acHhzfVoApi:showMainDialog(layerNum, joinFight, isShowResult)
    acHhzfVoApi:setFightVoApi(nil)
    local permitLevel = self:getCfg("levelLimit")
    if playerVoApi:getPlayerLevel() < permitLevel then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{permitLevel}),28)
        do return end
    end

    if joinFight then
        acHhzfVoApi:joinFight(layerNum)
        do return end
    end

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            acHhzfVoApi:updateSpecialData(sData.data)
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfDialog"
            local openDialog=acHhzfDialog:new(isShowResult)
            local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("activity_hhzf_tab1"),getlocal("activity_hhzf_tab2")},nil,nil,getlocal("activity_hhzf_title"),true,layerNum);
            sceneGame:addChild(vd,layerNum)
        end
    end
    socketHelper:seawar_crossinit(realSwitchSubTab)
end

function acHhzfVoApi:joinFight(layerNum, callBack)
    local function setTroopsFun()
        acHhzfVoApi:showSetTroops(layerNum)
    end

    local function setSkillFun()
        acHhzfVoApi:showSetSkill(layerNum)
    end
    local vo = acHhzfVoApi:getAcVo()
    local troopsTb = vo.tinfo and vo.tinfo.troops
    if troopsTb==nil or troopsTb[1]==nil or troopsTb[2]==nil or troopsTb[3]==nil or SizeOfTable(troopsTb[1])==0 or SizeOfTable(troopsTb[2])==0 or SizeOfTable(troopsTb[3])==0 then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),setTroopsFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_troops_tips"),nil,layerNum+1,nil,nil,nil,getlocal("ac_hhzf_troops_btn_goto_set"),getlocal("cancel"))
        return
    end
    if acHhzfVoApi:skillIsSetFull()==false then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),setSkillFun,getlocal("dialog_title_prompt"),getlocal("ac_hhzf_troops_tips4"),nil,layerNum+1,nil,nil,nil,getlocal("ac_hhzf_troops_btn_goto_set"),getlocal("cancel"))
        return
    end

    require "luascript/script/game/gamemodel/activity/acHhzfFightVoApi"
    local fightVoApi = acHhzfFightVoApi:new()
    acHhzfVoApi:setFightVoApi(fightVoApi)

    fightVoApi:getUserInfo(function()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true and sData.data then
                acHhzfVoApi:updateSpecialData(sData.data)
                require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfFightSceneDialog"
                local openDialog=acHhzfFightSceneDialog:new()
                local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,"",true,layerNum)
                sceneGame:addChild(vd,layerNum)
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper2:seawarserver_getlines(realSwitchSubTab)
    end)
end

function acHhzfVoApi:showSetTroops(layerNum)
    local canSet = nil
    local vo = acHhzfVoApi:getAcVo()
    local fightState = acHhzfVoApi:curFightState()
    local troopsTb = vo.tinfo and vo.tinfo.troops
    if fightState==1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_troop_set_tips2"),30)
        return
    end
    if troopsTb==nil or troopsTb[1]==nil or troopsTb[2]==nil or troopsTb[3]==nil or SizeOfTable(troopsTb[1])==0 or SizeOfTable(troopsTb[2])==0 or SizeOfTable(troopsTb[3])==0 then
        if fightState==1 or fightState==2 or fightState==3 or fightState==4 then
            canSet = true
        end
    end
    if (fightState==1 or fightState==2 or fightState==3) and canSet==nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_skill_tips2"),30)
        return
    elseif fightState~=4 and canSet==nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_skill_tips5"),30)
        return
    end
    G_ap("public/crossDrill/crossDrillImage1")
    G_ap("public/crossDrill/crossDrillImage2")
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetTroopDialog"
    local td=acHhzfSetTroopDialog:new({},self)
    local tabStr = {getlocal("world_war_sub_title22"),getlocal("world_war_sub_title23"),getlocal("world_war_sub_title24"),getlocal("ac_hhzf_troops_btn_tab4")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("fleetCard"),nil,layerNum+1)
    sceneGame:addChild(dialog,layerNum+1)
end

function acHhzfVoApi:showSetSkill(layerNum)
    local fightState = acHhzfVoApi:curFightState()
    if fightState==1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_troop_set_tips2"),30)
        return
    end
    local isGo = nil
    local vo = acHhzfVoApi:getAcVo()
    if acHhzfVoApi:skillIsSetFull()==false then
        isGo = true
    end
    if (fightState==1 or fightState==2 or fightState==3) and isGo==nil then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_skill_tips1"),30)
        return
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfSetSkillSD"
    local sDialog = acHhzfSetSkillSD:new()
    sDialog:init(layerNum + 1)
end

function acHhzfVoApi:showFightSpeedSD(layerNum, isBack, callBack)
    local nameStr = getlocal("ac_hhzf_item_name_"..(isBack and "p5" or "p3"))
    local descStr = getlocal("ac_hhzf_map_islane_dl_tips1", {nameStr})
    local costItemId = isBack and "p5" or "p3"

    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfFightSpeedSD"
    local sDialog = acHhzfFightSpeedSD:new()
    sDialog:init(layerNum + 1, costItemId, descStr, 1, callBack)
end

function acHhzfVoApi:showMoveSD(layerNum, costItemId, descStr, needNum, callBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfFightSpeedSD"
    local sDialog = acHhzfFightSpeedSD:new()
    sDialog:init(layerNum + 1, costItemId, descStr, needNum, callBack)
end

-- 是否需要返还坦克
function acHhzfVoApi:canTurnTank()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    if  vo.gts==nil or vo.gts<vo.ast+cfg.duration then
        return false
    end
    local tankTb = self:getAcVo().tank
    for k,v in pairs(tankTb) do
        if v then
            for k2,v2 in pairs(v) do
                if math.abs(v2[1]-v2[2])>0 then
                    return true
                end
            end
        end
    end
end

-- 获取返还部队
function acHhzfVoApi:getTroopsReturnTb()
    local vo = self:getAcVo()
    local tankTb = vo.tank
    local tb = {}
    for k,v in pairs(tankTb) do
        if v then
            for k2,v2 in pairs(v) do
                local getNum = math.abs(v2[1]-v2[2])
                if getNum>0 then
                    table.insert(tb,{key=k2, num=getNum})
                end
            end
        end
    end

    local tb2 = {}
    for k,v in pairs(tb) do
        local isFind = false
        for k2,v2 in pairs(tb2) do
            if v.key==v2.key then
                isFind = true
                v2.num = v2.num + v.num
            end
        end
        if isFind==false then
            table.insert(tb2, v)
        end
    end

    local len = SizeOfTable(tb2)
    for k=len,1,-1 do
        local v = tb2[k]
        local dieNum = vo.dtroops and vo.dtroops[v.key]
        if dieNum then
            if v.num>=dieNum then
                tb2[k].num = v.num-dieNum
                if tb2[k].num<1 then
                    table.remove(tb2, k, 1)
                end
            end
        end
    end
    return tb2
end

-- 获取预设部队 负数是更改部队后不能预设的部队
function acHhzfVoApi:getTroops4Tb()
    local vo = self:getAcVo()
    -- 获取所有当前设置的部队
    local tankTb = vo.tinfo.troops or {}
    local tb = {}
    for k,v in pairs(tankTb) do
        if v then
            for k2,v2 in pairs(v) do
                tb[v2[1]] = 1
            end
        end
    end
    -- print("获取所有当前设置的部队")
    -- G_dayin(tb)
    -- 获取当前所有预设的部队及数量
    local tankTb = vo.tank and vo.tank[4] or {}
    local tb2 = {}
    for k,v in pairs(tankTb) do
        local getNum = math.abs(v[1]-v[2])
        if getNum>0 then
            tb2[k] = getNum
        end
    end
    -- print("获取当前所有预设的部队及数量")
    -- G_dayin(tb2)
    -- 设置的3个部队里没预设过的设置数量为0
    for k,v in pairs(tb) do
        local isFind = false
        for k2,v2 in pairs(tb2) do
            if k==k2 then
                isFind = true
            end
        end
        if isFind==false then
            tb2[k] = 0
        end
    end
    -- print("设置的3个部队里没预设过的设置数量为0")
    -- G_dayin(tb2)
    -- 预设部队不在3个部队里的设置为负数
    for k,v in pairs(tb2) do
        local isFind = false
        for k2,v2 in pairs(tb) do
            if k==k2 then
                isFind = true
            end
        end
        if isFind==false then
            tb2[k] = -1*v
        end
    end
    -- print("预设部队不在3个部队里的设置为负数")
    -- G_dayin(tb2)
    local tb = {}
    for k,v in pairs(tb2) do
        table.insert(tb, {key=k, num=v})
    end
    return tb
end

-- 当前场战斗状态
function acHhzfVoApi:curFightState()
    local vo = self:getVo()
    local cfg=acHhzfVoApi:getCfg()
    local ast = vo.ast or 0
    local fightState = 0
    local todayTimeZero = G_getWeeTs(base.serverTime)
    if self:acIsDrawTime()==true then
        return 7 --领奖期
    elseif ast<todayTimeZero then
        local endTime = todayTimeZero + cfg.openTime[#cfg.openTime]-cfg.signupDeadline
        if base.serverTime<endTime then
            return 0 --未报名
        else
            return 6 --未报名，已结束今天报名
        end
    end
    for k,v in pairs(cfg.openTime) do
        local starTime = todayTimeZero + v --开始时间
        local stopTime = starTime - cfg.signupDeadline --准备时间
        local prepTime = starTime + cfg.prepTime --赛前准备
        local overTime = starTime + cfg.duration --结束时间
        if ast==starTime then
           if base.serverTime>=starTime and base.serverTime<=prepTime then
                return 2,k --准备阶段
            elseif base.serverTime>=stopTime and base.serverTime<starTime then
                return 1,k --匹配阶段
            elseif base.serverTime>starTime and base.serverTime<=overTime then
                return 3,k --战斗阶段
            end
            if ast>base.serverTime then
                return 4,k --未开始
            else
                return 5,k --已结束
            end
        end
    end
end

function acHhzfVoApi:forbidSystemToEditTroopsLayer(troopType, sysTb)
    local cfg = acHhzfVoApi:getCfg()
    local tmp = G_editLayer[troopType]
    if tmp then
        local forbidSystem = {}
        for k, v in pairs(sysTb) do
            local sysKey = cfg.disableSystem[v]
            if v then
                forbidSystem[k] = sysKey
            end
        end
        tmp:forbidSystemHandler(forbidSystem)
    end
end

-- 保存舰队
function acHhzfVoApi:requestSaveTroop(callBack,troopType,line,troopsData)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            acHhzfVoApi:updateSpecialData(sData.data)
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),28)
            if callBack then
                callBack()
            end
        end
    end
    troopsData.line = line
    socketHelper:seawar_setinfo(requestCallBack,troopType, troopsData)
end


function acHhzfVoApi:showUseSkill(layerNum)
    local fightState = acHhzfVoApi:curFightState()
    if fightState~=3 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hhzf_fight_tips"),30)
        return
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfUseSkillSD"
    local sDialog = acHhzfUseSkillSD:new()
    sDialog:init(layerNum + 1)
end

function acHhzfVoApi:showTaskSD(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfTaskSD"
    local sDialog = acHhzfTaskSD:new()
    sDialog:init(layerNum + 1)
end

function acHhzfVoApi:showResultSD(layerNum, ranks, callBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfFightResultSD"
    local sDialog = acHhzfFightResultSD:new()
    sDialog:init(layerNum, ranks, callBack)
end

function acHhzfVoApi:showTroopsReturnSD(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfTroopsReturnSD"
    local sDialog = acHhzfTroopsReturnSD:new()
    sDialog:init(layerNum + 1)
end

-- 显示战斗内排行榜 isSmall策划要两个排行榜，一个小的，一个大的
function acHhzfVoApi:showFightRankSD(layerNum, isSmall)

    local function showRankSd(ranks)
        if isSmall then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfFighRankSD"
            local sDialog = acHhzfFighRankSD:new()
            sDialog:init(layerNum+1, ranks)
        else
            require"luascript/script/game/scene/gamedialog/activityAndNote/acHhzfFighRankDialog"
            require"luascript/script/game/scene/gamedialog/activityAndNote/acHhzfFighRankTab1"
            require"luascript/script/game/scene/gamedialog/activityAndNote/acHhzfFighRankTab2"
            local td = acHhzfFighRankDialog:new(ranks)
            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {getlocal("ac_hhzf_fight_rank_tab1"), getlocal("ac_hhzf_fight_rank_tab2")}, nil, nil, getlocal("mainRank"), nil, layerNum+1)
            sceneGame:addChild(dialog, layerNum+1)
        end
    end

    local vo = acHhzfVoApi:getAcVo()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true and sData.data then
            local ranks = sData.data.ranks
            showRankSd(ranks)
        end
    end
     socketHelper2:seawarserver_ranklist(realSwitchSubTab)
end

-- 显示战斗内记录
function acHhzfVoApi:showFightLogDialog(layerNum)
    local vo = acHhzfVoApi:getAcVo()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData2(data)
        if ret==true and sData.data then
            require"luascript/script/game/scene/gamedialog/activityAndNote/acHhzfFightLogDialog"
            local td = acHhzfFightLogDialog:new(layerNum, sData.data.list)
            local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_Gqlh_log"), nil, layerNum+1)
            sceneGame:addChild(dialog, layerNum+1)
        end
    end
    socketHelper2:seawarserver_getlist(realSwitchSubTab)
end

-- 玩家技能是否都装备技能了
function acHhzfVoApi:skillIsSetFull()
    local vo = self:getAcVo()
    if vo.skills_id[1]~=0 and vo.skills_id[2]~=0 and vo.skills_id[3]~=0 then
        return true
    else
        return false
    end
end

-- 玩家技能是否都上阵部队了
function acHhzfVoApi:shipIsSetFull()
    for i=0,2 do
        -- 舰队为空的数量
        local num=0
        for k,v in pairs(tankVoApi:getTanksTbByType(G_FIGHT_TYPE_hhzf1+i)) do
            if SizeOfTable(v)==0 then
                num=num+1
            end
        end
        if num>0 then
            return false
        end
    end
    return true
end

-- 获取当前主动技能信息
function acHhzfVoApi:getSelectInfo()
    local vo = self:getAcVo()
    local cfg = self:getCfg()

    local useSkillIdTb = cfg.skills[3]
    local curUseSkillId = nil
    local curUseSkillEndTime = nil
    for k,v in pairs(vo.skills) do
        for k2,v2 in pairs(useSkillIdTb) do
            if k==v2 then
                curUseSkillId = k
                curUseSkillEndTime = v
            end
        end
    end
    if curUseSkillId==nil then
        return
    end
    local skillCfg = cfg.skillList[curUseSkillId].v
    local curUseSkillCd = cfg.skillList[curUseSkillId].v[2] - cfg.skillList[curUseSkillId].v[1]
    local skillTs = base.serverTime-100

    local useTime = curUseSkillEndTime-base.serverTime
    local info = {timeType=0}
    if useTime>0 then
        info.timeType = 1
        info.time=curUseSkillEndTime-base.serverTime
    elseif useTime+curUseSkillCd>0 then
        info.timeType = 2
        info.time=useTime+curUseSkillCd
    end
    return info
end

function acHhzfVoApi:getPropNumById(pid)
    local vo = self:getAcVo()
    return vo.props[pid] or 0
end

-- 获取迁城需要消耗几个道具 --b1随机搬家次数 --b2指定搬家次数
function acHhzfVoApi:getNeedMoveNum(type)
    local vo = self:getAcVo()
    local cfg = self:getCfg()
    local moveNum = (vo.mapdata and vo.mapdata[type] or 0) + 1
    return cfg.moveLimit[moveNum] or cfg.moveLimit[#cfg.moveLimit]
end

-- 获取周边怪
function acHhzfVoApi:getNearMonsterList()
    local vo = self:getAcVo()
    local cfg = self:getCfg()
    local cx = vo.x
    local cy = vo.y
    local dis = cfg.searchScope
    return {}
end

-- 判断您当前部队是否出征了
function acHhzfVoApi:getTroopState(troopIdx)
    local attack = acHhzfVoApi:getAcVo().attack or {}
    local str = ""
    for k,v in pairs(attack) do
        if v.cid == troopIdx then
            if v.dist>v.st then
                v.isGather = 1 --行进中
                str = getlocal("ac_hhzf_map_fight_attack_troop_tips")
            elseif v.bs then
                v.isGather = 2 --返回中
                str = getlocal("fleet_slot_state_back")
            else
                if v.city==1 then
                    v.isGather = 3 --占领王城
                    str = getlocal("ac_hhzf_map_islane_dl_tips2")
                else
                    v.isGather = 4 -- 采集资源
                    str = getlocal("fleet_slot_state_gather")
                end
            end
        end
    end
    return str
end

-- 出征面板获取当前船设置数量，总数量-当前面板已经设置的数量
function acHhzfVoApi:getLastShipNumById(fightType, shipId)
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local attackTanks=G_clone(tankVoApi:getTanksTbByType(fightType))
    local hasNum = vo.troops["a"..shipId]

    G_dayin(attackTanks)
    print("fjdlsfjdslf.....", fightType, shipId, hasNum)
    for id=1,6 do
        print("fdsfdsf....", id, attackTanks and attackTanks[id] and attackTanks[id][1])
        if attackTanks and attackTanks[id] and attackTanks[id][1] then
            local tid=attackTanks[id][1]
            local num=attackTanks[id][2] or 0
            print("fjdslfjds...", shipId, tid, hasNum)
            if shipId==tid then
                hasNum = hasNum - num
            end
        end
    end
    print("returnelswfds....", shipId, hasNum)
    return hasNum
end

-- 获取航行距离
function acHhzfVoApi:getGoToPos(lineInfo)
    local serverTime = lineInfo.serverTime or base.serverTime
    local cw = acHhzfFightVoApi.cellW
    local ch = acHhzfFightVoApi.cellH
    local startPoint = ccp(lineInfo.base[1]*cw-cw*0.5, lineInfo.base[2]*ch-ch*0.5)
    local endPoint = ccp(lineInfo.targetid[1]*cw-cw*0.5, lineInfo.targetid[2]*ch-ch*0.5)

    local totalTime = lineInfo.et - lineInfo.st
    local leftTime = lineInfo.et - serverTime
    -- if leftTime==math.ceil(leftTime) and totalTime-leftTime>2 then
    --     print(a.b.c)
    -- end
    if leftTime>0 then
        -- 航行距离
        local distance = worldScene:getDistance(startPoint,endPoint)
        -- 航行速度
        local speed = distance/totalTime
        -- 已经航行时间
        local passedTime = totalTime - leftTime
        -- 已经航行的距离
        local passedDistance = speed*passedTime
        -- 起始坐标
        local xOff = ((endPoint.x-startPoint.x)/distance)*passedDistance
        local yOff = ((endPoint.y-startPoint.y)/distance)*passedDistance
        return startPoint.x+xOff, startPoint.y+yOff
    end
end

-- 获取当前战斗场次报名人数
function acHhzfVoApi:getCurFightPeopleNum()
    local vo = acHhzfVoApi:getAcVo()
    local xx,fightNum = acHhzfVoApi:curFightState()
    local peopleNum = vo.applyinfo[fightNum] or 0
    return peopleNum
end


function acHhzfVoApi:refreshSlotList()
    local fightVo = acHhzfVoApi:getFightVoApi()
    local uiVo = fightVo:getMapUiVo()
    if uiVo and uiVo.refreshSlotList then
        uiVo:refreshSlotList()
    end
end

function acHhzfVoApi:checkLogData(logTb)
    local vo = acHhzfVoApi:getAcVo()
    local rids = vo.rids -- 参加过的房间id
    local applys = vo.applys -- 参加过的场次的时间

    local myUid = playerVoApi:getUid()
    local myName = playerVoApi:getPlayerName()
    local tb = {}
    for k,v in pairs(rids) do
        if logTb[k] then
            local roomId = v
            if roomId>0 then
                local roomTime = applys[k]
                local logTb1 = logTb[k][1]
                local logTb2 = logTb[k][2]
                local myRank1 = -1
                local myNum1 = 0
                local myRank2 = -1
                local myNum2 = 0
                for k2,v2 in pairs(logTb1) do
                    if tonumber(v2[2])==myUid and v2[3]==myName then
                        myRank1 = k2
                        myNum1 = v2[7]
                    end
                end
                for k2,v2 in pairs(logTb2) do
                    if tonumber(v2[2])==myUid and v2[3]==myName then
                        myRank2 = k2
                        myNum2 = v2[7]
                    end
                end
                local info1 = {roomId=roomId, roomTime=roomTime, type=1, list=logTb1, myRank=myRank1, myNum=myNum1}
                local info2 = {roomId=roomId, roomTime=roomTime, type=2, list=logTb2, myRank=myRank2, myNum=myNum2}
                table.insert(tb, info1)
                table.insert(tb, info2)
            end
        end
    end
    return tb
end

-- 过滤掉5级以下的船
function acHhzfVoApi:fleetFilter(troop,shipLv)
    local bRet = {}
    for k,v in pairs(troop) do
        local cfg = tankCfg[k]
        if cfg.troopLevel >= shipLv then
            bRet[k] = v
        end
    end
    return bRet
end