-- 活动 军团研发
acJtyfVoApi={
	rankList = nil,
}

function acJtyfVoApi:getAcVo()
	return activityVoApi:getActivityVo("jtyf")
end

function acJtyfVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJtyfVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acJtyfVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acJtyfVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJtyfVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJtyfVoApi:canReward()
	return false
end

function acJtyfVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJtyfVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st, G_getWeeTs(vo.et-40000)
end

function acJtyfVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acJtyfVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acJtyfVoApi:requestLottery(callBack,num,free)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.jtyf)
            if callBack then
            	callBack(sData.data.jtyf.clintres)
            end
        end
    end
    socketHelper:jtyf_lottery(requestCallBack,num,free)
end

function acJtyfVoApi:requestLotteryLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:jtyf_lotteryLog(requestCallBack)
end

function acJtyfVoApi:requestExchange(callBack,num,i)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.jtyf)
			if sData.data.jtyf.reward then
				FormatItem2(sData.data.jtyf.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:jtyf_exchange(requestCallBack,num,i)
end

function acJtyfVoApi:requestCommit(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.jtyf)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:jtyf_commit(requestCallBack,num)
end

function acJtyfVoApi:requestDonateRwd(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data.jtyf)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:jtyf_donateRwd(requestCallBack)
end

function acJtyfVoApi:requestRankList(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data.jtyf then
				self:updateData(sData.data.jtyf)
			else
				-- 无军团 清数据
				local vo = self:getAcVo()
				if vo then
					vo:clearAllianceData()
				end
			end
			if sData.data.rlist then
				self.rankList = sData.data.rlist
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:jtyf_rankList(requestCallBack)
end

function acJtyfVoApi:requestRankReward(callBack,rank)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data.jtyf then
				self:updateData(sData.data.jtyf)
			end
			if sData.data.jtyf.reward then
				FormatItem2(sData.data.jtyf.reward, true, true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:jtyf_rankRwd(requestCallBack,rank)
end

function acJtyfVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acJtyfLotteryLogSD"
        local td=acJtyfLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_jtyf_lotteryLog"), width=530, height=750, logList=list}
        td:init(params)
    end
	self:requestLotteryLog(showDialog)
end

function acJtyfVoApi:showSelectRwdSD(layerNum,parent,selectIdx,cb)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJtyfSelectRwdSD"
	local td=acJtyfSelectRwdSD:new()
	local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("tradeWar_trainSelectRwd"), jpgBg=true, width=530, height=600, selectIdx=selectIdx, closeCallBack=cb}
	td:init(params)
end

function acJtyfVoApi:showRwdDisplaySD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJtyfRwdDisplaySD"
	local td=acJtyfRwdDisplaySD:new()
	local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=530, height=530}
	td:init(params)
end

function acJtyfVoApi:showRankDialog(layerNum)
    local function showDialog()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJtyfRankDialog"
		local td=acJtyfRankDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mainRank"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
    end
	self:requestRankList(showDialog)
end

function acJtyfVoApi:showRankRwdSD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJtyfRankRwdSD"
    local td=acJtyfRankRwdSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=540, height=760}
    td:init(params)
end

function acJtyfVoApi:showDonateSD(layerNum,parent)
	if self:checkIsDisplayStatus() == true then
		G_showTipsDialog(getlocal("acOver"))
		do return end
	end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJtyfDonateSD"
    local td=acJtyfDonateSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_jtyf_commit"), width=540, height=470}
    td:init(params)
end

function acJtyfVoApi:showDonateRwdSD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJtyfDonateRwdSD"
    local td=acJtyfDonateRwdSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_jtyf_donateRwdBtn"), width=540, height=750}
    td:init(params)
end

function acJtyfVoApi:getVoData(key)
	local vo=self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

function acJtyfVoApi:getPropNum(key)
	local bRet = self:getVoData(key)
	return bRet or 0
end

function acJtyfVoApi:checkHasFree()
	if self:checkIsDisplayStatus() == true then
		return false
	end
	local freeNum = self:getCfg("free")
	local time = self:getVoData("freeTime") or 0
	if G_isToday(time) == true then
		freeNum = 0
	end
	return freeNum > 0
end

function acJtyfVoApi:getJumpFlag()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "acJtyf_jump@"..zoneId.."@"..uid
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

-- flag  -- 0 不跳过 1 跳过
function acJtyfVoApi:setJumpFlag(flag)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "acJtyf_jump@"..zoneId.."@"..uid
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flag)
	CCUserDefault:sharedUserDefault():flush()
end

function acJtyfVoApi:getGoodRewardList(idx)
	local cfg = self:getCfg("exchangeList")
	if idx then
		return cfg[idx]
	else
		return cfg
	end
end

function acJtyfVoApi:getGoodPropBuyTimes(idx)
	local tb = self:getVoData("exchangeNum")
	if tb and tb["i"..idx] then
		return tb["i"..idx]
	end
	return 0
end

function acJtyfVoApi:getGoodSelectIdx()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local st = acJtyfVoApi:getActiveDate()
	local cacheKey = "acJtyf_goodSelect@"..zoneId.."@"..uid.."@"..st
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	local bRet = tonumber(str)
	if bRet and bRet > 0 then
		return bRet
	end
	return nil
end

-- flag  -- 0 不跳过 1 跳过
function acJtyfVoApi:setGoodSelectIdx(idx)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local st = acJtyfVoApi:getActiveDate()
	local cacheKey = "acJtyf_goodSelect@"..zoneId.."@"..uid.."@"..st
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, idx)
	CCUserDefault:sharedUserDefault():flush()
end

function acJtyfVoApi:getScoreA()
	local aScore = self:getVoData("aScore") or 0
	-- local aScoreFromLog = self:getMyAScore()
	-- if G_checkIsSameNumber(aScore, aScoreFromLog) == true then
	return aScore
	-- else
	-- 	return 0
	-- end
end

function acJtyfVoApi:getScoreP()
	return self:getVoData("pScore") or 0
end

function acJtyfVoApi:getMyAScore()
	local scoreList = self:getVoData("scoreList") or {}
	return scoreList[tostring(playerVoApi:getPlayerAid())] or 0
end

-- 在此军团贡献积分达到要求才能领取奖励
function acJtyfVoApi:checkRankRwdLimit()
	local needScore = self:getCfg("gLimit")
	local score = self:getMyAScore()
	if score >= needScore then
		return true
	end
	return false
end

function acJtyfVoApi:getRankList()
	return self.rankList or {}
end

function acJtyfVoApi:checkCanRankReward()
	local vo = self:getAcVo()
	if vo and vo.rankFlag ~= nil then
		return false, 1 -- 领过了
	end
	if self:checkRankRwdLimit() == false then
		return false, 2 -- 未达到要求
	end
	local pNum = self:getVoData("rt1") or 0
	local pLimit = self:getCfg("mGet")
	if pNum < pLimit then
		return true
	else
		-- 团员领完40次，第41次只能团长领取
		if allianceVoApi:checkIsAllianceMaster() == true then
			local aNum = self:getVoData("rt2") or 0
			local aLimit = self:getCfg("rGet")
			if aNum < aLimit then
				return true
			else
				return false, 3 -- 军团长已领取过
			end
		end
		return false, 4 -- 团员领取次数已达上限
	end
end

function acJtyfVoApi:checkRankCanReward()
	local list = self:getRankList()
	local myRank = nil
	if list then
		for k, v in pairs(list) do
			if G_checkIsSameNumber(v[1], base.curZoneID) and G_checkIsSameNumber(v[2], playerVoApi:getPlayerAid()) then
				myRank = k
			end
		end
	end
	if myRank and self:checkCanRankReward() == true and self:checkIsDisplayStatus() == true then
		return true
	end
	return false
end

function acJtyfVoApi:getMyRank()
	local bRet = nil
	local num = nil
	local list = self:getRankList()
	if list then
		for k, v in pairs(list) do
			if G_checkIsSameNumber(v[1], base.curZoneID) and G_checkIsSameNumber(v[2], playerVoApi:getPlayerAid()) then
				bRet = k
				num = v[7]
				do break end
			end
		end
	end
	return bRet, num
end

-- 获取任务列表
function acJtyfVoApi:getTaskList()
	local bRet1, bRet2, bRet3 = {}, {}, {}
	local curSch = self:getScoreP()
	local cfg = self:getCfg("taskList")
	for k, v in pairs(cfg) do
		local vo = G_clone(v)
		vo.i = k
		if self:getTaskHadReward(vo.i) == true then
			table.insert(bRet3, vo)
		elseif curSch >= vo.s then
			table.insert(bRet1, vo)
		else
			table.insert(bRet2, vo)
		end
	end
	local function sortFunc(a,b)
		return a.i < b.i
	end
	table.sort(bRet1, sortFunc)
	table.sort(bRet2, sortFunc)
	table.sort(bRet3, sortFunc)
	for k, v in pairs(bRet2) do
		table.insert(bRet1, v)
	end
	for k, v in pairs(bRet3) do
		table.insert(bRet1, v)
	end
	return bRet1
end

-- 任务是否已经领奖
function acJtyfVoApi:getTaskHadReward(taskIdx)
	local flag = self:getVoData("donateRwdFlag") or 0
	if taskIdx > flag then
		return false
	end
	return true
end

function acJtyfVoApi:checkTaskCanReward(taskIdx)
	local cfg = self:getCfg("taskList")[taskIdx]
	if self:getScoreP() >= cfg.s and self:getTaskHadReward(taskIdx) == false then
		return true
	end
	return false
end

function acJtyfVoApi:checkTaskReward()
	local cfg = self:getCfg("taskList")
	for k, v in pairs(cfg) do
		if self:checkTaskCanReward(k) == true then
			return true
		end
	end
	return false
end

function acJtyfVoApi:getLotteryPercentList()
	local bRet = {}
	local function produceHandler(prop, percent, titltId)
		local list = FormatItem(prop, nil, true)
		for k, v in pairs(list) do
			local vo = {v, percent[k]}
			if k == 1 then
				vo[3] = "jtyf_title"..titltId
			end
			table.insert(bRet, vo)
		end
	end
	-- 每个奖池 第一行 有一个小标题, 按idx取文字
	produceHandler(self:getCfg("p1"), self:getCfg("p1Rate"), 1)
	produceHandler(self:getCfg("p2"), self:getCfg("p2Rate"), 2)
	return bRet
end