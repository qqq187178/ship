require "luascript/script/config/gameconfig/serverCompetitionCfg"

serverCompetitionVoApi=
{
    -- 公共数据
    startTime = 0, -- 开始时间
    endTime = 0, -- 结束时间
    cfgid = 1, -- 活动版本号
    taskData = {}, -- 任务数据
    taskStageNum = 0, -- 任务阶段数量 一个阶段一天
    pScoreMax = 0, -- 个人积分最大值
    sScoreMax = 0, -- 服务器积分最大值
    serverList = {}, -- 参加服务器列表

    -- 个人数据
    taskFlag = {}, -- 任务完成状态
    pScore = 0, -- 当前个人积分
    sScore = 0, -- 当前本服积分
    pRwdBoxFlag = {}, -- 个人奖励宝箱领取标识
    sRwdBoxFlag = {}, -- 本服奖励宝箱领取标识
    pRankRwdFlag = 0, -- 个人排行奖励领取标识
    sRankRwdFlag = 0, -- 第一服务器奖励领取标识
    sendRwdUid = 0, -- 赠送给谁的uid

    -- 排行榜
    rankData = nil, -- 排行榜数据
    LastRequestRankTime = 0, -- 最近刷新排行榜的时间
    firstServerData = nil, -- 排行第一的服务器数据

    -- 可赠送名单
    friendList = {}, -- 好友列表（已经过滤掉不可赠送的玩家）
    aMemberList = {}, -- 团友列表（已经过滤掉不可赠送的玩家）

}

-- 清理数据
function serverCompetitionVoApi:clear()
	-- 公共数据
    self.startTime = 0 -- 开始时间
    self.endTime = 0 -- 结束时间
    self.cfgid = 1 -- 活动版本号
    self.taskData = {} -- 任务数据
    self.taskStageNum = 0
    self.pScoreMax = 0 -- 个人积分最大值
    self.sScoreMax = 0 -- 服务器积分最大值
    self.serverList = {} -- 参加服务器列表

    -- 个人数据
    self.taskFlag = {} -- 任务完成状态
    self.pScore = 0 -- 当前个人积分
    self.sScore = 0 -- 当前本服积分
    self.pRwdBoxFlag = {} -- 个人奖励宝箱领取标识
    self.sRwdBoxFlag = {} -- 本服奖励宝箱领取标识
    self.pRankRwdFlag = 0 -- 个人排行奖励领取标识
    self.sRankRwdFlag = 0 -- 第一服务器奖励领取标识
    self.sendRwdUid = 0

    -- 排行榜
    self.rankData = nil -- 排行榜数据
    self.LastRequestRankTime = 0 -- 最近刷新排行榜的时间

    self.friendList = {} 
    self.aMemberList = {} 
end

function serverCompetitionVoApi:initData(data)
    if data and data.data then
        -- 公共数据
        if data.data.zzbp then
            local tmpData = data.data.zzbp or {}
            self.startTime = tonumber(tmpData.st) or 0
            self.endTime = tonumber(tmpData.et) or 0
            self.cfgid = tonumber(tmpData.cfgid) or 1
            self.taskData = tmpData.task or {}
            self.taskStageNum = SizeOfTable(self.taskData) or 0
            self.pScoreMax = tonumber(tmpData.pScore) or 0
            self.sScoreMax = tonumber(tmpData.sScore) or 0
            self.serverList = tmpData.zones  or {}
        end
        -- 个人数据
        if data.data.uinfo then
            local tmpData = data.data.uinfo or {}
            self.taskFlag = tmpData.task or {}
            self.pScore = tonumber(tmpData.score) or 0
            self.sScore = tonumber(tmpData.zscore) or 0
            self.pRwdBoxFlag = tmpData.person or {}
            self.sRwdBoxFlag = tmpData.server or {}
            self.pRankRwdFlag = tonumber(tmpData.rank) or 0
            self.sRankRwdFlag = tonumber(tmpData.fserver) or 0
            self.sendRwdUid = tonumber(tmpData.senduid) or 0
        end
    end
end

-- 请求初始化数据
function serverCompetitionVoApi:requestInitData(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:initData(sData)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverCompetitionInit(requestCallBack)
end

-- 开放等级
function serverCompetitionVoApi:checkOpenLv()
    local config = self:getConfig()
    if playerVoApi:getPlayerLevel()>=config.levelLimit then
        return true
    else
        return false,config.levelLimit
    end
end

-- 设置时间
function serverCompetitionVoApi:setTimeAndCfgId(st,et,cfgid)
    self.startTime = tonumber(st)
    self.endTime = tonumber(et)
    self.cfgid = tonumber(cfgid)
end

-- 获取时间
function serverCompetitionVoApi:getTime()
    return self.startTime,self.endTime
end

-- 活动是否开启
function serverCompetitionVoApi:checkOpen()
    if base.serverTime>=self.startTime and base.serverTime<=self.endTime then
    	return true
    else
        return false
    end
end

-- 获取活动状态及剩余时间
function serverCompetitionVoApi:getStatusAndTime()
    -- 结算时间
    local computeTime = self:getConfig().deadline
    -- 比赛期截止
    local time1 = self.startTime + (self.taskStageNum-1)*86400 + computeTime*3600
    -- 结算期截止
    local time2 = time1 + 3600*0.5
    if base.serverTime<time1 then -- 比赛期
        return 1,(time1-base.serverTime)
    elseif base.serverTime<time2 then -- 结算期
        return 2,(time2-base.serverTime)
    else -- 领奖期
        return 3,(self.endTime-base.serverTime)
    end
end

-- 获取参赛服务器列表
function serverCompetitionVoApi:getJoinServerList()
    return self.serverList
end

-- 获取本服积分
function serverCompetitionVoApi:getMyServerPoint()
    return self.sScore
end

-- 获取自己积分
function serverCompetitionVoApi:getMyPoint()
    return self.pScore
end

-- 获取当前是第几阶段
function serverCompetitionVoApi:getTaskStageNow()
    local time = base.serverTime - self.startTime + 1
    local stage = math.ceil(time/86400)
    return stage
end

-- 获取任务数据
function serverCompetitionVoApi:getTaskTb()
    local retTb = {}
    if self:getStatusAndTime()==1 then
        local stage = self:getTaskStageNow()
        retTb = self.taskData[stage]
    end
    return retTb
end

-- 获取配置,根据版本
function serverCompetitionVoApi:getConfig()
    return serverCompetitionCfg["cfg"..self.cfgid]
end

-- 获取任务描述
function serverCompetitionVoApi:getTaskDescStrTb(taskKey)
    local strTb = {}
    local taskCfg = self:getConfig()
    taskCfg = taskCfg.taskList[taskKey]
    if taskCfg.tType==1 then
        table.insert(strTb,getlocal("serverCompetition_task_desc_"..taskKey,{FormatNumber(taskCfg.num),taskCfg.pa}))
    elseif taskCfg.tType==2 then
        for k,v in pairs(taskCfg.pa) do
            table.insert(strTb,getlocal("serverCompetition_task_desc_"..taskKey,{v.min,v.max,taskCfg.num,v.score}))
        end
    elseif taskCfg.tType==3 then
        for k,v in pairs(taskCfg.pa) do
            table.insert(strTb,getlocal("serverCompetition_task_desc_"..taskKey,{taskCfg.num,v.key,v.value}))
        end
    elseif taskCfg.tType==4 then
        for k,v in pairs(taskCfg.pa) do
            table.insert(strTb,getlocal("serverCompetition_task_desc_"..taskKey,{taskCfg.num,getlocal("armorMatrix_color_"..v.key),v.value}))
        end
    elseif taskCfg.tType==5 then
        for k,v in pairs(taskCfg.pa) do
            if v.min==v.max then
                table.insert(strTb,getlocal("serverCompetition_task_desc_"..taskKey,{taskCfg.num,v.min,v.score}))
            else
                table.insert(strTb,getlocal("serverCompetition_task_desc_"..taskKey,{taskCfg.num,v.min.."~"..v.max,v.score}))
            end
        end
    elseif taskCfg.tType==6 then
        for k,v in pairs(taskCfg.pa) do
            table.insert(strTb,getlocal("serverCompetition_task_desc_"..taskKey,{taskCfg.num,getlocal("serverCompetition_ship_color_"..G_shipColorMap[v.key]),v.value}))
        end
    end
    return strTb
end

function serverCompetitionVoApi:goToDialog(layerNum,taskKey)
    if taskKey=="f1" then
        G_goToDialog("pe",layerNum,true)
    elseif taskKey=="f2" then
    elseif taskKey=="f3" then
        G_closeAllCommonDialog()
        vipVoApi:showRechargeDialog(layerNum)
    elseif taskKey=="f4" then
    elseif taskKey=="f5" then
        G_closeAllCommonDialog()
    elseif taskKey=="f6" then
        G_closeAllCommonDialog()
    elseif taskKey=="f7" then
        G_goToDialog("du",layerNum,true)
    elseif taskKey=="f8" then
        G_goToDialog2New("tankTun",3,true)
    elseif taskKey=="f9" then
        G_goToDialog("pe",layerNum,true)
    elseif taskKey=="f10" then
        G_goToDialog2New("superEquip",layerNum,true)
    elseif taskKey=="f11" then
        G_goToDialog("explore",layerNum,true)
    elseif taskKey=="f12" then
        G_goToDialog("trade",layerNum,true)
    elseif taskKey=="f13" then
        G_goToDialog("rob",layerNum,true)
    elseif taskKey=="f14" then
        alienWeaponStoneVoApi:showAlienStoneDialog(layerNum)
    elseif taskKey=="f15" then
        G_goToDialog("mw",layerNum,true)
    elseif taskKey=="f16" then
        G_goToDialog("sa",layerNum,true)
    elseif taskKey=="f17" then
        G_goToDialog("ms_minister",layerNum,true)
    elseif taskKey=="f18" then
        G_goToDialog("fg",layerNum,true)
    end  
end

function serverCompetitionVoApi:showTaskDescSmallDialog(layerNum,taskKey)
    local strTb = self:getTaskDescStrTb(taskKey)
    if SizeOfTable(strTb)>1 then
        for k,v in pairs(strTb) do
            strTb[k] = k.."."..v
        end
    end
    tipShowSmallDialog:showStrInfo(layerNum,true,true,nil,getlocal("serverCompetition_task_title"),strTb,nil,23)
end

-- 显示主界面
function serverCompetitionVoApi:showMainDialog(layerNum)
	local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverCompetition/serverCompetitionDialog"
        local td=serverCompetitionDialog:new()
        local tabStr = {getlocal("task"),getlocal("serverwar_point"),getlocal("rank")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("serverCompetition_title"),true,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
    self:requestInitData(showDialog)
end

-- 获取个人、服务器积分上线
function serverCompetitionVoApi:getScoreMax()
    return self.pScoreMax,self.sScoreMax
end

-- 获取积分宝箱领取状态
function serverCompetitionVoApi:getRewardBoxStatus(boxId)
    if boxId>3 then
        return self.sRwdBoxFlag[boxId-3]
    else
        return self.pRwdBoxFlag[boxId]
    end
end

-- 获取积分宝箱奖励配置
function serverCompetitionVoApi:getRewardBoxCfg(boxId)
    local config = self:getConfig()
    if boxId>3 then
        return config.sgift[boxId-3]
    else
        return config.pgift[boxId]
    end
end

-- 领取积分奖励
function serverCompetitionVoApi:recivePersonPointReward(callBack,itemid)
    local isServer = itemid>3
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                -- local reward = FormatItem(sData.data.reward)
                -- G_showRewardTip(reward)
                -- for m,n in pairs(reward) do
                --     G_addPlayerAward(n.type,n.key,n.id,n.num)
                -- end
                FormatItem2(sData.data.reward,true,true)
            end
            if isServer==true then
                self.sRwdBoxFlag[itemid-3] = 1
            else
                self.pRwdBoxFlag[itemid] = 1
            end
            if callBack then
                callBack()
            end
        end
    end
    if isServer==true then
        socketHelper:serverCompetitionServerPointReward(requestCallBack,itemid-3)
    else
        socketHelper:serverCompetitionPersonPointReward(requestCallBack,itemid)
    end
end

-- 请求排行榜数据
function serverCompetitionVoApi:requestRankData(callBack)
    if self.rankData==nil or (base.serverTime-self.LastRequestRankTime)>600 then
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData.data then 
                    if sData.data.ranklist then
                        self.rankData = sData.data.ranklist
                    end
                    if sData.data.fserver then
                        self.firstServerData = sData.data.fserver
                    end
                end

                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:serverCompetitionPersonRank(requestCallBack)
    else
        if callBack then
            callBack()
        end
    end
end

-- 获取排行榜列表
function serverCompetitionVoApi:getRankList()
    return self.rankData
end

-- 获取第一服务器的数据
function serverCompetitionVoApi:getRankFirstServer()
    return self.firstServerData
end

-- 宝箱奖励是否可领
function serverCompetitionVoApi:checkBoxCanReward(boxId)
    local bRet = false
    -- 个人、服务器积分上限
    local personScoreMax,serverScoreMax = self:getScoreMax()
    local config = self:getConfig()
    -- 服务器积分奖励
    if boxId>3 then
        if self:getMyServerPoint()>=(config.serverScore[boxId-3]*serverScoreMax) then
            bRet = true
        end
    else
        if self:getMyPoint()>=(config.personalScore[boxId]*personScoreMax) then
            bRet = true
        end
    end
    return bRet
end

-- 跨服大比拼 显示选择玩家小面板
function serverCompetitionVoApi:showSelectUserSmallDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/serverCompetition/serverCompetitionSelectUserSmallDialog"
        local td=serverCompetitionSelectUserSmallDialog:new()
        td:init(layerNum)
    end

    local function callbackList(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data then
                if sData.data.flist then
                    self.friendList = sData.data.flist
                end
                if sData.data.mlist then
                    self.aMemberList = sData.data.mlist
                end
            end
            showDialog()
        end
    end
    socketHelper:serverCompetitionRewardGiveList(callbackList)
end

-- 获取好友赠送列表
function serverCompetitionVoApi:getGiveListForFriend()
    return self.friendList
end

-- 获取军团赠送列表
function serverCompetitionVoApi:getGiveListForAlliance()
    return self.aMemberList
end

-- 获得个人排行榜奖励数据
function serverCompetitionVoApi:getPersonRankRewardData(myRank)
    myRank = tonumber(myRank)
    local config = self:getConfig()
    local reward = nil
    for k,v in pairs(config.section) do
        if type(v)=="table" then
            if myRank>=v[1] and myRank<=v[2] then
                reward = k
            end
        else
            if v==myRank then
                reward = k
            end
        end
    end
    for k,v in pairs(config.rank) do
        if k==reward then
            reward = v
            do break end
        end
    end
    if reward then
        reward = FormatItem(reward, nil, true)
    end
    return reward or {}
end

-- 领取个人排行榜积分奖励
function serverCompetitionVoApi:recivePersonRankReward(callBack,otherId)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if otherId==nil then
                if sData.data.reward then
                    local reward = FormatItem(sData.data.reward)
                    G_showRewardTip(reward)
                    for m,n in pairs(reward) do
                        G_addPlayerAward(n.type,n.key,n.id,n.num)
                    end
                end
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverCompetition_reward_send_ok"),28)
                self.sendRwdUid = otherId
            end
            self.pRankRwdFlag = 1
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverCompetitionPersonRankReward(requestCallBack,otherId)
end

-- 领取第一服务器积分奖励
function serverCompetitionVoApi:reciveFirstServerReward(callBack)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data.reward then
                local reward = FormatItem(sData.data.reward)
                G_showRewardTip(reward)
                for m,n in pairs(reward) do
                    G_addPlayerAward(n.type,n.key,n.id,n.num)
                end
            end
            self.sRankRwdFlag = 1
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:serverCompetitionFirstServerReward(requestCallBack)
end

-- 检测是否可领取排行榜奖励
function serverCompetitionVoApi:checkPersonRankCanReward()
    if self.pRankRwdFlag>0 then
        return false 
    else
        return true
    end
end

-- 检测是否可领取第一服务器奖励
function serverCompetitionVoApi:checkFirstServerCanReward()
    if self.sRankRwdFlag==1 then
        return false 
    else
        return true
    end
end

-- 检测是否有资格赠送奖励
function serverCompetitionVoApi:checkCanSendReward(myRank)
    local config = self:getConfig()
    local giveCfg = config.givenLimit
    if myRank>=giveCfg[1] and myRank<=giveCfg[2] then
        return true
    else
        return false
    end
end

-- 获得赠送奖励玩家uid
function serverCompetitionVoApi:getSendUid()
    return self.sendRwdUid
end

-- 积分奖励数
function serverCompetitionVoApi:getPointRewardNum()
    local num = 0
    for k=1,6 do
        local boxId = (k>3) and (k-3) or k
        if self:checkBoxCanReward(boxId) and (self:getRewardBoxStatus(boxId)~=1) then
            num = num + 1
        end
    end
    return num
end

-- 排名奖励数
function serverCompetitionVoApi:getRankRewardNum()
    local num = 0
    if self:checkPersonRankCanReward()==true then
        num = num + 1
    end
    if self:checkFirstServerCanReward()==true then
        num = num + 1
    end
    return num
end

function serverCompetitionVoApi:getCanRewardNum()
    local num = serverCompetitionVoApi:getPointRewardNum() + serverCompetitionVoApi:getRankRewardNum()
    return num
end

-- 设置今日已经进入过活动
function serverCompetitionVoApi:setDailyLoginActivity()
    local zoneId=base.curZoneID
    local uid=playerVoApi:getUid()
    local key=zoneId.."@"..uid.."@zzbpFirstLogin"
    CCUserDefault:sharedUserDefault():setStringForKey(key,base.serverTime)
    CCUserDefault:sharedUserDefault():flush()
end

-- 是否转圈
function serverCompetitionVoApi:checkFlicker()
    if self:checkOpen()==true then
        local zoneId=base.curZoneID
        local uid=playerVoApi:getUid()
        local key=zoneId.."@"..uid.."@zzbpFirstLogin"
        local firstLogin = CCUserDefault:sharedUserDefault():getStringForKey(key)
        if firstLogin==nil or firstLogin=="" then
            return true
        else
            firstLogin = tonumber(firstLogin)
            if G_isToday(firstLogin)==false then
                return true
            else
                return false
            end
        end
    else
        return false
    end
end



