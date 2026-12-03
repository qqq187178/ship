acJjryVoApi = {}

function acJjryVoApi:getAcVo()
    local vo = activityVoApi:getActivityVo("jjry")
    self.vo = vo
    return vo
end

function acJjryVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acJjryVoApi:showRewardDialog(params)  --排行榜奖励预览
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRankRewardDialog"
    local td = acFtyxRankRewardDialog:new()
    local initData = {
        layerNum = params.layerNum,
        titleStr = getlocal("ac_ftyx_preview_title"),
        noTouch = true,
        type = "jjry"
    }
    td:init(initData)
end

function acJjryVoApi:showRecordDialog(params)   --抽奖记录
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxRecordSD"
    local td = acFtyxRecordSD:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = getlocal("ac_ftyx_lottery_record_title"),
        noTouch = true,
        type = "jjry"
    }
    td:init(initData)
end

function acJjryVoApi:showDrawLuckyDialog(params) --瓜分钻石弹板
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
        dataTb = params.dataTb,
        type = "jjry"
    }
    td:init(initData)
end

function acJjryVoApi:showDrawResultDialog(params) --抽奖结果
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
        type = "jjry",
    }
    td:init(initData)
end

function acJjryVoApi:showDrawRewardDialog(params) --抽奖奖励预览
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFtyxDrawRewardDialog"
    local td = acFtyxDrawRewardDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = getlocal("ac_ftyx_preview_title"),
        noTouch = true,
        type = "jjry"
    }   
    td:init(initData)
end

-- 是否是领奖时间
function acJjryVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acJjryVoApi:isOpen()
    return  activityVoApi:isStart(self.vo)
end

function acJjryVoApi:isShow()
    local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) and vo.acCfg.levelLimit and playerVoApi:getPlayerLevel()>=vo.acCfg.levelLimit then
        return true
    end
end

function acJjryVoApi:clearAll()
    self.vo = nil
end

function acJjryVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end

-- 1免费 2未购买 3领取 4已经领取
function acJjryVoApi:checkGiftState(giftTb)
    local vo = self:getAcVo()
    if vo.zg[giftTb.gfId] ~= nil then 
        if giftTb.limit and vo.zg[giftTb.gfId][3] >= giftTb.limit then
            return 4
        elseif vo.zg[giftTb.gfId][2] > vo.zg[giftTb.gfId][3] then
            return 3
        elseif vo.zg[giftTb.gfId][2] == vo.zg[giftTb.gfId][3] then
            return 2
        end
    else
        if giftTb.rechargeCN > 0 then
            return 2
        else
            return 1
        end
    end
end

-- 是否有可领奖的
function acJjryVoApi:canReward()

    local vo = self:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        return false
    end
    
    local able = false
    local extraAble = self:extraCanReward()  --进度奖励
    if extraAble then
        able = true
    end

    local taskAble = self:getTaskRedPoint()   --任务奖励
    if taskAble then
        able = true
    end

    local giftAble = self:giftCanReward()     --直购红点
    if giftAble then
        able = true
    end

    local giftAble2 = self:giftCanReward2()     --直购2红点
    if giftAble2 then
        able = true
    end

    local giftBoxAble = self:getGiftBoxCanReward() --宝箱登录奖励红点
    if giftBoxAble then
        able = true
    end

    return able 
end

--进度奖励红点
function acJjryVoApi:extraCanReward()
    local able = false
    local cur,max = acJjryVoApi:getDrawProRewardNum()
    if cur >= max then      --进度奖励
        able = true
    end
    return able
end

--直购礼包红点
function acJjryVoApi:giftCanReward()
    local able = false
    local vo = self:getAcVo()
    local num = SizeOfTable(vo.acCfg.giftList)
    local sub = 0
    for i= 1,num do
        local nums = self:getGiftInformation(i)
        if nums ~= nil and nums > 0 then 
            able = true
            sub = sub + nums
        end
    end
    return able,sub
end

function acJjryVoApi:resetGiftPoint()
    for k, v in pairs(self.vo.acCfg.giftList) do
        local able = false
        for _k,_v in pairs(v) do
            local state = self:checkGiftState(_v)
            if state == 3 then
                able = true
            end
        end
        if not able then
            self:setGiftInformation(k, 0)
        end
    end
    for k, v in pairs(self.vo.acCfg.gift2List) do
        local state = self:checkGiftState(v)
        if state ~= 3 then
            acJjryVoApi:setGiftInformation(k, 0,1)
        end
    end
end

function acJjryVoApi:getGiftBoxCanReward()
    local able = false
    for k, v in pairs(self.vo.acCfg.gift2List) do
        for i=1,3 do
            local state = self:getBoxGiftState(k,i)
            if state == 2 then
                able = true
            end
        end
    end
    return able 
end

function acJjryVoApi:giftCanReward2()
    local able = false
    local vo = self:getAcVo()
    local num = SizeOfTable(vo.acCfg.gift2List)
    local sub = 0
    for i= 1,num do
        local nums = self:getGiftInformation(i,1)
        if nums ~= nil and nums > 0 then 
            able = true
            sub = sub + nums
        end
    end
    return able,sub
end


-- 抽奖
function acJjryVoApi:jjryLottery(idx, callback,errorCallBack)
    local function ftyxLotteryCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jjry then
            self:updateData(sData.data.jjry)
            if callback then
                callback(sData.data.jjry.report)
            end
        else
            if errorCallBack then
                errorCallBack()
            end
        end

    end
    socketHelper:jjry_lottery(idx, ftyxLotteryCallBack)
end

function acJjryVoApi:getGiftList(giftTb)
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

function acJjryVoApi:sortGiftList(giftTb)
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
function acJjryVoApi:getLotteryReport(callBack)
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
    socketHelper:jjry_lotteryreport(ftyxLotteryreportCallBack)
end

--领取进度奖励
function acJjryVoApi:getExtrareward(callBack)
    local function ftyxExtrarewardCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jjry then
            self:updateData(sData.data.jjry)
            if callBack then
                callBack(sData.data.jjry.reward)
            end
        end
    end
    socketHelper:jjry_extrareward(ftyxExtrarewardCallBack)
end


--幸运记录
function acJjryVoApi:getLucyReport(callBack)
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
    socketHelper:jjry_luckyreport(ftyxLucyreportCallBack)
end

--任务奖励
function acJjryVoApi:getTaskReward(idx,callBack)
    local function ftyxTaskRewardCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.jjry then
            self:updateData(sData.data.jjry)
            if callBack then
                callBack(sData.data.jjry.reward)
            end
        end
    end
    socketHelper:jjry_task(idx,ftyxTaskRewardCallBack)
end

--奖励预览
function acJjryVoApi:getRewardPreViewData()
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

--宝箱奖励预览
function acJjryVoApi:getBoxRewardPreViewData(tabIndex)
    local tab = {}
    local cfg = self.vo.acCfg.gift2List[tabIndex]
    local arr = {
        [1] = cfg.r,
        [2] = cfg.r1,
        [3] =cfg.r2,
        [4] =cfg.r3,
    }
    for i = 1,4 do
        tab[i] = arr[i]
    end
    return tab
end
--拆分服务端幸运图标道具
function acJjryVoApi:splitLuckyData(data)
    local temp = {}
    if not data then
        return temp
    end
    for key, value in pairs(data) do
        for i = 1,value do
            temp[#temp + 1] = key
        end
    end
    return temp
end

--把幸运图标和道具分开
function acJjryVoApi:splitItemReward(data)
    local tempData = {}
    for key, value in pairs(data) do
        if key ~= "jjry" and  key ~= "u"then  --u 钻石
            tempData[key] = value
        end
    end
    return tempData
end

function acJjryVoApi:getTaskPro(idx)
    local maxPro = 0
    local curPro = 0
    local vo = self:getAcVo()
    curPro = vo.task[idx][1]
    maxPro = vo.acCfg.taskList[idx].value
    return curPro,maxPro
end

function acJjryVoApi:getLuckyListData(report)
    local luckyList = {}
    for key, value in pairs(report) do
        if value[3] then
            luckyList[#luckyList + 1] = value[3]
        end
    end
    return luckyList
end

function acJjryVoApi:getLuckyData(report)
    local luckyList
    if report[3] then
        return report[3]
    end
    return luckyList
end

--获取道具奖励列表
function acJjryVoApi:getRewardListData(report)
    local rewardList = {}
    for key, value in pairs(report) do
        if value[1] then
            rewardList[#rewardList + 1] = value[1]
        end
    end
    return rewardList
end

--进度奖励的 当前抽奖进度和可领奖的进度
function acJjryVoApi:getDrawProRewardNum()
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
function acJjryVoApi:getDrawPostNum(type)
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
function acJjryVoApi:getGiftDataById(giftId)
    local vo = self:getAcVo()
    if vo.zg and vo.zg[giftId] then
         return vo.zg[giftId]
    end
end

function acJjryVoApi:setGiftInformation(index, giftNums,type)
    local sign = "jjry" 
    if type == 1 then           --宝箱直购
        sign = "jjry_box"
    end
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() -- 玩家uid
    local key = zoneId .. "@" .. uid .. "@" .. sign .. "@" .. index
    CCUserDefault:sharedUserDefault():setStringForKey(key, giftNums)
    CCUserDefault:sharedUserDefault():flush()
end

function acJjryVoApi:getGiftInformation(index,type)
    local sign = "jjry" 
    if type == 1 then               --宝箱直购
        sign = "jjry_box"
    end
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() -- 玩家uid
    local key = zoneId .. "@" .. uid .. "@" .. sign .. "@" .. index
    local giftNums = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if giftNums ~= nil and giftNums ~= "" then
        return tonumber(giftNums)
    end
end

function acJjryVoApi:getLuckyGroup()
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

function acJjryVoApi:showJjryMainDialog(layerNum, closeCallback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJjryDialog"
    local acTitle = getlocal("ac_jjry_jjyx_title")
    local openDialog=acJjryDialog:new(closeCallback)
    local tabTb ={}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end

function acJjryVoApi:showJjryDrawDialog(layerNum, closeCallback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJjryDrawDialog"
    local acTitle = getlocal("ac_jjry_jjyx_title")  
    local openDialog=acJjryDrawDialog:new(closeCallback)
    local tabTb ={}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end

function acJjryVoApi:showJjryGiftDialog(layerNum, closeCallback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJjryGiftDialog"
    local acTitle = getlocal("ac_jjry_gift_title")
    local openDialog=acJjryGiftDialog:new(closeCallback)
    local tabTb ={}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end

function acJjryVoApi:showJjryTaskDialog(layerNum, closeCallback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJjryTaskDialog"
    local acTitle = getlocal("ac_jjry_task_title")
    local openDialog=acJjryTaskDialog:new(closeCallback)
    local tabTb ={}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end

function acJjryVoApi:showJjryRankDialog(layerNum, closeCallback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJjryRankDialog"
    local acTitle = getlocal("ac_jjry_btn_rank")
    local openDialog=acJjryRankDialog:new(closeCallback)
    local tabTb ={}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
    sceneGame:addChild(vd,layerNum)
end

function acJjryVoApi:showJjryBoxDialog(params) --宝箱弹板
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJjryBoxDialog"
    local td = acJjryBoxDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = "",
        bkg = "BlackBg.png",
        noTouch = false,
        isUseAmi = true,
        closeUseAmi = true,
        type = "jjry",
    }
    td:init(initData)
end

function acJjryVoApi:showJjryRewardDialog(params) --宝箱奖励预览
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJjryBoxRewardDialog"
    local td = acJjryBoxRewardDialog:new()
    local initData = {
        layerNum = params.layerNum + 10,
        titleStr = getlocal("ac_ftyx_preview_title"),
        noTouch = true,
        dataTb = params.dataTb,
        type = "jjry",
    }
    td:init(initData)
end

function acJjryVoApi:getTaskRedByKey(tkey)
    local able = false
    local cfg = self.vo.acCfg.taskList[tkey]
    for key, value in pairs(cfg) do
        local state = self:getTaskState(tkey,value.index)
        if state == 2 then
            able = true
        end
    end
    return able
end

function acJjryVoApi:getTaskRedPoint()
    local able = false
    if self.vo then
        for k,v in pairs(self.vo.acCfg.taskList) do
            for key, value in pairs(v) do
                local state = self:getTaskState(k,value.index)
                if state == 2 then
                    able = true
                end
            end
        end
    end   
    return able
end


--任务状态 1未完成 2 已完成未领取 3已领取
function acJjryVoApi:getTaskState(tab,id)
    local vo = self:getAcVo()
    if not vo.task then 
        return 1
    end
    local cfg =  vo.acCfg.taskList[tab]
    if not cfg then
        return 1
    end
    local max = cfg[id].value
    local cur = vo.task[tab][id][1]
    local pro = vo.task[tab][id][2]
    if pro > 0 then
        return 3
    end
    if cur < max then
        return 1
    else
        return 2
    end
end

--获得任务数据
function acJjryVoApi:getTaskData(tab)
    local temp = {}
    local data = G_clone(self.vo.acCfg.taskList[tab])
    for key, value in pairs(data) do
        temp[value.index] = value
        local state = self:getTaskState(tab,value.index)
        if state == 1 then
            temp[value.index].sort = 200
        elseif state == 2 then
            temp[value.index].sort = 300
        elseif state == 3 then
            temp[value.index].sort = 100
        end
    end
    table.sort(temp,function(t1,t2)
        if t1.sort > t2.sort then
            return t1.sort > t2.sort
        elseif t1.sort == t2.sort then
            return t1.index < t2.index
        end
    end)
    return temp
end

function acJjryVoApi:getGiftRMB(giftTb)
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

--1未完成 2已完成未领取 3已领取
function acJjryVoApi:getBoxGiftState(tab,idx)
    if not self.vo.dr then
        return 1
    end
    local num = 0
    local cfg = self.vo.acCfg.gift2List[tab]
    if self.vo.dg and self.vo.dg[tab] then
        num = self.vo.dg[tab]
    end
    
    if num < cfg.unlock then   --未解锁
        return 1
    end

    local srd = self.vo.dr[tab]
    if srd and srd["r" .. idx] and srd["r" .. idx] >= 0 then    --已领取
        return 3
    end
   
    local cDay = self.vo.dn[tab]            --当前登录了几天
    local mDay = cfg.loginDays[idx]         --需要登录几天
    if cDay < mDay then
        return 1
    else
        return 2
    end
end

--目前固定三个
function acJjryVoApi:getBoxNum()
    return 3
end




