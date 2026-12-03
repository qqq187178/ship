-- 花花僵尸 （坦克合成争霸）
acHhjsVoApi = {
    totalp = 0, --全服总击杀
    rankList = {}, --排行信息
    maxk = 0, --全服历史最高击杀
    myselfRank = {}, --自己的排行信息
    -- 以上废弃

    -- 以下是改版新增数据
    newRankData = {}, -- 新的排行数据
    newTaskData = {}, -- 新的任务数据
    syncData = {}, -- 存储单局的游戏数据，用来传给后端
    rewardData = {}, -- 存储单局游戏中获得的奖励，最后结算的时候展示
    rewardBoxNum = {} -- 存储单局游戏中获得的宝箱数量
}

function acHhjsVoApi:getVo()
    if not self.vo then
        self.vo = activityVoApi:getActivityVo("hhjs")
    end
    return self.vo
end

function acHhjsVoApi:getAcVo()
    return self:getVo()
end

function acHhjsVoApi:getCfg(key)
    local vo = self:getVo()
    if vo and vo.acCfg then
        if key then
            return vo.acCfg[key]
        else
            return vo.acCfg
        end
    end
    return nil
end

function acHhjsVoApi:getVersion()
    local vo = self:getVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acHhjsVoApi:canReward()
    local vo = self:getVo()
    if (not vo) or (not vo.acCfg) then
        return false
    end

    -- if self:isTotalRewardCanGet() == 1 then
    --     return true
    -- end

    return false
end

function acHhjsVoApi:updateSpecialData(data)
    local vo = self:getVo()
    if vo then
        vo:updateSpecialData(data)
    end
end

function acHhjsVoApi:updateData(data)
    if not data or not next(data) then
        do return end
    end

    if data.totalp then
        self.totalp = data.totalp
    end

    if data.ranklist then
        self.rankList = data.ranklist

        local maxk = 0
        local uid = playerVoApi:getUid()
        for k, v in pairs(self.rankList) do
            for m, p in pairs(v) do
                if tonumber(p[2]) == uid then
                    local my = G_clone(p)
                    my[5] = m
                    self.myselfRank[k] = my
                    if k ~= 2 then
                        do break end
                    end
                end
                if k == 2 and tonumber(p[4]) > maxk then
                    maxk = tonumber(p[4])
                end
            end
        end

        self.maxk = maxk
    end

    if data.hhjs and data.hhjs.task then
        self.newTaskData = data.hhjs.task
    end
end

function acHhjsVoApi:sendRequest(cmd, args, callback, errorCallback)
    socketHelper:sendReq(string.format("active.hhjs.%s", cmd), args, function (fn, data)
        local ret, sData = base:checkServerData(data)
        if ret then

            if cmd == "use" then
                self:resetRewardData()
                self:resetSyncData()
                self:resetRewardBoxNum()
            end

            if sData.data and sData.data.hhjs then
                self:updateSpecialData(sData.data.hhjs)
            end
            self:updateData(sData.data)
            if sData.data and sData.data.reward then
                FormatItem2(sData.data.reward,true,true)
            end
            if callback and type(callback) == "function" then
                if cmd == "gameover" then
                    callback(sData.data.reward)
                else
                    callback()
                end
            end
        else
            if errorCallback and type(errorCallback) == "function" then
                errorCallback()
            end
        end
    end)
end

function acHhjsVoApi:getHeart()
    local vo = self:getVo()
    if vo and vo.heart then
        if vo.heartSt and vo.heartSt > 0 and base.serverTime > vo.heartSt then
            local recoveryTime = self:getCfg().tl[2]
            local heart = vo.heart + math.floor((base.serverTime - vo.heartSt) / recoveryTime)
            if heart >= self:getCfg().tl[1] then
                heart = self:getCfg().tl[1]
                vo.heartSt = 0
            end

            --重置恢复时间
            if vo.heart < heart then
                if vo.heartSt > 0 then
                    vo.heartSt = vo.heartSt + (heart - vo.heart) * recoveryTime
                end
            end

            vo.heart = heart

            return heart
        end

        return vo.heart
    end

    return 0
end

function acHhjsVoApi:getHeartRecoveryLeftTime()
    local vo = self:getVo()
    if vo and vo.heartSt then
        return vo.heartSt + self:getCfg().tl[2] - base.serverTime
    end
    return 0
end

function acHhjsVoApi:getProp()
    local vo = self:getVo()
    if vo and vo.a1 then
        return vo.a1
    end
    return 0
end

--0 可以使用， 1 道具数量不足， 2 道具使用次数已达上限
function acHhjsVoApi:isPropCanUse()
    local vo = self:getVo()
    local pUseNum = 0
    if vo and vo.pUseNum then
        pUseNum = vo.pUseNum
    end
    if pUseNum >= self:getCfg().use then
        return 2
    end
    local propNum = self:getProp()
    if propNum == 0 then
        return 1
    end
    return 0
end

function acHhjsVoApi:isHeartCanBuy()
    local heart = self:getHeart()
    if heart >= self:getCfg().tl[1] then
        return false
    end
    return true
end

function acHhjsVoApi:getHeartBuyCost()
    local vo = self:getVo()
    if not vo then
        return 99999999999
    end

    if vo.buyTs and vo.buyTs > 0 and not G_isToday(vo.buyTs) then
        vo.buyTs = base.serverTime
        vo.hBuyNum = 0
    end

    local bn = (vo.hBuyNum or 0)
    local gm = self:getCfg().gm
    local cost = gm[bn + 1] or gm[#gm]

    return cost
end

--全服击杀进度阶段进度
function acHhjsVoApi:isTotalRewardCanGet()
    do return 0,0,0 end
    local vo = self:getVo()
    local jd = vo.jd or 0
    if jd >= #self:getCfg().jd then
        return 2, 1
    end

    local curjd = self:getCfg().jd[jd] or {num = 0}
    local nextjd = self:getCfg().jd[jd + 1]

    local per = (self.totalp - curjd.num) / (nextjd.num - curjd.num)
    if per >= 1 then
        return 1, 1
    end
    return 0, per, nextjd.num
end

function acHhjsVoApi:getRank(rid)
    return self.rankList[rid] or {}
end

function acHhjsVoApi:getRankReward(rid, rank)
    for k, v in pairs(self:getCfg()[string.format("rank%d", rid)]) do
        if rank >= v.num[1] and rank <= v.num[2] then
            return FormatItem(v.reward, nil, true)
        end
    end
end

function acHhjsVoApi:getServerMaxKill()
    local bRet = 0
    local vo = self:getVo()
    if vo and vo.max then
        bRet = vo.max
    end
    return bRet
end

function acHhjsVoApi:getMyRank(rid)
    local score = 0
    local vo = self:getVo()
    if rid == 1 then --单日积分榜
        if not G_isToday(vo.hBuyTs) then
            vo.dm = {}
        end
        if vo.dm and next(vo.dm) then
            for k, v in pairs(vo.dm or {}) do
                score = score + tonumber(v)
            end
        end
    elseif rid == 2 then --历史最高击杀榜
        score = vo.max or 0
    elseif rid == 3 then --终极击杀榜
        local addycost = 0
        if vo.dmx and next(vo.dmx) then
            for k, v in pairs(vo.dmx) do
                addycost = addycost + v
            end    
        end
        score = (vo.max or 0) * 10 + addycost + (vo.uc or 0)
    end

    if not self.myselfRank[rid] then
        self.myselfRank[rid] = {base.curZoneID, playerVoApi:getUid(), playerVoApi:getPlayerName(), score, 0}
    end
    local str = ""
    if score >= self:getCfg().need[rid] then
        local rankcfg = self:getCfg()[string.format("rank%d", rid)]
        str = rankcfg[#rankcfg].num[2]
        str = str .. "+"
    else
        str = getlocal("dimensionalWar_out_of_rank")
    end

    self.myselfRank[rid][4] = score
    self.myselfRank[rid][6] = str

    return self.myselfRank[rid]
end

function acHhjsVoApi:main(layerNum)
    local vo = self:getVo()
    if not vo then
        return
    end
    if self:isEnd() == true then
        G_showTipsDialog(getlocal("acOver"))
        do return end
    end

    if playerVoApi:getPlayerLevel() < self:getCfg("levelLimit") then
        G_showTipsDialog(getlocal("tactical_lvNotEnought", {self:getCfg("levelLimit")}))
        do return end
    end

    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHhjsDialog"
        local td=acHhjsDialog:new()
        local titleStr = getlocal("activity_hhjs_title")
        if vo and vo.acCfg and vo.acCfg.version > 1 then
            titleStr = getlocal("activity_hhjs_title_v"..vo.acCfg.version)
        end
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, titleStr, true, layerNum, nil, nil, 1)
        sceneGame:addChild(dialog, layerNum)
    end

    local function requestCallBack( ... )
        showDialog()
    end
    
    self:sendRequest("get", {}, requestCallBack)
end

function acHhjsVoApi:showRankdRewardSD(layerNum,rankType)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhjsRankRewardSD"
    local td=acHhjsRankRewardSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("ac_ryml_tab1"), width = 540, height = 650, rankType=rankType}
    td:init(params)
end

function acHhjsVoApi:showRankDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhjsRankDialog"
    local td=acHhjsRankDialog:new()
    local tabStr = {getlocal("acHhjs_rank1"),getlocal("acHhjs_rank2"),getlocal("acHhjs_rank3")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("acHhjs_rank"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function acHhjsVoApi:showTaskDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhjsTaskDialog"
    local td=acHhjsTaskDialog:new()
    local tabStr = {getlocal("activity_ganenjiehuikui_eveTask"),getlocal("ac_yjxd_task_tab_2")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("acHhjs_task"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function acHhjsVoApi:showKillTruckDialog(layerNum)
    G_requireLua("game/gamemodel/killTruck/killTruckVoApi")
    killTruckVoApi:setCfg(self:getCfg().floor)
    killTruckVoApi:main(layerNum)
end

function acHhjsVoApi:addActivieIcon()
    spriteController:addPlist("public/activeCommonImage4.plist")
    spriteController:addTexture("public/activeCommonImage4.png")
end
function acHhjsVoApi:removeActivieIcon()
    spriteController:removePlist("public/activeCommonImage4.plist")
    spriteController:removeTexture("public/activeCommonImage4.png")
end

function acHhjsVoApi:getTimeStr()
    local vo = self:getVo()
    if vo then
        return getlocal("activityCountdown") .. ":"..G_formatActiveDate(vo.et - base.serverTime)
    end
    return ""
end

function acHhjsVoApi:isEnd()
    local vo = self:getVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

-- 是否是领奖时间
function acHhjsVoApi:acIsStop()
    local vo = self:getVo()
    if vo and base.serverTime < (vo.et) then
        return false
    end
    return true
end

function acHhjsVoApi:setNewRankData(rType,data)
    self.newRankData[rType] = data
end

function acHhjsVoApi:getNewRankData(rType)
    return self.newRankData[rType]
end

function acHhjsVoApi:getNewRankList(rType)
    local bRet = {}
    if self:getNewRankData(rType) then
        bRet = self:getNewRankData(rType).ranklist
    end
    return bRet
end

-- 击败波数 分数
function acHhjsVoApi:getMyNewRankScore(rType)
    local bRet = 0
    if self:getNewRankData(rType) then
        bRet = self:getNewRankData(rType).selfscore
    end
    return bRet
end

-- 当前我的排名
function acHhjsVoApi:getMyNewRank(rType)
    local bRet = 0
    if self:getNewRankData(rType) then
        bRet = self:getNewRankData(rType).selfrank
    end
    return bRet
end

function acHhjsVoApi:getMyNewRankStr(rType)
    local rank = self:getMyNewRank(rType)
    if rank < 0 then
        rank = getlocal("dimensionalWar_out_of_rank")
    end
    return rank
end

-- 昨日我的排名
function acHhjsVoApi:getMyNewRankLastDay(rType)
    local bRet = 0
    if self:getNewRankData(rType) then
        bRet = self:getNewRankData(rType).yesrank
    end
    return bRet
end

function acHhjsVoApi:getMyNewRankLastDayStr(rType)
    local rank = self:getMyNewRankLastDay(rType)
    if rank == -1 then
        rank = getlocal("dimensionalWar_out_of_rank")
    elseif rank == -2 then
        rank = getlocal("email_zanwu")
    end
    return rank
end

-- 排行榜奖励预览
function acHhjsVoApi:getNewRankRewardCfg(rType)
    local cfg = self:getCfg()
    return cfg["rank"..rType]
end

function acHhjsVoApi:getTaskCfg(tType,idx)
    local cfg = self:getCfg()
    if idx then
        return cfg.taskList[tType][idx]
    else
        return cfg.taskList[tType]
    end
end

function acHhjsVoApi:getTaskShowList(tType)
    local list = self:getTaskCfg(tType)
    local bRet = G_clone(list)
    local map = {1,0,2}
    local function sortAsc(a, b)
        local aStatus = self:getTaskStatus(tType,a.index)
        local bStatus = self:getTaskStatus(tType,b.index)
        if aStatus==bStatus then
            return a.index<b.index
        else
            return map[aStatus+1]>map[bStatus+1]
        end
    end
    table.sort(bRet,sortAsc)
    return bRet
end

function acHhjsVoApi:getTaskDescStr(tType,idx)
    local cfg = self:getTaskCfg(tType,idx)
    local key = "acHhjs_taskDesc_"..cfg.task
    local str = getlocal(key,{cfg.value1,cfg.value2,self:getTaskCurValue(tType,idx)})
    return str
end

function acHhjsVoApi:getTaskCurValue(tType,idx)
    local bRet = 0
    if self.newTaskData and self.newTaskData[tType] and self.newTaskData[tType][idx] then
        bRet = self.newTaskData[tType][idx][1]
    end
    return bRet
end

-- 0：未完成 1：已领取 2：可领取
function acHhjsVoApi:getTaskStatus(tType,idx)
    local bRet = 0
    if self.newTaskData and self.newTaskData[tType] and self.newTaskData[tType][idx] then
        bRet = self.newTaskData[tType][idx][2]
    end
    if bRet == 0 then
        local cfg = self:getTaskCfg(tType,idx)
        if self:getTaskCurValue(tType,idx) >= cfg.value1 then
            bRet = 2
        end
    end
    return bRet
end

-- 任务是否有可领取奖励的
function acHhjsVoApi:checkTaskCanReward(tType)
    local bRet = false
    local function checkReward(t)
        local cfg = self:getTaskCfg(t)
        for k,v in pairs(cfg) do
            if self:getTaskStatus(t,v.index) == 2 then
                return true
            end
        end
        return false
    end
    if tType then
        bRet = checkReward(tType)
    else
        for k=1,2,1 do
            if checkReward(k) == true then
                bRet = true
            end
        end
    end
    return bRet
end

-- 获取游戏奖励预览数据
function acHhjsVoApi:getGameRewardPool()
    local cfg = self:getCfg()
    local tb = {}
    for k = 1, 3, 1 do
        local r = FormatItem(cfg["rp"..k],nil,true)
        for kk, vv in pairs(r) do
            table.insert(tb, vv)
        end
    end
    return tb
end

function acHhjsVoApi:resetSyncData()
    self.syncData = {}
    self.syncData.task = { o = {}, h = {} }
-- local task={
--     o={ -- 单回合击杀敌人详细
--         t1={ -- t1代表第1回合
--             {
--                 "1":1, -- 血量为"1"的击杀1个
--                 "2":1,
--             },
--             {
--                 1,
--                 1,
--             },
--         },
--         t2={
--             {
--                 "1":1, -- 血量为"1"的击杀1个
--                 "2":2,
--             },
--             {
--                 1,
--                 2,
--             },
--         },
--     }, -- 单回合最多击杀10个人
--     h={ -- 合成x次y级及以上战舰s
--         "2":10,
--         "3":20,
--     },
-- }
end

-- killTarget:被击杀

function acHhjsVoApi:updateSyncData(killTarget, composeTarget)
    local turn = killTruckVoApi:getFloor()

    if self.syncData.task.o["t"..turn] == nil then
        self.syncData.task.o["t"..turn] = { {}, {0, 0} }
    end
    if killTarget then
        local bloodKey = tostring(killTarget:getMaxHp())
        if self.syncData.task.o["t"..turn][1][bloodKey] == nil then
            self.syncData.task.o["t"..turn][1][bloodKey] = 0
        end
        self.syncData.task.o["t"..turn][1][bloodKey] = self.syncData.task.o["t"..turn][1][bloodKey] + 1
        self.syncData.task.o["t"..turn][2][killTarget:getType()] = self.syncData.task.o["t"..turn][2][killTarget:getType()] + 1
    end
    if composeTarget then
        local key = tostring(composeTarget:getKind())
        if self.syncData.task.h[key] == nil then
            self.syncData.task.h[key] = 0
        end
        self.syncData.task.h[key] = self.syncData.task.h[key] + 1
    end
end

function acHhjsVoApi:getSyncData()
    return self.syncData
end

function acHhjsVoApi:resetRewardData()
    self.rewardData = {}
end

function acHhjsVoApi:updateRewardData(reward)
    -- local tmp = FormatItem(reward)
    -- for k,v in pairs(tmp) do
    --     table.insert(self.rewardData, v)
    -- end
    for k, v in pairs(reward) do
        if self.rewardData[k] == nil then
            self.rewardData[k] = {}
        end
        for kk, vv in pairs(v) do
            if self.rewardData[k][kk] == nil then
                self.rewardData[k][kk] = 0
            end
            self.rewardData[k][kk] = self.rewardData[k][kk] + vv
        end
    end
end

function acHhjsVoApi:getRewardData()
    return self.rewardData
end

-- 多少回合同步一次数据
function acHhjsVoApi:getSyncDataTurnNum()
    local cfg = self:getCfg()
    return cfg.transTurns
end

-- 获取敌人掉落的宝箱key
function acHhjsVoApi:getEnemyRewardBox(floor, kind)
    local cfg = self:getCfg().floor[floor]
    if cfg then
        return cfg.dropPool[kind]
    end
end

-- 重置宝箱数量
function acHhjsVoApi:resetRewardBoxNum()
    self.rewardBoxNum = {}
end

function acHhjsVoApi:updateRewardBoxNum(key)
    if self.rewardBoxNum[key] == nil then
        self.rewardBoxNum[key] = 0
    end
    self.rewardBoxNum[key] = self.rewardBoxNum[key] + 1
end

function acHhjsVoApi:getRewardBoxNum(key)
    return self.rewardBoxNum[key] or 0
end

function acHhjsVoApi:getRankNeed(rType)
    local cfg = self:getCfg()
    return cfg.need[rType]
end

function acHhjsVoApi:getRankParams(idx)
    local cfg = self:getCfg()
    return cfg.rankValue[idx]
end

-- 请求排行榜数据
function acHhjsVoApi:requestGetRankList(callBack,rType)
    self.newRankData = {}
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data then
                self:setNewRankData(rType,sData.data)
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:hhjs_rankList(requestCallBack,rType)
end

-- 任务领奖
function acHhjsVoApi:requestTaskReward(callBack,id1,id2)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.hhjs then
                self:updateSpecialData(sData.data.hhjs)
                self:updateData(sData.data)
                local reward = sData.data.hhjs.reward
                if reward then
                    FormatItem2(reward, true, true)
                end
            end
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:hhjs_taskReward(requestCallBack,id1,id2)
end

-- 给后端发送游戏数据
function acHhjsVoApi:requestRandOver(callBack, isOver)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:resetSyncData()
            if sData.data.hhjs then
                self:updateSpecialData(sData.data.hhjs)
                self:updateData(sData.data)
            end
            if sData.data.reward then
                self:updateRewardData(sData.data.reward)
            end
            if callBack then
                callBack()
            end
        else
            -- 如果接口返回异常，则直接显示结算界面
            local function confirm()
                if isOver == true and callBack ~= nil then
                    callBack()
                else
                    eventDispatcher:dispatchEvent("killtruck.refresh", {action = "showResult"})
                end
            end
            if sData and sData.ret == -33004 then -- 活动已过期
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("acHhjs_acEndPrompt1"),nil,99,nil,confirm)
            elseif sData and sData.ret == -1 then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("acHhjs_acEndPrompt2"),nil,99,nil,confirm)
            end
        end
    end
    socketHelper:hhjs_randOver(requestCallBack,self:getSyncData().task,isOver)
end

function acHhjsVoApi:clearAll()
    self.totalp = 0
    self.rankList = {}
    self.maxk = 0
    self.myselfRank = {}
    self.vo = nil

    self.newRankData = {}
    self.newTaskData = {}
    self.syncData = {}
    self.rewardData = {}
    self.rewardBoxNum = {}
end
