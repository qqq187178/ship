
require "luascript/script/config/gameconfig/warTechCfg"

-- 天梯科技
warTechVoApi=
{   
    techData = {{}, {}},
    props={}
}

-- 清理数据
function warTechVoApi:clear()
    self.techData = {{}, {}}
    self.props = {}
end

-- 初始化数据
function warTechVoApi:initData(data)
    if data then
        if data.points then
            self.techData = data.points
        end

        if data.props then
            self.props = data.props
        end

        if data.info then
            self.effTime = data.info
        end
    end
end

-- 获取道具数量
function warTechVoApi:getPropNum(propKey)
    local ownNum = 0
    if self.props[propKey] then
        ownNum = self.props[propKey]
    end
    return ownNum
end

-- 更新道具数量
function warTechVoApi:updatePropNum(propKey, num)
    local oldNum = self:getPropNum(propKey)
    if self.props[propKey] then
        self.props[propKey] = oldNum + num
    else
        self.props[propKey] = num
    end
end

-- 配置读取
function warTechVoApi:getConfig(key)
    local cfg
    if key and warTechCfg[key] then
        cfg = warTechCfg[key]
    else
        cfg = warTechCfg
    end
    return cfg
end

-- 建筑可见等级限制
function warTechVoApi:getShowBuildLevel()
    return self:getConfig("seeBuildingLv")
end

-- 开启等级
function warTechVoApi:getOpenLevel()
    return self:getConfig("levelLimit")
end

function warTechVoApi:checkLvEnough(noTips)
    local permitLevel = self:getOpenLevel()
	if permitLevel > playerVoApi:getPlayerLevel() then
		if noTips ~= true then
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{permitLevel}),30)
		end
        return false
    else
    	return true
    end
end

-- 开关开了没
function warTechVoApi:checkSwitchOpen()
    return G_checkSwitchOpen("ttkjSwitch")
end

-- 判断是否已经解锁
function warTechVoApi:checkOpen(showTips)
    if self:checkSwitchOpen() == false then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
        end
        return false
    end
    if playerVoApi:getPlayerLevel() < self:getOpenLevel() then
        if showTips == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tactical_lvNotEnought", {self:getConfig("levelLimit")}), 28)
        end
        return false
    end
    return true
end

-- 某个道具的配置
function warTechVoApi:getPropCfg(propId)
    if propId then
        return self:getConfig("propList")[propId]
    else
        return self:getConfig("propList")
    end
end

-- 获取某个分组科技需要展示的道具信息
function warTechVoApi:getShowProp(groupIndex)
    local propTb = {warTech={}}
    local allProp = self:getPropCfg()
    for k, v in pairs(allProp) do
        if v.showTab == groupIndex then
            local pData = {}
            pData[k] = 1
            pData.index = v.index
            table.insert(propTb.warTech, pData)
        end
    end
    return propTb
end

-- 某个科技的配置
function warTechVoApi:getTechCfg(techId, techType)
    if techId then
        local groupIndex = tonumber(string.sub(techId, 2, 2))
        return self:getConfig("techList")[groupIndex][techId]
    else
        if techType then
            return self:getConfig("techList")[techType]
        else
            return self:getConfig("techList")
        end

    end
end

-- 科技等级的数据
function warTechVoApi:getTechData(groupIndex)
    if groupIndex then
        return self.techData[groupIndex]
    else
        return self.techData
    end
end

-- 获取某个科技的当前等级
function warTechVoApi:getTechLv(groupIndex, techId)
    local techLv = 0
    if groupIndex == nil then
        groupIndex = tonumber(string.sub(techId, 2, 2))
    end
    local groupData = self:getTechData(groupIndex)
    if techId and groupData and groupData[techId] then
        techLv = groupData[techId]
    end
    return techLv
end

-- 某类科技的配置总点数（等级）
function warTechVoApi:getTechTotalLv(groupIndex)
    local techMap = self:getTechCfg(nil, groupIndex)
    local totalLv = 0
    for k, v in pairs(techMap) do
        totalLv = totalLv + v.maxLv
    end
    return totalLv
end

-- 获取某类科技当前研究的总点数
function warTechVoApi:getStudyPoint(groupIndex)
    local groupData = self:getTechData(groupIndex)
    local curPoint = 0
    for k, v in pairs(groupData) do
        curPoint = curPoint + v
    end
    return curPoint
end

-- 科技总强度
function warTechVoApi:getQDTotal(groupIndex)
    local QDValue = 0
    local groupData = self:getTechData(groupIndex)
    for k, v in pairs(groupData) do
        local techCfg = self:getTechCfg(k)
        QDValue = QDValue + techCfg.strengthC * v
    end
    return QDValue
end

-- 获取某个科技的强度
function warTechVoApi:getTechQD(techId)
    local techLv = self:getTechLvData(techId)
    local techCfg = self:getTechCfg(techId)
    local QDValue = techCfg.strengthC * techLv
    return QDValue
end

-- 某个科技的等级数据
function warTechVoApi:getTechLvData(techId)
    local techLv = 0
    local groupIndex = tonumber(string.sub(techId, 2, 2))
    if self.techData and self.techData[groupIndex] and self.techData[groupIndex][techId] then
        techLv = self.techData[groupIndex][techId]
    end
    return techLv
end

-- 科技升级消耗
function warTechVoApi:getTechUpgradeCost(techId)
    local curLv = self:getTechLvData(techId)
    local groupIndex = tonumber(string.sub(techId, 2, 2))
    local techConfig = self:getTechCfg(techId)
    local costProps = FormatItem(techConfig.upProps, nil, true)
    local costNum = techConfig.upPropNums[curLv+1]
    for k, v in pairs(costProps) do
        v.num = costNum[k]
    end
    return costProps
end

-- 科技的名字、图标
function warTechVoApi:getTechNameAndIcon(techId)
    local techConfig = self:getTechCfg(techId)
    local unlockStatus = self:getUnlcokStatusByTechID(techId)

    local techIconPreStr = "warTech_"..techConfig.icon
    if unlockStatus < 2 then
        techIconPreStr = techIconPreStr.."a"
    end

    return techIconPreStr..".png", getlocal("warTech_name_"..techId)
end

-- 各种大战商店购买道具的处理
function warTechVoApi:checkCanBuy(techId, showTips)
    local canBuy
    local techLv = self:getTechLv(nil, techId)

    if self:checkOpen(false) == false or techLv <= 0 then
        canBuy = false
        local techIcon, techName = self:getTechNameAndIcon(techId)
        if showTips == nil or showTips == true then
            G_showTipsDialog(getlocal("warTech_lb_tipsShopBuy", {techName}))
        end
    end
    return canBuy
end

-- 某个科技点的解锁状态 -- 0未解锁 1已解锁未升级 2已解锁并升级 3已满级
function warTechVoApi:getUnlcokStatusByTechID(techId)
    local status = 0
    local techConfig = self:getTechCfg(techId)
    local techLv = self:getTechLvData(techId)
    if techLv > 0 then
        status = 2 -- 已解锁并升级
        if techLv >= techConfig.maxLv then
            status = 3
        end
    else
        local preTechTb = techConfig.preTech
        if preTechTb == nil then -- 没有前置科技
            status = 1 -- 已解锁未升级
            if techId == "t2001" then
                local totalLv1 = self:getStudyPoint(1)
                local needLv = self:getConfig("tech2Unlock")
                if totalLv1 < needLv then
                    status = 0
                end
            end
        else
            local unlockFlag = true -- 前置科技是否都已解锁
            for k, v in pairs(preTechTb) do
                local preTechLv = self:getTechLvData(v)
                if preTechLv <= 0 then
                    unlockFlag = false
                    do break end
                end
            end
            if unlockFlag == true then
                status = 1 -- 已解锁未升级
            else
                status = 0 -- 未解锁
            end
        end
    end

    -- 测试 todo
    -- if status == 0 then
    --     status = 1
    -- end
    -------
    return status
end

-- 当前已经解锁的最后一个科技的id
function warTechVoApi:getLastUnlockTechID(techType)
    local techId = "t"..techType.."001"
    local techGroupCfg = self:getTechCfg(nil, techType)

    local unlockIndex = 1
    for k, v in pairs(techGroupCfg) do
        local status = self:getUnlcokStatusByTechID(k)
        if status == 0 then
        else
            if v.index > unlockIndex then
                unlockIndex = v.index
                techId = k
            end
        end
    end
    return techId
end

-- 获取某科技某等级的属性加成值
function warTechVoApi:getTechAttValueStr(techId, techLv)
    local techConfig = self:getTechCfg(techId)
    local valueTypes = techConfig.valueTypes
    local valueTb = techConfig.values
    local changeIndex = techConfig.changeValueIndex
    local valueStr = ""
    for k, v in pairs(valueTypes) do
        if k == changeIndex then
            if v == 1 then
                valueStr = (valueTb[k] * 100 * techLv).."%"
            elseif v == 2 then
                valueStr = valueTb[k] * techLv
            end
            do break end
        end
    end
    return valueStr
end

-- 获取某个科技当前生效的属性值
function warTechVoApi:getEffValue(techId)
    local effValue = 0
    local techLv = self:getTechLv(nil, techId)
    local techConfig = self:getTechCfg(techId)

    local valueTypes = techConfig.valueTypes
    local valueTb = techConfig.values
    local changeIndex = techConfig.changeValueIndex
    for k, v in pairs(valueTypes) do
        if k == changeIndex then
            if v == 1 or v == 2 then
                effValue = valueTb[k] * techLv
            end
            do break end
        end
    end
    return effValue
end

-- 技能描述
function warTechVoApi:getTechDesc(techId, techLv)
    local techConfig = self:getTechCfg(techId)
    local parmaTb = {}
    local valueTypes = techConfig.valueTypes
    local changeIndex = techConfig.changeValueIndex
    local valueTb = techConfig.values
    -- 1=百分比型，2=数值型，3=属性类型，
    -- 4=大战类型（1=跨服战-sevbattleCfg；2=跨服军团战-serverWarTeamCfg；3=群雄争霸-serverWarLocalCfg；4=世界争霸-worldWarCfg；5=海域争霸-serverSeaWarTeam；6=巅峰竞技场-peakArena；7=跨服军演-competition；8=历练对决-lldj；9=天梯大战），
    -- 5=战舰类型（0/1/2/4/8=全体战舰/战列舰/潜艇/护卫舰/航母），6=战舰名称，7=资源名称；
    for k, v in pairs(valueTypes) do
        local param
        if v == 1 then
            param = valueTb[k] * 100
        elseif v == 2 then
            param = valueTb[k]
        elseif v == 3 then
            param = getlocal("property_"..valueTb[k])
        elseif v == 4 then
            local warType = valueTb[k]
            local warName = ""
            if warType == 1 then
                warName = getlocal("serverwar_title")
            elseif warType == 2 then
                warName = getlocal("serverwarteam_title")
            elseif warType == 3 then
                warName = getlocal("serverWarLocal_title")
            elseif warType == 4 then
                warName = getlocal("world_war_title")
            elseif warType == 5 then
                warName = getlocal("serverSeaWarTeam_title")
            elseif warType == 6 then
                warName = getlocal("peakArena_title")
            elseif warType == 7 then
                warName = getlocal("crossDrill_name")
            elseif warType == 8 then
                warName = getlocal("lldj_title")
            else
                warName = getlocal("warTech_battleType_"..warType)
            end
            param = warName
        elseif v == 5 then
            local shipType = valueTb[k]
            local shipName = ""
            if shipType == 0 then
                shipName=getlocal("shipType_all")
            else
                shipName=getlocal("ship_name"..shipType)
            end
            param = shipName
        elseif v == 6 then
            local tankId = tonumber(RemoveFirstChar(valueTb[k]))
            if tankCfg[tankId] then
                param = getlocal(tankCfg[tankId].name)
            else
                param = tankId
            end
        elseif v == 7 then
            local res = {u={}}
            res.u[valueTb[k]]=1
            param = FormatItem(res)[1].name
        end

        if k == changeIndex and techLv >= 1 then
            param = param * techLv
        end

        table.insert(parmaTb, param)
    end
    local descStr = getlocal("warTech_des_"..techConfig.des, parmaTb)
    return descStr
end

-- 各种大战天梯科技生效的临时带兵量
function warTechVoApi:getTroopsAddNum_battle(battleType)
    local troopsAdd = 0
    -- 1=跨服战-serverWarPersonalCfg；2=跨服军团战-serverWarTeamCfg；3=群雄争霸-serverWarLocalCfg；4=世界争霸-worldWarCfg；5=海域争霸-serverSeaWarTeam；6=巅峰竞技场-peakArena；7=跨服军演-competition；8=历练对决-lldj
    local idMap = {[7]=1, [8]=1, [9]=1, [10]=2, [24]=3, [25]=3, [26]=3, [27]=3, [13]=4, [14]=4, [15]=4, [G_FIGHT_TYPE_ServerSea1]=5, [G_FIGHT_TYPE_ServerSea2]=5, [G_FIGHT_TYPE_ServerSea3]=5, [G_troopType_peakArena1]=6, [G_troopType_peakArena2]=6, [G_FIGHT_TYPE_crossDrill1]=7, [G_FIGHT_TYPE_crossDrill2]=7, [G_FIGHT_TYPE_crossDrill3]=7, [G_FIGHT_TYPE_LLDJ]=8} -- {battleType = 描述的type}
    
    -- 应该都在武装科技里
    local techMap = self:getTechCfg(nil, 1)
    for k, v in pairs(techMap) do
        if v.des == 4 and v.values[2] == "add" then -- 带兵量
            -- 生效的大战范围
            local warRange = v.roleWar
            for kk, vv in pairs(warRange) do
                if vv == idMap[battleType] then
                    local addNum = self:getEffValue(k)
                    troopsAdd = troopsAdd + addNum
                end
            end
        end
    end
    return troopsAdd
end

-- 资源兑换的配置
function warTechVoApi:getExchangeCfg(expKey)
    if expKey then
        return self:getConfig("exchangeList")[expKey]
    else
        return self:getConfig("exchangeList")
    end
end

function warTechVoApi:getBaseAttAddTb(tankId)
    local attTb = {}
    local troopsAdd = 0
    -- 应该都在武装科技里
    local techMap = self:getTechCfg(nil, 2)
    for k, v in pairs(techMap) do
        if v.des == 34 then -- 属性加成
            local attType
            for kk, vv in pairs(v.valueTypes) do
                if vv == 3 then -- 参数类型是3的表示的是船的属性
                    attType = v.values[kk]
                    do break end
                end
            end
            if attType and G_checkIsSameString(v.values[1], "a"..tankId) then
                local attValue = self:getEffValue(k)
                if attTb[attType] then
                    attTb[attType] = attTb[attType] + attValue
                else
                    attTb[attType] = attValue
                end
            end
        end
    end
    return attTb
end

-- 当前生效的海星buff
function warTechVoApi:getBuffTb()
    local buffTb = {}
    -- 应该都在内政科技里
    local techMap = self:getTechCfg(nil, 2)
    for k, v in pairs(techMap) do
        local buffData
        if v.hxbuff and v.hxbuff ~= "" then
            buffData = {}
            local buffId = v.hxbuff
            buffData.v = self:getEffValue(k)
            buffData.id = buffId

            -- b100="{1}类型战舰改造速度提升{2}%",
            -- b101="{1}类型战舰生产速度提升{2}%",
            -- b102="世界地图{1}类型资源采集速度提升{2}%",
            if buffId == "b100" or buffId == "b101" then
                -- 生效船的类型
                local effectShipType = nil
                for kk, vv in pairs(v.valueTypes) do
                    if vv == 5 then
                        effectShipType = v.values[kk]
                        do break end
                    end
                end
                if effectShipType then
                    buffData.id = buffId.."_"..effectShipType
                end
            elseif buffId == "b102" then
                local resMap = {r1=1, r2=2, r3=3, r4=4, gold=5}
                -- 生效的资源类型
                local resType = nil
                for kk, vv in pairs(v.valueTypes) do
                    if vv == 7 then
                        resType = resMap[v.values[kk]]
                        do break end
                    end
                end
                if resType then
                    buffData.id = buffId.."_"..resType
                end
            end
        end
        if buffData then
            table.insert(buffTb, buffData)
        end
    end

    return buffTb
end

-- 给船增加的属性、带兵量
function warTechVoApi:getAttTb(battleType, justBase)
    local attTb = {}
    local troopsAdd = 0
    -- 应该都在武装科技里
    local techMap = self:getTechCfg(nil, 1)
    for k, v in pairs(techMap) do
        if v.des == 1 or v.des == 33 then -- 属性加成
            local attType
            for kk, vv in pairs(v.valueTypes) do
                if vv == 3 then -- 参数类型是3的表示的是船的属性
                    attType = v.values[kk]
                    do break end
                end
            end
            if attType then
                local attValue = self:getEffValue(k)
                if attTb[attType] then
                    attTb[attType] = attTb[attType] + attValue
                else
                    attTb[attType] = attValue
                end
            end
        elseif v.des == 3 and v.values[1] == "add" then -- 带兵量
            local addNum = self:getEffValue(k)
            troopsAdd = troopsAdd + addNum
        end
    end
    if battleType and justBase ~= true then
        troopsAdd = troopsAdd + self:getTroopsAddNum_battle(battleType)
    end
    return attTb, troopsAdd
end

-- 船的光环 && 技能buff（光环增加的等级、最终生效的光环属性值）
function warTechVoApi:getBuffTb_gh()
    local buffTb_gh = {}
    local buffTb_skill = {}
    -- 应该都在内政科技里
    local techMap = self:getTechCfg(nil, 2)
    for k, v in pairs(techMap) do
        if v.des == 31 then -- 光环
            local addLv = 0
            local buffParam = v.buffParam
            local dataKey = "g_"..buffParam[1].."_"..v.values[1]
            local ghFinalValue = buffParam[2]
            local ghFinalValue2 = buffParam[3]

            local techLv = self:getTechLv(nil, k)
            if techLv > 0 then
                local buffData = {addLv=self:getEffValue(k), addV=ghFinalValue, addV2=ghFinalValue2}
                if buffTb_gh[dataKey] == nil then
                    buffTb_gh[dataKey] = buffData
                else
                    -- 等级
                    buffTb_gh[dataKey].addLv = buffTb_gh[dataKey].addLv + self:getEffValue(k)
                    -- 属性
                    buffTb_gh[dataKey].addV = buffTb_gh[dataKey].addV + ghFinalValue
                    if buffTb_gh[dataKey].addV2 then
                        buffTb_gh[dataKey].addV2 = buffTb_gh[dataKey].addV2 + ghFinalValue2
                    end
                end
            end
        elseif v.des == 30 then -- 技能
            local buffParam = v.ability
            local dataKey = "sk_"..buffParam[1].."_"..v.values[1]
            local lv_withBuff = buffParam[2]

            local techLv = self:getTechLv(nil, k)
            if techLv > 0 then
                if buffTb_skill[dataKey] == nil then
                    buffTb_skill[dataKey] = {addSkillLv=lv_withBuff}
                else
                    buffTb_skill[dataKey].addSkillLv = buffTb_skill[dataKey].addSkillLv + lv_withBuff
                end
            end
        end
    end

    return buffTb_gh, buffTb_skill
end

-- 一些大战技能的科技点激活时间
function warTechVoApi:getEffTime()
    return self.effTime
end

-- 内政科技的一些可以叠加数量的buff   st -- 当期活动的开始时间
-- 18 历练对决增伤减伤buff提升 19 历练对决体力恢复时间减少 20 跨服军演挑战次数  21 跨服军演代币产出速率提升 
-- 22 巅峰竞技场挑战次数 23 巅峰竞技场购买buff消耗减少的船的数量 24 海域争霸钻石恢复损兵消耗钻石降低 25 海域争霸损兵恢复速率提升  29 火线补给免费刷新次数
function warTechVoApi:getAddNumByDes(desKey, st)
    local addNum = 0
    local techMap = self:getTechCfg(nil, 2)
    local effTimeTb = self:getEffTime()
    for k, v in pairs(techMap) do
        if v.des == desKey then
            local techLv = self:getTechLv(nil, k)
            if techLv > 0 then
                local buffAdd = self:getEffValue(k)
                if v.des == 29 then
                    addNum = addNum + buffAdd
                elseif (effTimeTb and effTimeTb[k] and st and st > effTimeTb[k])  then                
                    addNum = addNum + buffAdd
                end
            end
        end
    end
    return addNum
end

-- 带兵量
function warTechVoApi:getAddTroopsNum()
    local addNum = 0
    local formationData = self:getZhenshiInfo() -- 当前随机出来的阵势属性信息
    for k, v in pairs(formationData) do
        if (v[1] and v[1] ~= "" and v[1] ~= 0) and v[2] == 1 then
            local attId = v[1]
            local attCfg = self:getFormationCfg(attId)
            if attCfg.attr and attCfg.attr == "add" then
                addNum = addNum + attCfg.value
            end
        end
    end
    return addNum
end
---------------接口----------------
-- 刷新
function warTechVoApi:refreshData(callback)
    if self:checkLvEnough(true) == false then
        do return end
    end

    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:warTech_refresh(requestCallBack)
end

-- 研究
function warTechVoApi:study(techId, propTb, callback)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callback then
                callback()
            end
        end
    end
    socketHelper:warTech_study(techId, propTb, requestCallBack)
end
---------------界面----------------
-- 主界面
function warTechVoApi:showMainDialog(layerNum)
    if self:checkLvEnough(false) == false then
        do return end
    end
    local function callBackFunc()
        require "luascript/script/game/scene/gamedialog/warTech/warTechMainDialog"
        local td=warTechMainDialog:new()
        local tbArr={}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("warTech_lb_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:refreshData(callBackFunc)
end

-- 科技树界面
function warTechVoApi:showTreeDialog(layerNum, groupIndex, callBack)
    require "luascript/script/game/scene/gamedialog/warTech/warTechTreeDialog"
    local td=warTechTreeDialog:new(groupIndex, callBack)
    local tbArr={}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600,900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("warTech_lb_techTitle"..groupIndex),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 科技升级弹板
function warTechVoApi:showUpLvSD(layerNum, techId, callBack)
    require "luascript/script/game/scene/gamedialog/warTech/warTechUpLvSD"
    local td = warTechUpLvSD:new(techId, callBack)
    local techIcon, techName = self:getTechNameAndIcon(techId)
    local height = 525
    -- local techCfg = self:getTechCfg(techId)
    -- if techCfg.maxLv > 3 then
    --     height = height + 30*(techCfg.maxLv-3)
    -- end
    local initData = {layerNum = layerNum, parent=parent, titleStr = techName, width = 540, height = height}
    td:init(initData)
end

-- 选择船的弹板
function warTechVoApi:showSelectShipSD(layerNum, needExpProp, callBack)
    require "luascript/script/game/scene/gamedialog/warTech/warTechSelectShipSD"
    local td = warTechSelectShipSD:new(needExpProp, callBack)
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("peakArena_selectShip"), width = 540, height = 760, noTouch=true}
    td:init(initData)
end

-- 选资源的弹板
function warTechVoApi:showSelectResourceSD(layerNum, needExpProp, callBack)
    require "luascript/script/game/scene/gamedialog/warTech/warTechSelectResourceSD"
    local td = warTechSelectResourceSD:new(needExpProp, callBack)
    local initData = {layerNum = layerNum, parent=parent, titleStr = getlocal("donateTitle"), width = 540, height = 540}
    td:init(initData)
end
