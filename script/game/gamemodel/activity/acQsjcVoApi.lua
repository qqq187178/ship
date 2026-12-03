acQsjcVoApi = {

}

function acQsjcVoApi:getAcVo()
	return activityVoApi:getActivityVo("qsjc") 
end

function acQsjcVoApi:updateData(data)
	local vo=acQsjcVoApi:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acQsjcVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end
function acQsjcVoApi:getCfg()
	require "luascript/script/config/gameconfig/qsjcCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return qsjcCfg.cfg1
	end
end

function acQsjcVoApi:getRankList()
    return self:getAcVo().rlist or {}
end

function acQsjcVoApi:getRankGetNum()
    local vo = self:getAcVo()
    return (vo.sc or 0)-(vo.gc or 0)
end

function acQsjcVoApi:getMyRank()
    local rList = self:getRankList()
    for k,v in pairs(rList) do
        if v[2]==playerVoApi:getUid() then
            return k
        end
    end
    return -1
end

function acQsjcVoApi:getGameTime(cfg)
    if G_isGermony() then
        return cfg.gameTimeGEM
    else
        return cfg.gameTime
    end
end

function acQsjcVoApi:getGameDate(cfg)
    if G_isGermony() then
        return cfg.gameDateGEM
    else
        return cfg.gameDate
    end
end

function acQsjcVoApi:getGuessST()
    local cfg=acQsjcVoApi:getAcVo().acCfg
    if G_isGermony() then
        return cfg.guessSTGEM
    else
        return cfg.guessST
    end
end

function acQsjcVoApi:getGuessET()
    local cfg=acQsjcVoApi:getAcVo().acCfg
    if G_isGermony() then
        return cfg.guessETGEM
    else
        return cfg.guessET
    end
end

function acQsjcVoApi:getResultTime()
    local cfg=acQsjcVoApi:getAcVo().acCfg
    if G_isGermony() then
        return cfg.resultTimeGEM
    else
        return cfg.resultTime
    end
end



function acQsjcVoApi:getDb()
    local cfg = self:getCfg()
    local db1 = cfg.acProp1
    local db2 = cfg.acProp2
    local db1Num = bagVoApi:getItemNumId(FormatItem(db1)[1].id)
    local db2Num = bagVoApi:getItemNumId(FormatItem(db2)[1].id)
    return {db1Num,db2Num}
end

function acQsjcVoApi:getInfoByGroup(group)
    local vo = self:getAcVo()
    if vo then--if
        local info = vo.todayInfo["d"..group]
        local comp = function(a,b)
            return a.index < b.index
        end
        table.sort(info,comp)
        return info
    end
end

function acQsjcVoApi:firstGroup()
    local vo = self:getAcVo()
    if vo then
        if vo.yestGroup ~= 0 then
            return vo.yestGroup
        else
            return vo.todayGroup[1]
        end
    end
end

function acQsjcVoApi:lastGroup()
    local vo = self:getAcVo()
    if vo then 
        return vo.todayGroup[#vo.todayGroup]
    end
end

function acQsjcVoApi:getTimeStr(group)
    local vo = self:getAcVo()
    local cfg = self:getCfg()
    if vo then
        local guessSt = acQsjcVoApi:getGuessST()
        local guessEt = acQsjcVoApi:getGuessET()
        local start = os.time({year=cfg.acYear,month=cfg.guessSDate[group][1],day=cfg.guessSDate[group][2],hour=guessSt[1],minute=guessSt[2]})
        local endTime = os.time({year=cfg.acYear,month=cfg.guessEDate[group][1],day=cfg.guessEDate[group][2],hour=guessEt[1],minute=guessEt[2]})
        if base.serverTime < start then
            return getlocal("ac_qsjc_jrjcswks")
        elseif base.serverTime > endTime then
            return getlocal("ac_qsjc_jrjcyjz")
        else
            local djs = endTime - base.serverTime
            local day = math.floor(djs/3600/24)
            local hour = math.floor((djs%(24*3600))/3600)
            local minute = math.floor((djs%3600)/60)
            local second = djs%60
            if hour < 10 then
                hour = "0"..hour
            end
            if minute < 10 then
                minute = "0"..minute
            end
            if second < 10 then
                second = "0"..second
            end
            return getlocal("ac_qsjc_jrjcjzsj",{day,hour..":"..minute..":"..second})
        end
    else
        return getlocal("ac_qsjc_jrjcswks")
    end
end

function acQsjcVoApi:getTimeStr2()
    local str=""
    local vo=self:getAcVo()
    if vo and vo.st and vo.et then
        local activeTime = (vo.et - base.serverTime) > 0 and G_formatActiveDate(vo.et - base.serverTime) or nil
        if activeTime==nil then
            activeTime=getlocal("serverwarteam_all_end")
        end
        return getlocal("activity_xcjh_activeRewardTime")..activeTime
    end
    return str
end

function acQsjcVoApi:addXzBar(parent,t1,tie,t2,all,stage)
    if all[1] == 0 then
        all[1] = 1
    end
    local startX = 70
    local t1Len = t1[1]/all[1]*484
    local tieLen = tie[1]/all[1]*484
    local t2Len = t2[1]/all[1]*484
    if t1Len == 0 and t2Len == 0 and tieLen == 0 then
        t1Len = 484/3
        t2Len = 484/3
        tieLen = 484/3
        -- if stage >= 2 then
        --     t1Len = 484/2
        --     t2Len = 484/2
        --     tieLen = 0
        -- end
    end
    G_addItem(parent,3,ccp(50,180),50,FormatItem(self:getCfg().acProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    G_addSp(parent,ccp(startX,180),"ac_qsjc_barDi.png",{anchorCcp=ccp(0,0.5)})
    G_addScale9Sp(parent,ccp(startX,180),"ac_qsjc_barT1.png",CCRect(10,1,474,11),CCSizeMake(t1Len+10,13),{anchorCcp=ccp(0,0.5)})
    if stage == 1 then
        G_addScale9Sp(parent,ccp(startX+t1Len,180),"ac_qsjc_barTie.png",CCRect(10,1,474,11),CCSizeMake(tieLen+10,13),{anchorCcp=ccp(0,0.5)})
    end
    G_addScale9Sp(parent,ccp(startX+t1Len+tieLen,180),"ac_qsjc_barT2.png",CCRect(10,1,474,11),CCSizeMake(t2Len+10,13),{anchorCcp=ccp(0,0.5)})
    G_addSp(parent,ccp(startX+t1Len,180),"ac_qsjc_barDivide.png",{anchorCcp=ccp(0.5,0.5)})
    if stage == 1 then
        G_addSp(parent,ccp(startX+t1Len+tieLen,180),"ac_qsjc_barDivide.png",{anchorCcp=ccp(0.5,0.5)})
    end
    G_addLb(parent,ccp(70,160),getlocal("ac_qsjc_xz",{t1[1]}),18,{anchorCcp=ccp(0,0.5)})
    if stage == 1 then
        G_addLb(parent,ccp(317,160),getlocal("ac_qsjc_xz",{tie[1]}),18,{anchorCcp=ccp(0.5,0.5)})
    end
    G_addLb(parent,ccp(564,160),getlocal("ac_qsjc_xz",{t2[1]}),18,{anchorCcp=ccp(1,0.5)})
    -- if stage >= 2 then
    --     if not all[2] then
    --         all[2] = 1
    --     end
    --     if all[2] == 0 then
    --         all[2] = 1
    --     end
    --     local startX = 70
    --     local t1Len = t1[2]/all[2]*484
    --     local t2Len = t2[2]/all[2]*484
    --     if t1Len == 0 and t2Len == 0 then
    --         t1Len = 484/2
    --         t2Len = 484/2
    --     end
    --     G_addItem(parent,3,ccp(50,140),50,FormatItem(self:getCfg().acProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    --     G_addScale9Sp(parent,ccp(startX,140),"ac_qsjc_barT1.png",CCRect(10,1,474,11),CCSizeMake(t1Len+10,13),{anchorCcp=ccp(0,0.5)})
    --     G_addScale9Sp(parent,ccp(startX+t1Len+tieLen,140),"ac_qsjc_barT2.png",CCRect(10,1,474,11),CCSizeMake(t2Len+10,13),{anchorCcp=ccp(0,0.5)})
    --     G_addSp(parent,ccp(startX+t1Len,140),"ac_qsjc_barDivide.png",{anchorCcp=ccp(0.5,0.5)})
    --     G_addLb(parent,ccp(70,120),getlocal("ac_qsjc_xz",{t1[2]}),18,{anchorCcp=ccp(0,0.5)})
    --     G_addLb(parent,ccp(564,120),getlocal("ac_qsjc_xz",{t2[2]}),18,{anchorCcp=ccp(1,0.5)}) 
    -- end
end

function acQsjcVoApi:showRedPoint()
    if G_commonStringCheck2("ac_qsjc_lastTab") ~= nil and G_commonStringCheck2("ac_qsjc_lastTab") ~= "" then
        local lastTab = tonumber(G_commonStringCheck2("ac_qsjc_lastTab"))
        local vo = self:getAcVo()
        if #vo.todayGroup > lastTab then
            return true
        else
            return false
        end
    end
    return false
end

function acQsjcVoApi:showMainDialog(layerNum, closeCallFunc)
	local acTitle="activity_qsjc_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acQsjcDialog")
	local openDialog=acQsjcDialog:new()
	self.opendl = openDialog
    local tabTb ={getlocal("activity_qsjc_tab1"),getlocal("activity_qsjc_tab2"),getlocal("activity_qsjc_tab3")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

function acQsjcVoApi:showRankRewardSD(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQsjcRankRewardSD"
    local td = acQsjcRankRewardSD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 538, height = 720}
    td:init(params)
end

function acQsjcVoApi:showBuyDialog(layerNum)
    local qdVo = activityVoApi:getActivityVo("sjbqd")
    if qdVo == nil or activityVoApi:isStart(qdVo) == false then
        G_showTipsDialog(getlocal("acOver"))
        do return end
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQsjcBuySD"
    local td = acQsjcBuySD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 538, height = 720}
    td:init(params)
end

function acQsjcVoApi:getBtnPrice(idx)
    local moneyNum=G_getMoney_ac(idx)
    local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    return mType.." "..moneyNum
end

-- 猜冠军----
function acQsjcVoApi:getCgjState()--返回猜冠军当前阶段，0不可押注，1，2，3，4对应4个赔率，也返回4个赔率对应的开始时间和结束时间
    local vo = self:getAcVo()
    local cfg = self:getCfg()
    if vo and vo.times and vo.times[1] and vo.times[2] and vo.times[3] and vo.times[4] then
        if base.serverTime < vo.st or base.serverTime >= vo.times[4] then
            return 0
        elseif base.serverTime >= vo.st and base.serverTime < vo.times[1] then
            return 1,vo.st,vo.times[1]
        elseif base.serverTime >= vo.times[1] and base.serverTime < vo.times[2] then
            return 2,vo.times[1],vo.times[2]
        elseif base.serverTime >= vo.times[2] and base.serverTime < vo.times[3] then
            return 3,vo.times[2],vo.times[3]
        elseif base.serverTime >= vo.times[3] and base.serverTime < vo.times[4] then
            return 4,vo.times[3],vo.times[4]
        end
    end
    return 0
end

function acQsjcVoApi:getBetTimeStr()
    local str=""
    local vo=self:getAcVo()
    local state,startTime,endTime = self:getCgjState()
    if state == 0 then
        str = getlocal("acSjbjc_cgj_lb3")
    elseif endTime then
        local winRate = self:getCfg().win[state]
        local activeTime = (endTime - base.serverTime) >= 0 and G_formatActiveDate(endTime - base.serverTime) or nil
        if activeTime==nil then
            str = getlocal("acSjbjc_cgj_lb3")
        else
            print("lsfjdlsjfdlsf", state, startTime, endTime)
            G_dayin(vo.times)
            str = getlocal("acSjbjc_cgj_lb2",{winRate,activeTime})
        end
    end
    return str
end

function acQsjcVoApi:getRewardItem()
    local vo = self:getAcVo()
    local cfg = self:getCfg()
    local item,itemKey
    itemKey = "h2"
    item = {ac={{}}}
    item["ac"][1]["sjbjc_"..itemKey] = 1
    return item,itemKey
end

function acQsjcVoApi:getPropNum(key)
    local vo=self:getAcVo()
    if vo and vo[key] then
        return vo[key]
    end
    return 0
end

function acQsjcVoApi:getCgjCanBet(teamIdx)--返回猜冠军特定队伍是否还可以下注 2可以下注 1竞猜成功0竞猜失败  3等待运营设置结果
    local vo = self:getAcVo()
    local cfg = self:getCfg()
    local state,startTime,endTime = self:getCgjState()
    if state == 0 then
        if vo and vo.result and vo.result.win then
            if tonumber(teamIdx) == tonumber(vo.result.win) then
                return 1
            else
                return 0
            end
        else
            return 3
        end
    else
        return 2
    end
end

function acQsjcVoApi:getCgjBetNum(nation)--返回已下注数量，猜中可获得数量
    local vo = self:getAcVo()
    local cfg = self:getCfg()
    local result1,result2 = 0,0
    if vo and vo.cgjBet and vo.cgjBet["c"..nation] then
        for k, v in pairs(vo.cgjBet["c"..nation]) do
            local winRate = tonumber(RemoveFirstChar(k))
            result1 = result1 + v
            result2 = result2 + v*winRate
        end
    end
    return result1,result2
end


function acQsjcVoApi:canRewardAC(cid)
    local vo = self:getAcVo()
    local cfg = self:getCfg()
    if vo and vo.cgjBet then
        local wr = vo.wr or {}
        for k, v in pairs(vo.cgjBet) do
            for kk, vv in pairs(v) do
                -- 是否押注过
                if vv > 0 then
                    -- 领取时间
                    if vo and vo.times and vo.times[4] and base.serverTime > vo.times[4] then
                        -- 某个国家还是所有的
                        if cid then
                            print("jdlfjdslfjdslf", "c"..cid==k, cid, v2, k, v, kk, vv)
                            if "c"..cid==k then
                                local isDraw=false
                                for k2,v2 in pairs(wr) do
                                    if "c"..cid==v2 then
                                        isDraw=true
                                    end
                                end
                                if isDraw==false then
                                    return true
                                end
                            end
                        else
                            local isDraw=false
                            for k2,v2 in pairs(wr) do
                                if k==v2 then
                                    isDraw=true
                                end
                            end
                            if isDraw==false then
                                return true
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

function acQsjcVoApi:canReward()
    if self:canRewardAC()==true then
        return true
    end
    if self:canQuickDrawFun()==true then
        return true
    end
end

-- 判断当天是否已经开奖
function acQsjcVoApi:curDayAlreadyOpenReward()
    local resultTime = acQsjcVoApi:getResultTime()
    local curHours = G_getDate(base.serverTime).hour
    if curHours>=resultTime then
        return true
    else
        return false
    end
end

function acQsjcVoApi:getGuess()
    return acQsjcVoApi:getAcVo().guess
end


-- -- 判断当天是否开奖后第一次进入活动
-- function acQsjcVoApi:curDayOpenFirst()
--     local noOpen = G_getCache("qsjc_cur_day_no_open_"..G_getWeeTs(base.serverTime))=="false"
--     if noOpen and self:curDayAlreadyOpenReward() then
--         return true
--     else
--         return false
--     end
-- end


function acQsjcVoApi:canQuickDrawFun()
    return self.canQuickDraw or false
end

-- 是否能一件领奖
function acQsjcVoApi:checkCanQuickDraw(data)
    local vo = self:getAcVo()
    -- 检查投注记录的所有日期是否有领奖
    if vo.guess then
        for k,v in pairs(vo.guess) do
            for k2,v2 in pairs(v) do
                local logTb = v2[5]
                if logTb then
                    local log = {}
                    log.score1 = logTb[6][1]
                    log.score2 = logTb[6][2]
                    if v2[1]==-1 or v2[3]==1 then
                    else
                        self.canQuickDraw = true
                        return true
                    end
                end
            end
        end
    end
    self.canQuickDraw = false
    return false
end

-- 获取压住某个国家的奖励总和
function acQsjcVoApi:getCountryRewardNum(countryId)
    local vo = self:getAcVo()
    local ntb = self:getCountrPayNum(countryId)
    local getNum = 0
    for k,v in pairs(ntb) do
        if countryId==vo.result.win then
            getNum = getNum + k * v
        else
            getNum = getNum + v
        end
    end
    return getNum
end

-- 获取压住某个国家的数量总和
function acQsjcVoApi:getCountrPayNum(countryId)
    local vo = self:getAcVo()
    local cfg = self:getCfg()

    local ctb = {}
    local countryNum = 0
    for k, v in pairs(vo.cgjBet) do
        for kk, vv in pairs(v) do
            local bet = tonumber(RemoveFirstChar(kk))
            local cid = tonumber(RemoveFirstChar(k))
            if cid==countryId then
                if ctb[bet]==nil then
                    ctb[bet]=0
                end
                ctb[bet] = ctb[bet] + tonumber(vv)
            end
        end
    end
    return ctb
end

