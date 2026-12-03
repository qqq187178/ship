require "luascript/script/config/gameconfig/massTroopsCfg"
-- 新版军团集结
armyGatherVoApi=
{
    gatherList = {}, -- 军团集结列表
    teamDetailData = {}, -- 集结队伍数据
    powerNum = 0, -- 当前集结号(体力)数量，cd时间定时恢复
    powerCdLastTime = 0, -- 上次消耗集结号的时间戳
    powerCdMaxNum = 0, -- 体力可恢复的最大值
    troopNumLimit = 0, -- 队伍带兵量上限
    lastInviteTime = 0, -- 最近一次邀请时间
    waitRemoveList = {}, -- 等待移除的队列
    myTeamId = {}, -- 我所有队伍的队长id集合(哈希表格式)
    myYlcTeamId = {}, -- 我所有队伍的队长id集合 ylc (哈希表格式)
    myYbtzTeamId = {}, -- 我所有队伍的队长id集合 ybtz
    captainPos = nil, -- 队长的坐标
    attackPos = nil, -- 进攻目标的坐标
    attackStartTime = nil, -- 集结出发时间
    attackArriveTime = nil, -- 集结到达时间
    buyEnergyTimes = 0, -- 当天已经购买体力次数
    allGatherSlot = nil, -- 全军团的集结出征队列
    ylcGatherSlot = nil, -- 全军团的ylc集结出征队列
    ybtzGatherSlot = nil, -- 佣兵挑战集结出征队列
    cueFlag = false, -- 是否显示军团建筑头顶起泡（提示有集结队伍等人）
    removeLastTime = nil, -- 最近一次被请离队伍的时间戳
    lineRequestFlag = nil, -- 行军路线请求数据的标识

    gatherTroopFlag = nil, -- 用于标记当前是发起集结,还是创建集结,以此来判断增加带兵量,只允许armyGatherSetTroopsDialog使用,使用完之后在armyGatherSetTroopsDialog回收
    gatherBossFlag = nil, -- boss战斗标记, 用于释放图片缓存
}

-- 清理数据
function armyGatherVoApi:clear()
    self.gatherList = {}
    self.teamDetailData = {}
    self.powerNum = 0
    self.powerCdLastTime = 0
    self.powerCdMaxNum = 0
    self.troopNumLimit = 0
    self.lastInviteTime = 0
    self.waitRemoveList = {}
    self.myTeamId = {}
    self.myYlcTeamId = {}
    self.myYbtzTeamId = {}
    self.captainPos = nil
    self.attackPos = nil
    self.attackStartTime = nil
    self.attackArriveTime = nil
    self.buyEnergyTimes = 0
    self.allGatherSlot = nil
    self.ylcGatherSlot = nil
    self.ybtzGatherSlot = nil
    self.cueFlag = false
    self.removeLastTime = nil
    self.lineRequestFlag = nil
    self.gatherTroopFlag = nil
    self.gatherBossFlag = nil
end

function armyGatherVoApi:initData(data)
    if data then
        if data.list then
            self:initGatherList(data.list)
        end
        if data.partner then
            self.teamDetailData.partner = data.partner
        end
        if data.totaltroops then
            self.teamDetailData.totaltroops = data.totaltroops
        end
        if data.st then
            self.teamStartTime = data.st
        end
        if data.et then
            self.teamEndTime = data.et
        end
        if data.tnum then
            self.troopNumLimit = data.tnum
        end
        if data.cauid then
            self:setMyTeamId(data.cauid)
        end
        if data.yuid then
            self:setMyYlcTeamId(data.yuid)
        end
        if data.ybtzuid then
            self:setMyYbtzTeamId(data.ybtzuid)
        end
        if data.ux and data.uy then
            self.captainPos = {data.ux, data.uy}
        end
        if data.tx and data.ty then 
            self.attackPos = {data.tx, data.ty}
        end
        if data.st1 then
            self.attackStartTime = data.st1
        end
        if data.et1 then
            self.attackArriveTime = data.et1
        end
        if data.energy then
            self:setPowerNum(data.energy)
        end
        if data.energylt then
            self.powerCdLastTime = data.energylt
        end
        if data.buytimes then
            self.buyEnergyTimes = data.buytimes
        end
        if data.cdtime then
            self.removeLastTime = data.cdtime
        end
    end
end

-- 请求军团集结列表
function armyGatherVoApi:requestGatherList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:armyGatherList(requestCallBack)
end

-- 请求军团集结某个队伍的数据
function armyGatherVoApi:requestGatherTeamDetail(callBack,guid)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:armyGatherDetail(requestCallBack,guid)
end

-- -- 同步舰队信息模块
-- function armyGatherVoApi:requestGatherTroopSync(callBack)
--     local function requestCallBack(fn,data)
--         local ret,sData=base:checkServerData(data)
--         if ret==true then
--             if callBack then
--                 callBack()
--             end
--         end
--     end
--     socketHelper:fireLandGatherTroopSync(requestCallBack)
-- end

-- 创建集结
-- pos:目标坐标 targetid:目标坐标 tidx:集结时间下标idx idx:情报下标索引
function armyGatherVoApi:requestGatherCreate(callBack,targetid,tidx,idx,fleet,hero,equip,plane,equipSkill,aiTroop,heroList,targetData)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local function listCallBack()
                local function sendToAlliance()
                    self:syncData(130, {teamInfo = self:getGatherTeamInfo(playerVoApi:getUid())})
                end
                self:showTeamDialog(4, playerVoApi:getUid(),targetData.type, sendToAlliance)
            end
            self:showListDialog(3, listCallBack ,targetData.type)
            if callBack then
                callBack()
            end
        end
    end
    if targetData and targetData.type == G_landType_acYlc_t3 then
        socketHelper:ylcGatherCreate(requestCallBack,targetid,tidx,idx,fleet,hero,equip,plane,equipSkill,aiTroop,heroList)
    elseif targetData and targetData.type == G_landType_YbtzMonster then
        socketHelper:ybtzGatherCreate(requestCallBack,targetid,tidx,idx,fleet,hero,equip,plane,equipSkill,aiTroop,heroList)
    else
        socketHelper:armyGatherCreate(requestCallBack,targetid,tidx,idx,fleet,hero,equip,plane,equipSkill,aiTroop,heroList)
    end
end

-- 解散队伍
function armyGatherVoApi:requestGatherDissolve(callBack,teamInfo)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            self:syncData(131, {teamId = playerVoApi:getUid()})
            self:removeMyTeamId(playerVoApi:getUid())
            if callBack then
                callBack()
            end
        end
    end
    if teamInfo and teamInfo.landType == G_landType_acYlc_t3 then
        socketHelper:acYlc_dissolve(requestCallBack)
    elseif teamInfo and teamInfo.landType == G_landType_YbtzMonster then
        socketHelper:ybtz_dissolve(requestCallBack)
    else
        socketHelper:armyGatherDissolveTeam(requestCallBack)
    end
end

-- 加入集结
function armyGatherVoApi:requestGatherJoin(callBack,fleet,teamId,targetData)
    if self:checkRemoveFlag() == true then
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local function detailCallBack()
                local paramTb = {}
                paramTb.teamId = teamId
                self:syncData(132, paramTb)
                eventDispatcher:dispatchEvent("aGather.teamInfo.refresh",{})
                if callBack then
                    callBack()
                end
            end
            self:joinTeamRefreshMyTeamId(teamId,targetData)
            if targetData and targetData.landType == G_landType_acYlc_t3 then
                local function requestCallBack1(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        detailCallBack()
                    end
                end
                socketHelper:acYlc_detail(requestCallBack1,teamId)
            elseif targetData and targetData.landType == G_landType_YbtzMonster then
                local function requestCallBack1(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        detailCallBack()
                    end
                end
                socketHelper:ybtz_detail(requestCallBack1,teamId)
            else
                self:requestGatherTeamDetail(detailCallBack,teamId)
            end
        end
    end
    local isGather = 8 -- 集结加入队伍时特殊参数
    local landType = G_landType_infoStation_t3
    local massuid
    if targetData and targetData.landType == G_landType_acYlc_t3 then
        landType = G_landType_acYlc_t3
        isGather = 11
    elseif targetData and targetData.landType then
        landType = targetData.landType
        if targetData.landType == G_landType_YbtzMonster then
            isGather = 12
            massuid = armyGatherVoApi:getTeamId(targetData)
        end
    else
    end
    socketHelper:attackTroop(self:getCaptainPos(),fleet,isGather,nil,requestCallBack,nil,nil,nil,nil,landType,nil,nil,nil,nil,nil,{mass=1, massuid=massuid})
end

-- 踢出队伍
function armyGatherVoApi:requestGatherRemovePartner(callBack,uid,teamInfo)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            self:syncData(133, {teamId = playerVoApi:getUid(), targetUid = uid})
            if callBack then
                callBack()
            end
        end
    end
    if teamInfo and teamInfo.landType == G_landType_acYlc_t3 then
        socketHelper:acYlc_remove(requestCallBack, uid)
    elseif teamInfo and teamInfo.landType == G_landType_YbtzMonster then
        socketHelper:ybtz_remove(requestCallBack, uid)
    else
        socketHelper:armyGatherRemovePartner(requestCallBack, uid)
    end
end

-- 退出队伍
function armyGatherVoApi:requestGatherExit(callBack,teamInfo)
    local teamId = self:getTeamId(teamInfo)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            self:syncData(133, {teamId = teamId, targetUid = playerVoApi:getUid()})
            self:removeMyTeamId(teamId)
            if callBack then
                callBack()
            end
        end
    end
    if teamInfo and teamInfo.landType == G_landType_acYlc_t3 then
        socketHelper:acYlc_quit(requestCallBack, teamId)
    elseif teamInfo and teamInfo.landType == G_landType_YbtzMonster then
        socketHelper:ybtz_quit(requestCallBack, teamId)
    else
        socketHelper:armyGatherExit(requestCallBack, teamId)
    end
end

-- 集结队列加速
function armyGatherVoApi:requestGatherSpeedUp(callBack,costGems,gatherType)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aiTroops_lb15"),28)
            if costGems then
                playerVoApi:setGems(playerVoApi:getGems()-costGems)
            else
                local costProp = self:getSpeedUpPropInfo()
                bagVoApi:useItemNumId(costProp.id,costProp.num)
            end
            if callBack then
                callBack()
            end
        end
    end
    if gatherType == G_landType_acYlc_t3 then
        socketHelper:acYlc_speed(requestCallBack,costGems)
    elseif gatherType == G_landType_YbtzMonster then
        socketHelper:ybtz_speed(requestCallBack,costGems)
    else
        socketHelper:armyGatherSpeedUp(requestCallBack,costGems)
    end
end

-- 获取军团其他人的集结队列
function armyGatherVoApi:requestGatherGetQueue(callBack, flag, slotVo)
    if self:getAllGatherSlot() == nil or flag == true then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.gatherqueues then
                    self:setAllianceGatherQueue(sData.data.gatherqueues)
                end
                if callBack then
                    callBack()
                end
            end
        end
        if slotVo and slotVo.isGather and (slotVo.isGather == 11 or slotVo.isGather == 10) then
            socketHelper:acYlc_getqueues(requestCallBack)
        elseif slotVo and slotVo.type and (slotVo.type == G_landType_acYlc_t3) then
            socketHelper:acYlc_getqueues(requestCallBack)
        elseif slotVo and slotVo.type and (slotVo.isGather == 12 or slotVo.isGather == 13 or slotVo.type == G_landType_YbtzMonster) then
            socketHelper:ybtz_getqueues(requestCallBack)
        else
            socketHelper:armyGatherGetQueue(requestCallBack)
        end
    end
end

-- 购物体力
function armyGatherVoApi:requestGatherBuyEnergy(callBack,costGems)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:armyGatherBuyEnergy(requestCallBack, costGems)
end

-- 军团集结 队伍列表
function armyGatherVoApi:showListDialog(layerNum,callBack,gatherType)
    if self:checkOpen(true,gatherType)==false then
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/armyGather/armyGatherListDialog"
        local td=armyGatherListDialog:new(gatherType)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("fireLand_aGather"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
        if callBack then
            callBack()
        end
    end
    if gatherType and gatherType == G_landType_acYlc_t3 then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                showDialog()
            end
        end
        socketHelper:acYlc_gatherlist(requestCallBack)
    elseif gatherType and gatherType == G_landType_YbtzMonster then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                showDialog()
            end
        end
        socketHelper:ybtz_gatherlist(requestCallBack)
    else
        self:requestGatherList(showDialog)
    end
end

-- 军团集结 队伍详情
function armyGatherVoApi:showTeamDialog(layerNum,teamId,gatherType,callBack)
    if self:checkOpen(true,gatherType)==false then
        do return end
    end
    local function showDialog()
        local teamInfo = self:getGatherTeamInfo(teamId)
        if teamInfo then
            local detailData = self:getTeamDetailData()
            if self:checkTeamDetailValid(detailData) == false then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyGather_operatePrompt2"), 28)
                do return end
            end
            require "luascript/script/game/scene/gamedialog/armyGather/armyGatherTeamDialog"
            local td=armyGatherTeamDialog:new(teamInfo,detailData)
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("oceanExpedition_manage_btn_2"),true,layerNum)
            sceneGame:addChild(dialog,layerNum)
            if callBack then
                callBack()
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage30828"), 28)
        end
    end
    if gatherType and gatherType == G_landType_acYlc_t3 then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                showDialog()
            end
        end
        socketHelper:acYlc_detail(requestCallBack,teamId)
    elseif gatherType and gatherType == G_landType_YbtzMonster then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                showDialog()
            end
        end
        socketHelper:ybtz_detail(requestCallBack,teamId)
    else
        self:requestGatherTeamDetail(showDialog,teamId)
    end
end

-- 设置部队
function armyGatherVoApi:showAttackEditTroopsDialog(layerNum,data,isCreate,callBack)
    if self:checkCanCreateOrJoinGather(isCreate,nil,data.gatherTeamId) == false then
        do return end
    end
    if isCreate ~= true and self:checkRemoveFlag() == true then
        do return end
    end
    require "luascript/script/game/scene/gamedialog/armyGather/armyGatherSetTroopsDialog"
    local td=armyGatherSetTroopsDialog:new(data)
    local titleStr=getlocal("armyGather_setTroopCreate")
    if data.gatherTeamId then
        titleStr=getlocal("armyGather_setTroopjoin")
    end
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,titleStr,nil,layerNum)
    sceneGame:addChild(dialog,layerNum)

    if callBack then
        callBack()
    end
end

-- 军团集结 查看部队信息
function armyGatherVoApi:showTroopDetailSD(layerNum,parent,troop)
    require "luascript/script/game/scene/gamedialog/armyGather/armyGatherTroopDetailSD"
    local td = armyGatherTroopDetailSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("fleet_slot_title"), width = G_VisibleSizeWidth - 20, height = 800, displayTroop = troop}
    td:init(params)
end

-- 军团集结 战报界面显示其他人战损
function armyGatherVoApi:showOtherDamageDialog(layerNum,emailId)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/armyGather/armyGatherReportDamageDialog"
        local td=armyGatherReportDamageDialog:new(list)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("armyGather_otherDamage"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            showDialog(sData.data.detail.content)
        end
    end
    socketHelper:armyGatherOtherDamage(requestCallBack,emailId)
end


-- 只读，禁止修改
function armyGatherVoApi:getConfig(param)
    if param then
        return massTroopsCfg[param]
    else
        return massTroopsCfg
    end
end

-- 是否开启
function armyGatherVoApi:checkOpen(showTips,gatherType)
    if gatherType and gatherType == G_landType_acYlc_t3 then
        if acYlcVoApi and acYlcVoApi:acIsStop() == false then
            return true
        else
            return false
        end
    elseif gatherType and gatherType == G_landType_YbtzMonster then
        return ybtzVoApi:isOpen()
    else
        if base.armyGatherSwitch~=1 then
            if showTips==true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("not_open"), 28)
            end
            return false
        end
        if playerVoApi:getPlayerLevel()<self:getConfig("openLv") then
            if showTips==true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tactical_lvNotEnought",{self:getConfig()["openLv"]}), 28)
            end
            return false
        end
    end
    return true
end

-- 是否可以军团集结出征
function armyGatherVoApi:checkCanGather(landType)
    if landType == G_landType_infoStation_t3 or landType == G_landType_acYlc_t3 or landType == G_landType_YbtzMonster then
        return true
    else
        return false
    end
end

function armyGatherVoApi:setGahterTroopFlag(flag)
    self.gatherTroopFlag = flag
end

function armyGatherVoApi:getGahterTroopFlag()
    return self.gatherTroopFlag
end

function armyGatherVoApi:getTroopNumType()
    if self:getGahterTroopFlag() then
        return self:getGahterTroopFlag() + 1
    end
end

function armyGatherVoApi:setPowerNum(value)
    self.powerNum = value
    self:setPowerCdMaxNum(value)
end

-- 获取当前集结号（体力）
function armyGatherVoApi:getPowerCurNum()
    local cdValue = self:getAddPowerNum()
    if cdValue > self:getPowerCdMaxNum() then
        cdValue = self:getPowerCdMaxNum()
    end
    local num = math.floor(self.powerNum + cdValue)
    return num
end

-- 集结号最大值
function armyGatherVoApi:getPowerMaxNum()
    return self:getConfig("saveLimit")
end

-- 体力是否满了
function armyGatherVoApi:checkPowerMax()
    if self:getPowerCurNum() >= self:getPowerMaxNum() then
        return true
    else
        return false
    end
end

-- 上次变化的时间戳
function armyGatherVoApi:getLastPowerAddTime()
    return self.powerCdLastTime
end

-- 同步完数据，设置体力可恢复的最大值
function armyGatherVoApi:setPowerCdMaxNum(curValue)
    local num = self:getPowerMaxNum() - curValue
    num = num < 0 and 0 or num
    self.powerCdMaxNum = num
end

-- 获取体力可恢复的最大值
function armyGatherVoApi:getPowerCdMaxNum()
    return self.powerCdMaxNum
end

-- 距离上次变化时间恢复了多少体力
function armyGatherVoApi:getAddPowerNum()
    if self:getLastPowerAddTime() <= 0 then
        return 0
    end
    local time = base.serverTime - self:getLastPowerAddTime()
    local num = (time / self:getPowerAddNeedTime()) * self:getPowerNumAddValue()
    num = num < 0 and 0 or num
    return math.floor(num) 
end

-- 下一次体会恢复的时间戳
function armyGatherVoApi:getPowerNextGetTime()
    local time = base.serverTime - self:getLastPowerAddTime()
    local goneTime = time % self:getPowerAddNeedTime()
    return base.serverTime + self:getPowerAddNeedTime() - goneTime
end

-- 恢复体力需要的时间
function armyGatherVoApi:getPowerAddNeedTime()
    return self:getConfig("recover")[2]
end

-- 恢复值
function armyGatherVoApi:getPowerNumAddValue()
    return self:getConfig("recover")[1]
end

-- 获取集结号恢复冷却时间和恢复值
function armyGatherVoApi:getCdTimeAndValue()
    return (self:getPowerNextGetTime() - base.serverTime), self:getPowerAddNeedTime(), self:getPowerNumAddValue()
end

-- 获取集结队伍的最大兵力
function armyGatherVoApi:getTeamTroopMaxNum()
    local num = self.troopNumLimit
    if num <= 0 then
        num = self:getConfig("perTroopNums")
        num = num + domainTechVoApi:getGatherAddTroopNum(1)
    end
    return num
end

function armyGatherVoApi:initGatherList(list)
    local function sortFunc(a,b)
        if a and b then
            if G_checkIsSameNumber(self:getTeamId(a), playerVoApi:getUid()) == true then
                return true
            else
                return false
            end
        end
    end
    table.sort(list, sortFunc)
    self.gatherList = list
end

function armyGatherVoApi:getGatherList()
    return self.gatherList
end

-- 获取集结列表内的队伍现有部队数量
function armyGatherVoApi:getGatherListCurTroop(id)
   for k,v in pairs(self.gatherList) do
        if self:getTeamId(v)==id then
            if v.curTroop == nil and v.troops then
                local num = 0
                for kk, vv in pairs(v.troops) do
                    num = num + (vv[2] or 0)
                end
                v.curTroop = num
            end
            return v.curTroop or 0
        end
    end 
end

-- 刷新集结列表内的队伍现有部队数量
function armyGatherVoApi:refreshGatherListCurTroop(id, num)
    for k,v in pairs(self.gatherList) do
        if self:getTeamId(v)==id and v.curTroop ~= num then
            v.curTroop = num
        end
    end
end

function armyGatherVoApi:setTeamDetailData(data)
    self.teamDetailData = data
end

function armyGatherVoApi:getTeamDetailData()
    return self.teamDetailData
end

-- 获取目标的icon
-- landType: 106=情报集结
function armyGatherVoApi:getLandSp(landType,handler)
    local pic = "world_island_6_127.png"
    if landType == G_landType_infoStation_t3 then
        pic = "infoStation_map4.png"
    elseif landType == G_landType_acYlc_t3 then
        pic = "acYlc_bossHead.png"
    elseif landType == G_landType_YbtzMonster then
        pic = ybtzVoApi:getMonsterPic()
    end
    local sp
    if handler then
        sp = LuaCCSprite:createWithSpriteFrameName(pic,handler)
    else
        sp = CCSprite:createWithSpriteFrameName(pic)
    end
    return sp
end

function armyGatherVoApi:addActionToLandSp(sp)
    local headPic = { "fireLandBuild_fire" , "fireLandBuild_radar" , "fireLandBuild_light"} 
    for k=1,3 do
        local fireSp = CCSprite:createWithSpriteFrameName(headPic[k].."1.png")
        fireSp:setAnchorPoint(ccp(0.5, 0.5))
        fireSp:setPosition(sp:getContentSize().width/2,sp:getContentSize().height/2+(k==3 and -9 or 0))
        sp:addChild(fireSp)

        if k==3 then
            G_setBlendFunc(fireSp,GL_SRC_ALPHA,GL_ONE)
        end

        local pzArr = CCArray:create()
        local pzNum = k==3 and 15 or 8
        for i = 1, pzNum do
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(headPic[k]..i..".png")
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation = CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(k == 3 and 0.08 or 0.3)
        local animate = CCAnimate:create(animation)
        if k==3 then
            local repeatEver = CCRepeatForever:create(animate)
            fireSp:runAction(repeatEver)
        else
            local animateReverse = animate:reverse()
            local seq = G_getActionSequence({animate,animateReverse})
            local repeatEver = CCRepeatForever:create(seq)
            fireSp:runAction(repeatEver)
        end
    end
end

-- 获取目标的名字
function armyGatherVoApi:getLandName(landType)
    if landType == G_landType_infoStation_t3 then
        return infoStationVoApi:getMapNpcName(landType)
    elseif landType == G_landType_acYlc_t3 then
        return getlocal("acYlc_lb4")
    elseif landType == G_landType_acYlc_t1 then
        return getlocal("acYlc_lb13")
    elseif landType == G_landType_YbtzMonster then
        return getlocal("ybtz_lb_mName")
    end
    return getlocal("world_war_landType_unknow")
end

function armyGatherVoApi:getArriveCaptainStatus()
    return 11
end

function armyGatherVoApi:getPartnerWaitStatus()
    return 9
end

-- 是否为军团集结
function armyGatherVoApi:checkIsAllianceGather(attackVo)
    -- status: nil=不是集结 0=出发倒计时 11=集结倒计时（队员出发到队长）
    local status = nil -- 不是集结
    if self:checkOpen(nil,attackVo.type) == false then
        do return end
    end
    if (attackVo.type==G_landType_infoStation_t3 and attackVo.isGather == 7) or (attackVo.type==G_landType_acYlc_t3 and attackVo.isGather == 10) or (attackVo.type==G_landType_YbtzMonster and attackVo.isGather == 13) then -- 队长的出征队列
        if attackVo.gatherGoTime and attackVo.gatherGoTime >= base.serverTime then -- 队长等待其它队员
            status = 0 
        elseif attackVo.bs then -- 队长返回
            status = 2
        else
            status = 1 -- 队长的队列出发，前进状态
        end
    elseif attackVo.isGather == 8 or attackVo.isGather == 11 or attackVo.isGather == 12 then -- 队员出发到队长基地
        if attackVo.gatherGoTime and attackVo.gatherGoTime < base.serverTime then -- 队长出征
            status = self:getPartnerWaitStatus()
        elseif attackVo.dist < base.serverTime then -- 已经到达队长家，等待队长出征
            status = 10
        else
            status = self:getArriveCaptainStatus() -- 前往队长家
        end
    end
    return status
end

-- 获取队列当前状态的结束时间
function armyGatherVoApi:getSlotEndTime(attackVo)
    local status = self:checkIsAllianceGather(attackVo)
    if status == 0 or status == 10 then
        return attackVo.gatherGoTime
    elseif status == self:getArriveCaptainStatus() or status == 1 then
        return attackVo.dist or 0
    elseif status == 2 then
        return attackVo.bs
    elseif status == self:getPartnerWaitStatus() then
        return 0
    end
end

-- 通过队长的uid获取集结队伍
function armyGatherVoApi:getGatherTeamInfo(uid)
    for k,v in pairs(self.gatherList) do
        if self:getTeamId(v)==uid then
            return v
        end
    end
end

-- 同步或添加集结队伍数据
function armyGatherVoApi:setGatherTeamInfo(data)
    for k,v in pairs(self.gatherList) do
        if self:getTeamId(v)==self:getTeamId(data) then
            self.gatherList[k] = data
            do return end
        end
    end
    table.insert(self.gatherList,data)
end

-- 移除某个队伍
function armyGatherVoApi:removeTeamInfoFromList(id)
    -- if G_checkIsSameString(id,self:getQueueId()) == true then
    --     self:clearQueueId()
    -- end
    if id then
        self:removeMyTeamId(id)
        table.insert(self.waitRemoveList,id)
        if #self.waitRemoveList>1 then
            do return end
        end
    end
    local removeIdx = nil
    for k,v in pairs(self.gatherList) do
        if self:getTeamId(v)==self.waitRemoveList[1] then
            removeIdx = k
            do break end
        end
    end
    table.remove(self.gatherList,removeIdx)
    table.remove(self.waitRemoveList,1)
    if #self.waitRemoveList>0 then
        self:removeTeamInfoFromList()
    else
        eventDispatcher:dispatchEvent("aGather.teamInfo.refresh",{sType=131})
        eventDispatcher:dispatchEvent("aGather.teamList.refresh",{})
    end
end

function armyGatherVoApi:getTroopNeedTime(landType)
    local selfPos = {playerVoApi:getMapX(),playerVoApi:getMapY()}
    local targetPos = self:getCaptainPos()
    return MarchTimeConsume(selfPos,targetPos,nil,nil,landType,nil,true)
end

-- 军团内邀请玩家
-- isNew：刚创建队伍，立即在军团内发邀请
function armyGatherVoApi:inviteUserHandler(teamInfo,isNew)
    local roomId = self:getTeamId(teamInfo)
    local function sendHandler(channelType)
        local sender=playerVoApi:getUid()
        local senderName=playerVoApi:getPlayerName()
        base.lastSendTime=base.serverTime
        local message = getlocal("fireLand_aGather_invite",{self:getTeamName(teamInfo)})
        if teamInfo.landType == G_landType_acYlc_t3 then
            message = getlocal("ylc_aGather_invite",{self:getTeamName(teamInfo)})
        elseif teamInfo.landType == G_landType_YbtzMonster then
            message = getlocal("ybtz_lb_gatherInvite",{self:getTeamName(teamInfo)})
        end
        local params = playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
        params.aGatherRoomId = roomId
        params.aGatherType = teamInfo.landType
        if channelType==1 then
            chatVoApi:sendChatMessage(1,sender,senderName,0,"",params)
        else
            local aid=playerVoApi:getPlayerAid()
            if aid then
                chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
            end
        end
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_sendSuccess"),28)
        self.lastInviteTime = base.serverTime
    end
    if isNew==nil and self.lastInviteTime>0 and (base.serverTime-self.lastInviteTime)<60 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("unionDrill_invitePrompt",{60-(base.serverTime-self.lastInviteTime)}),28)
    elseif allianceVoApi:isHasAlliance()==true then
        sendHandler(3)
    else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage4005"),28)
    end
end

-- 移除队伍成员
function armyGatherVoApi:removeMemberInfoToTeamInfo(callBack,memberUid)
    local detailData = self:getTeamDetailData()
    if detailData then
        local removeTroops = nil
        if detailData.partner then
            for k, v in pairs(detailData.partner) do
                if v.info[1] == memberUid then
                    removeTroops = v.troop
                    table.remove(detailData.partner, k)
                    do break end
                end
            end
        end
        if removeTroops and detailData.totaltroops and detailData.totaltroops.troops then
            local tmp = detailData.totaltroops.troops
            for k, v in pairs(removeTroops) do
                if tmp[k][1] == v[1] and tmp[k][2] and v[2] then
                    tmp[k][2] = tmp[k][2] - v[2]
                end
            end
        end
    end
    if callBack then
        callBack()
    end
end

-- 前端发送同步消息
function armyGatherVoApi:syncData(sType,paramTb)
    -- 给军团其他玩家同步数据
    local params={aid=playerVoApi:getPlayerAid(),uid=playerVoApi:getUid()}
    if sType==130 then -- 创建队伍
        params.teamInfo = paramTb.teamInfo
    elseif sType==131 then -- 解散队伍
        params.teamId = paramTb.teamId
    elseif sType==132 then -- 加入队伍
        local detailData = self:getTeamDetailData()
        if detailData==nil then
            do return end
        end
        params.teamId = paramTb.teamId
        params.detailData = detailData
    elseif sType==133 then -- 离开队伍 踢出队伍
        params.teamId = paramTb.teamId
        params.targetUid = paramTb.targetUid
    -- elseif sType==134 then -- 军团集结队列 同步一条队列数据
    --     params.gatherId = paramTb.gatherId
    --     params.gatherVo = paramTb.gatherVo
    elseif sType==135 then -- 海域科技 升级数据同步 不可删
        params.techKey = paramTb.techKey
        params.techQueue = paramTb.techQueue
        params.startFlag = paramTb.startFlag -- 是否为开启升级
        params.speedTimes = paramTb.speedTimes
        params.userName = playerVoApi:getPlayerName()
    end
    local channelType = 1
    if sType~=134 then -- 只有134是全服同步,其余为军团内同步数据
        channelType = playerVoApi:getPlayerAid()+1
    end
    chatVoApi:sendUpdateMessage(sType,params,channelType)
end

-- 前端收取同步消息
function armyGatherVoApi:reciveData(sType,params)
    print("军团集结 收到消息",sType)
    G_dayin(params)
    if sType~=134 and G_checkIsSameNumber(params.aid,playerVoApi:getPlayerAid())==false then
        print("该消息非本军团成员发送，不同步")
        do return end
    end
    if G_checkIsSameNumber(params.uid,playerVoApi:getUid())==true then
        print("该消息为自己发送，不同步")
        do return end
    end
    if sType==130 then -- 创建队伍
        if params.teamInfo then
            self:setGatherTeamInfo(params.teamInfo)
            eventDispatcher:dispatchEvent("aGather.teamList.refresh",{})
            self:refreshCurFlag(true)
        end
    elseif sType==131 then -- 解散队伍
        if params.teamId and self:checkInTeam(params.teamId) then
            self:removeTeamInfoFromList(params.teamId)
            G_SyncData()
        end
    elseif sType==132 then -- 加入队伍 只处理自己的队伍
        if params.teamId and self:checkInTeam(params.teamId) then
            self:setTeamDetailData(params.detailData)
            eventDispatcher:dispatchEvent("aGather.teamInfo.refresh",{sType=sType,teamId=params.teamId})
        end
    elseif sType==133 then -- 离开或踢出队伍 只处理自己的队伍
        if params.teamId and self:checkInTeam(params.teamId) then
            local function callBack()
                eventDispatcher:dispatchEvent("aGather.teamInfo.refresh",{sType=sType,teamId=params.teamId,targetUid=params.targetUid})
                if params.targetUid==playerVoApi:getUid() then
                    self:removeMyTeamId(params.teamId)
                    G_SyncData()
                end
            end
            self:removeMemberInfoToTeamInfo(callBack,params.targetUid)
        end
    -- elseif sType==134 then -- 军团集结队列数据同步
    --     if params.gatherId and params.gatherVo then
    --         -- 更新集结队列数据
    --         self:refreshGatherSlotTime(params.gatherId, params.gatherVo)
    --         -- 刷新包含全服集结队列的所有队列
    --         attackTankSoltVoApi:refreshAllAttackTankSlotsHasGather()
    --         -- 移除旧的行军路线
    --         worldScene:removeTankSlotSp(tonumber(RemoveFirstChar(params.gatherId)))
    --     end
    elseif sType==135 then -- 海域科技 升级数据同步
        if params.techKey then
            domainTechVoApi:syncAllianceTechQueue(params.techKey,params.techQueue)
            eventDispatcher:dispatchEvent("domainTech.aTechList.refresh",{sType=sType,params=params})
        end
    end 
end

-- 获取集结出征队列
function armyGatherVoApi:getAllGatherSlot(id)
    local result = {}
    if self.ylcGatherSlot then
        if id then
            return self.ylcGatherSlot[id]
        else
            for k, v in pairs(self.ylcGatherSlot) do
                result[k] = v
            end
        end
    end
    if self.ybtzGatherSlot then
        if id then
            return self.ybtzGatherSlot[id]
        else
            for k, v in pairs(self.ybtzGatherSlot) do
                result[k] = v
            end
        end
    end
    if self.allGatherSlot then
        if id then
            return self.allGatherSlot[id]
        else
            for k, v in pairs(self.allGatherSlot) do
                result[k] = v
            end
        end
    end
    return result
end

-- -- 更新集结队列(原始数据)中的数据
-- function armyGatherVoApi:refreshGatherSlotTime(id,vo)
--     if self.allGatherSlot==nil then
--         do return end
--     end
--     -- 先判断是否延时推送，如果当前数据中此id队列的出发时间早于vo，则vo数据已过期，不需要再同步
--     if self.allGatherSlot[id] then
--         local targetVo = self.allGatherSlot[id]
--         if targetVo.st<vo.st then
--             do return end
--         end
--     end
--     -- 再更新行军队列里面vo
--     self.allGatherSlot[id] = vo
-- end

-- 将全团所有的集结出征队列添加到tb(不包括自己的队列)
function armyGatherVoApi:addAllGatherSlotToAttackSlot(tb)
    local tmp = self:getAllGatherSlot()
    if tmp then
        for k,v in pairs(tmp) do
            -- 自己是队长，则不添加此队列
            if G_checkIsSameNumber(k, playerVoApi:getUid()) == false then
                local vo = attackTankSoltVoApi:newAttackSlotVo(k,v)
                table.insert(tb,vo)
            end
        end
    end
    return tb
end

-- 获取加速道具的信息
function armyGatherVoApi:getSpeedUpPropInfo()
    local prop = FormatItem(self:getConfig("speedProp"))[1]
    return prop
end

function armyGatherVoApi:getMemberSlotStatus(time,noNextLine)
    local status = 2
    local leftTime = 0
    if time>base.serverTime then
        leftTime = time - base.serverTime
    else
        status = 1
    end
    local str = getlocal("fireLand_aGather_status"..status)
    if leftTime>0 then
        str = str..(noNextLine==true and " " or "\n")..GetTimeStrForFleetSlot(leftTime)
    end
    return str,status,leftTime
end

function armyGatherVoApi:tick()

    -- self:refreshPowerCdTime()

    -- self:sendPromptChatMessage()
    -- self:checkNeedRefreshGatherList()
    -- self:checkHasErrorAttackSlot()
end

-- -- 检查集结队列出发之前是否可以到达
-- function armyGatherVoApi:checkGatherAttackTimeEnough(data,targetid)
--     if data and data.gatherEndTime then 
--         local selfCoord = {playerVoApi:getMapX(), playerVoApi:getMapY()}
--         local moveTime = MarchTimeConsume(selfCoord,targetid,false,2)
--         if (base.serverTime + moveTime) > data.gatherEndTime then
--             return false
--         end
--     end
--     do return true end
-- end

-- -- 获取队员到队长基地的航行时间
-- function armyGatherVoApi:getMemberGotoCaptainTime(time,gahterType)
--     local rate = gahterType==1 and self:getConfig("speedRate") or self:getConfig("massSpeedRate")
--     local time = time/rate
--     if gahterType==2 then
--         local buffData90 = G_addBuff("b90") or 0
--         time = time / (1 + buffData90)
--         time = math.ceil(time)
--     else
--         time = math.ceil(time)
--         time = time + self:getConfig("baseTime")
--     end
--     return time
-- end

-- -- 显示集结队伍中队长的舰队
-- function armyGatherVoApi:showGatherPartnerTroop(layerNum,parent,targetUid)
--     local function requestCallBack(fn,data)
--         local ret,sData=base:checkServerData(data)
--         if ret==true then
--             greatRouteVoApi:showTroopInfoSD(layerNum,parent,sData.data.info)
--         end
--     end
--     socketHelper:fireLandGatherTroopInfo(requestCallBack,targetUid)
-- end

-- -- 检查是否需要刷新集结队列
-- function armyGatherVoApi:checkNeedRefreshGatherList()
--     if self.needRefreshList == 1 then
--         self.needRefreshList = 2
--         local function refreshCallBack()
--             self.needRefreshList = nil
--             eventDispatcher:dispatchEvent("aGather.teamList.refresh")
--             eventDispatcher:dispatchEvent("aGather.teamInfo.refresh",{refreshFlag=1})
--         end
--         self:requestGatherList(refreshCallBack)
--     end
-- end

-- -- 标记状态，需要刷新集结队列
-- function armyGatherVoApi:addNeedRefreshGatherList(flag)
--     if self.needRefreshList then
--         do return end
--     end
--     self.needRefreshList = 1
-- end

-- -- 战斗期，检查是否有异常的集结队列
-- function armyGatherVoApi:checkHasErrorAttackSlot()
--     if self:checkShowFireLandIcon() == 2 then
--         local needCheck = nil
--         local slotTb = attackTankSoltVoApi:getAllAttackTankSlots()
--         if slotTb then
--             for k,v in pairs(slotTb) do
--                 if v.allianceGather == 2 and v.isGather == 0 and v.dist and v.dist > 0 then -- 集结大队伍
--                     if (v.dist - base.serverTime) < (-3) then -- 剩余时间小于-3，异常
--                         needCheck = v.slotId
--                         do break end
--                     end
--                 end
--             end
--         end
--         if needCheck ~= nil and self.lastRepairTime == nil then
--             local function requestCallBack(fn,data)
--                 local ret,sData=base:checkServerData(data)
--                 if ret==true then
--                     self.lastRepairTime = nil
--                 end
--             end
--             self.lastRepairTime = base.serverTime
--             socketHelper:fireLandGatherErrorCheck(requestCallBack, needCheck)
--         end
--     end
-- end

function armyGatherVoApi:getGatherWaitTime(landType)
    if landType == G_landType_infoStation_t3 then
        return infoStationCfg.waitTime
    elseif landType == G_landType_acYlc_t3 then
        return acYlcVoApi:getCfg("waitTime")
    elseif landType == G_landType_YbtzMonster then
        return ybtzVoApi:getCfg("wtime")
    end
end

function armyGatherVoApi:getSlotIconSp(attackVo)
    local sp = CCSprite:createWithSpriteFrameName("armyGather_power.png")
    sp:setTag(106)
    return sp
end

function armyGatherVoApi:setMyYlcTeamId(idTb)
    self.myYlcTeamId = {}
    for k, v in pairs(idTb) do
        self.myYlcTeamId[tostring(v)] = 1
    end
end

function armyGatherVoApi:setMyYbtzTeamId(idTb)
    self.myYbtzTeamId = {}
    for k, v in pairs(idTb) do
        self.myYbtzTeamId[tostring(v)] = 1
    end
end

function armyGatherVoApi:setMyTeamId(idTb)
    self.myTeamId = {}
    for k, v in pairs(idTb) do
        self.myTeamId[tostring(v)] = 1
    end
end

function armyGatherVoApi:removeMyTeamId(id)
    if self.myTeamId then
        for k, v in pairs(self.myTeamId) do
            if G_checkIsSameNumber(k, id) == true then
                v = nil
                self.myTeamId[tostring(k)] = nil
                do break end
            end
        end
    end
    if self.myYlcTeamId then
        for k, v in pairs(self.myYlcTeamId) do
            if G_checkIsSameNumber(k, id) == true then
                v = nil
                self.myYlcTeamId[tostring(k)] = nil
                do break end
            end
        end
    end

    if self.myYbtzTeamId then
        for k, v in pairs(self.myYbtzTeamId) do
            if G_checkIsSameNumber(k, id) == true then
                v = nil
                self.myYbtzTeamId[tostring(k)] = nil
                do break end
            end
        end
    end
end

function armyGatherVoApi:joinTeamRefreshMyTeamId(teamId,targetData)
    if targetData and targetData.landType == G_landType_acYlc_t3 then
        if self.myYlcTeamId then
            self.myYlcTeamId[tostring(teamId)] = 1
        end
    elseif targetData and targetData.landType == G_landType_YbtzMonster then
        if self.myYbtzTeamId then
            self.myYbtzTeamId[tostring(teamId)] = 1
        end
    else
        if self.myTeamId then
            self.myTeamId[tostring(teamId)] = 1
        end
    end
end

function armyGatherVoApi:getMyTeamId()
    local result = {}
    for k, v in pairs(self.myTeamId) do
        result[k] = v
    end
    for k, v in pairs(self.myYlcTeamId) do
        result[k] = v
    end
    for k, v in pairs(self.myYbtzTeamId) do
        result[k] = v
    end
    return result
end

function armyGatherVoApi:getTeamId(teamInfo)
    if teamInfo and teamInfo.u and teamInfo.u[1] then
        return teamInfo.u[1]
    end
end

function armyGatherVoApi:getTeamName(teamInfo)
    if teamInfo and teamInfo.u and teamInfo.u[2] then
        return teamInfo.u[2]
    end
end

function armyGatherVoApi:openTargetTeam(layerNum,teamId,gatherType)
    if teamId then
        local function listCallBack()
            self:showTeamDialog(layerNum+1, teamId, gatherType)
        end
        self:showListDialog(layerNum, listCallBack, gatherType)
    end
end

function armyGatherVoApi:getCaptainPos()
    return self.captainPos
end

function armyGatherVoApi:getSlotStr(attackVo, status)
    local str1 = getlocal("armyGather_slotStatus_"..status)
    local str2 = ""
    if status == 0 or status == 10 or status == 2 or status == 1 then
        str2 = GetTimeStrForFleetSlot(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(attackVo.slotId))
    elseif status == self:getPartnerWaitStatus() then
        str2 = getlocal("armyGather_slotStatus_9_1")
    end
    return str1, str2
end

function armyGatherVoApi:touchSlotOperateHandler(tag,attackVo,callBack)
    local gatherStatus = tag - 100
    if gatherStatus == 1 or gatherStatus == 2 then
        local speedItem = self:getSpeedUpPropInfo()
        local costGems = nil
        if bagVoApi:getItemNumId(speedItem.id) <= 0 then
            costGems = infoStationCfg.gemCost
        end
        if attackVo.isGather and (attackVo.isGather == 11 or attackVo.isGather == 10) then
            costGems = 10
            if acYlcVoApi and acYlcVoApi:getCfg("movecost") then
                costGems = acYlcVoApi:getCfg("movecost")
            end
        elseif attackVo.isGather and (attackVo.isGather == 12 or attackVo.isGather == 13) then
            costGems = ybtzVoApi:getCfg("movecost")
        end
        local function confirm()
            if costGems and costGems > playerVoApi:getGems() then
                GemsNotEnoughDialog(nil,nil,costGems-playerVoApi:getGems(),100,costGems)
            else
                if attackVo.isGather and (attackVo.isGather == 11 or attackVo.isGather == 10) then
                    self:requestGatherSpeedUp(callBack,costGems,G_landType_acYlc_t3)
                elseif attackVo.isGather and (attackVo.isGather == 12 or attackVo.isGather == 13) then
                    self:requestGatherSpeedUp(callBack,costGems,G_landType_YbtzMonster)
                else
                    self:requestGatherSpeedUp(callBack,costGems,attackVo.type)
                end
            end
        end
        local promptStr
        if costGems then
            promptStr = getlocal("armyGather_speedPrompt2",{costGems, speedItem.name})
        else
            promptStr = getlocal("armyGather_speedPrompt1")
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),promptStr,nil,99)
    else
        G_closeAllCommonDialog()
        G_closeAllSmallDialog()
        if attackVo.isGather and (attackVo.isGather == 11 or attackVo.isGather == 10) then
            self:openTargetTeam(3,attackVo.gatherYlcId,G_landType_acYlc_t3)
        elseif attackVo.isGather and (attackVo.isGather == 12 or attackVo.isGather == 13) then
            self:openTargetTeam(3,attackVo.gatherYbtzId,G_landType_YbtzMonster)
        else
            self:openTargetTeam(3,attackVo.gatherTeamId,attackVo.type)
        end
    end
end

function armyGatherVoApi:getShowBtnStr(attackVo)
    local gatherStatus = self:checkIsAllianceGather(attackVo)
    if gatherStatus == 1 or gatherStatus == 2 then
        return getlocal("accelerateBuild")
    else
        return getlocal("alliance_list_check_info")
    end
end

function armyGatherVoApi:getBuyCostGems()
    local cfg = self:getConfig("buyCost")
    local len = #cfg
    if (self.buyEnergyTimes + 1) > len then
        return cfg[len]
    else
        return cfg[self.buyEnergyTimes + 1]
    end
end

function armyGatherVoApi:getBuyTimesMax()
    local cfg = self:getConfig("vipBuyLimit")
    local tmp = cfg[playerVoApi:getVipLevel() + 1]
    return tmp
end

function armyGatherVoApi:checkCanBuyEnergy()
    if self.buyEnergyTimes >= self:getBuyTimesMax() then
        return false
    else
        return true
    end
end

-- 获取一个军团内集结队伍的数量上限
function armyGatherVoApi:getTeamMaxNum()
    local num = armyGatherVoApi:getConfig("teamLimit")
    local domainTechAddNum = domainTechVoApi:getGatherAddTroopNum(4)
    return num + domainTechAddNum
end

-- 获取集结出征队列的进度条图片名
function armyGatherVoApi:getSlotBarPicName()
    return "fleet_slot_gather_bar.png", "fleet_slot_gather_bar_bg.png"
end

-- 获取集结出征队列的按钮去图片名
function armyGatherVoApi:getSlotBtnPicName()
    return "fleet_slot_gather_btn1.png", "fleet_slot_gather_btn2.png"
end

function armyGatherVoApi:checkSlotBtnPicName2(status)
    if status == self:getArriveCaptainStatus() or status == 1 or status == 2 then
        return "ui2022_btnGoTo.png","ui2022_btnGoTo.png"
    else 
        return "ui2022_btnDetail.png","ui2022_btnDetail.png"
    end 
end

function armyGatherVoApi:addSlotOperateBtn(armyStatus, cellTankSlot,backSprie,layerNum)
    local function processHandler(tag)
        self:touchSlotOperateHandler(tag,cellTankSlot)
    end
    if armyStatus < self:getArriveCaptainStatus() then
        local btnPic1, btnPic2 = self:checkSlotBtnPicName2(armyStatus)
        local operateItem = GetButtonItem(btnPic1,btnPic2,btnPic2,processHandler,100+armyStatus)
        local operateMenu = CCMenu:createWithItem(operateItem)
        operateMenu:setPosition(ccp(backSprie:getContentSize().width-50,backSprie:getContentSize().height/2))
        operateMenu:setTouchPriority(-(layerNum-1)*20-2)
        backSprie:addChild(operateMenu,3)
    end
end

--行军地图皮肤新增
function armyGatherVoApi:addSlotOperateBtnNew(armyStatus, cellTankSlot,backSprie,layerNum)
    local function processHandler(t1,t2,tag)
        self:touchSlotOperateHandler(tag,cellTankSlot)
    end
    if armyStatus < self:getArriveCaptainStatus() then
        local upBtn = G_addSp(backSprie, ccp(201, 35), "trade_world_btn_up.png", {
            anchorCcp = ccp(0.5, 0.5),
            callFun = processHandler,
            touchNum = -999, -- 比遮罩层优先级高
            tag = 100+armyStatus,
            scale = 0.75,
        })
        upBtn:setTouchPriority(-999)
    end
end

function armyGatherVoApi:setAllianceGatherQueue(data)
    if data.list then
        self.allGatherSlot = data.list
    end
    if data.myid then
        self:setMyTeamId(data.myid)
    end
    if data.energy then
        self:setPowerNum(data.energy)
    end
    if data.energylt then
        self.powerCdLastTime = data.energylt
    end
    if data.qnums then
        self:refreshCurFlag(data.qnums>0)
    end
    attackTankSoltVoApi:refreshAllAttackTankSlotsHasGather()
end

function armyGatherVoApi:setYlcGatherQueue(data)
    if data.list then
        self.ylcGatherSlot = data.list
    end
    if data.myid then
        self:setMyYlcTeamId(data.myid)
    end
    attackTankSoltVoApi:refreshAllAttackTankSlotsHasGather()
end

function armyGatherVoApi:setYbtzGatherQueue(data)
    if data.list then
        self.ybtzGatherSlot = data.list
    end
    if data.myid then
        self:setMyYbtzTeamId(data.myid)
    end
    attackTankSoltVoApi:refreshAllAttackTankSlotsHasGather()
end

-- 当前队列是否为集结队列并且是前进状态
function armyGatherVoApi:checkSlotIsGoStatus(attackVo)
    local status = self:checkIsAllianceGather(attackVo)
    if status == 1 or status == self:getArriveCaptainStatus() or ((attackVo.type == G_landType_infoStation_t3 or attackVo.type == G_landType_acYlc_t3 or attackVo.type == G_landType_YbtzMonster) and attackVo.dist and attackVo.dist > base.serverTime) then
        return true
    else
        return false
    end
end

-- 体力图标
function armyGatherVoApi:getPowerSp()
    local sp = CCSprite:createWithSpriteFrameName("armyGather_power.png")
    return sp
end

-- 获取当前集结号
function armyGatherVoApi:getGatherCostPower(landType)
    if landType == G_landType_infoStation_t3 then
        return infoStationCfg.needEnergy
    else
        return 1
    end
end

-- 检测自己是否已经有集结队伍
function armyGatherVoApi:checkCanCreateOrJoinGather(isCreate,noPrompt,targetId)
    if isCreate == true then 
        if allianceVoApi:isHasAlliance() == false then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("allianceDomain_war_sign_no_alliance"), 28)
            return false
        end
        if self:checkInTeam(playerVoApi:getUid()) == true then -- 每个人只能创建一支队伍
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyGather_operatePrompt1"), 28)
            return false
        end
    elseif targetId then
        if self:checkInTeam(targetId) == true then -- 已经在此队伍内，不可重复加入
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyGather_operatePrompt4"), 28)
            return false
        end
    end
    return true
end

function armyGatherVoApi:formatLandPos(data)
    return {x=data.tx, y=data.ty}
end

function armyGatherVoApi:checkTeamDetailValid(data)
    if data.partner == {} or data.totaltroops == {} then
        return false
    else
        return true
    end
end

function armyGatherVoApi:checkPowerEnough(landType)
    if self:getGatherCostPower(landType) > self:getPowerCurNum() then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyGather_operatePrompt3"),28)
        return false
    else
        return true
    end
end

function armyGatherVoApi:getTimeFromSlotQueue(teamId)

end

-- 当前队伍的状态 0=异常 1=等待出发 2=已出发
function armyGatherVoApi:getTeamStatus(teamInfo)
    local status = 0
    local time = self.attackStartTime
    if time and time <= 0 then
        time = self.teamEndTime
    end
    if teamInfo and (teamInfo.landType == G_landType_acYlc_t3 or teamInfo.landType == G_landType_YbtzMonster) then
        time = teamInfo.et
    end
    if time then
        if base.serverTime >= time then
            status = 2
        else
            status = 1
        end
    end
    return status
end

function armyGatherVoApi:getTeamStatusStr(teamInfo)
    
end

-- 检查是否在targetId的队伍内
function armyGatherVoApi:checkInTeam(targetId)
    local myTeamId = self:getMyTeamId()
    if myTeamId == {} then
    else
        if myTeamId[tostring(targetId)] == 1 then
            return true
        end
    end
    return false
end

function armyGatherVoApi:worldFocusPos(x,y)
    G_closeAllCommonDialog()
    if mainUI then
        mainUI:changeToWorld()
    end
    if worldScene then
        worldScene:focus(x, y, nil, true)
    end
end

function armyGatherVoApi:refreshCurFlag(flag)
    self.cueFlag = flag
end

function armyGatherVoApi:getCurFlag()
    return self.cueFlag
end

function armyGatherVoApi:getGahterEmailInfo(gift, landType, captainName)
    landType = tonumber(landType)
    local title = getlocal("gift_mail_title_"..gift,{self:getLandName(landType)})
    local content = getlocal("gift_mail_content_"..gift,{self:getLandName(landType),captainName or ""})
    return title,content
end

-- 获取战损字符串
function armyGatherVoApi:getTroopLossStr(landType)
    local bRet = ""
    if landType == G_landType_infoStation_t3 then
        bRet = getlocal("armyGather_reportDamage",{infoStationCfg.injuryRateP*100,infoStationCfg.deadRateP})
    end
    return bRet
end

-- 检测是否请离冷却中
function armyGatherVoApi:checkRemoveFlag()
    if self.removeLastTime and base.serverTime < self.removeLastTime then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("armyGather_operatePrompt7",{self.removeLastTime - base.serverTime}),28)
        return true
    end
    return false
end

function armyGatherVoApi:checkNeedRemoveMyTeamId(slotVo)
    if slotVo and slotVo.type == G_landType_infoStation_t3 and G_checkIsSameNumber(slotVo.gatherTeamId,playerVoApi:getUid()) == true then
        self:removeMyTeamId(slotVo.gatherTeamId)
    end
    if slotVo and slotVo.type == G_landType_acYlc_t3 and G_checkIsSameNumber(slotVo.gatherYlcId,playerVoApi:getUid()) == true then
        self:removeMyTeamId(slotVo.gatherYlcId)
    end
    if slotVo and slotVo.type == G_landType_YbtzMonster and G_checkIsSameNumber(slotVo.gatherYbtzId,playerVoApi:getUid()) == true then
        self:removeMyTeamId(slotVo.gatherYbtzId)
    end
end

function armyGatherVoApi:checkIsGatherWait(slotVo)
    local bRet = 0
    if slotVo then
        if slotVo.type == 6 and slotVo.isGather == 8 then
            bRet = -2
        elseif self:checkCanGather(slotVo.type) == true and slotVo.aGatherUid and slotVo.aGatherUid[1] then
            -- 集结队列大于出发时间，则请求数据
            if base.serverTime > slotVo.st and self:checkInTeam(slotVo.aGatherUid[1]) and self.lineRequestFlag == nil then
                local function requestCallBack()
                    self.lineRequestFlag = nil
                end
                self.lineRequestFlag = true
                self:requestGatherGetQueue(requestCallBack, true, slotVo)
            else
                bRet = -1
            end
        end
    end
    return bRet
end

function armyGatherVoApi:addBossPlist()
    if self.gatherBossFlag == nil then
        self.gatherBossFlag = true
        G_ap("public/achglx/bossFight",1)
        G_ap("public/achglx/bossFight2",1)
    end
end

function armyGatherVoApi:removeBossPlist()
    if self.gatherBossFlag == true then
        self.gatherBossFlag = nil
        G_rp("public/achglx/bossFight",1)
        G_rp("public/achglx/bossFight2",1)
    end
end

function armyGatherVoApi:showBossBattle(sData)
    -- require "luascript/script/game/scene/gamedialog/activityAndNote/battleScene4th"
    -- self:addBossPlist()
    -- local bossSkin = "ac_hglx_fight_big_boss.png"
    local bossName = getlocal("infoStation_infotitle4")
    local bossLevel = 100
    local bossType = -2
    -- sData.data.report.bossSkin=bossSkin
    sData.data.report.bossType=bossType
    sData.data.report.t[1][2][1]="a99997" --={{},{"a99997",1},{},{},{},{}}
    sData.data.report.p[1]={bossName,bossLevel,0}

    -- local rt1=sData.data.report.t[1][2][1]
    -- local tanksId=tonumber(RemoveFirstChar(rt1))
    -- sData.battleType=G_FIGHT_TYPE_4TH
    battleScene:initData(sData)
end


function armyGatherVoApi:checkIsGatherBoss(initData)
    if initData and initData.data and initData.data.gatherDamageId ~= nil then
        return true
    else
        return false
    end
end


