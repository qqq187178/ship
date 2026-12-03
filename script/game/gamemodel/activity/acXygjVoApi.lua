-- 活动 携友共进 
acXygjVoApi = {
    vo = nil,
    lastTeamSyncTime = nil, -- 上一次同步队伍数据的时间戳
    syncFlag = nil, -- 同步线程锁
    rwdPoolList = nil, -- 奖励配置格式，防止重复无用的FormatItem
    displayRewardFlag = nil, -- 记录最近一次展示奖励掉落的队伍key
}

function acXygjVoApi:clearAll()
    self.vo = nil
    self.lastTeamSyncTime = nil
    self.syncFlag = nil
    self.rwdPoolList = nil
    self.displayRewardFlag = nil
end

function acXygjVoApi:getVo()
    if not self.vo then
        self.vo = activityVoApi:getActivityVo("xygj")
    end
    return self.vo
end

function acXygjVoApi:getAcVo()
    return self:getVo()
end

function acXygjVoApi:getCfg(key)
    local vo = self:getVo()
    local cfg = nil
    if vo and vo.acCfg then
        cfg = vo.acCfg
    end
    if key then
        return cfg[key]
    else
        return cfg
    end
end

function acXygjVoApi:getVersion()
    local vo = self:getVo()
    if vo and vo.version then
        return vo.version
    end
    return 1
end

function acXygjVoApi:canReward()
    local vo = self:getVo()
    if (not vo) or (not vo.acCfg) then
        return false
    end

    return false
end

function acXygjVoApi:updateSpecialData(data)
    local vo = self:getVo()
    if vo then
        vo:updateSpecialData(data)
        if data.teamData and #data.teamData > 0 then
            self:setLastTeamSyncTime()
        end
    end
end

function acXygjVoApi:updateData(data)
    if not data or not next(data) then
        do return end
    end

end

function acXygjVoApi:isEnd()
    local vo = self:getVo()
    if vo and base.serverTime < vo.et then
        return false
    end
    return true
end

-- 获取活动的剩余时间
function acXygjVoApi:getAcLeftTime()
    local et = base.serverTime
    if self:getVo() and self:getVo().et then
        et = self:getVo().et
    end 
    return et - base.serverTime
end

-- 是否是领奖时间
function acXygjVoApi:acIsStop()
    local vo = self:getVo()
    if vo and base.serverTime < (vo.et) then
        return false
    end
    return true
end

function acXygjVoApi:showMainDialog(layerNum)
    local function showDialog()
        if self:checkHasTeam() == true then
            self:showTeamDialog(layerNum)
        else
            require "luascript/script/game/scene/gamedialog/activityAndNote/acXygjDialog"
            local td=acXygjDialog:new()
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("activity_xygj_title"),nil,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end
    end
    self:requestInit(showDialog)
end

function acXygjVoApi:showdRecordSD(layerNum)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acXygjRecordSD"
            local td=acXygjRecordSD:new()
            local params = {layerNum = layerNum, titleStr = getlocal("serverwar_point_record"), width = 540, height = 650, xygjLog=sData.data.log}
            td:init(params)
        end
    end
    socketHelper:xygj_rewardLog(requestCallBack)
end

function acXygjVoApi:showdSelectRewardSD(layerNum,callback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acXygjSelectRewardSD"
    local td=acXygjSelectRewardSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("acXygj_selectReward"), width = 540, height = 650, xygjSelectCallBack=callback}
    td:init(params)
end

function acXygjVoApi:showTeamDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acXygjTeamDialog"
    local td=acXygjTeamDialog:new()
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("acXygj_teamTitle"),nil,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

function acXygjVoApi:showdRewardDisplaySD(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acXygjRewardDisplaySD"
    local td=acXygjRewardDisplaySD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("ac_ryml_tab1"), width = 540, height = 650}
    td:init(params)
end

function acXygjVoApi:requestInit(callBack,teamRefresh)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if teamRefresh == true then
                if callBack then
                    callBack(sData.data.xygj)
                end
                do return end
            else
                self:updateSpecialData(sData.data.xygj)
            end
            if callBack then
                callBack()
            end
        else
            -- 队伍界面刷新请求,非初始化
            if teamRefresh == true then
                if callBack then
                    callBack()
                end
            end 
        end
    end
    socketHelper:xygj_init(requestCallBack)
end

function acXygjVoApi:requestTeam(callBack,join,layerNum,key)

    local needCoin = join == 1 and self:getCfg("leaderNeed") or self:getCfg("memberNeed")

    if self:getSelectRewardIdx(1) == nil then
       smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_joinTeamPrompt5"),28)
        do return end 
    end

    if self:getTeamPropNum() < needCoin then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acXygj_joinTeamPrompt1"),28)
        do return end
    end

    local acLeftTime = self:getAcLeftTime()
    -- 活动剩余时间大于20秒才能加入队伍
    if acLeftTime <= (self:getCfg("waitTime") + self:getCfg("drawTime") + 5) then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage36111"),28)
        do return end
    end

    local function confirm()
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self:updateSpecialData(sData.data.xygj)
                if callBack then
                    callBack()
                end
            end
        end
        socketHelper:xygj_teamJoin(requestCallBack,join,key)
    end
    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("acXygj_joinTeamPrompt2",{needCoin,getlocal("acXygj_job"..join)}),nil,layerNum)
end

function acXygjVoApi:requestSelectCard(callBack,cardIdx)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if sData and sData.data and sData.data.xygj then
            local needList = self:getNeedRefreshCardList(sData.data.xygj.teamData)
            self:updateSpecialData(sData.data.xygj)
            if callBack then
                callBack(#needList>0 and needList or nil)
            end
        end
    end
    socketHelper:xygj_selectCard(requestCallBack,cardIdx)
end

function acXygjVoApi:requestDailyGiftBuy(callBack,num)
    local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            self:updateSpecialData(sData.data.xygj)
            if callBack then
                callBack()
            end
        end
    end
    socketHelper:xygj_dailyGiftBuy(requestCallBack,num)
end

-- 获取入场券道具剩余数量
function acXygjVoApi:getTeamPropNum()
    local vo = self:getAcVo()
    if vo and vo.teamCoin then
        return vo.teamCoin
    end
    return 0
end

function acXygjVoApi:getSelectRewardIdx(rwdIdx)
    local vo = self:getAcVo()
    if vo and vo.select then
        if rwdIdx then
            return vo.select[rwdIdx]
        else
            return vo.select
        end
    end
end

function acXygjVoApi:getBigRewardByIdx(idx)
    local rwdList = FormatItem(self:getCfg("rp3"), nil, true)
    if idx then
        return rwdList[idx]
    else
        return rwdList
    end
end

function acXygjVoApi:checkSelectRewardFlag(idx)
    local list = self:getSelectRewardIdx()
    if list then
        for k,v in pairs(list) do
            if G_checkIsSameNumber(idx, v) then
                return true
            end
        end
    end
    return false
end

function acXygjVoApi:getTeamData()
    local vo = self:getAcVo()
    if vo and vo.teamData then
        return vo.teamData
    end
end

function acXygjVoApi:getUserData(idx)
    local teamData = self:getTeamData()
    if teamData and teamData[1] then
        local list = teamData[1]
        if idx then
            if list and list[idx] and #list[idx] > 0 then
                return list[idx]
            end
        else
            return list
        end
    end
end

function acXygjVoApi:pushTeamData(data)
    -- self:syncTeamDataHandler(data)
end

function acXygjVoApi:checkHasTeam()
    local teamData = self:getTeamData()
    if teamData and #teamData > 0 then
        return true
    else
        return false
    end
end

-- 获取玩家昵称，机器人名字前缀为xygjNpc_
function acXygjVoApi:getUserName(userData)
    local bRet = userData[2]
    if G_checkIsSameNumber(userData[1],110) and G_checkIsSameString(string.sub(bRet,1,7), "xygjNpc") == true then
        local str1 = string.sub(bRet,8,8)
        local str2 = string.sub(bRet,9,9)
        local str3 = string.sub(bRet,10,10)
        bRet = getlocal("alienWeapon_npc_name_1_"..str1)..getlocal("alienWeapon_npc_name_2_"..str2)..getlocal("alienWeapon_npc_name_3_"..str3)
    end
    return bRet
end

function acXygjVoApi:getTeamStatus()
    local status, leftTime = nil, nil
    local teamData = self:getTeamData()
    if teamData and teamData[2] then
        -- 组队完成
        if teamData[3] and teamData[3] > 0 then
            local gameSt = teamData[3] + self:getCfg("waitTime")
            local gameEt = gameSt + self:getCfg("drawTime")
            -- 开始倒计时
            if base.serverTime < gameSt then
                status = 2
                leftTime = gameSt - base.serverTime
            elseif base.serverTime >= gameSt and base.serverTime < gameEt then
                -- 已经开始
                status = 3
                leftTime = gameEt - base.serverTime
            elseif base.serverTime >= gameEt then
                status = 4
                leftTime = 0
            end
        else
            -- 组队中
            status = 1
            leftTime = base.serverTime - teamData[2]
        end
    end
    return status, leftTime
end

function acXygjVoApi:getTeamStatusStr()
    local status, leftTime = self:getTeamStatus()
    local bRet = ""
    if status and leftTime then
        bRet = getlocal("acXygj_teamStatus"..status,{GetTimeStrForFleetSlot(leftTime)})
    end
    return bRet
end

-- 获取我在队伍中的序号
function acXygjVoApi:getMyUserIdxInTeam()
    local bRet = nil
    local bRet2 = nil
    for idx = 1, self:getCfg("nums"), 1 do
        local userData = self:getUserData(idx)
        if userData and G_checkIsSameNumber(userData[1],playerVoApi:getUid()) == true then
            bRet = idx
            bRet2 = userData
        end
    end
    return bRet,bRet2
end

function acXygjVoApi:getTeamJob()
    local vo = self:getAcVo()
    if vo and vo.teamInfo and vo.teamInfo[1] then
        return vo.teamInfo[1]
    end
end

function acXygjVoApi:getTeamKey()
    local vo = self:getAcVo()
    if vo and vo.teamInfo and vo.teamInfo[2] then
        return vo.teamInfo[2]
    end
end

function acXygjVoApi:chatJoinTeam(layerNum,params)
    if G_checkIsSameNumber(params.uid, playerVoApi:getUid()) == true then
        do return end
    end
    local function joinCallBack()
        G_closeAllCommonDialog()
        acXygjVoApi:showTeamDialog(3)
    end
    local data = params.params.acXygjData
    acXygjVoApi:requestTeam(joinCallBack,data.job,layerNum,data.key)
end

-- 设置最近一次同步队伍数据的时间戳
function acXygjVoApi:setLastTeamSyncTime()
    self.lastTeamSyncTime = base.serverTime
end

function acXygjVoApi:getLastTeamSyncTime()
    return self.lastTeamSyncTime
end

-- 每个几秒刷新一下队伍数据，防止推送失灵导致刷新不及时
function acXygjVoApi:checkNeedRefreshTeam()
    local time = self:getLastTeamSyncTime()
    if time and (base.serverTime - time) >= self:getCfg("waitTime") then
        return true
    else
        return false
    end
end

-- 判断新老数据，分析出哪些玩家需要刷新
function acXygjVoApi:getNeedRefreshUserList(teamData)
    local needRefreshUserList = {}
    -- 判断需要刷新的玩家
    if teamData[1] and #teamData[1] > 0 then
        for userIdx, newUser in pairs(teamData[1]) do
            local oldUser = self:getUserData(userIdx)
            if #newUser > 0 then -- 有玩家数据
                -- 玩家变化，需要刷新
                if oldUser == nil or G_checkIsSameNumber(newUser[1], oldUser[1]) == false then
                    table.insert(needRefreshUserList, userIdx)
                end
            else
                -- 没有玩家数据,但是此位置老数据有玩家，需要移除
                if oldUser ~= nil then
                    table.insert(needRefreshUserList, userIdx)
                end
            end
        end
    end
    return needRefreshUserList
end

-- 推送刷新队伍数据
function acXygjVoApi:syncTeamDataHandler(teamData)

    if teamData and #teamData > 0 then

        if self.syncFlag ~= nil then
            do return end
        end

        self.syncFlag = 1

        local needRefreshUserList = self:getNeedRefreshUserList(teamData)
        local needRefreshCardList = self:getNeedRefreshCardList(teamData)
        -- 同步数据
        self:updateSpecialData({teamData=teamData})

        local userList, cardList = nil, nil
        if #needRefreshUserList > 0 then
            userList = needRefreshUserList
        end
        if #needRefreshCardList > 0 then
            cardList = needRefreshCardList
        end
        if userList ~= nil or cardList ~= nil then
            eventDispatcher:dispatchEvent("acxygj.team.refresh",{oType=1, userList=userList, cardList=cardList})
        end

        self.syncFlag = nil
    end
end

-- 获取牌的用户序号
function acXygjVoApi:getCardUserIdx(cardIdx,targetData)
    local userList = targetData or self:getUserData()
    for userIdx, userData in pairs(userList) do
        if userData[6] then
            for k, v in pairs(userData[6]) do
                if G_checkIsSameNumber(cardIdx, v) == true then
                    return userIdx
                end
            end
        end
    end
end

-- 获取牌的选择玩家（已开奖，未选择的玩家按顺序分配牌）
function acXygjVoApi:getCardUserIdxFormat(cardIdx)
    local userIdx = self:getCardUserIdx(cardIdx)
    if userIdx == nil then
        local userList = self:getUserData()
        for k, v in pairs(userList) do
            if v[6] and #v[6] < self:getJobLotteryNum(k) then
                table.insert(v[6], cardIdx)
                return k
            end
        end
    end
    return userIdx
end

function acXygjVoApi:getJobLotteryNum(userIdx)
    if userIdx == 1 then
        return self:getCfg("leaderDraw")
    else
        return self:getCfg("memberDraw")
    end
end

-- 获取玩家此牌的奖励序号
function acXygjVoApi:getRewardIdxByUser(userIdx, cardIdx)
    local userData = self:getUserData(userIdx)
    if userData[6] then
        for k, v in pairs(userData[6]) do
            if G_checkIsSameNumber(v, cardIdx) == true then
                return k
            end
        end
    end
end

-- 获取玩家此牌的奖励
function acXygjVoApi:getCardRewardByUserIdx(userIdx,cardIdx)
    local rwdIdx = self:getRewardIdxByUser(userIdx, cardIdx)
    local userData = self:getUserData(userIdx)
    if userData[7] then
        local rwdKey = userData[7][rwdIdx]
        -- print("getCardRewardByUserIdx === ",userIdx, cardIdx,rwdIdx,rwdKey)
        return self:getRewardByRpKey(rwdKey)
    end
end

-- 从奖池获取数据
function acXygjVoApi:getRewardFromPool(poolKey, rwdIdx)
    if poolKey == nil or rwdIdx == nil then
        do return end
    end
    if self.rwdPoolList == nil then
        self.rwdPoolList = {}
    end
    if self.rwdPoolList[poolKey] == nil then
        self.rwdPoolList[poolKey] = FormatItem(self:getCfg(poolKey), nil, true)
    end
    if self.rwdPoolList[poolKey] and self.rwdPoolList[poolKey][rwdIdx] then
        return self.rwdPoolList[poolKey][rwdIdx]
    end
end

-- 判断奖池是否需要特效
function acXygjVoApi:checkIsBigReward(poolKey)
    for k,v in pairs(self:getCfg("nbPool")) do
        if G_checkIsSameString(v, poolKey) == true then
            return true
        end
    end
    return false
end

function acXygjVoApi:getRewardByRpKey(rwdKey)
    local params = Split(rwdKey, "_")
    local poolKey = params[1]
    local rwdIdx = tonumber(params[2])
    -- print("poolKey == 222",poolKey,rwdIdx,rwdKey)
    -- G_dayin(params)
    local bRet = self:getRewardFromPool(poolKey, rwdIdx)
    return bRet, poolKey, rwdIdx
end

-- 特惠礼包已经购买次数
function acXygjVoApi:getDailyGiftBuyNum()
    local num = 0
    local time = nil
    local vo = self:getAcVo()
    if vo and vo.giftBuyNum then
        num = vo.giftBuyNum
        time = vo.giftTime
    end
    if time and time >0 and G_isToday(time) == false then
        num = 0
    end
    return num
end

function acXygjVoApi:getDailyGiftLeftNum()
    local hasBuy = self:getDailyGiftBuyNum()
    local maxNum = self:getCfg("taskList")[1]["limit"]
    return (maxNum-hasBuy), maxNum
end

function acXygjVoApi:getDailyGiftProp()
    return FormatItem(self:getCfg("taskList")[1]["r"],nil,true)[1]
end

function acXygjVoApi:getDailyGiftCostGems()
    return self:getCfg("taskList")[1]["value"]
end

-- 查看是否还可以选择牌
function acXygjVoApi:checkCanSelectCard()
    local vo = self:getAcVo()
    if vo and vo.selectCardIdx then
        local myIdx = self:getMyUserIdxInTeam()
        if myIdx then
            local leftNum = self:getJobLotteryNum(myIdx) - #vo.selectCardIdx
            return leftNum > 0, leftNum
        end
    end
    return false, 0
end

-- 判断新老数据，分析出哪些牌需要刷新
function acXygjVoApi:getNeedRefreshCardList(teamData)
    local needRefreshCardList = {}
    -- 判断需要刷新的玩家
    if teamData and teamData[1] and #teamData[1] > 0 then
        for cardIdx = 1, 10, 1 do
            local oldUserIdx = self:getCardUserIdx(cardIdx)
            local newUserIdx = self:getCardUserIdx(cardIdx,teamData[1])
            if G_checkIsSameNumber(oldUserIdx, newUserIdx) == false then
                table.insert(needRefreshCardList, cardIdx)
            end
        end
    end
    return needRefreshCardList
end

function acXygjVoApi:checkRewardHasDisplay()
    if self.displayRewardFlag == nil then
        self.displayRewardFlag = {1, self:getTeamKey()}
        return false
    end
    -- 还是当前这个队伍
    if G_checkIsSameString(self:getTeamKey(), self.displayRewardFlag[2]) == true then
        -- 展示奖励次数没超过上限
        if self.displayRewardFlag[1] < self:getJobLotteryNum(self:getTeamJob()) then
            self.displayRewardFlag[1] =  self.displayRewardFlag[1] + 1
            return false
        else
            return true
        end
    else
        -- 不是当前队伍了  更新数据
        self.displayRewardFlag = {1, self:getTeamKey()}
        return false
    end
end

function acXygjVoApi:displayReward(userIdx,cardIdx)
    if self:getTeamStatus() == 4 and self:checkRewardHasDisplay() == false then
        local rwdTb = {}
        local item = self:getCardRewardByUserIdx(userIdx,cardIdx)
        if item then
            table.insert(rwdTb,item)
        end
        if rwdTb and #rwdTb>0 then
            FormatItem2(rwdTb,true,true,nil,nil,nil,true)
        end
    end
end






