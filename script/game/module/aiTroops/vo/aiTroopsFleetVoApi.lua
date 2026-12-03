--AI部队所有战斗设置部队相关
AITroopsFleetVoApi = {
    stats = {d = {}, m = {}, a = {}, w = {}, l = {}, z = {}}, --各种队列状态
    troopsTb = {0, 0, 0, 0, 0, 0}, --设置部队时缓存列表
    defTroops = {0, 0, 0, 0, 0, 0},
    arenaTroops = {0, 0, 0, 0, 0, 0},
    allianceTroops = {0, 0, 0, 0, 0, 0},
    aiTroopsVo=nil,
    
    otherAiTroops = {},
}

-- 显示选择AI部队界面
function AITroopsFleetVoApi:showSelectAiDialog(type, layerNum, callBack)
    require "luascript/script/game/module/aiTroops/view/aiTroopsSelectDialog"
    
    local sd=aiTroopsSelectDialog:new()

    local params = {}
    params.layerNum = layerNum
    params.callBack = callBack
    params.type = type
    sd:init(params)
end

-- 对临时保存的部队进行两个位置交换AI
function AITroopsFleetVoApi:exchangeByMid(id1,id2)
    local tempTab = self:getAITroopsTb()
    local tab1 = tempTab[id1]
    tempTab[id1] = tempTab[id2]
    tempTab[id2] = tab1
end

-- 获取当前某个属性值
function AITroopsFleetVoApi:getCurPro(aiVo, name)
    local baseNum=aiVo.aiCfg[name] or 0
    local levelNum=aiVo.levelList[name] and aiVo.levelList[name][aiVo.lv] or 0
    local strenNum=aiVo.strenList[name] and aiVo.strenList[name][aiVo.qhLv] or 0
    local bNum=baseNum+levelNum+strenNum

    return bNum
end

function AITroopsFleetVoApi:getOpenLevel()
    return aiTroopsCfg.openLv
end

--@return 0：功能开关未开 -1：玩家等级不够 1：功能开启
function AITroopsFleetVoApi:isOpen()
    if base.AITroopsSwitch == 0 then
        return 0
    end
    local playerLv = playerVoApi:getPlayerLevel()
    if playerLv < aiTroopsCfg.openLv then
        return - 1, aiTroopsCfg.openLv
    end
    return 1
end

function AITroopsFleetVoApi:showDialog(layerNum,tabType)
    if self:isOpen()==0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage180"),30)
        do return end
    elseif self:isOpen()==-1 then
        -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("functionUnlockStr",{aiTroopsCfg.openLv}),30)
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{aiTroopsCfg.openLv}),30)
        do return end
    end
    require "luascript/script/game/module/aiTroops/view/aiTroopsDialog"
    local finalTabType = 0
    if tabType then
        finalTabType = tabType-1
    end

    if aiTroopsVoApi:checkIfCanGuid()==true and aiTroopsVoApi:getGuideFlag()==0 then
        finalTabType = 0
    end
    local td = aiTroopsDialog:new(finalTabType)
    local tabTb ={getlocal("aiTroops_tab1"),getlocal("aiTroops_tab2"),getlocal("aiTroops_tab3")}
    local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("aiTroops_title"),true,layerNum + 1)
    sceneGame:addChild(dialog,layerNum)
    

    if aiTroopsVoApi:checkIfCanGuid()==true and aiTroopsVoApi:getGuideFlag()==0 then
        aiTroopsGuideMgr:setCurStep(1)
    end
    --  aiTroopsGuideMgr:setCurStep(1)
end

-- 获取升级1/强化2/突破3后的属性值
function AITroopsFleetVoApi:getNextPro(aiVo, name, type)
    local bNum=0
    local vo=G_clone(aiVo)
    if type==1 then
        vo.lv=vo.lv+1
        bNum=self:getCurPro(vo, name)
    elseif type==2 then
        vo.qhLv=vo.qhLv+1
        bNum=self:getCurPro(vo, name)
    elseif type==3 then
        local nextId=aiVo.aiCfg.nextId
        if aiTroopsCfg.aiList[nextId] then
            local nextVo=aiVo:new(nextId, {aiVo.lv, aiVo.qhLv})
            if nextVo then
                local baseNum=nextVo.aiCfg[name] or 0
                local levelNum=nextVo.levelList[name] and nextVo.levelList[name][nextVo.lv] or 0
                local strenNum=nextVo.strenList[name] and nextVo.strenList[name][nextVo.qhLv] or 0
                bNum=baseNum+levelNum+strenNum
            end
        end
    end
    return bNum
end

function AITroopsFleetVoApi:getAiVoByAid(aid)
    -- print("getvo.....", aid)
    for k,v in pairs(self.aiTroopsVo.troops) do
        local aiVo=v
        -- print(aid, aiVo.aid)
        if aid==aiVo.aid then
            return aiVo
        end
    end
end

function AITroopsFleetVoApi:getAiTroopsVo()
    return self.aiTroopsVo
end

function AITroopsFleetVoApi:updateVo(data)
    if self.aiTroopsVo==nil then
        self.aiTroopsVo=aiTroopsVo:new()
    end
    self.aiTroopsVo:updateData(data)
    self.stats=data.aitroop.stats
    self:initStats()
end

function AITroopsFleetVoApi:initStats()
    if self.stats and self.stats.a then
        for k,v in pairs(self.stats.a) do
            -- 同步异星武器护航队列的将领信息
            if k=="aweapon1" then
                self:setAITroopsByType(35,v)
            elseif k=="aweapon2" then
                self:setAITroopsByType(36,v)
            elseif k=="aweapon3" then
                self:setAITroopsByType(37,v)
            end
        end
    end

    -- 战机革新死斗防守的AI部队
	if self.stats and self.stats.z then
		local aitroops = self.stats.z
        planeZjgxVoApi:setDefenseTroopsInfo({aitroops=aitroops})
	end
end

function AITroopsFleetVoApi:clearAITroops()
    self.troopsTb = {0, 0, 0, 0, 0, 0}
end

function AITroopsFleetVoApi:getAITroopsTb()
    return self.troopsTb
end

function AITroopsFleetVoApi:setAITroopsTb(tb)
    -- print("set......")
    -- G_dayin(tb)
    if tb ~= nil then
        self.troopsTb = G_clone(tb)
    end
end

function AITroopsFleetVoApi:isHaveAITroops()
    local ishave = false
    for k, v in pairs(self.troopsTb) do
        if v and v ~= 0 and v ~= "" then
            ishave = true
        end
    end
    return ishave
end

-- 这个会把当前设置的ai队列去除掉
function AITroopsFleetVoApi:getCanUseAITroopsList2(battleType, cid, isNotMirror, idTb)
    local idTb=self:getCanUseAITroopsList(battleType, cid, isNotMirror, idTb)
    local curTb=self:getAITroopsTb()
    local ftb={}
    for k, v in pairs(idTb) do
        local isUse=false
        for i, j in pairs(curTb) do
            if tostring(v) == tostring(j) then
                isUse=true
                break
            end
        end
        if isUse==false then
            table.insert(ftb, v)
        end
    end
    return ftb
end

--获取当前可以用的AI部队列表
function AITroopsFleetVoApi:getCanUseAITroopsList(battleType, cid, isNotMirror, idTb)
    local idTb = idTb or self:getTroopsId()
    local allTb = self:allAtkAITroops()
        for k, v in pairs(allTb) do
            for i, j in pairs(idTb) do
                if tostring(v) == tostring(j) then
                    table.remove(idTb, i)
                    break
                end
            end
        end

    local notUseAITroopsTb = {} --不可用的AI部队
    local function getNotTb(typeTb)
        local isIn=false
        for k,v in pairs(typeTb) do
            if battleType==v then
                isIn=true
            end
        end
        if isIn==true then
            for k,v in pairs(typeTb) do
                if v~=battleType then
                    local tb = G_clone(self:getAITroopsByType(v))
                    for m, n in pairs(tb) do
                        table.insert(notUseAITroopsTb, n)
                    end
                end
            end
        end
    end
    
    if battleType >= 7 and battleType <= 9 then
        getNotTb({7,8,9})
    end

    if battleType >= 13 and battleType <= 15 then
        getNotTb({13,14,15})
    end

    if battleType >= 24 and battleType <= 26 then
        getNotTb({24,25,26})
    end

    if battleType >= G_troopType_platWarTroop1 and battleType <= G_troopType_platWarTroop3 then
        getNotTb({G_troopType_platWarTroop1,G_troopType_platWarTroop2,G_troopType_platWarTroop3})
    end
    
    if battleType >= G_troopType_defenceEnemy_troop1 and battleType <= G_troopType_defenceEnemy_troop4 then
        getNotTb({G_troopType_defenceEnemy_troop1,G_troopType_defenceEnemy_troop2,G_troopType_defenceEnemy_troop3,G_troopType_defenceEnemy_troop4})
    end

    if battleType >= G_FIGHT_TYPE_rewourceWar1 and battleType <= G_FIGHT_TYPE_rewourceWar3 then
        getNotTb({G_FIGHT_TYPE_rewourceWar1,G_FIGHT_TYPE_rewourceWar2,G_FIGHT_TYPE_rewourceWar3})
    end

    if battleType >= G_FIGHT_TYPE_crossDrill1 and battleType <= G_FIGHT_TYPE_crossDrill3 then
        getNotTb({G_FIGHT_TYPE_crossDrill1,G_FIGHT_TYPE_crossDrill2,G_FIGHT_TYPE_crossDrill3})
    end

    if battleType >= G_FIGHT_TYPE_tradeWar_pTrade1 and battleType <= G_FIGHT_TYPE_tradeWar_pTrade5 then
        getNotTb({G_FIGHT_TYPE_tradeWar_pTrade1,G_FIGHT_TYPE_tradeWar_pTrade2,G_FIGHT_TYPE_tradeWar_pTrade3,G_FIGHT_TYPE_tradeWar_pTrade4,G_FIGHT_TYPE_tradeWar_pTrade5})
    end
    
    if battleType >= G_FIGHT_TYPE_tradeWar_aTrade1 and battleType <= G_FIGHT_TYPE_tradeWar_aTrade3 then
        getNotTb({G_FIGHT_TYPE_tradeWar_aTrade1,G_FIGHT_TYPE_tradeWar_aTrade2,G_FIGHT_TYPE_tradeWar_aTrade3})
    end

    if battleType >= G_FIGHT_TYPE_tradeWar_aRob1 and battleType <= G_FIGHT_TYPE_tradeWar_aRob3 then
        getNotTb({G_FIGHT_TYPE_tradeWar_aRob1,G_FIGHT_TYPE_tradeWar_aRob2,G_FIGHT_TYPE_tradeWar_aRob3})
    end

    if battleType >= G_FIGHT_TYPE_trioWar1 and battleType <= G_FIGHT_TYPE_trioWar3 then
        getNotTb({G_FIGHT_TYPE_trioWar1,G_FIGHT_TYPE_trioWar2,G_FIGHT_TYPE_trioWar3})
    end

    if battleType >= G_FIGHT_TYPE_hhzf1 and battleType <= G_FIGHT_TYPE_hhzf3 then
        getNotTb({G_FIGHT_TYPE_hhzf1,G_FIGHT_TYPE_hhzf2,G_FIGHT_TYPE_hhzf3})
    end

    if battleType >= G_FIGHT_TYPE_hhzfb1 and battleType <= G_FIGHT_TYPE_hhzfb3 then
        getNotTb({G_FIGHT_TYPE_hhzfb1,G_FIGHT_TYPE_hhzfb2,G_FIGHT_TYPE_hhzfb3})
    end

    if battleType == 11 then
        notUseAITroopsTb = expeditionVoApi:getDeadAITroops() or {}
    end

    -- print("min fight.....")
    -- G_dayin(idTb)

    for k, v in pairs(notUseAITroopsTb) do
        local tmpId
        local isMirror, arr = AITroopsFleetVoApi:checkIsAITroopsMirror(v)
        if isMirror == true then
            tmpId = arr[1]
        else
            tmpId = v
        end
        for i, j in pairs(idTb) do
            if tostring(tmpId) == tostring(j) then
                table.remove(idTb, i)
                break
            end
        end
    end
    -- print("min jx...")
    -- G_dayin(notUseAITroopsTb)
    -- G_dayin(idTb)

    local canUseTb = {}
    for k, v in pairs(idTb) do
        table.insert(canUseTb, v)
    end
    
    return canUseTb
end

--因为设置部队中有些是镜像或者跨服带入的部队数据，则需要判断一下
function AITroopsFleetVoApi:checkIsAITroopsMirror(atid)
    local arr = Split(atid, "-")
    if arr and SizeOfTable(arr) > 3 then
        --arr中包含了AI部队相关数据
        return true, arr
    end
    return false
end

--根据队列id获得当前队列对应的ai
function AITroopsFleetVoApi:getAiTbBySlotId(slotId)
    local tb = {}
    if slotId and self.stats and self.stats.a~=nil then
        for k,v in pairs(self.stats.a) do
            if tonumber(RemoveFirstChar(k)) == slotId then
                for i,j in pairs(v) do
                    table.insert(tb,j)
                end
            end
        end
    end
    return tb
end

-- 查看是否已经派出
function AITroopsFleetVoApi:isAtt(aid)
    local atkTb=self:allAtkAITroops()
    for k,v in pairs(atkTb) do
        -- print(k, v, aid)
        if aid==v then
            return true
        end
    end
    return false
end

--获取所有处于攻击状态的AI部队
function AITroopsFleetVoApi:allAtkAITroops()
    local tb = {}
    if self.stats then
        if self.stats.a ~= nil then
            for k, v in pairs(self.stats.a) do
                for i, j in pairs(v) do
                    table.insert(tb, j)
                end
            end
        end
        if self.stats.l ~= nil then
            for k, v in pairs(self.stats.l) do
                for i, j in pairs(v) do
                    table.insert(tb, j)
                end
            end
        end
    end
    return tb
end

--ai部队是否出征
function AITroopsFleetVoApi:getIsBattled(atid)
    if self.stats and self.stats.a then
        for k, v in pairs(self.stats.a) do
            for m, n in pairs(v) do
                if atid == n then
                    return true
                end
            end
        end
    end
    return false
end

function AITroopsFleetVoApi:setDefAITroopsList(tb)
    if tb ~= nil then
        if self.stats.d == nil then
            self.stats.d = {}
            self.stats.d[1] = {}
        end
        self.stats.d[1] = tb
        self.defTroops = tb
    end
end

--防守部队AI部队布置列表
function AITroopsFleetVoApi:getDefAITroopsList()
    local tmpDefTroops = {0, 0, 0, 0, 0, 0}
    if self.stats.d ~= nil and SizeOfTable(self.stats.d) > 0 then
        self.defTroops = self.stats.d[1]
        
        local tankTb = tankVoApi:getTemDefenseTanks()
        for k, v in pairs(tankTb) do
            if SizeOfTable(v) == 0 or (v[2] and v[2] == 0) then
                --当前位置没有坦克时，清空该位置的AI部队
                self.defTroops[k] = 0
            end
        end
        --除去出战的英雄
        tmpDefTroops = G_clone(self.defTroops)
        local tb = self:allAtkAITroops()
        if tb and SizeOfTable(tb) > 0 then
            for k, v in pairs(tb) do
                for m, n in pairs(tmpDefTroops) do
                    if v == n then
                        tmpDefTroops[m] = 0
                    end
                end
            end
        end
    end
    return tmpDefTroops
end

--军事演习AI部队
function AITroopsFleetVoApi:getArenaAITroopsList()
    if self.stats.m ~= nil and SizeOfTable(self.stats.m) > 0 then
        self.arenaTroops = self.stats.m[1]
    end
    return self.arenaTroops
end

function AITroopsFleetVoApi:setArenaAITroopsList(tb)
    if tb == nil then
        tb = {0, 0, 0, 0, 0, 0}
    end
    if self.stats.m == nil then
        self.stats.m = {}
        self.stats.m[1] = {}
    end
    self.stats.m[1] = tb
    self.arenaTroops = tb
end

function AITroopsFleetVoApi:getAllianceAITroopsList()
    if self.stats and self.stats.l ~= nil and SizeOfTable(self.stats.l) > 0 then
        self.allianceTroops = self.stats.l[1]
    end
    return self.allianceTroops
end

--selectType ：选中的设置部队的类型，如果传了这个参数则取出刨去该支部队的所有Ai部队，如果没有传则取所有部队的AI部队
--传入selectType一般用于设置部队，不传一般用于设置部队最大战力
function AITroopsFleetVoApi:getServerWarUsedAITroops(selectType)
    local useTb = {}
    for k = 1, 3 do
        if (tonumber(selectType) or 0) ~= (k + 6) then
            local tb = self:getAITroopsByType(k+6)
            for k, v in pairs(tb) do
                table.insert(useTb, v)
            end
        end
    end
    return useTb
end

-- 两个位置交换AI部队
function AITroopsFleetVoApi:exchangeAITroopsByType(battleType, id1, id2)
    local tempTab = self:getAITroopsTb()
    local tab1 = tempTab[id1]
    tempTab[id1] = tempTab[id2]
    if battleType == 3 or battleType == 35 or battleType == 36 then
        self:setAITroopsByPos(id1, tempTab[id1], battleType)
        self:setAITroopsByPos(id2, tab1, battleType)
    end
    tempTab[id2] = tab1
end

function AITroopsFleetVoApi:getMatchAITroopsList(tb)
    if base.AITroopsSwitch == 0 then
        do return {0, 0, 0, 0, 0, 0} end
    end
    for k, v in pairs(self.troopsTb) do
        if SizeOfTable(tb[k]) == 0 then --如果此位置没有坦克部队，则要清空该位置的AI部队
            self.troopsTb[k] = 0
        end
    end
    local aitTb = {0, 0, 0, 0, 0, 0}
    for k, v in pairs(self.troopsTb) do
        local atid = self:getRealAITroopsId(v)
        aitTb[k] = atid
    end
    -- return self.troopsTb
    return aitTb
end

--发送请求时，没有部队不设置AI部队
--isSetTroops 不设置troops,只检测AI部队对应位置是否有部队，不在设置部队发请求时使用
function AITroopsFleetVoApi:getBindFleetAITroopsList(aitroops, tb, battleType, isSetTroops)
    if isSetTroops == nil then
        isSetTroops = true
    end
    local aitTb = {0, 0, 0, 0, 0, 0}
    if base.AITroopsSwitch == 0 then
        return aitTb
    end
    local tmpTb = {}
    if isSetTroops == true then
        for k, v in pairs(aitroops) do
            if SizeOfTable(tb[k]) == 0 then
                self:setAITroopsByPos(k, 0, battleType)
            end
        end
        tmpTb = aitroops
        -- return aitroops
    else
        local list = G_clone(aitroops)
        for k, v in pairs(list) do
            if SizeOfTable(tb[k]) == 0 then
                list[k] = 0
            end
        end
        tmpTb = list
        -- return list
    end
    for k, v in pairs(tmpTb) do
        local atid = self:getRealAITroopsId(v)
        aitTb[k] = atid
    end
    return aitTb
end

--因为设置部队中有些是镜像或者跨服带入的部队数据，则需要判断一下
function AITroopsFleetVoApi:checkIsAITroopsMirror(atid)
    local arr = Split(atid, "-")
    if arr and SizeOfTable(arr) > 3 then
        --arr中包含了AI部队相关数据
        return true, arr
    end
    return false
end

function AITroopsFleetVoApi:getRealAITroopsId(atid)
    if atid == 0 or atid == "" then
        return atid
    end
    local isMirror, arr = self:checkIsAITroopsMirror(atid)
    if isMirror == true then
        return arr[1]
    end
    return atid
end

function AITroopsFleetVoApi:isSameAI(type, at1)
    local at1=at1 or AITroopsFleetVoApi:getAITroopsByType(type)
    local at2=AITroopsFleetVoApi:getAITroopsTb()
    return self:isSameAITroops(at1, at2)
end

--AI部队是否完全一样
function AITroopsFleetVoApi:isSameAITroops(aitroops1, aitroops2)
    -- print("isSameAi....")
    -- G_dayin(aitroops1)
    -- G_dayin(aitroops2)
    local isSame = true
    if aitroops1 and aitroops2 then
        for k, v in pairs(aitroops1) do
            if aitroops2[k] == nil then
                isSame = false
            elseif aitroops2[k] ~= v then
                local atid1, atid2 = v, aitroops2[k]
                local isMirror1, arr1 = AITroopsFleetVoApi:checkIsAITroopsMirror(atid1)
                local isMirror2, arr2 = AITroopsFleetVoApi:checkIsAITroopsMirror(atid2)
                if isMirror1 == true then
                    atid1 = arr1[1]
                end
                if isMirror2 == true then
                    atid2 = arr2[1]
                end
                if atid1 ~= atid2 then
                    isSame = false
                end
            end
        end
    end
    return isSame
end

--判断AI部队的可用列表里有没有不可以一起上阵的队伍
function AITroopsFleetVoApi:judgeAILimit( AITroopsTb,n,atid )
    local limitTb = AITroopsVoApi:getLimitTroopsCfg(atid)
    for i,j in pairs(AITroopsTb) do
        if i<n then
            for k,v in pairs(limitTb) do
                if v==j then
                    return false
                end
            end
        end
    end
    return true
end

-- 获取按品质然后战力排序后的所有ai部队
function AITroopsFleetVoApi:getTroops1()
    local troops=self:getAiTroopsVo().troops
    local troopsTb=G_clone(troops) or {}
    local function sortFun(a,b)
        if a.aiCfg.quality>b.aiCfg.quality then
            return true
        elseif a.aiCfg.quality==b.aiCfg.quality and a:getQD()>b:getQD() then
            return true
        end
    end
    table.sort(troopsTb, sortFun)

    return troopsTb
end

-- 0.归类同种羁绊 1.按战力排序 2.然后按羁绊排序
function AITroopsFleetVoApi:getTroops3(type)
    local troopsTb=self:getCanUseAITroopsList(type, nil, true)--self:getTroops1() --按战力排序好的部队
    if #troopsTb<1 then
        return {}
    end

    local troops=self:getAiTroopsVo().troops
    local allAiVo=G_clone(troops) or {}
    local aiVoTb={}
    for k,v in pairs(troopsTb) do
        for k2,v2 in pairs(allAiVo) do
            if v==v2.aid then
                table.insert(aiVoTb, v2)
            end
        end
    end

    local tb={}
    for k1,v1 in pairs(aiVoTb) do
        for k2,v2 in pairs(v1.jbIdTb) do
            if tb[v2]==nil then
                tb[v2]={}
            end
            tb[v2][1]=v2
            tb[v2][2]=(tb[v2][2] or 0)+v1:getQD()
            if tb[v2][3]==nil then
                tb[v2][3]={}
            end
            table.insert(tb[v2][3], v1)
        end
    end

    local tb2={}
    for k,v in pairs(tb) do
        table.insert(tb2, v)
    end

    local function sortFun(a, b)
        return a[2]>b[2]
    end
    table.sort(tb2, sortFun)

    local tjTb={}
    for k,v in pairs(tb2) do
        local jbCfg=aiTroopsCfg.teamEffectList[v[1]]
        if #v[3]>=#jbCfg.aiType then
            local minQ=99
            for k2,v2 in pairs(v[3]) do
                minQ=math.min(minQ, v2.aiCfg.quality)
            end
            if minQ>1 then
                table.insert(tjTb, v)
            end
        end
    end

    return tjTb
end

function AITroopsFleetVoApi:getTroopsId(aiVo)
    local aiVoTb=self:getTroops1(aiVo)
    local idTb={}
    for k,v in pairs(aiVoTb) do
        -- print(k,v.aid)
        table.insert(idTb, v.aid)
    end
    return idTb
end

--AI部队最大战力
function AITroopsFleetVoApi:bestAITroops(battleType, tanks)
    if base.AITroopsSwitch == 0 then
        do return {0, 0, 0, 0, 0, 0} end
    end
    local tankTb = tanks or tankVoApi:getTanksTbByType(battleType)
    
    local idTb = self:getCanUseAITroopsList(battleType, nil, true)

    local tb = {0, 0, 0, 0, 0, 0}
    local num = 0
    local equipLimitNum = aiTroopsCfg.fightLimit
    for k, v in pairs(tankTb) do
        local tankId, tankNum = v[1], v[2]
        if tankId and tankNum and tonumber(tankNum) > 0 then --该位置有坦克
            num = num + 1
            tb[k] = idTb[num] or 0
            if num >= equipLimitNum then
                do break end
            end
        end
    end  
    return tb
end


-- 检查是否存在该ai
function AITroopsFleetVoApi:checkAI(aiTb)
    local ctb={0,0,0,0,0,0}
    if aiTb and #aiTb and #aiTb==6 then
        ctb=G_clone(aiTb)
        for k,v in pairs(ctb) do
            -- print(k, v, aiTroopsVoApi:getAiVoByAid(v))
            if aiTroopsVoApi:getAiVoByAid(v)==nil then
                ctb[k]=0
            end
        end
    end

    return ctb
end

-- 处理一个队列的ai，检查是否可以设置，有没有拍出，有没有坦克
function AITroopsFleetVoApi:filterAiTb2(battleType, tanks, aiTb)
    local idTb=self:getCanUseAITroopsList(battleType, nil, nil, aiTb)
    idTb=self:filterAiTb(battleType, tanks, idTb)
    return idTb--self:checkAI(idTb)
end

-- 根据当前的部队情况，将给定的AI部队装上去
function AITroopsFleetVoApi:filterAiTb(battleType, tanks, aiTb)
    if base.AITroopsSwitch == 0 then
        do return {0, 0, 0, 0, 0, 0} end
    end
    local tankTb = tanks or tankVoApi:getTanksTbByType(battleType)
    
    local idTb = aiTb

    local tb = {0, 0, 0, 0, 0, 0}
    local num = 0
    local equipLimitNum = aiTroopsCfg.fightLimit
    for k, v in pairs(tankTb) do
        local tankId, tankNum = v[1], v[2]
        if tankId and tankNum and tonumber(tankNum) > 0 then --该位置有坦克
            num = num + 1
            -- 注意下aiTb是id还aivo
            if idTb and type(idTb) == "table" and idTb[num] then
                if type(idTb[num]) == "string" then
                    tb[k] = idTb[num] or 0
                else
                    tb[k] = idTb[num]~=0 and idTb[num].aid or 0
                end
            end
            local len=0
            for m,n in pairs(tb) do
                if n and n~=0 then
                    len=len+1
                end
            end
            -- print("len....", len)
            if len >= equipLimitNum then
                do break end
            end
        end
    end  
    return tb
end

function AITroopsFleetVoApi:getAITroopSp(parent, posTb, aiVo)
    if aiVo then
        local quality=aiVo.aiCfg.quality
        local bkg=G_addSp(parent, posTb, G_iconBgTb[quality], {anchorCcp=ccp(0,0)})
        local bkgW=G_getW(bkg)
        local bkgH=G_getH(bkg)

        G_addSp(bkg, ccp(bkgW*0.5, bkgH*0.5), aiVo.icon , {anchorCcp=ccp(0.5,0.5)})
        
        G_addSp(bkg, ccp(25,bkgH-25), "ai_redBkg.png" , {scale=1, anchorCcp=ccp(0.5,0.5), childNum=2})
        G_addLb(bkg, ccp(25,bkgH-25), aiVo.qhLv, 18, {scale=1, anchorCcp=ccp(0.5,0.5), childNum=3})

        G_addWrapLb(bkg, ccp(bkgW*0.5, -30), aiVo.name, G_getLS(20,16), 165, {fColor=G_ColorAiTb[quality], anchorCcp=ccp(0.5,0.5), lbType="center"})
        G_addLb(bkg, ccp(bkgW-2, 5), G_LV()..aiVo.lv, 20, {anchorCcp=ccp(1,0), childNum=2})
    else
        G_addSp(parent, posTb, "blueBg.png", {anchorCcp=ccp(0,0)})
    end
end

function AITroopsFleetVoApi:deleteAITroopsByPos(pos, battleType)
    self:setAITroopsByPos(pos, 0, battleType)
end

function AITroopsFleetVoApi:deleteAITroopsByType(battleType)
    for i=1,6 do
        self:setAITroopsByPos(i, 0, battleType)
    end
end

function AITroopsFleetVoApi:setAITroopsByPos(pos, atid, battleType)
    atid=self:getRealAITroopsId(atid)
    self.troopsTb[pos] = atid
    
    -- print("set....", pos, atid, battleType)
    if self.otherAiTroops[battleType]==nil then
        self.otherAiTroops[battleType]={0, 0, 0, 0, 0, 0}
    end

    if battleType==1 then --防守部队
    elseif battleType==5 then
    -- elseif battleType==G_FIGHT_TYPE_crossDrill1 or battleType==G_FIGHT_TYPE_crossDrill2 or battleType==G_FIGHT_TYPE_crossDrill3 then
    else
        self.otherAiTroops[battleType][pos]=atid
    end
end

-- 使用的时候请对照get方法，看对应类型是否处理了
function AITroopsFleetVoApi:setAITroopsByType(battleType, aiTb)
    if aiTb==nil then
        do return end
    end
    local aiTb2={}
    for k,v in pairs(aiTb) do
        local atid=nil
        if battleType and battleType > 1000 then
            atid = v
        else
            atid=self:getRealAITroopsId(v)
        end
        table.insert(aiTb2, atid)
    end
    
    -- G_dayin(aiTb)
    -- print("set....... ai", battleType)
    -- G_dayin(aiTb2)
    if battleType==1 then --防守部队
        self:setDefAITroopsList(aiTb2)
    elseif battleType==5 then
        self:setArenaAITroopsList(aiTb2)
    else
        self.otherAiTroops[battleType]=aiTb2
    end
end

function AITroopsFleetVoApi:getAITroopsByType(battleType)
    local isFind=G_checkAutoType(battleType)
    local at={0, 0, 0, 0, 0, 0}
    if battleType == 1 then --防守部队
        at = self:getDefAITroopsList()
    elseif battleType == 4 then
        at = self:getAllianceAITroopsList()
    elseif battleType == 5 then --军事演习
        at = self:getArenaAITroopsList()
    elseif battleType == 20 then --超级武器掠夺
        at = self:getSWDefenceAITroopsList()
    elseif battleType == 3 or battleType == 7 or battleType == 8 or battleType == 9 or battleType == 10 or battleType==12 or battleType==13 or battleType==14 or battleType==15 or battleType==17 or battleType==18 or battleType==21 or battleType==22 or battleType==23 or battleType==24 or battleType==25 or battleType==26 or battleType==27 or battleType==28 or battleType==29 or battleType==30 or battleType==31 or battleType==32 or battleType==33 or battleType==34 or battleType == 35 or battleType == 36 or battleType == 37 or battleType == 38 or battleType == 39 or battleType == 41 or battleType == 42 or battleType == 43 or battleType == 46 or battleType == 47 or battleType == 48 or battleType == 49 or battleType == 50 or battleType == 51 or battleType==52 or battleType==54 or battleType==56 or battleType==57
           or battleType == G_troopType_platWarTroop1 or battleType == G_troopType_platWarTroop2 or battleType == G_troopType_platWarTroop3 
           or battleType == G_troopType_defenceEnemy_troop1 or battleType == G_troopType_defenceEnemy_troop2 or battleType == G_troopType_defenceEnemy_troop3 or battleType == G_troopType_defenceEnemy_troop4 or isFind==true
           or battleType==G_FIGHT_TYPE_rewourceWar1 or battleType==G_FIGHT_TYPE_rewourceWar2 or battleType==G_FIGHT_TYPE_rewourceWar3 or battleType==G_FIGHT_TYPE_planeZjgx or battleType==G_FIGHT_TYPE_kingBattle1 or battleType==G_FIGHT_TYPE_kingBattle2 or battleType==G_FIGHT_TYPE_kingBattle3 or battleType==G_FIGHT_TYPE_hhzf1 or battleType==G_FIGHT_TYPE_hhzf2 or battleType==G_FIGHT_TYPE_hhzf3 or battleType==G_FIGHT_TYPE_hhzfb1 or battleType==G_FIGHT_TYPE_hhzfb2 or battleType==G_FIGHT_TYPE_hhzfb3 then
        -- print("get....ai", battleType)
        -- if self.otherAiTroops[battleType] then
        --     G_dayin(self.otherAiTroops[battleType])
        -- else
        --     print("{0, 0, 0, 0, 0, 0}")
        -- end
        at = self.otherAiTroops[battleType] or {0, 0, 0, 0, 0, 0}
    else
        at = self.troopsTb
    end
    return at
end

-- 当有AI部队宝箱生产完成可领取时，建筑顶部有宝箱图标
function AITroopsFleetVoApi:hasBox()
    local vo=self:getAiTroopsVo()
    if vo then
        return vo.queue.et and vo.queue.et<=base.serverTime
    end
    return false
end

-- 当可的领取AI经验满时，建筑顶部有经验图标；
function AITroopsFleetVoApi:hasExp()
    local vo=AITroopsFleetVoApi:getAiTroopsVo()
    return aiTroopsVoApi:getMakeExp()>=aiTroopsCfg.expStore
end

-- 当AI部队有可强化、升级、突破等操作时，建筑顶部有向上的箭头提示；
function AITroopsFleetVoApi:hasUp()
    local allAiTb=self:getTroops1()
    local hasUp=false
    for k,v in pairs(allAiTb) do
        if aiTroopsVoApi:canTips(v)==true then
            hasUp=true
        end
    end
    return hasUp
end

function AITroopsFleetVoApi:isInit()
    return self.aiTroopsVo==nil
end

function AITroopsFleetVoApi:getData(callback)
    local cmd="aitroop.aitroop.init"
    local params={}
    local function onRequestEnd(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            AITroopsFleetVoApi:updateVo(sData.data)
            if callback then
                callback()
            end
        end
    end
    return cmd,params,onRequestEnd
end

function AITroopsFleetVoApi:clear()
    self.stats = {d = {}, m = {}, a = {}, w = {}, l = {}, z = {}}
    self.troopsTb = {0, 0, 0, 0, 0, 0}
    self.defTroops = {0, 0, 0, 0, 0, 0}
    self.arenaTroops = {0, 0, 0, 0, 0, 0}
    self.allianceTroops = {0, 0, 0, 0, 0, 0}
    self.aiTroopsVo=nil
    self.otherAiTroops={}
end

