acFtyxVoApi = {}

function acFtyxVoApi:getAcVo()
    return activityVoApi:getActivityVo("ftyx")
end

function acFtyxVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

-- 判断某类直购礼包是不是有可以领取的奖励
function acFtyxVoApi:checkHasGiftR(giftGroup)
    local hasR = false
    local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) == true and vo.acCfg then
        local zgInfo = vo.zg
        local gList = vo.acCfg.giftList[giftGroup]

        for k, v in pairs(gList) do
            local gid = v.gfId
            if zgInfo and zgInfo[gid] then
                if zgInfo[gid][2] > 0 and zgInfo[gid][2] > zgInfo[gid][3] then
                    hasR = true
                    do break end
                end
            end
        end
    end
    return hasR
end

function acFtyxVoApi:showRewardDialog(params)  --排行榜奖励预览
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
    local td = acFtyxRankRewardDialog:new()
    local initData = {
        layerNum = params.layerNum,
        titleStr = getlocal("ac_ftyx_preview_title"),
        noTouch = true
    }
    td:init(initData)
end

function acFtyxVoApi:showRecordDialog(params)   --抽奖记录
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRecordSD"
    local td = acFtyxRecordSD:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = getlocal("ac_ftyx_lottery_record_title"),
        noTouch = true
    }
    td:init(initData)
end

function acFtyxVoApi:showDrawLuckyDialog(params) --瓜分钻石弹板
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxDrawLuckyDialog"
    local td = acFtyxDrawLuckyDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = "",
        bkg = "BlackBg.png",
        noTouch = false,
        isUseAmi = true,
        closeUseAmi = true,
        closeCallBack = params.closeCallBack,
        dataTb = params.dataTb
    }
    td:init(initData)
end

function acFtyxVoApi:showDrawResultDialog(params) --抽奖结果
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxDrawResultDialog"
    local td = acFtyxDrawResultDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = "",
        noTouch = false,
        isUseAmi = true,
        closeUseAmi = true,
        bkg = "BlackBg.png",
        dataTb = params.dataTb,
        closeCallBack = params.closeCallBack,
    }
    td:init(initData)
end

function acFtyxVoApi:showDrawRewardDialog(params) --抽奖奖励预览
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxDrawRewardDialog"
    local td = acFtyxDrawRewardDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = getlocal("ac_ftyx_preview_title"),
        noTouch = true
    }
    td:init(initData)
end

-- 是否是领奖时间
function acFtyxVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acFtyxVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end

-- 1免费 2未购买 3领取
function acFtyxVoApi:checkGiftState(giftTb)
    local vo = self:getAcVo()
    if giftTb.rechargeCN > 0 then
        if vo.zg[giftTb.gfId] ~= nil and vo.zg[giftTb.gfId][2] >
            vo.zg[giftTb.gfId][3] then
            return 3
        else
            return 2
        end
    else
        return 1
    end
end

function acFtyxVoApi:getGiftRMB(giftTb)
    local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil, true)
    local moneyNum = RMBTb[giftTb.rechargeCN].rmb
    local payCfg = G_getPayCfg("platCfgStoreCfg")
    if G_isZhCN() == false then
        moneyNum = G_getMoney_new(giftTb.rechargeGER)
    end
    local mType = payCfg.moneyType[GetMoneyName()]
    local costStr = getlocal("ac_dybjj_lb1", {moneyNum, mType})
    return costStr
end

-- 是否有可领奖的
function acFtyxVoApi:canReward()
    local able = false
    local extraAble = self:extraCanReward()
    if extraAble then
        able = true
    end
    local taskAble = self:taskCanReward()
    if taskAble then
        able = true
    end
    local giftAble = self:giftCanReward()
    if giftAble then
        able = true
    end
    return able 
end

--进度奖励红点
function acFtyxVoApi:extraCanReward()
    local able = false
    local cur,max = acFtyxVoApi:getDrawProRewardNum()
    if cur >= max then      --进度奖励
        able = true
    end
    return able
end

--任务奖励红点
function acFtyxVoApi:taskCanReward()
    local sub = 0
    local able = false
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.taskList) do
        local state = self:getTaskState(value.index)
        if state == 2 then
            able = true
            sub = sub + 1
        end
    end
    return able,sub
end

--直购礼包红点
function acFtyxVoApi:giftCanReward()
    local able = false
    local vo = self:getAcVo()
    local num = SizeOfTable(vo.acCfg.giftList)
    local sub = 0
    for i= 1,num do
        -- local nums = self:getGiftInformation(i)
        -- if nums ~= nil and nums > 0 then 
        --     able = true
        --     sub = sub + nums
        -- end

        local hasR = self:checkHasGiftR(i)
        if hasR == true then
            able = true
            do break end
        end
    end
    return able,sub
end

-- 比拼任务请求
function acFtyxVoApi:getFtyxData(callback)
    local function ftyxRefreshCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.ftyx then
            self:updateData(sData.data.ftyx)
            if callback then
                callback()
            end
        end
    end
    socketHelper:ftyx_refresh(ftyxRefreshCallBack)
end

function acFtyxVoApi:getFtyxRankData(callback)
    local function ftyxRanklinstCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.ftyx then
            self:updateData(sData.data.ftyx)
            if callback then
                callback()
            end
        end
    end
    socketHelper:ftyx_ranklist(ftyxRanklinstCallBack)
end

--飞艇重生
function acFtyxVoApi:getRebirthData(airShipId,callback)
    local function ftyxRebirthCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.ftyx then
            self:updateData(sData.data.ftyx)
            if callback then
                callback(sData.data.ftyx.reward)
            end
        end
    end
    socketHelper:ftyx_rebirth(airShipId,ftyxRebirthCallBack)
end

--是已经重生飞艇
function acFtyxVoApi:checkFtrebirth()
    local able = false
    local vo = self:getAcVo()
    if vo.aid or vo.r == 1 then
        able = true
    end
    return able
end


-- 抽奖
function acFtyxVoApi:ftyxLottery(idx, callback,errorCallBack)
    local function ftyxLotteryCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.ftyx then
            self:updateData(sData.data.ftyx)
            if callback then
                callback(sData.data.ftyx.report)
            end
        else
            if errorCallBack then
                errorCallBack()
            end
        end

    end
    socketHelper:ftyx_lottery(idx, ftyxLotteryCallBack)
end

function acFtyxVoApi:getGiftList(giftTb)
    local vo = self:getAcVo()
    local giftTbnew = {}
    for k, v in pairs(giftTb) do
        if v.limit == nil then
            -- 插入
            table.insert(giftTbnew, v)
        else
            if vo.zg[v.gfId] == nil then
                -- 插入
                table.insert(giftTbnew, v)
            else
                if vo.zg[v.gfId][3] < v.limit then
                    -- 插入
                    table.insert(giftTbnew, v)
                end
            end
        end
    end
    if next(giftTbnew) == nil then
        local size = SizeOfTable(giftTb)
        if size > 0 then
            local tempData = G_clone(giftTb[size])
            tempData.shouxin = 1 --全买完展示最后一个
            table.insert(giftTbnew, giftTb[size])
        end
    end
    return giftTbnew
end

function acFtyxVoApi:sortGiftList(giftTb)
    local vo = self:getAcVo()
    local tb = {}
    for k, v in pairs(giftTb) do
        local state = self:checkGiftState(v)
        if state == 1 then
            v.giftIndex = v.giftIndex + 10
        elseif state == 2 then
            v.giftIndex = v.giftIndex + 1000
        elseif state == 3 then
            v.giftIndex = v.giftIndex + 100
        end
        table.insert(tb, v)
    end

    local function sortFun(a, b)
        return a.giftIndex < b.giftIndex
    end
    table.sort(tb, sortFun)
    return tb
end

--抽奖记录
function acFtyxVoApi:getLotteryReport(callBack)
    local function ftyxLotteryreportCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.report then
            local showTb = G_clone(sData.data.report)
            local function sortfunction(a,b) --按时间排序
               return a[1]>b[1]
            end

           table.sort(showTb, sortfunction)
            if callBack then
                callBack(showTb)
            end
        end
    end
    socketHelper:ftyx_lotteryreport(ftyxLotteryreportCallBack)
end

--领取进度奖励
function acFtyxVoApi:getExtrareward(callBack)
    local function ftyxExtrarewardCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.ftyx then
            self:updateData(sData.data.ftyx)
            if callBack then
                callBack(sData.data.ftyx.reward)
            end
        end
    end
    socketHelper:ftyx_extrareward(ftyxExtrarewardCallBack)
end


--幸运记录
function acFtyxVoApi:getLucyReport(callBack)
    local function ftyxLucyreportCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.report then
            local showTb = G_clone(sData.data.report)
            local function sortfunction(a,b) --按时间排序
               return a[6]>b[6]
            end

           table.sort(showTb, sortfunction)
            if callBack then
                callBack(showTb)
            end
        end
    end
    socketHelper:ftyx_luckyreport(ftyxLucyreportCallBack)
end

--任务奖励
function acFtyxVoApi:getTaskReward(idx,callBack)
    local function ftyxTaskRewardCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.ftyx then
            self:updateData(sData.data.ftyx)
            if callBack then
                callBack(sData.data.ftyx.reward)
            end
        end
    end
    socketHelper:ftyx_task(idx,ftyxTaskRewardCallBack)
end

--奖励预览
function acFtyxVoApi:getRewardPreViewData()
    local tab = {}
    local vo = self:getAcVo()
    local arr = {
        [1] = vo.acCfg.progressReward,
        [2] = vo.acCfg.drawPool,
        [3] = vo.acCfg.luckyList,
    }
    for i = 1,3 do
        tab[i] = arr[i]
    end
    return tab
end
--拆分服务端幸运图标道具
function acFtyxVoApi:splitLuckyData(data)
    local temp = {}
    for key, value in pairs(data) do
        for i = 1,value do
            temp[#temp + 1] = key
        end
    end
    return temp
end

--把幸运图标和道具分开
function acFtyxVoApi:splitItemReward(data)
    local tempData = {}
    for key, value in pairs(data) do
        if key ~= "ftyx" and  key ~= "u"then  --u 钻石
            tempData[key] = value
        end
    end
    return tempData
end

function acFtyxVoApi:getTaskPro(idx)
    local maxPro = 0
    local curPro = 0
    local vo = self:getAcVo()
    curPro = vo.task[idx][1]
    maxPro = vo.acCfg.taskList[idx].value
    return curPro,maxPro
end

function acFtyxVoApi:getLuckyListData(report)
    local luckyList = {}
    for key, value in pairs(report) do
        if value[3] then
            luckyList[#luckyList + 1] = value[3]
        end
    end
    return luckyList
end

function acFtyxVoApi:getLuckyData(report)
    local luckyList
    if report[3] then
        return report[3]
    end
    return luckyList
end

--获取道具奖励列表
function acFtyxVoApi:getRewardListData(report)
    local rewardList = {}
    for key, value in pairs(report) do
        if value[1] then
            rewardList[#rewardList + 1] = value[1]
        end
    end
    return rewardList
end

--任务状态 1未完成 2 已完成未领取 3已领取
function acFtyxVoApi:getTaskState(id)
    local vo = self:getAcVo()
    if not vo.task then 
        return 1
    end
    local max = vo.acCfg.taskList[id].value
    local cur = vo.task[id][1]
    local pro = vo.task[id][2]
    if pro > 0 then
        return 3
    end
    if cur < max then
        return 1
    else
        return 2
    end
end


--进度奖励的 当前抽奖进度和可领奖的进度
function acFtyxVoApi:getDrawProRewardNum()
    local cur = 0
    local max = 0 
    local vo = self:getAcVo()
    if vo and vo.p then
        cur = vo.p / vo.acCfg.drawScore 
        if vo.e > 0 then
            cur = (vo.p - vo.e * vo.acCfg.progressScore) /  vo.acCfg.drawScore
        end
        max = vo.acCfg.progressScore / vo.acCfg.drawScore
    end
    return cur,max
end

--获取抽奖需要的道具数量
function acFtyxVoApi:getDrawPostNum(type)
    local one = 1
    local ten = 10 
    local vo = self:getAcVo()
    if vo and vo.acCfg then
        one = vo.acCfg.cost
        ten = vo.acCfg.mulcost
    end
    if type == 1 then
        return one
    elseif type == 10 then
        return ten
    end
end

--获取礼包购买信息
function acFtyxVoApi:getGiftDataById(giftId)
    local vo = self:getAcVo()
    if vo.zg and vo.zg[giftId] then
         return vo.zg[giftId]
    end
end

function acFtyxVoApi:setGiftInformation(index, giftNums)
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() -- 玩家uid
    local key = zoneId .. "@" .. uid .. "@" .. "ftyx" .. "@" .. index
    CCUserDefault:sharedUserDefault():setStringForKey(key, giftNums)
    CCUserDefault:sharedUserDefault():flush()
end

function acFtyxVoApi:getGiftInformation(index)
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() -- 玩家uid
    local key = zoneId .. "@" .. uid .. "@" .. "ftyx" .. "@" .. index
    local giftNums = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if giftNums ~= nil and giftNums ~= "" then
        return tonumber(giftNums)
    end
end

function acFtyxVoApi:getLuckyGroup()
    local temp = {}
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.luckyList) do
        if not temp[value.showRank] then
            temp[value.showRank] = {}
        end
        temp[value.showRank][#temp[value.showRank] + 1] = value
    end
    return temp
end

--飞艇重生过的奖励储存到本地
function acFtyxVoApi:setRebirthRewardList(tab)
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() -- 玩家uid
    local key = "ftyx_rebirthreward_" .. zoneId .. uid 
    local str = G_Json.encode(tab)
    G_setCache(key,str)
end

function acFtyxVoApi:getRebirthRewardList()
    local sData
    local uid = playerVoApi:getUid() -- 玩家uid
    local zoneId = base.curZoneID -- 服id
    local key = "ftyx_rebirthreward_" .. zoneId .. uid 
    local responseStr = G_getCache(key)
    if responseStr and responseStr~="" then
        sData=G_Json.decode(responseStr)
    end
    return sData
end




