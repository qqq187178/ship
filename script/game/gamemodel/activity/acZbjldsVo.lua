-- 配件精炼 活动vo
acZbjldsVo = activityVo:new()

function acZbjldsVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

--这里更新活动数据
function acZbjldsVo:updateSpecialData(data)

    if data.cfg then 
        self.cfg = data.cfg --版本号
        require "luascript/script/config/gameconfig/zbjldsCfg"
        self._activeCfg = zbjldsCfg["cfg"..self.cfg]
        self.acCfg = self._activeCfg
    end

    -- if data._activeCfg then
    --     require "luascript/script/config/gameconfig/zbjldsCfg"
    --     self._activeCfg = zbjldsCfg["cfg"..self.cfg]
    --     self.acCfg = self._activeCfg
    -- end

    if data.ranklist then --排行榜
        self.ranklist = data.ranklist
    end

    if data.log then --活动日志
        self.log = data.log --活动日志
    end

    if data.r1 then ---领取表示 是具体的排名1-10
        self.r1 = data.r1
    end
    if data.v then ---精炼次数
        self.v = data.v
    end
    if data.n then --进度奖励领取
        self.n = data.n
    end

    if data.selfrank then
        self.myRank = data.selfrank
    end

    if data.selfTimes then
        self.selfTimes = data.selfTimes
    end

    if data.rwdNum then
        self.rankRewardFlag = data.rwdNum
    end

    -- eventDispatcher:dispatchEvent("jlds.tip.change") --配件界面刷新下
end

--算一下红点标志
function acZbjldsVo:showFlicker()
    if self._activeCfg then 
        --次数奖励
        local _, flag1 = self:getRewardData()
        local numFlag = 0 -- 1代表第一个页签有 2代表第二个页签有 3代表两个页签都有 0都没有
        local flag2 = false
        local _____, acStage = self:getLeftTime()
        if acStage == 2 then --领奖期才显示排行榜红点
            if self.ranklist then
                --排行奖励
                local __, ___, _status = self:getRankData()
                if _status == 4 then --上榜并且可以领取
                    flag2 = true
                end
            elseif self.rankRewardFlag and self.rankRewardFlag > 0 then
                flag2 = true
            end
        end
        if flag1 == true and flag2 == false then
            numFlag = 1
        end
        if flag1 == false and flag2 == true then
            numFlag = 2
        end
        if flag1 == true and flag2 == true then
            numFlag = 3
        end
        return (flag1 or flag2), numFlag
    end
    return false
end

--获取进度奖励
function acZbjldsVo:getRewardData()
    local haveReward = false --是否有奖励可以领取？
    local curNum = self.v or 0 -- 精炼次数
    local n = self.n or {} --领取状态
    local sMap = {}
    if next(n) then
        for _, value in pairs(n) do
            sMap[value] = true
        end
    end

    local arr1 = {} --可以领取
    local arr2 = {} --前往
    local arr3 = {} --已经领取
    local scher = G_clone(self._activeCfg.scher)
    for id, info in ipairs(scher) do
        info.rewardList = FormatItem(info.r, nil, true)
        local status = 2 --领取状态 领取:1 前往: 2 已领取: 3
        if curNum < info.num then --不满足条件，不可领取
            status = 2
            table.insert(arr2, info)
        else --满足条件
            if sMap[id] then --已经领取
                status = 3
                table.insert(arr3, info)
            else --可以领取
                status = 1
                haveReward = true
                table.insert(arr1, info)
            end
        end
        info.status = status
        info.id = id
        info.curNum = curNum
    end

    local retArr = {}
    for _, info in ipairs(arr1) do
         table.insert(retArr, info)
    end
    for _, info in ipairs(arr2) do
         table.insert(retArr, info)
    end
    for _, info in ipairs(arr3) do
         table.insert(retArr, info)
    end

    return retArr, haveReward
end

--获取排行榜奖励配置
function acZbjldsVo:getRankr()
    local rankr = G_clone(self._activeCfg.rankr)
    for _, info in ipairs(rankr) do
        info.rewardList = FormatItem(info.r, nil, true)
    end
    return rankr
end

--获取排行奖励
function acZbjldsVo:getRankData()
    local ranklist = self.ranklist or {} --服务器数据
    local myRank = -1 --我自己的排名
    local myRewardList = nil --我自己的排名奖励
    local curNum = self.v or 0 ---精炼次数
    local r1 = self.r1 or -1 ---领取表示 是具体的排名1-10
    --处理排行榜
    if next(ranklist) then 
        ranklist = G_clone(ranklist)
        local rankr = G_clone(self._activeCfg.rankr)
        local rankMap = {} --排名id - 奖励
        for _, info in ipairs(rankr) do
            for __, rankId in pairs(info.rank) do
                rankMap[rankId] = info.r
            end
        end
        --自己的uid
        local uid = playerVoApi:getUid()
        --排名和奖励对应上 顺带找到自己的排名
        for rankId, info in ipairs(ranklist) do
            local reInfo = rankMap[rankId]
            info.rewardList = FormatItem(reInfo, nil, true)
            local sUid= info[1]
            if uid == sUid then
                myRank = rankId
            end
        end
        if myRank ~= -1 then --我自己上榜了
            myRewardList = FormatItem(rankMap[myRank], nil, true)
        end
    end

    local time = self._activeCfg.time --排行榜上榜需求
    --按钮的状态
    local status = nil
    if r1 > -1 then --已经领取过
        status = 5 --已经领取了
    else --没有领取过
        if curNum < time then --没有达到上榜次数
            status = 2 --没有达到上榜要求
        else --达到上榜条件
            if myRank == -1 then
                status = 3 --达成上榜条件但是没有上榜
            else
                status = 4 --上榜了 可以领取
            end
        end
    end

    --自己的信息计算
    local ret = {}
    ret.myRank = myRank --排名
    ret.v = curNum ---精炼次数
    ret.rewardList = myRewardList --奖励
    ret.name = playerVoApi:getPlayerName()
    ret.needNum = time
    local _, acStage = self:getLeftTime()
    return ranklist, ret, status, acStage
end

--获取日志
function acZbjldsVo:getLog()
    return (self.log or {})
end

--倒计时
function acZbjldsVo:getLeftTime()
    local starTime = self.st
    local endTime = self.et
    --1天领奖期
    local oneDay = 86400
    local eT = endTime - oneDay --活动期结束时间
    local timeStr = nil
    local status = 1 -- 1活动中， 2领奖中
    local leftTime = 0
    if base.serverTime < eT then --活动中
        leftTime = eT - base.serverTime
    else --领奖期
        leftTime = self.et - base.serverTime
        status = 2
    end
    local str = getlocal("ac_zbjlds_status_time"..status,{GetTimeStrForFleetSlot(leftTime)})
    if leftTime < 0 then
        str = ""
    end
    return str, status  
end

--退出活动页面清理一下 清理下数据
function acZbjldsVo:clear()
    self.log = nil
end

--配件里的信息
function acZbjldsVo:getUpData()
    local range = self._activeCfg.range
    local v = self.v or 0 ---精炼次数
    local curIdx = 1
    for idx, info in ipairs(range) do
        if v <= info.time then
            curIdx = idx
            break
        end
    end
    if curIdx > SizeOfTable(range) then
        curIdx = SizeOfTable(range)
    end
    local item = G_clone( range[curIdx] )
    item.showNum = v - math.floor( v / item.num) *  item.num
    item.leftNum = item.num - item.showNum --剩余多少次必然升级
    return item
end

function acZbjldsVo:getMyRank()
    return self.myRank or -1, self.selfTimes or 0
end