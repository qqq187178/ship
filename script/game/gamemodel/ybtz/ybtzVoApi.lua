require "luascript/script/config/gameconfig/ybtzCfg"

ybtzVoApi={
    st = 0, -- 开始时间
    et = 0, -- 结束时间
    initFlag = false, -- 数据初始化标记
    initTime = 0, -- 初始化时间戳
    energy = nil, -- 体力值
    energycd = nil, -- 上一次体力值恢复的时间
    be = nil, -- 购买体力次数
    props = 0, -- 系统道具数量
    selectGrade = nil, -- 当前所选的小怪难度
    mgrade = 1, -- 历史解锁的小怪最高难度
    mid = 0, -- 击杀过的最高难度的怪的最高等级
    did = 0, -- 攻打第几个怪了
    det = 0, -- 自己召唤的小怪的消失时间戳
    mPos = nil, -- 自己的小怪坐标
    mInfoTs = 0, -- 上次请求地图小boss信息的时间戳
    help = 0, -- 自己的小怪的求助状态 0 未发起请求 1 没人帮 uid 协助者的uid
    membersInfo = {}, -- 团员攻打小怪的数据
    hTime = 0, -- 帮助别人获得的奖励次数
    gTime = 0, -- 参与集结获得的奖励次数
    mRInfo = {}, -- 小怪奖励领取数据 {i1=1, i3=1} 领过奖励的存在里面
    helpOtherInfo = nil, -- 帮别人的信息
    bInfo = {}, -- 军团boss信息
}

-- 清理数据
function ybtzVoApi:clear()
    self.st = 0
    self.et = 0
    self.initFlag = false
    self.initTime = 0
    self.energy = nil
    self.energycd = nil
    self.be = nil
    self.props = {}
    self.selectGrade = nil
    self.mgrade = 1
    self.mid = 0
    self.did = 0
    self.det = 0
    self.mPos = nil
    self.mInfoTs = 0
    self.help = 0
    self.membersInfo = {}
    self.hTime = 0
    self.gTime = 0
    self.bInfo = {}
    self.mRInfo = {}
    self.helpOtherInfo = nil
end

-- 同步数据
function ybtzVoApi:formatData(sData)

	self.initFlag = true
	self.initTime = base.serverTime


	if sData then
        if sData.st then
            self.st = tonumber(sData.st)
        end
    
        if sData.et then
            self.et = tonumber(sData.et)
        end

        if sData.energy then
            self.energy = sData.energy
        end

        if sData.energy_at then
            self.energycd = sData.energy_at
        end

        if sData.props then
            self.props = sData.props
        end

        if sData.grade then
            self.selectGrade = sData.grade
        end

        if sData.mgrade then
            self.mgrade = sData.mgrade
        end

        if sData.mid then
            self.mid = sData.mid
        end

        if sData.did then
            self.did = sData.did
        end

        if sData.det then
            self.det = sData.det
        end

        if sData.x and sData.y then
            self.mPos = ccp(sData.x, sData.y)
        end

        if sData.help then
            self.help = sData.help
        end

        if sData.info then
            local otherInfo = sData.info
            if otherInfo.rd then
                self.mRInfo = {}
                self.mRInfo = self:formatRInfo(otherInfo.rd)
            end
            if otherInfo.help then
                self.helpOtherInfo = otherInfo.help
            else
                self.helpOtherInfo = nil
            end
            if otherInfo.kill then
                self.hTime = otherInfo.kill[1] or 0
                self.gTime = otherInfo.kill[2] or 0
                self.be = otherInfo.kill[3] or 0
            end
        end
	end
end

-- 同步军团数据
function ybtzVoApi:formatAData(sData)
    if sData then
        if sData.boss then -- boss数据
            local bInfo = sData.boss
            self.bInfo = {
                dis=bInfo[2] or 0,-- 当前boss消失时间
                curGrade=bInfo[1] or 1,-- 当前已经打的最高难度的boss
                hp=bInfo[3],-- 当前boss的剩余血量
                mapPosTb=bInfo[6] or {}, -- 世界地图坐标
            }
        end
    end

end

-- 判断当前是不是已经帮了别人
function ybtzVoApi:isHelpOther()
    local helpFlag = false
    if self.helpOtherInfo and next(self.helpOtherInfo) then
        helpFlag = true

        local escapeTS = self.helpOtherInfo[5]
        local otherUid = self.helpOtherInfo[1]
        -- 不在自己这个团了或者怪过期了
        local allmembers = self:getMemberList()
        if base.serverTime > escapeTS then
            helpFlag = false
        end
        if helpFlag == true then
            local notInAlliance = true
            for k, v in pairs(allmembers) do
                if G_checkIsSameString(v[1], otherUid) == true then
                    notInAlliance = false
                    do break end
                end
            end
            if notInAlliance == true then
                helpFlag = false
            end
        end
    end
    return helpFlag
end


-- 格式化小怪奖励领取数据
function ybtzVoApi:formatRInfo(rInfo)
    local tb = {}
    for k, v in pairs(rInfo) do
        tb["i"..v] = 1
    end
    return tb
end

function ybtzVoApi:getSwitch()
    local kg = tonumber(G_getSwitch("ybtzSwitch")) or 0
    return kg
end

-- 获取起始结束时间
function ybtzVoApi:getTime()
    local st = self.st
    if self:getSwitch() > 0 then
        st = self:getSwitch()
    end
    local et
    if st then
        et = st + self:getCfg("dtime")*86400 - 60
    end
    return st, et
end

function ybtzVoApi:getGradeQualityIdx(grade)
    return math.min(grade, 4)
end

function ybtzVoApi:getCfg(key)
    if key then
        return ybtzCfg[key]
    else
        return ybtzCfg
    end
end

function ybtzVoApi:getPermitLevel()
	local permitLevel = self:getCfg("levelLimit") or 1
	return permitLevel
end

-- 领奖结束时间
function ybtzVoApi:getRewardEndTime()
    local startTime,endTime = self:getTime()
    return endTime + 86400
end

function ybtzVoApi:getMemberList()
    return self.membersInfo
end

function ybtzVoApi:setMemberList(members)
    self.membersInfo = {}
    for k, v in pairs(members) do
        table.insert(self.membersInfo, v)
    end
end

-- 军团boss信息
function ybtzVoApi:getBossInfo()
    return self.bInfo
end

-- 获取某个难度的boss状态 0 未解锁 1 未召唤 2 还没消失 3 消失
function ybtzVoApi:getBossState(idx)
    local bCfg = self:getBCfg(idx)
    local bInfo = self:getBossInfo() or {}
    local curGrade = bInfo.curGrade or 0

    local status = 0

    if curGrade > idx then -- 已经打完了
        status = 3
    elseif curGrade == idx then
        local dis = bInfo.dis -- boss消失时间
        if base.serverTime >= dis then
            if bInfo.hp > 0 then
                status = 1
            else
                status = 3
            end
        else
            status = 2
        end
    else
        if idx == (curGrade+1) then
            local conditionFlag = self:getUnlock1Flag(idx)
            -- 当前这个没打死或者没消失或者条件没解锁
            if (bInfo and next(bInfo) ~= nil and (bInfo.dis > base.serverTime or bInfo.hp > 0)) or conditionFlag == false then -- 上一个没打完或者选中的这个boss的解锁条件没达成
                status = 0
            else
                status = 1
            end
        else
            status = 0
        end
    end

    return status
end

-- boss解锁条件1是否达成 ret 是否达成条件, 达成条件的人数
function ybtzVoApi:getUnlock1Flag(bGrade)
    local bCfg = self:getBCfg(bGrade)

    -- unlock1=全团有x个玩家击败y难度的敌人z个
    local con1 = bCfg.unlock1 -- 条件一只解锁一次就可以（之后再开默认条件已经达成），下一个等级的boss只有在前一个等级的打完才能解锁
    local reachNum = 0
    local needNum = con1[1]

    local minNeedGrade = con1[2]
    local minNeedLv = con1[3]

    local members = self:getMemberList()
    for k, v in pairs(members) do
        local tempMaxLv= v[12] or 0
        local tempMaxGrade= v[13] or 0

        if tempMaxGrade > minNeedGrade or (tempMaxGrade == minNeedGrade and tempMaxLv >= minNeedLv) then
            reachNum = reachNum + 1
        end
    end

    local flag = reachNum >= needNum
    return flag, reachNum
end

-- 能挑战的最大难度等级的boss
function ybtzVoApi:getLastBossIdx()
    local bCfg = self:getBCfg()
    local bInfo = self:getBossInfo()
    local idxShow = 1
    local maxIdx = #bCfg
    if bInfo and bInfo.curGrade then
        local curGrade = bInfo.curGrade

        if curGrade <= 0 then
            idxShow = 1
        elseif curGrade >= maxIdx then
            idxShow = maxIdx
        else
            idxShow = curGrade
            if self:getBossState(curGrade+1) ~= 0 then
                idxShow = curGrade + 1
            end
        end

    end
    return idxShow
end

-- 本期所选择的小怪难度
function ybtzVoApi:getSelectGrade()
    return self.selectGrade
end

-- 自己小怪的地图位置
function ybtzVoApi:getMPos()
    return self.mPos
end

-- 获取帮助奖励的次数
function ybtzVoApi:getHelpRewardTime()
    return self.hTime or 0
end

-- 获取集结奖励的次数
function ybtzVoApi:getGatherRewardTime()
    return self.gTime or 0
end

-- 当前可以挑战的最高小怪难度
function ybtzVoApi:getUnlockGrade()
    local maxGrade = self:getMaxGrade()
    local maxId = self:getMaxLv()
    if maxGrade == 0 then
        return maxGrade+1
    else
        local curMaxGradeCfg = self:getMCfg(maxGrade)
        if maxId >= #curMaxGradeCfg then
            return math.min(maxGrade+1, #(self:getMCfg()))
        else
            return maxGrade
        end
    end
end

-- 获取某一难度某一关的小怪配置信息
function ybtzVoApi:getMCfg(grade, level)
    local mList = self:getCfg("monsterQList")
    if grade and level then
        return mList[grade][level]
    elseif grade then
        return mList[grade]
    else
        return mList
    end
end

-- 获取某一难度boss配置
function ybtzVoApi:getBCfg(idx)
    local bList = self:getCfg("bossList")
    if idx then
        return bList[idx]
    else
        return bList
    end
end

-- 小怪难度等级title
function ybtzVoApi:getMGradeName(grade)
    return getlocal("ybtz_lb_mGrade"..grade)
end
-- 获取某一难度小怪的推荐战力
function ybtzVoApi:getRecommendPower(grade)
    local gradeCfg = self:getMCfg(grade, 1)
    return gradeCfg.force
end

-- 获取小怪历史最高难度、最高等级
function ybtzVoApi:getMaxGrade()
    return self.mgrade
end

function ybtzVoApi:getMaxLv()
    return self.mid
end

-- 当前击杀到的最高小怪等级
function ybtzVoApi:getCurKilledMLv()
    return math.max(0, self.did-1)
end

-- 当前选中难度下能攻打的最高等级的小怪
function ybtzVoApi:getCurMLv()
    local gradeCfg = self:getMCfg(self.selectGrade)
    local curKilledMLv = self:getCurKilledMLv()
    return math.min(curKilledMLv + 1, #gradeCfg)
end

-- 某个小怪难度是不是解锁了, 以及该难度下可以进攻的最高等级的小怪
function ybtzVoApi:checkMGradeUnlock(grade)
    local maxGrade = self:getMaxGrade()
    local maxId = self:getMaxLv()
    local flag = false
    local canAttackMaxLv = 1
    if grade > 1 then
        if grade < maxGrade then
            flag = true
            local gradeCfg = self:getMCfg(grade)
            canAttackMaxLv = #gradeCfg
        elseif grade == maxGrade then
            local gradeCfg = self:getMCfg(grade)
            flag = true
            if maxId <= 0 then
                canAttackMaxLv = 1
            else
                canAttackMaxLv = math.min(maxId + 1, #gradeCfg)
            end
        elseif grade > maxGrade then
            local gradeCfg = self:getMCfg(maxGrade)
            if maxGrade+1 == grade then
                if maxId >= #gradeCfg then
                    flag = true
                    canAttackMaxLv = 1
                else
                    flag = false
                end
            else
                flag = false
            end
        end
    else
        local gradeCfg = self:getMCfg(grade)
        flag = true
        if maxId <= 0 then
            canAttackMaxLv = 1
        else
            canAttackMaxLv = math.min(maxId + 1, #gradeCfg)
        end
    end
    return flag, canAttackMaxLv
end

-- 自己当前有没有召唤小怪
function ybtzVoApi:checkHasMonster()
    local hasM, det
    if self.det and self.det > 0 and base.serverTime < self.det then
        hasM = true
        det = self.det
    end
    return hasM, det
end

-- 小怪消失后重置消失时间
function ybtzVoApi:resetMDet()
    self.det = 0
end

-- 判断当前该玩法处于哪个时间阶段 （阶段, 对应阶段剩余时间）
function ybtzVoApi:getStatus()
	local startTime,endTime = self:getTime()
    local rewardEndTs = self:getRewardEndTime()
	-- 未开放
	if base.serverTime<startTime or base.serverTime>rewardEndTs then
		return -1,0
	end

	if base.serverTime>=startTime and base.serverTime<endTime then
		return 0, endTime-base.serverTime  -- 活动期
	elseif base.serverTime>=endTime and base.serverTime<(rewardEndTs) then
		return 1, rewardEndTs-base.serverTime -- 领奖期
	end
end

function ybtzVoApi:isRewardTime(showTips)
    if self:getStatus() == 1 then
        if showTips == true then
            G_showTipsDialog(getlocal("acOver"))
        end
        return true
    end
    return false
end

function ybtzVoApi:getTimeStr()
	local startTime,endTime = self:getTime()
	return getlocal("activity_time",{G_getDataTimeStr(startTime),G_getDataTimeStr(endTime)})
end

-- 获取道具数量
function ybtzVoApi:getPropNum(propKey)
    local pNum = 0
    if self.props and self.props[propKey] then
        pNum = self.props[propKey]
    end
    return pNum
end

-- 更新道具数量
function ybtzVoApi:setPropNum(propKey, addNum)
    local oldNum = self:getPropNum(propKey)
    self.props[propKey] = self.props[propKey] + addNum
end

-- 体力值道具
function ybtzVoApi:getEnergyPInfo()
    return FormatItem(self:getCfg("sitem"))[1]
end

-- 求助消耗道具
function ybtzVoApi:getHelpPInfo()
    return FormatItem(self:getCfg("fitem"))[1]
end

-- 自己的怪的求助信息
function ybtzVoApi:getSelfMonsterHelpInfo()
    return self.help
end

-- 当前所选难度下某个等级小怪奖励的领取状态  0 可领奖 1 没打  2 领过奖励了
function ybtzVoApi:getMRFlag(mLv)
    local rFlag = 1
    local curKilledMLv = self:getCurKilledMLv()
    if curKilledMLv >= mLv then
        rFlag = 0

        if self.mRInfo["i"..mLv] == 1 then
            rFlag = 2
        end
    else
        rFlag = 1
    end
    return rFlag
end

-- 判断是不是有可领取的小怪奖励
function ybtzVoApi:checkHasMR()
    local hasR = false
    if self.selectGrade and self.selectGrade > 0 then
        local mCfg = self:getMCfg(self.selectGrade)
        local curKilledMLv = self:getCurKilledMLv()
        for k, v in pairs(mCfg) do
            if curKilledMLv >= k and self.mRInfo["i"..k] ~= 1 then
                hasR = true
                do break end
            end
        end
    end
    return hasR
end

function ybtzVoApi:getBossName(bGrade)
    return getlocal("ybtz_lb_bGrade", {bGrade})
end

-- 战报小怪展示图标
function ybtzVoApi:getMonsterPic()
    return "ybtz_iconMonster.png"
end

-- 战报Boss展示图标
function ybtzVoApi:getBossPic()
    return "ybtz_iconBoss.png"
end

function ybtzVoApi:isOpen(showTips)
    local startTime,endTime = self:getTime()
    local rewardEndTs = self:getRewardEndTime()

    if startTime==0 or endTime==0 then
        return false
    end

    if self:getSwitch() > base.serverTime or base.serverTime > endTime then
        if showTips == true then
            G_showTipsDialog(getlocal("resourceWar_lb4"))
        end
        return false
    end

    local lvLimit = self:getPermitLevel()
    if playerVoApi:getPlayerLevel() < lvLimit then -- 等级不够
        if showTips == true then
            G_showTipsDialog(getlocal("joinNeedLv",{lvLimit}))
        end
        return false
    end

    if base.serverTime < startTime or base.serverTime > rewardEndTs then -- 不在活动开启时间
        if showTips == true then
            G_showTipsDialog(getlocal("rebelReactor_lb18"))
        end
        return false
    end

    return true
end

-- 购买兵力值需要消耗的钻石数
function ybtzVoApi:getBuyEnergyCost()
	-- 当前已经购买几次兵力值
	local gemCost
	local costCfg = self:getCfg("diam")
	if self.be then
		gemCost = costCfg[math.min(self.be+1, #costCfg)]
	else
		gemCost = costCfg[1]
	end
	return gemCost
end

-- 获取体力值、下次体力值回复时间
function ybtzVoApi:getEnergy()
	local maxEnergyNum = self:getCfg("str") -- 体力值上限
	local leftEnergyNum, nextRecoverTime = maxEnergyNum, 0
	-- 进攻次数上限
	if self.energy then
        local sEnergyNum = self.energy
		local addNum = 0
		local passTime = 0 -- 下一次进攻次数恢复已经走过的时间
		local recInterval = self:getCfg("rec")

		if self.energycd and sEnergyNum < maxEnergyNum then
			addNum = math.floor((base.serverTime-self.energycd)/recInterval)
			if addNum >= 0 then
				passTime = base.serverTime - (self.energycd + addNum*recInterval)
			end
		end
		leftEnergyNum = sEnergyNum
        if addNum > 0 then
            leftEnergyNum = math.min(sEnergyNum + addNum, maxEnergyNum)
        end
		if leftEnergyNum < maxEnergyNum and self.energycd and passTime then
			nextRecoverTime = recInterval - passTime
		end
    else
        leftEnergyNum = maxEnergyNum
	end
	return leftEnergyNum, nextRecoverTime, maxEnergyNum
end

----------------------- 界面 -----------------------
-- 主界面
function ybtzVoApi:showMainDialog(layerNum, callBack, noReq, challengeTabIdx)
    if self:isOpen(true) == false then
        do return end
    end

    local function realShow()
        local curSelectGrade = self:getSelectGrade()
        if curSelectGrade and curSelectGrade > 0 then
            self:showChallengeDialog(curSelectGrade, layerNum, challengeTabIdx)
        else
            require "luascript/script/game/scene/gamedialog/ybtz/ybtzMainDialog"
            local td=ybtzMainDialog:new(callBack)
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("ybtz_title"),true,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end
	end
    if noReq == true then
        realShow()
    else
        self:initData(realShow)
    end
end

-- 挑战主界面
function ybtzVoApi:showChallengeDialog(selectGrade, layerNum, tabIdx)
    require "luascript/script/game/scene/gamedialog/ybtz/ybtzChallengeDialog"
    local td=ybtzChallengeDialog:new(tabIdx)
    local tabStr = {getlocal("ybtz_challengeTab1"),getlocal("ybtz_challengeTab2")}
    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabStr,nil,nil,getlocal("ybtz_title"),true,layerNum)
    sceneGame:addChild(dialog,layerNum)
end

-- 小怪信息
function ybtzVoApi:showMonsterInfo(layerNum, island)
	if self:isRewardTime(true) == true then
		do return end
	end

    local function reqCallFunc(helpData)
		self.mInfoTs = base.serverTime

        local function initCallBack()
            require "luascript/script/game/scene/gamedialog/ybtz/ybtzMonsterInfoDialog"
            local td=ybtzMonsterInfoDialog:new(island, helpData)
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,"",true,layerNum)
            sceneGame:addChild(dialog,layerNum)
        end

        self:initData(initCallBack)
	end
	if self.mInfoTs > 0 and base.serverTime - self.mInfoTs < 3 then
		G_showTipsDialog(getlocal("tacLottery_requestLater"))
	else
		self:getMonsterInfo(island.ownerUid, reqCallFunc)
	end
end

-- boss信息弹板
function ybtzVoApi:showBossInfo(layerNum, island)
	if self:isRewardTime(true) == true then
		do return end
	end

    -- 不是自己军团的boss
    local ownerAid = island.infoStation.aid or 0
    local selfAlliance=allianceVoApi:getSelfAlliance()-- 自己的军团

    local selfAid 
    if selfAlliance then
        selfAid = selfAlliance.aid
    end
    if selfAid == nil or G_checkIsSameString(selfAid, ownerAid) == false then
        G_showTipsDialog(getlocal("ybtz_lb_noOperate"))
        do return end
    end

    local function reqCallFunc()
        require "luascript/script/game/scene/gamedialog/ybtz/ybtzBossInfoDialog"
        local td=ybtzBossInfoDialog:new(island)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,"",true,layerNum)
        sceneGame:addChild(dialog,layerNum)
	end
	
    self:initData(reqCallFunc)
end

-- 某难度所有小怪的奖励预览
function ybtzVoApi:showMonsterRewardSD(grade, layerNum, callBack)
    require "luascript/script/game/scene/gamedialog/ybtz/ybtzMonsterRewardSD"
    local td = ybtzMonsterRewardSD:new(grade, callBack)
    local titleStr = getlocal("ac_ryml_tab1")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 726, noTouch=true}
    td:init(params)
end

-- 军团成员小怪攻打信息列表
function ybtzVoApi:showMonsterListSD(layerNum)
    if self:isOpen(true) == false then
        do return end
    end
    local function showMembersInfo(list)
        require "luascript/script/game/scene/gamedialog/ybtz/ybtzMonsterListSD"
        local td = ybtzMonsterListSD:new(list)
        local titleStr = getlocal("ybtz_lb_monstersTitle")
        local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 724, noTouch=true}
        td:init(params)
    end
    self:getMonstersInfo(showMembersInfo)
end

-- 帮助奖励弹板
function ybtzVoApi:showHelpRewardSD(layerNum)
    require "luascript/script/game/scene/gamedialog/ybtz/ybtzHelpRewardSD"
    local td = ybtzHelpRewardSD:new()
    local titleStr = getlocal("ybtz_lb_helpReward")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 577, noTouch=true}
    td:init(params)
end

-- boss进攻奖励弹板
function ybtzVoApi:showBossReward(layerNum, bGrade)
    local function showSD(rInfo)
        require "luascript/script/game/scene/gamedialog/ybtz/ybtzBossRewardSD"
        local td = ybtzBossRewardSD:new(bGrade, rInfo)
        local titleStr = getlocal("heroTrial_task_rewardTitle")
        local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 725, noTouch=true}
        td:init(params)
    end
    -- 获奖数据
    self:getBossRewardInfo(bGrade, showSD)
end

function ybtzVoApi:showIntroduction(layerNum, strTb, funKey, titleStr)
    require "luascript/script/game/scene/gamedialog/shipFormation/shipFormationInfoDialog"
    local td = shipFormationInfoDialog:new(strTb, funKey)
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),nil, nil, nil, titleStr, true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

----------------------- 请求 -----------------------
-- 数据初始化
function ybtzVoApi:initData(callBack)
	local function reqCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
	socketHelper:ybtz_init(reqCallBack)
end

-- 选择小怪难度
function ybtzVoApi:selectMonsterGrade(grade, callBack)
	local function reqCallBack(fn,data)
		local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
	end
    socketHelper:ybtz_check(grade, reqCallBack)
end

-- 刷新小怪
function ybtzVoApi:searchMonster(callBack)
    local function reqCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack then
				callBack()
			end
		end
    end
    socketHelper:ybtz_refresh(reqCallBack)
end

-- 获取军团成员小怪数据
function ybtzVoApi:getMonstersInfo(callBack)
    local selfAlliance=allianceVoApi:getSelfAlliance()-- 自己的军团
    if not(selfAlliance) then
        G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
        do return end
    end

    local function reqCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
		if ret==true then
			if callBack and sData.data and sData.data.list then
                self:setMemberList(sData.data.list) -- 更新成员小怪信息

				callBack(sData.data.list)
			end
		end
    end
    socketHelper:ybtz_members(reqCallBack)
end

-- 承接别人的小怪
function ybtzVoApi:helpOther(uid, callBack, mInfo)
    if self:isHelpOther() == true then
        G_showTipsDialog(getlocal("yblz_tips_helpOnlyOne"))
        do return end
    end
    local function reqCallBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            G_showTipsDialog(getlocal("alliance_help_help_success"))
            
            -- 向军团成员同步帮助信息
            local helpInfo = G_clone(mInfo)
            helpInfo[9] = playerVoApi:getUid()
            chatVoApi:sendUpdateMessage(172, {info = helpInfo, finderUid=uid}, playerVoApi:getPlayerAid()+1)
        else
            G_showTipsDialog(getlocal("ybtz_lb_helped"))
        end
        if callBack and sData.data and sData.data.list then
            callBack(sData.data.list)
        end
    end
    socketHelper:ybtz_help(uid, reqCallBack)
end

-- 邀请别人攻打小怪
function ybtzVoApi:inviteOthers(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

            -- 更新道具数量
            -- local helpPInfo = self:getHelpPInfo()
            -- local costNum = self:getCfg("help")
            -- self:setPropNum(helpPInfo.key, -1*costNum)

			if callback then
				callback()
			end
		end
	end
    socketHelper:ybtz_help(1, reqCallBack)
end

-- 获取小怪信息
function ybtzVoApi:getMonsterInfo(finderUid, callback, refreshUIFunc)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			local helpData = sData.data.helpinfo or {}
			if callback then
                callback(helpData)
            end
        end
	end
	socketHelper:ybtz_monsterInfo(finderUid, reqCallBack)
end

-- 玩法 佣兵挑战 领小怪进攻奖励
function ybtzVoApi:getMReward(mid, callback)
    local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

            if sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end

			if callback then
				callback()
			end
		end
	end
    socketHelper:ybtz_monsterReward(mid, reqCallBack)
end

-- 召唤boss
function ybtzVoApi:callBoss(bid, callback)
    local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback(sData.data.ybtz)
			end

            -- 通知团员
            local selfAlliance = allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.aid then
                local aid = selfAlliance.aid
                chatVoApi:sendUpdateMessage(173, {ybtzBossData=sData.data.allianceInfo, callUid=playerVoApi:getUid()}, aid+1)
            end

            -- 发军团聊天
            local bInfo = self:getBossInfo()
            local bName = self:getBossName(bInfo.curGrade)
            base.lastSendTime=base.serverTime
            local channelType=3
            local sender=playerVoApi:getUid()
            local senderName=playerVoApi:getPlayerName()
            local message=getlocal("ybtz_lb_chatMsg2", {bInfo.mapPosTb[1][1], bInfo.mapPosTb[1][2], bName})
            local params=playerVoApi:getPlayerDataForChatMsg(channelType,2,message)
            params["ybtzShareData"]={isCallBoss=true}

            local aid=playerVoApi:getPlayerAid()
            chatVoApi:sendChatMessage(aid+1,sender,senderName,0,"",params)
        

            -- 刷新地图
            local mPos = bInfo.mapPosTb
            for k, v in pairs(mPos) do
                local x, y = v[1], v[2]
                local mid = nil
                worldBaseVoApi:addMapObj(x, y, G_landType_YbtzBoss, mid, bInfo.dis, {aid=aid, id=bInfo.curGrade})
            end
		end
	end
    socketHelper:ybtz_callBoss(bid, reqCallBack)
end

-- boss进攻奖励
function ybtzVoApi:getBossRewardInfo(bid, callback)
    local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
            local rInfo = sData.data.list or {}

			if callback then
				callback(rInfo)
			end
        end
    end
    socketHelper:ybtz_bossRewardInfo(bid, reqCallBack)
end

-- 购买体力
function ybtzVoApi:buyEnergy(callback, gemCost)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
            if gemCost and gemCost > 0 then
                playerVoApi:setGems(playerVoApi:getGems()-gemCost)
            end

			if callback then
				callback()
			end
		end
	end
	socketHelper:ybtz_buyEnergy(reqCallBack)
end
