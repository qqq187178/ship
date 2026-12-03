require "luascript/script/config/gameconfig/blueCaveCfg"

-- 海底蓝洞api （船坞改造厂产出玩法）
blueCaveVoApi=
{   
    initTime = nil, -- 是否初始化
    troopInfo = nil, -- 部队数据
    rankList = nil, -- 排行榜
    lastRankList = nil, -- 上一周排行榜
    buffList = nil, -- buff列表
    level = nil, -- 当前的关卡id
    levelMax = nil, -- 本周最大关卡id
    historyLevelMax = nil, -- 历史最大关卡id
    resetNum = nil, -- 重置次数
    buyResetNum = nil, -- 购买的重置次数
    fleedLine = {1,2,3,4,5,6}, -- 部队船只的排列顺序
    selectBuffMap = {}, -- 已经选择过的buffkey
}

-- 清理数据
function blueCaveVoApi:clear()
    self.initTime = nil
    self.troopInfo = nil
    self.rankList = nil
    self.lastRankList = nil
    self.buffList = nil
    self.level = nil
    self.levelMax = nil
    self.historyLevelMax = nil
    self.resetNum = nil
    self.buyResetNum = nil
    self.fleedLine = {1,2,3,4,5,6}
    self.selectBuffMap = {}
end

function blueCaveVoApi:initData(data)

    if data then

        if data.info then
            self.troopInfo = data.info
            self:initMyTroops()
        end
        
        if data.buff then
            self.buffList = data.buff
            self:initSelectBuffMap()
        end
        
        if data.id then
            self.level = data.id
        end

        if data.max then
            self.levelMax = data.max
        end

        if data.maxid then
            self.historyLevelMax = data.maxid
        end
        
        if data.attcount then
            self.resetNum = data.attcount
        end
        
        if data.buyatt then
            self.buyResetNum = data.buyatt
        end
    end
end

-- 请求 初始化数据
function blueCaveVoApi:requestInitData(callBack,flag)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.initTime = base.serverTime
            if callBack then
                callBack()
            end
        end
    end
    if flag == true or self:checkNeedRefresh() == true then
        socketHelper:blueCaveInit(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

-- 请求 设置部队
function blueCaveVoApi:requestSetTroop(callBack,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
    if self:checkIsRestTime() == true then
        G_showTipsDialog(getlocal("blueCave_noTroops4"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("save_success"))
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:blueCaveSetTroop(requestCallBack,fleetinfo,hero,equip,plane,sequipSkill,at,heroList)
end

-- 请求 攻打关卡
function blueCaveVoApi:requestBattle(callBack,layerNum,isRaid)
    if self:checkIsRestTime() == true then
        G_showTipsDialog(getlocal("blueCave_noTroops4"))
        do return end
    end
    if self:checkIsSetTroop() == false then
        G_showTipsDialog(getlocal("blueCave_noTroops1"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local report = sData.data.report
            if isRaid == true then
                if report.r == -1 then
                    callBack(false)
                else
                    if sData.data.reward then
                        FormatItem2(sData.data.reward,true,true)
                    end
                    callBack(true)
                end
            else
                if report and SizeOfTable(report) ~= {} then
                    local function diceActionCallBack()
                        if report.r == 1 then
                            report.r = sData.data.reward or {}
                        end
                        if sData.data.reward then
                            FormatItem2(sData.data.reward,true,false)
                        end
                        local battleData={data={report=report}, isAttacker=true, battleType=G_FIGHT_TYPE_blueCave}
                        battleScene:initData(battleData,layerNum+2)
                        if callBack then
                            callBack()
                        end
                    end
                    local diceNum = sData.data.dice or 1
                    local caveId = sData.data.caveid or 1
                    local cfg = self:getCfg("levelList")[caveId]
                    local winFlag = diceNum >= cfg.diceNeed and 1 or 2 -- 1为先手
                    self:showDiceActionSD(layerNum+1,sceneGame,diceActionCallBack,diceNum,winFlag,cfg.diceNeed)
                end
            end
        end
    end
    socketHelper:blueCaveBattle(requestCallBack)
end

-- 请求 选择buff
function blueCaveVoApi:requestChooseBuff(callBack,id)
    if self:checkIsRestTime() == true then
        G_showTipsDialog(getlocal("blueCave_noTroops4"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:blueCaveChooseBuff(requestCallBack,id)
end

-- 请求 排行榜数据
function blueCaveVoApi:requestRankList(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self.rankList = sData.data.ranklist
            self.lastRankList = sData.data.yranklist
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:blueCaveRankList(requestCallBack)
end

-- 请求 重置关卡
function blueCaveVoApi:requestReset(callBack)
    if self:checkIsRestTime() == true then
        G_showTipsDialog(getlocal("blueCave_noTroops4"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
                callBack()
            end
        end
    end
    local function resetHandler()
        socketHelper:blueCaveReset(requestCallBack)
    end
    if self:getResetNum() >= (self:getCfg("weekFree")-1) then
        local costGems = self:getBuyTimesCostGems()
        if costGems == -1 then
            G_showSureSD(getlocal("blueCave_resetPrompt2"), 99)
            do return end
        end
        local function buyHandler()
            local function buyCallBack()
                playerVoApi:setGems(playerVoApi:getGems()-costGems)
                resetHandler()
            end
            self:requestBuyResetNum(buyCallBack)
        end
        local function cancelHandler()
        end
        G_showSureAndCancle2(99,getlocal("blueCave_resetPrompt1",{costGems}),buyHandler,cancelHandler)
    else
        resetHandler()
    end
end

-- 请求 购买重置次数
function blueCaveVoApi:requestBuyResetNum(callBack)
    if self:checkIsRestTime() == true then
        G_showTipsDialog(getlocal("blueCave_noTroops4"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
        end
        if callBack then
            callBack()
        end
    end
    socketHelper:blueCaveBuyResetNum(requestCallBack)
end

-- 开始探险之后，修改部队顺序
function blueCaveVoApi:requestTroopExchangeFleet(callBack)
    if self:checkIsRestTime() == true then
        G_showTipsDialog(getlocal("blueCave_noTroops4"))
        do return end
    end
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("save_success"))
            blueCaveVoApi:resetTroopFleetLine()
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:blueCaveTroopExchangeFleet(requestCallBack,self:getTroopFleetLine())
end

-- 主界面
function blueCaveVoApi:showMainDialog(layerNum)
    if self:checkOpenLv()==false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_unlockTip",{getlocal("dockRefit_title"),self:getOpenLv()}),28)
        do return end
    end
    local function showDialog()
        G_setCache("blueCave_enterEuildSaveTime",tostring(base.serverTime))
        require "luascript/script/game/scene/gamedialog/dockRefit/blueCaveMainDialog"
        local td=blueCaveMainDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("blueCave_title"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog)
end

-- 排行榜
function blueCaveVoApi:showRankDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/dockRefit/blueCaveRankDialog"
        local td=blueCaveRankDialog:new()
        local tabs = {getlocal("blueCave_rankTab1"),getlocal("blueCave_rankTab2")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("blueCave_rankTitle"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
        td:tabClick(0)
    end
    self:requestRankList(showDialog)
end

-- 海底蓝洞
function blueCaveVoApi:showSetTroopDialog(layerNum)
    if self:checkDead() == true then
        G_showTipsDialog(getlocal("blueCave_noTroops3"))
        do return end
    end
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/dockRefit/blueCaveSetTroopDialog"
        local td=blueCaveSetTroopDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("ac_hglx_lb3"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    showDialog()
end

-- 奖励预览
function blueCaveVoApi:showRewardDisplaySD(layerNum,parent,dType)
    require "luascript/script/game/scene/gamedialog/dockRefit/blueCaveRewardDisplaySD"
    local td = blueCaveRewardDisplaySD:new()
    local initData = {layerNum = layerNum, parent = parent, titleStr = getlocal("ac_ryml_tab1"), width = 530, height = 670, dType=dType}
    td:init(initData)
end

-- buff预览
function blueCaveVoApi:showBuffDisplaySD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/dockRefit/blueCaveBuffDisplaySD"
    local td = blueCaveBuffDisplaySD:new()
    local initData = {layerNum = layerNum, parent = parent, titleStr = getlocal("blueCave_funcBtn2"), width = 530, height = 800}
    td:init(initData)
end

-- 当前已选择的buff
function blueCaveVoApi:showOwnBuffSD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/dockRefit/blueCaveOwnBuffSD"
    local td = blueCaveOwnBuffSD:new()
    local initData = {layerNum = layerNum, parent = parent, titleStr = getlocal("blueCave_buffDisplay"), width = 530, height = 670, bkg="TankInforPanel.png", bkgRect=CCRect(130, 50, 1, 1)}
    td:init(initData)
end

-- 选择buff
function blueCaveVoApi:showSelectBuffSD(layerNum,parent,closeCallBack)
    require "luascript/script/game/scene/gamedialog/dockRefit/blueCaveSelectBuffSD"
    local td = blueCaveSelectBuffSD:new()
    local initData = {layerNum = layerNum, noTouch=true, parent = parent, width = G_SW, height = 491, bkg="blueCave_selectBg.png", bkgRect=CCRect(0, 40, 17, 458), closeCallBack=closeCallBack}
    td:init(initData)
end

-- 扫荡
function blueCaveVoApi:showRaidSD(layerNum,parent)
    if self:checkIsRestTime() == true then
        G_showTipsDialog(getlocal("blueCave_noTroops4"))
        do return end
    end
    if self:checkIsSetTroop() == false then
        G_showTipsDialog(getlocal("blueCave_noTroops1"))
        do return end
    end
    if blueCaveVoApi:checkCanRaid() == false then
        do return end
    end
    require "luascript/script/game/scene/gamedialog/dockRefit/blueCaveRaidSD"
    local td = blueCaveRaidSD:new()
    local initData = {layerNum = layerNum, parent = parent, width = G_SW, height = 491, bkg="blueCave_selectBg.png", bkgRect=CCRect(0, 40, 17, 458)}
    td:init(initData)
end

-- 骰子动画
function blueCaveVoApi:showDiceActionSD(layerNum,parent,closeCallBack,diceNum,winFlag,diceNeed)
    require "luascript/script/game/scene/gamedialog/dockRefit/blueCaveDiceActionSD"
    local td = blueCaveDiceActionSD:new()
    local initData = {layerNum = layerNum, parent = parent, width = G_SW, height = 220, closeCallBack = closeCallBack, diceNum = diceNum, winFlag = winFlag, diceNeed = diceNeed}
    td:init(initData)
end

function blueCaveVoApi:getCfg(key)
    if key then
        return blueCaveCfg[key]
    else
        return blueCaveCfg
    end
end

-- 系统开启等级
function blueCaveVoApi:getOpenLv()
    return blueCaveVoApi:getCfg("levelLimit")
end

function blueCaveVoApi:checkOpenLv()
    return playerVoApi:getPlayerLevel() >= self:getOpenLv()
end

function blueCaveVoApi:checkOpen()
    if dockRefitVoApi:checkSwitch() == true and self:checkOpenLv() == true then
        return true
    end
    return false
end

function blueCaveVoApi:getEmemyTroop()
    local bRet = {{},{},{},{},{},{}}
    if self.troopInfo and self.troopInfo.dtroops and self.troopInfo.dtroops.fleetInfo then
        bRet = self.troopInfo.dtroops.fleetInfo
    end
    return bRet
end

function blueCaveVoApi:getMyTroopData()
    local bRet = {}
    if self.troopInfo and self.troopInfo.atroops then
        bRet = self.troopInfo.atroops
    end
    return bRet
end

-- 本轮攻击次数
function blueCaveVoApi:getTurnAttackNum()
    local bRet = 0
    if self.troopInfo and self.troopInfo.att then
        bRet = self.troopInfo.att
    end
    return bRet
end

-- 是否已经死亡
function blueCaveVoApi:checkDead()
    local bRet = false
    if self.troopInfo and self.troopInfo.die == 1 then
        bRet = true
    end
    -- 已经开始闯关，但是没设置部队，说明船已经全死亡了
    if self:getTurnAttackNum() > 0 and self:checkIsSetTroop() == false then
        bRet = true
    end
    return bRet
end

function blueCaveVoApi:getRankList(rankType)
    if rankType == 2 then
        return self.lastRankList or {}
    else
        return self.rankList or {}
    end
end

function blueCaveVoApi:checkNeedRefresh()
    return true
end

function blueCaveVoApi:getCurLevel()
    return self.level or 1
end

-- 本周最大关卡
function blueCaveVoApi:getThisWeekMaxLevel()
    return self.levelMax or 1
end

-- 上一周最大关卡
function blueCaveVoApi:getLastWeekMaxLevel()
    local bRet = 0
    if self.troopInfo and self.troopInfo.max then
        bRet = self.troopInfo.max
    end
    return bRet
end

function blueCaveVoApi:getBuffDescStr(key,posTb)
    local cfg = self:getCfg("buffList")[key]
    local params = {}
    local descType = cfg.bType
    if cfg.bType == 1 then
        params[1] = getlocal("blueCave_buffParam_"..cfg.value1)
    elseif cfg.bType == 2 or cfg.bType == 4 then
        if posTb ~= nil then
            descType = cfg.bType == 2 and 101 or 102
            local str = ""
            for k, v in pairs(posTb) do
                if k ~= 1 then
                    str = str .. getlocal("alliance_join_condition_and")
                end
                str = str .. v
            end
            params[1] = str
        else
            params[1] = cfg.value1
        end
    elseif cfg.bType == 3 then
        params[1] = getlocal("alienArms_ship_name"..cfg.value1)
    end

    if cfg.value2 then
        params[2] = getlocal("property_"..cfg.value2)
    end

    if cfg.value3 then
        params[3] = cfg.value3Type == 1 and (cfg.value3*100).."%%" or cfg.value3
    end

    return getlocal("blueCave_buffDesc_"..descType,params)
end

function blueCaveVoApi:initMyTroops()
    local tmpTroop = self:getMyTroopData()
    local troopType = G_FIGHT_TYPE_blueCave
    if tmpTroop.fleetInfo then
        for k, v in pairs(tmpTroop.fleetInfo) do
            local fleetNum = v[2] or 0
            if tmpTroop.new and tmpTroop.new[k] then
                fleetNum = tmpTroop.new[k] or 0
            end
            fleetNum = tonumber(fleetNum) or 0
            if v and v[1] and fleetNum > 0 then
                local tid=(tonumber(v[1]) or tonumber(RemoveFirstChar(v[1])))
                tankVoApi:setTanksByType(troopType,k,tid,fleetNum)
            else
                tankVoApi:deleteTanksTbByType(troopType,k)
            end
        end
    else
        for i=1,6 do
            tankVoApi:deleteTanksTbByType(troopType,i)
        end
    end

    if tmpTroop.hero then
        for k, v in pairs(tmpTroop.hero) do
            heroVoApi:setTroopsByPos(k,v,troopType)
        end
    else
        for i=1,6 do
            heroVoApi:deletTroopsByPos(i,troopType)
        end
    end

    if tmpTroop.heroList then
        heroVoApi:setHeroListForDisplay(troopType,tmpTroop.heroList)
    end

    if tmpTroop.equip then
        superEquipVoApi:setBattleEquip(troopType,tmpTroop.equip)
    else
        superEquipVoApi:setBattleEquip(troopType,nil)
    end

    if tmpTroop.plane then
        planeVoApi:setBattleEquip(troopType,tmpTroop.plane)
    else
        planeVoApi:setBattleEquip(troopType,nil)
    end

    if tmpTroop.sequipSkill then
        redEquipVoApi:setBattleEquipSkill(troopType,tmpTroop.sequipSkill)
    else
        redEquipVoApi:setBattleEquipSkill(troopType,nil)
    end

    if tmpTroop.aitroops then
        AITroopsFleetVoApi:setAITroopsByType(troopType, tmpTroop.aitroops)
    else
        AITroopsFleetVoApi:setAITroopsByType(troopType, {0,0,0,0,0,0})
    end

    GF_setTroops(troopType, tmpTroop)

    if tmpTroop.airship == nil then
        warAirShipTroopsVoApi:setAirShipId(troopType, nil)
    end

    if tmpTroop.mecha == nil then
        mechaTroopsVoApi:setMechaId(troopType, nil)
    end
end

-- 是否已经设置过部队
function blueCaveVoApi:checkIsSetTroop()
    local fleet = tankVoApi:getTanksTbByType(G_FIGHT_TYPE_blueCave)
    for k, v in pairs(fleet) do
        if v[1] and v[2] and v[2] > 0 then
            return true
        end
    end
    return false
end

function blueCaveVoApi:getBuffData(key)
    if self.buffList then
        if key then
            return self.buffList[key] or {}
        else
            return self.buffList or {}
        end
    end
end

-- 获取可选择buff关卡的层数列表
function blueCaveVoApi:getBuffFloorList()
    local bRet = {}
    local cfg = self:getCfg("levelList")
    for k, v in pairs(cfg) do
        if v.attrPool then
            table.insert(bRet, v.floor)
        end
    end
    return bRet
end

function blueCaveVoApi:checkShowSelectBuff()
    local bl = self:getBuffData("bl") or {}
    local cl = self:getBuffData("cl") or {}
    if #bl > #cl then
        return true
    end
    return false
end

function blueCaveVoApi:getHistoryLevelMax()
    return self.historyLevelMax or 1
end

function blueCaveVoApi:checkCanRaid()
    if self:checkDead() == true then
        return false
    end
    local limit = self:getCfg("sdLimit")
    if self:getHistoryLevelMax() > limit and self:getCurLevel() <= limit then
        return true
    else
        return false
    end
end

function blueCaveVoApi:getResetNum()
    local bRet = 0
    if self.resetNum then
        bRet = self.resetNum
    end
    return bRet
end

function blueCaveVoApi:getBuyResetNum()
    local bRet = 0
    if self.buyResetNum then
        bRet = self.buyResetNum
    end
    return bRet
end

function blueCaveVoApi:getBuyTimesCostGems()
    local maxBuyTimes = self:getCfg("buyLimit")[playerVoApi:getVipLevel()+1]
    local buyTimes = self:getBuyResetNum()
    if buyTimes >= maxBuyTimes then
        return -1
    end
    return self:getCfg("cost")[buyTimes+1]
end

function blueCaveVoApi:getBuffRandPos(buffKey,idx)
    local cfg = self:getCfg("buffList")[buffKey]
    if cfg.bType == 2 or cfg.bType == 4 then
        local bs = self:getBuffData("bs")
        if bs and bs["s"..idx] then
            local bRet = bs["s"..idx]
            local function sortFunc(a,b)
                return a<b
            end
            table.sort(bRet,sortFunc)
            return bRet
        end
    end
end

function blueCaveVoApi:resetTroopFleetLine()
    self.fleedLine = {1,2,3,4,5,6}
end

function blueCaveVoApi:getTroopFleetLine()
    return self.fleedLine
end

function blueCaveVoApi:exchangeTroopFleetLine(id1,id2)
    local tmp = self.fleedLine[id1]
    self.fleedLine[id1] = self.fleedLine[id2]
    self.fleedLine[id2] = tmp
end

function blueCaveVoApi:getLeftResetNum()
    local bRet = (self:getCfg("weekFree")-1) - self:getResetNum()
    if bRet < 0 then
        bRet = 0
    end
    return bRet
end

function blueCaveVoApi:getBuffIconSp(buffKey)
    local cfg = self:getCfg("buffList")[buffKey]
    local pic = "blueCave_buffIcon_"
    if cfg.value2 then
        pic = pic .. cfg.value2
    else
        pic = pic .. "troopNum"
    end
    local iconSp = CCSprite:createWithSpriteFrameName(pic..".png")

    if cfg.icon then
        local micPic
        if cfg.icon < 5 then
            micPic = "aum_suitIcon_"..cfg.icon..".png"
        else
            micPic = "blueCave_buffIcon_type"..cfg.icon..".png"
        end
        G_addSp(iconSp, ccp(G_getW(iconSp)+3, -2), micPic, {noTouch=true, anchorCcp=ccp(1, 0), childNum=1})
    end

    return iconSp
end

function blueCaveVoApi:checkBuildTipEveryWeek()
    local time = G_getCache("blueCave_enterEuildSaveTime")
    if time and time ~= "" then
        time = tonumber(time)
        if time and G_getWeekDay(time,base.serverTime,true) == true then
            return false
        end
    end
    return true
end

function blueCaveVoApi:initSelectBuffMap()
    local buffList = self:getBuffData("bl")
    -- local selectIdxList = self:getBuffData("cl")
    self.selectBuffMap = {}
    for k, v in pairs(buffList) do
        for kk, vv in pairs(v) do
            self.selectBuffMap[vv] = 1
        end
    end
end

function blueCaveVoApi:getShowBuffLeftNum(buffKey)
    local cfg = self:getCfg("buffShowList")[buffKey]
    local leftNum = cfg.maxNum
    for k, v in pairs(cfg.buffs) do
        if self.selectBuffMap and self.selectBuffMap[v] == 1 then
            leftNum = leftNum - 1
        end
    end
    return leftNum, cfg.maxNum
end

-- 是否为休战期
function blueCaveVoApi:checkIsRestTime()
    if G_getFormatWeekDay(base.serverTime) == 1 then 
        local zeroTime = G_getWeeTs(base.serverTime)
        local time = base.serverTime - zeroTime
        local hours = math.floor(time / 3600)
        if hours >= 5 and hours < 6 then
            return true
        end
    end
    return false
end