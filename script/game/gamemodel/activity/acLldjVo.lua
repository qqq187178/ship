acLldjVo = activityVo:new()

function acLldjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/lldjCfg"
    return nc
end

--这里更新活动数据
function acLldjVo:updateSpecialData(data)
    -- dump(data, "data ==> ", 10)
    if data.cfg then
        self.cfg = data.cfg --配置表的子配置的序号
        --配置表
        self._activeCfg = lldjCfg[data.cfg] --具体用的配置表
    end
    -- dump(data, "self._activeCfg ===> ", 10)

    if data.servers then --开服列表
        self.servers = data.servers
    end
end

--获取主题配置
function acLldjVo:getThemeCfg()
    return G_clone(self._activeCfg.ti), G_clone(self._activeCfg.yl)
end

--兑换商店的配置
function acLldjVo:getShopData()
    local sy = self.sy or {} --服务器信息
    local qbuy = self.qbuy or {} --直购礼包购买的次数 这里拼上了b需要解析
    local qb = self.qb or {}
    local win = self.win or 0 --累计连胜次数
    local r = self.r or {} -- 三个积分榜的最终排名
    local sp = G_clone(self._activeCfg.sp) 
    local uid = playerVoApi:getUid()
    for key, info in ipairs(sp) do
        local sInfo = sy["i" .. key] or 0 --已经购买的次数
        info.surplus = info.max - sInfo --剩余购买次数
        info.haveBuy = sInfo --已经购买的次数
        local status = 1 --0 不满足条件, 1 满足条件
        if info.rank and info.rank>0 then --有限制条件
            status = 0
            local myRank=self:getMaxRank()
            if myRank and myRank <= info.rank then
                status = 1
            end
        end
        info.status = status
    end

    return sp
end

function acLldjVo:getMyRank(idx)
    local curRank=self.r[ idx ]
    curRank=curRank==0 and 9999999 or curRank
    return curRank
end

function acLldjVo:getMyScore(idx)
    return self.sc[ idx ]
end

function acLldjVo:getMaxRank(idx)
    local ababrank = self.r or {0,0,0} --积分排行榜
    local maxRank = 9999999
    for k, v in ipairs(ababrank) do 
        if v>0 then
            maxRank=math.min(v, maxRank)
        end
    end
    return maxRank
end


function acLldjVo:refreshData(data)
    -- dump(data, "data ==> " , 100)

    local tinfo = data.tinfo --部队信息
    if tinfo then 


    end

    local info = data.info --一些信息
    if info then 
        if info.tep then -- 三个主题强度
            self.tep = info.tep 
        end        
        if info.te then -- 主题顺序
            self.te = info.te 
        end
        if info.sc then --每个主题历练的积分
            self.sc = info.sc
        end
        if info.tkp then --任务的积分 两个主题的
            self.tkp = info.tkp
        end
        if info.tkr then --任务奖励 两个主题的
            self.tkr = info.tkr
        end
        if info.tk then --  任务信息 两个主题的
            self.tk = info.tk
        end

        if info.sy then --兑换商店
            self.sy = info.sy
        end

        if info.qbuy then --直购礼包购买的次数 这里拼上了b需要解析
            self.qbuy = info.qbuy
        end

        if info.win then --累计连胜次数
            self.win = info.win
        end

        if info.r then --三个积分榜的最终排名
            self.r = info.r
        end

        if info.si then --定制商城不分主题。永远是当前主题。跨主题就清除了。
            self.si = info.si
        end
        if info.qb then --每个主题购买特惠礼包的次数 。
            self.qb = info.qb
        end

        if info.match then --匹配的玩家
            self.match = info.match
        end
        if info.mc then --匹配的次数
            self.mc = info.mc
        end
        if info.buy then --每个主题购买的体力值
            self.buy = info.buy
        end
        if info.sp then --标志是否充值过
            self.sp = info.sp
        end
        if info.zgr then -- 特惠礼包购买后待领取
            self.zgr = info.zgr
        end   
    end

    if data.tinfo then  --部队信息
        self.tinfo = data.tinfo
        self:formatTroops(self.tinfo)
    end

    if data.point then --任务分数
        self.point = data.point
    end

    if data.energycd then --体力cd 和异星怪兽算法一致
        self.energycd = data.energycd
    end

    if data.energy then --挑战次数  类似体力
        self.energy = data.energy
    end

    -- print("结束时间???? "  .. tostring(self.et) )
end

--根据主题获取图片名字 
function acLldjVo:getThemeById(themeId)
    if themeId < 0 then return {} end
    local item =  self._activeCfg.ti[themeId]
    local key = nil
    if #item.id == 1 then 
        key = item.id[1]
    else 
        key = item.id[1] .. "_" .. item.id[2]
    end
    local pic = "acLldj_main_icon" .. key .. ".png"
    local pic2 = "acLldj_select_icon" .. key .. ".png"
    local nameKey = "lldj_theme_name_" .. key
    local takeKey = "lldj_theme_name_" .. key
    if #item.id > 1 then 
        nameKey = "lldj_theme_name_1_2"
        takeKey = "lldj_theme_name_1_2"
    end

    local desKey = "lldj_select_des_" .. key

    local ret = {}
    ret.pic = pic
    ret.pic2 = pic2
    ret.nameKey = nameKey --主题图标上显示的名字
    ret.takeKey = takeKey --
    ret.desKey = desKey --选择界面的描述
    ret.themeKey = key
    return ret
end


--获取匹配玩家
function acLldjVo:getMatch()
    local r = self.r or {}
    local passTime = self:getPassTime()
    local te = self.te or {} --顺序
    local themeId = 3 --第三个主题
    if passTime < 2 * 24 * 60 * 60 then --1-2天
        themeId = te[1] 
    elseif passTime < 4 * 24 * 60 * 60 then  --3-4天 
        themeId = te[2] 
    else 
        themeId = 3
    end

    local tkr = self.tkr or {} --任务奖励id  两个主题的
    local taskId = tkr[themeId] or 0
    local buffInfo = self:getJdById(taskId)

    local buy = self.buy or {}
    --匹配到的人 ，匹配的次数， 最大匹配次数
    local mcLimit = {}
            mcLimit.mc = self.mc or 0
            mcLimit.hyp = self._activeCfg.hyp --换一批次数（每日）
            mcLimit.atz = self._activeCfg.atz --单次购买挑战次数
            mcLimit.gm = self._activeCfg.gm --购买挑战次数上限

            if mcLimit.gm==-1 then
                mcLimit.gm=9999999
            end
            mcLimit.tz = self._activeCfg.tz --初始挑战次数
            mcLimit.energy = self.energy or 0  --挑战次数 
            mcLimit.buy = buy[themeId] or 0 --当前主题体力
            mcLimit.mtz = self._activeCfg.mtz --购买挑战次数价格
            mcLimit.r = r[themeId] or -1 --排名
            mcLimit.themeId = themeId --主题
            mcLimit.themePic = self:getThemeById(themeId).pic
            mcLimit.buffInfo = buffInfo
    return (self.match or {}), mcLimit
end
--战报数据
function acLldjVo:refreshReportData(reportData)
    if reportData then 
        if reportData.list then 
            self.reportList = reportData.list --战报列表
        end
    end
end

--获取战报列表
function acLldjVo:getReportList()
    return self.reportList or {}
end

--排行榜奖励预览
function acLldjVo:getPreviewCfg()
    if self._activeCfg then 
        local info = {}
        info.pmr = G_clone(self._activeCfg.pmr) 
        info.pre = G_clone(self._activeCfg.pre)  --竞技场排行榜奖励
        return info
    end
end

--特惠礼包是否关闭
function acLldjVo:superIsClose()
    local passTime = self:getPassTime()
    if passTime > 6 * 24 * 60 * 60 then  --3-4天 
        return true
    end
end

--获取任务信息
function acLldjVo:getTaskInfo()
    local haveRed = false --是否有红点
    local ret = nil
    if self._activeCfg then 
        local xx,isEnd = acLldjVoApi:getSysLeftTime()
        local taskId = 3 --任务id :1 :1-2天任务,2:3-4天任务，3：任务
        local passTime = self:getPassTime()
        if passTime < 2 * 24 * 60 * 60 then 
            taskId = 1
        elseif passTime < 4 * 24 * 60 * 60 then  --3-4天 
            taskId = 2
        end
        local te = self.te or {} --顺序
        local tk = self.tk or {} --  任务信息 两个主题的
        local rw = G_clone( self._activeCfg.rw )
        local taskCfg = nil
        local sTaskInfo = nil --服务器关于任务的信息
        local currentId = te[taskId] or 1 --当前主题id
 
        taskCfg = rw[currentId]
        sTaskInfo = tk[currentId] or {}

        local taskList = {}
        --计算任务
        for key, subArr in pairs(taskCfg) do
            local haveNum = sTaskInfo[key][1] or 0 --当前进度
            --找到当前做到的任务
            local subTaskId = sTaskInfo[key][2]+1--完成到了第几个任务
            local curTaskId = subTaskId
            local count = haveNum --剩余的次数
            local totalNum = subArr[#subArr].num --最后一个原始数据记录的是总数
            local item = G_clone(subArr[subTaskId] or subArr[subTaskId-1])            

            local status = 0 --按钮状态: 0:前往, 1：未完成,2:已完成
            if haveNum >= totalNum then 
                status = 2 --已完成
                count = totalNum
            else 
                status = isEnd==true and 1 or 0
            end
            item.status = status
            item.key = key
            item.count = count --当前完成次数的要显示出来的
            item.totalTaskNum = #subArr --总任务数量
            item.curTaskId = curTaskId --当前做的任务id
            table.insert(taskList, item)
        end

        --领取过的置底
        table.sort( taskList, function(aaa, bbb) 
            return aaa.status < bbb.status
        end)

        local taskListCopy = G_clone(taskList) --这个专门用来找推荐任务用
        table.sort( taskListCopy, function(aaa, bbb) 
            if aaa.xj == bbb.xj then 
                --星级相同、积分多的排前面
                return aaa.point > bbb.point
            else --星级最大排前面去
                return aaa.xj > bbb.xj
            end
        end)

        local recommendKey = nil
-- 推荐任务，先判断任务星级，同星级的判断积分，积分多的优先置顶推荐
        for key, item in ipairs(taskListCopy) do
            if item.status ~= 2 then --没领取
                recommendKey = item.key
                break
            end
        end
        if not recommendKey then --如果全都完成了
            recommendKey = taskListCopy[1].key
        end

        --推荐任务
        local recommend = nil
        for i = #taskList, 1, -1 do
            local info = taskList[i]
            if info.key == recommendKey then 
                recommend = info
                table.remove(taskList, i)
                break
            end
        end

        --进度奖励
        local tkp = self.tkp or {} --积分
        local tkr = self.tkr or {} --任务奖励id  两个主题的
        local jd = G_clone( self._activeCfg.jd )
        local point = tkp[currentId] or 0
        local jdCfg = jd[currentId]
        local maxGetId = tkr[currentId] or 0 --当前领取到的奖励id, 0代表一个没有领

        local unlockMax = 0 --最大解锁的key
        --算一下进度的领取状态
        for key, jdInfo in ipairs(jdCfg) do
            local status = 0 --0没完成， 1已经完成 2已经领取
            if point >= jdInfo.mb then 
                if maxGetId >= key then --已经领取
                    status = 2
                else 
                    status = 1
                    haveRed = true
                end
                unlockMax = key
            end
            jdInfo.status = status
        end

        local percent = 0
        if unlockMax == 0 then --一个都没解锁

        elseif unlockMax == 6 then --解锁到最后一个
            percent = 100
        else 
            local unlockMaxItem = jdCfg[unlockMax]
            local nextUnlockItem = jdCfg[unlockMax + 1]

            local baseNum = nextUnlockItem.mb - unlockMaxItem.mb
            local leftScore = point - unlockMaxItem.mb --计算剩余分数

            --算进度条进度
            local tmpNum = unlockMax - 1
            if tmpNum < 0 then 
                tmpNum = 0
            end
            percent = (tmpNum * 0.2 + 0.2 * leftScore / baseNum) * 100

        end


        ret = {}
        ret.taskList = taskList
        ret.recommend = recommend
        ret.jdInfo = jdCfg
        ret.percent = percent
        ret.unlockMax = unlockMax
        ret.point = point
        ret.isEnd = isEnd
        if isEnd then 
            haveRed = false
        end
    end
    self.haveRed = haveRed
    return ret    
end

function acLldjVo:getHaveRed()
    self:getTaskInfo()
    return self.haveRed
end

--获取AB榜中自己信息信息
function acLldjVo:getABMyInfo()
    local info = {}
    info.sc = G_clone((self.sc or {})) 
    info.tep = G_clone((self.tep or {}))  -- 三个主题强度
    return info
end

--获取主题信息
function acLldjVo:getTheme()
    return self.te or {}
end

--获取活动结束时间
function acLldjVo:getStEt()
    local time = {}
    time.st = self.st or 0
    time.et = self.et or 0
    return time
end

--获取部队信息
function acLldjVo:getTinfo()
    return self.tinfo or {}
end

--任务界面倒计时
-- 1-2天时文本显示“更新倒计时{1d 23:59:59}”；
-- 3-4天时文本显示“结束倒计时{1d 23:59:59}”；
-- 5-7天时，显示“活动已结束，无法获得积分
function acLldjVo:getTaskLeftTime()
    local st = G_getWeeTs(self.st) 
    local passTime =self:getPassTime()
    local endTime = -1 --结束的时间
    local timeTitle = ""
    local onDayTime = 24 * 60 * 60
    if passTime < 2 * onDayTime then --1-2天
        endTime = st + 2 * onDayTime 
        timeTitle = getlocal("lldj_task_leftTime1")
    elseif passTime < 4 * onDayTime then --3-4天
        timeTitle = getlocal("lldj_task_leftTime2")
        endTime = st + 4 * onDayTime
    else --5-7天时
        endTime = -1
        timeTitle = getlocal("lldj_task_taskEnd")
    end
    local timeStr = nil
    if endTime > -1 then 
        local leftTime = endTime - base.serverTime 
        if leftTime < 0 then 
            leftTime = 0
        end
        timeStr =  G_formatActiveDate(leftTime)
    end

    return timeTitle, timeStr
end

--任务界面排行榜的倒计时
-- a)活动开启期间，显示“排名截止计时：{}5d 23:59:59}”；
-- b)领奖期间显示文本：“领奖倒计时：{23:59:59}”；
function acLldjVo:getTaskRankTime()
    local st = G_getWeeTs(self.st)
    local passTime = self:getPassTime()
    local endTime = nil
    local timeTitle = nil
    local onDayTime = 24 * 60 * 60
    if passTime < 4 * onDayTime then --活动期间
        timeTitle = getlocal("lldj_task_rankTime1")
        endTime = st + 4 * onDayTime 
    else --领奖期
        timeTitle = getlocal("lldj_task_rankTime2")
        endTime = self.et
    end
    local leftTime = endTime - base.serverTime
    if leftTime < 0 then 
        leftTime = 0
    end
    timeTitle = timeTitle .. G_formatActiveDate(leftTime)
    return timeTitle
end

--商店里倒计时
--开启倒计时和结束倒计时
function acLldjVo:getShopTime()
    local st = G_getWeeTs(self.st)
    local cfg = self._activeCfg or {}
    local skq = cfg.skq or 0 --兑换商店开启时间点
    local dh = cfg.dh or 0 --兑换商店兑换时间
    local getState = 0 --商店状态
    local passTime = self:getPassTime()
    local endTime = nil
    local timeTitle = nil
    local onDayTime = 24 * 60 * 60
    if passTime < skq then --活动没开启
        getState = 0
        timeTitle = getlocal("lldj_shop_time1")
        endTime = st + skq
    elseif passTime < (skq + dh) then --领奖期
        getState = 1
        timeTitle = getlocal("lldj_shop_time2")
        endTime = st + skq + dh
    else --结束 
        timeTitle = getlocal("lldj_shop_end")
        getState = 2
    end

    if endTime then 
        local leftTime = endTime - base.serverTime
        if leftTime < 0 then 
            leftTime = 0
        end
        timeTitle = timeTitle .. G_formatActiveDate(leftTime)
    end
    return timeTitle, getState
end

--获取特惠礼包数据
function acLldjVo:getSuperGift()
    local uid = playerVoApi:getUid()
    self.superRed2 = false
    local win = self.win or 0 --累计连胜次数
    local th = G_clone(self._activeCfg.th)
    local pool1 = G_clone(self._activeCfg.pool1)
    local qb = self.qb or {} --每个主题购买特惠礼包的次数 i开头
    local qbuy = self.qbuy or {} --每个主题礼包购买的次数 b1 b是拼接的 1是主题二的第一个定制礼包
    local te = self.te or {} --顺序
    local si = self.si or {} --定制商城不分主题。永远是当前主题。跨主题就清除了。
    local passTime = self:getPassTime()
    local curIdx = 3
    local onDayTime = 24 * 60 * 60
    if passTime < 2 * onDayTime then --1-2天
        curIdx = 1
    elseif passTime < 4 * onDayTime then --3-4天
        curIdx = 2
    end

    if curIdx and te[curIdx] then 
        local id = te[curIdx] --主题的ID
        local thCfg = th[id] --配置表
        local zkqb = qb[id] or {} --折扣：当前购买次数
        local ptqb = qbuy[id] or {} --普通礼包购买次数
        local tkp = self.tkp or {} --任务积分
        local point = tkp[id] or 0
        for key, value in ipairs(thCfg) do
            local zkKey = "t" .. key --折扣
            local ptKey = "t" .. key --普通

            local zkBuyNum = zkqb[zkKey] or 0 --折扣
            local ptBuyNum = ptqb[ptKey] or 0 --普通
            local buyNum = ptBuyNum

            --看看激活没有
            local isActive = false --是否激活
            if value.tj then 
                if value.tj == "jf" then --任务积分到达num分
                    if point >= value.value then 
                        isActive = true
                    end
                elseif value.tj == "sc" then --竞技场累积胜场达到num场
                    if win >= value.value then 
                        isActive = true
                    end
                    value.win = win
                end
            end
            value.isActive = isActive
            local tongjinFunc = function()
                --折扣卷达成人数
                local zkKey = "lldj_zk_num" .. uid
                local flag = CCUserDefault:sharedUserDefault():getIntegerForKey(zkKey) or 0
                if flag == 0 then 
                    G_dadian2("lldj_zk_num", 1)
                    CCUserDefault:sharedUserDefault():setIntegerForKey(zkKey,1)
                    CCUserDefault:sharedUserDefault():flush()
                end
            end
            local status = 0 
            -- 0没激活不可以买,
            --1没激活可以普通价买,
            --2激活可以折扣价买,
            --3激活折扣买满了普通可以买,
            --4激活折扣和普通都买满了
            --5激活了但是普通买满了
            if isActive then --激活了
                if buyNum < value.max then --还可以买
                   if zkBuyNum < value.enum then --可以折扣买
                        status = 2
                    else --折扣已经买了
                        status = 3
                    end
                else --不能买了
                    if zkBuyNum == value.enum then 
                        status = 4
                    else 
                        status = 5
                    end
                end
                tongjinFunc()
            else --没激活
                if ptBuyNum < value.max then --可以买
                    status = 1
                else --不可以买
                    status = 0
                end
            end
            value.status = status
            value.buyNum = buyNum
            --计算是否选择了道具
            local currentSi = si[key] or {} --当前的选择池
            local select = {} --当前已经选择的奖励
            local pool=G_isGermony() and value.poolG or value.pool
            for kkkkk, poolId in ipairs(pool) do
                local poolItem = G_clone(pool1[poolId]) 
                poolItem.gid = value.index
                poolItem.poolIndex = kkkkk
                table.insert(select, poolItem)
                local rewardlist = FormatItem(poolItem.prop, true, true)
                poolItem.rewardlist = rewardlist
            end

            value.select = select

            if status == 2 then --有红点
                self.superRed2 = true
            end            
        end
        -- dump(thCfg, "thCfg ====> ", 10)
        return thCfg
    end
end

--特惠礼包倒计时
function acLldjVo:getSuperGiftTime()
    local st = G_getWeeTs(self.st)
    local passTime = self:getPassTime()
    local endTime = st
    local onDayTime = 24 * 60 * 60
    if passTime < 2 * onDayTime then --活动期间
        endTime = st + 2 * onDayTime 
    elseif passTime < 4 * onDayTime then --领奖期
        endTime = st + 4 * onDayTime 
    elseif passTime < 6 * onDayTime then -- 第三个战场对应的时间
        endTime = st + 6 * onDayTime 
    end

    local leftTime = endTime - base.serverTime
    if leftTime < 0 then 
        leftTime = 0
    end
    local timeTitle = getlocal("activity_xcjh_activeRewardTime") .. G_formatActiveDate(leftTime)
    return timeTitle
end

--根据id获取进度
function acLldjVo:getJdById(id)
    local themeId = self:getCurrentTheme()
    if themeId == -1 or themeId == 3 then 
        local te = self.te or {} --顺序
        themeId = te[2]
    end
    if not themeId then 
        themeId = 1
    end
    local index = id
    local ret = nil

    local ret
    if not self._activeCfg.jd[themeId][index] then 
        ret = G_clone(self._activeCfg.jd[themeId][1])
        ret.value=0
    else
        ret = G_clone(self._activeCfg.jd[themeId][index])
    end
    

    ret.lv = id
    return ret
end

--任务结束:第七天只让进主界面
function acLldjVo:isTaskEnd()
    local passTime = self:getPassTime()
    local onDayTime = 24 * 60 * 60
    if  passTime >= 6 * onDayTime then --活动期间
        return true
    end
end

--累积胜利奖励
function acLldjVo:getWinReward()
    local win = self.win or 0
    local rw = self._activeCfg.rw

    local winReward = {}
    for k, v in ipairs(rw) do
        local item = G_clone(v)
        table.insert(winReward, item)
        local status = 0 --未完成
        if win >= item.num then 
            status = 1 --已领取
        end
        item.status = status
        item.win = win
    end
    return winReward
end

--体力恢复倒计时
function acLldjVo:getRecoverEnergyTime()
    local energy = self.energy or 0
    local energycd = self.energycd or 0
    local status = 0 -- 0:不需要显示倒计时, 1需要显示倒计时, 2需要去请求下数据
    if energy < 10 then --这时候恢复次数
        if energycd > 0 then 
            local hf = self._activeCfg.hf
            local timeReduce = warTechVoApi:getAddNumByDes(19, self.st)
            local time = energycd + hf - timeReduce - base.serverTime
            if time > 0 then 
                status = 1
            else 
                time = 0
                status = 2
            end
            local str = getlocal("lldj_recover") .. G_formatActiveDate(time)
            return status, str
        end
    end
    return status
end

--初始挑战次数
function acLldjVo:getTzNum()
    return self._activeCfg.tz
end

--初始化部署部队信息
function acLldjVo:formatTroops(tinfo)
    self:clearTroops()

    if (not tinfo) or (not next(tinfo)) then
        do return end
    end

    local battleType = G_FIGHT_TYPE_LLDJ
    if tinfo.troops then --坦克部队
        for k, v in pairs(tinfo.troops) do
            if v[1] and v[2] then
                tankVoApi:setTanksByType(battleType, k, tonumber(RemoveFirstChar(v[1])), v[2])
            end
        end
        -- if tinfo.skin then --坦克皮肤数据
        --     tankSkinVoApi:setTankSkinListByBattleType(battleType, tinfo.skin)
        -- end
    end

    if tinfo.equip then
        superEquipVoApi:setBattleEquip(battleType, tinfo.equip)
    end

    if tinfo.hero and next(tinfo.hero) then --将领
        for k, v in pairs(tinfo.hero) do
            heroVoApi:setTroopsByPos(k,v,battleType)
        end
    else
        for i=1,6 do
            heroVoApi:deletTroopsByPos(i,battleType)
        end
    end

    if tinfo.aitroops then --AI部队
        for k, v in pairs(tinfo.aitroops) do
            AITroopsFleetVoApi:setAITroopsByPos(k, v, battleType)
        end
    end
    -- if tinfo.equip then --军徽
    --     emblemVoApi:setTmpEquip(tinfo.equip, battleType)
    --     emblemVoApi:setBattleEquip(battleType, tinfo.equip)
    -- end
    -- if tinfo.plane then --飞机
    --     planeVoApi:setTmpEquip(tinfo.plane, battleType)
    --     planeVoApi:setBattleEquip(battleType, tinfo.plane)
    -- end
    if tinfo.ap then --飞艇
        warAirShipTroopsVoApi:setTempAirShipId(battleType, tinfo.ap)
        warAirShipTroopsVoApi:setAirShipId(battleType, tinfo.ap)
    end
end

function acLldjVo:clearTroops()
    local battleType = G_FIGHT_TYPE_LLDJ
    tankVoApi:clearTanksTbByType(battleType)
    -- -- tankSkinVoApi:clearTankSkinListByBattleType(battleType)
    -- for k = 1, 6 do
    --     heroVoApi:deletTroopsByPos(k, battleType)
    --     AITroopsFleetVoApi:deleteAITroopsByPos(k, battleType)
    -- end
    -- -- emblemVoApi:setBattleEquip(battleType, nil)
    -- planeVoApi:setBattleEquip(battleType, nil)
    -- airShipVoApi:setBattleEquip(battleType, nil)
end

--排行榜切换主题的凌晨前后五分钟不让进
function acLldjVo:isRankOpen()
    local passTime = self:getPassTime()
    local onDayTime = 24 * 60 * 60

    --2-3的零点 4-5的零点 6-7的零点
    local time1 = onDayTime * 2 - 5 * 60
    local time2 = onDayTime * 2 + 5 * 60

    local time3 = onDayTime * 4 - 5 * 60
    local time4 = onDayTime * 4 + 5 * 60

    local time5 = onDayTime * 6 - 5 * 60
    local time6 = onDayTime * 6 + 5 * 60

    if (passTime < time2 and passTime > time1) or 
        (passTime < time4 and passTime > time3) or 
        (passTime < time6 and passTime > time5) then 
            return false
    else 
        return true
    end
end

--当前主题
function acLldjVo:getCurrentTheme()
    local te = self.te or {} --顺序
    local passTime = self:getPassTime()
    local onDayTime = 24 * 60 * 60
    local themeId = -1
    if passTime < 2 * onDayTime then 
        themeId = te[1]
    elseif passTime < 4 * onDayTime then
        themeId = te[2]
    elseif passTime < 6 * onDayTime then
        themeId = 3
    end
    return themeId
end

--获取竞技场当前排名
function acLldjVo:getJjcRank()
    local rankInfo = {}
    local themeId = self:getCurrentTheme()
    local sc = self.sc or {}
    rankInfo.score = sc[themeId] or 0 --积分
    rankInfo.rank=self:getMyRank(themeId)
    return rankInfo
end

--AB榜开启了？ 5-6天开启
function acLldjVo:isABOpen()
    local passTime = self:getPassTime()
    local onDayTime = 24 * 60 * 60
    if passTime > 4 * onDayTime then
        return true
    end
end

--是否是首个主题？
function acLldjVo:isFirstTheme()
    local passTime = self:getPassTime()
    local onDayTime = 24 * 60 * 60
    if passTime < 2 * onDayTime then
        return true
    end
end

--最后一天?
function acLldjVo:isLastTime()
    local passTime = self:getPassTime()
    local onDayTime = 24 * 60 * 60
    if passTime >= 6 * onDayTime then
        return true
    end
end

--获取当前时间过了活动开始多久
function acLldjVo:getPassTime()
    local passTime = base.serverTime - G_getWeeTs(self.st)
    return passTime
end

--主界面上奖励预览的数据
function acLldjVo:getMainPreReward(selectThemeIdx)
    local yl = self._activeCfg.yl or {}
    local mainPreRewardList = {}
    if selectThemeIdx == -1 then 
        for kkk, vvv in ipairs(yl) do
            local rewardlist = FormatItem(vvv.r, true, true)
            for __, item in ipairs(rewardlist) do
                table.insert(mainPreRewardList, item)
            end
        end
    else 
        local ylItem = yl[selectThemeIdx]
        mainPreRewardList = FormatItem(ylItem.r, true, true)
    end
    return mainPreRewardList
end

--特惠礼包的红点是否有?
--条件 当玩家获得折扣卷时、首次进入活动、切换主题
function acLldjVo:haveSuperRed()
    --首次登录
    local uid = playerVoApi:getUid()
    local firstKey = "lldj_first" .. uid
    local flag = CCUserDefault:sharedUserDefault():getIntegerForKey(firstKey) or 0
    local red1 = false
    if flag == 0 then 
        red1 = true --第一次进活动
    end
    --折扣券
    self:getSuperGift()
    --切换主题
    
    local zhutiId = self:getCurrentTheme()
    local zhutiKey = "lldj_zhuti" .. uid
    local zhutiFlag = CCUserDefault:sharedUserDefault():getIntegerForKey(zhutiKey) or 0
    local red3 = false
    if zhutiFlag ~= zhutiId then --切换主题了
        red3 = true
    end

    return (red1 or self.superRed2 or red3 )
end

return acLldjVo