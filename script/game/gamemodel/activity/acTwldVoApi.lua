-- 活动 天外来敌
acTwldVoApi={
	rankList = nil,
	attackLogList = nil,
	coreLogList = nil,
}

function acTwldVoApi:getAcVo()
	return activityVoApi:getActivityVo("twld")
end

function acTwldVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acTwldVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acTwldVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acTwldVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acTwldVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acTwldVoApi:canReward()
	if self:checkBoxHasCanReward() == true then
		return true
	end
	if self:checkTaskCanReward() == true then
		return true
	end
	if self:checkRankCanReward() == true then
		return true
	end
	return false
end

function acTwldVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acTwldVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st, G_getWeeTs(vo.et-40000)
end

function acTwldVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acTwldVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acTwldVoApi:requestInit(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.twld then
			self:updateData(sData.data.twld)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:twld_init(requestCallBack)
end

function acTwldVoApi:requestAttack(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.twld then
			self:updateData(sData.data.twld)

			if sData.data.twld.reward then
				FormatItem2(sData.data.twld.reward,true,true)
			end

            if callBack then
            	callBack(sData.data.twld)
            end
        end
    end
	socketHelper:twld_attack(requestCallBack,num)
end

function acTwldVoApi:requestBuyProp(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.twld then
			self:updateData(sData.data.twld)
			
			if sData.data.twld.reward then
				FormatItem2(sData.data.twld.reward,false,true)
			end

            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:twld_buyProp(requestCallBack,num)
end

function acTwldVoApi:requestRankList(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

			if sData.data.rlist then
				self.rankList = sData.data.rlist
			end

            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:twld_rankList(requestCallBack)
end

function acTwldVoApi:requestRankReward(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.twld then
			self:updateData(sData.data.twld)

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:twld_rankRwd(requestCallBack)
end

function acTwldVoApi:requestLogList(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

			if sData.data.log then
				self.attackLogList = sData.data.log
			end

			if sData.data.elog then
				self.coreLogList = sData.data.elog
			end

            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:twld_logList(requestCallBack)
end

function acTwldVoApi:requestCoreReward(callBack,rid)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.twld then
			self:updateData(sData.data.twld)

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

            if callBack then
            	callBack(sData.data.twld.rlog)
            end
        end
    end
	socketHelper:twld_coreRwd(requestCallBack,rid)
end

function acTwldVoApi:requestBoxReward(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.twld then
			self:updateData(sData.data.twld)

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:twld_boxRwd(requestCallBack)
end

function acTwldVoApi:requestTaskReward(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.twld then
			self:updateData(sData.data.twld)

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:twld_taskRwd(requestCallBack)
end

-- 主界面
function acTwldVoApi:main(layerNum)
	local function showDialog()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acTwldDialog"
		local td=acTwldDialog:new()
		local tabs = {getlocal("ac_twld_tab1"),getlocal("ac_twld_tab2")}
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("activity_twld_title"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	showDialog()
end

function acTwldVoApi:showTaskSD(layerNum,parent,cb)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTwldTaskSD"
        local td=acTwldTaskSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_twld_taskTitle"), width=540, height=760, closeCallBack=cb}
        td:init(params)
    end
	showDialog()
end

function acTwldVoApi:showRewardShowSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTwldRewardShowSD"
        local td=acTwldRewardShowSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=540, height=480}
        td:init(params)
    end
	showDialog()
end

function acTwldVoApi:showLogSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acTwldRecordSD"
        local td=acTwldRecordSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_twld_recordTab1"), width=540, height=760}
        td:init(params)
    end
	self:requestLogList(showDialog)
end

function acTwldVoApi:showRankRwdSD(layerNum,parent,myRank)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acTwldRankRwdSD"
    local td=acTwldRankRwdSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=540, height=760, myRank=myRank}
    td:init(params)
end

function acTwldVoApi:showCoreRwdSD(layerNum,parent,coreData)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acTwldCoreRewardSD"
    local td=acTwldCoreRewardSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("plat_war_reward_detail"), width=540, height=640, coreData=coreData, blackOpacity=255}
    td:init(params)
end

function acTwldVoApi:getJumpFlag()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "acTwld_jump@"..zoneId.."@"..uid
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

-- flag  -- 0 不跳过 1 跳过
function acTwldVoApi:setJumpFlag(flag)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "acTwld_jump@"..zoneId.."@"..uid
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flag)
	CCUserDefault:sharedUserDefault():flush()
end

function acTwldVoApi:getVoData(key)
	local vo = self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

function acTwldVoApi:getCurDmgValue()
	return self:getVoData("curDmg") or 0
end

function acTwldVoApi:getCoreNumValue()
	local needNum = self:getCfg("exploreNeed")
	local bRet = math.floor(self:getCurDmgValue() / needNum)
	return bRet
end

function acTwldVoApi:getTotalDmgValue()
	return self:getVoData("serverDmg")
end

function acTwldVoApi:getPropItemByCfgKey(key)
	local cfg = self:getCfg(key)
	return FormatItem(cfg, nil, true)[1]
end

function acTwldVoApi:getPropNum(key)
	local bRet = self:getVoData(key)
	return bRet or 0
end

function acTwldVoApi:getCoreList()
	local bRet = {}
	local data = self:getVoData("coreData")
	if data and data.rt and data.det then
		if base.serverTime >= data.rt and base.serverTime < data.det then
			for k, v in pairs(data.info) do
				local vo = {}
				vo.rid = k
				vo.et = data.det
				table.insert(bRet, vo)
			end
		end
	end
	return bRet
end

function acTwldVoApi:getTaskData()
	local bRet = self:getVoData("taskData")
	local initTime = self:getVoData("initTime")
	if initTime and G_isToday(initTime) == false then
		bRet = nil
	end
	return bRet
end

function acTwldVoApi:getTaskHadReward(idx)
	local bRet = false
	local taskData = self:getTaskData()
	if taskData and taskData["t"..idx] and taskData["t"..idx][2] == 1 then
		bRet = true
	end
	return bRet
end

function acTwldVoApi:getTaskCurValue(idx)
	local bRet = 0
	local taskData = self:getTaskData()
	if taskData and taskData["t"..idx] then
		bRet = taskData["t"..idx][1] or 0
	end
	return bRet
end

-- 获取任务列表
function acTwldVoApi:getTaskList()
	local bRet1, bRet2, bRet3 = {}, {}, {}
	local cfg = self:getCfg("taskList")
	for k, v in pairs(cfg) do
		local curSch = self:getTaskCurValue(v.i)
		if self:getTaskHadReward(v.i) == true then
			table.insert(bRet3, v)
		elseif curSch >= v.v then
			table.insert(bRet1, v)
		else
			table.insert(bRet2, v)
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

function acTwldVoApi:getLotteryLogList()
	local bRet = {}
	if self.attackLogList then
		for k, v in pairs(self.attackLogList) do
			local vo = {}
			vo.time = v[3] or 0
			vo.num = v[1] or 1
			if v[2] and v[2][2] then
				vo.r = FormatItem(v[2][2], nil, true)
			end
			table.insert(bRet, vo)
		end
	end
	return bRet
end

function acTwldVoApi:getCoreLogList()
	local bRet = {}
	if self.coreLogList then
		for k, v in pairs(self.coreLogList) do
			local vo = {}
			vo.time = v[2] or 0
			if v[1] then
				vo.r = FormatItem(v[1], nil, true)
			end
			table.insert(bRet, vo)
		end
	end
	return bRet
end

function acTwldVoApi:checkRankCanReward()
	local list = self:getRankList()
	local myRank = nil
	if list then
		for k, v in pairs(list) do
			if G_checkIsSameNumber(v[1], base.curZoneID) and G_checkIsSameNumber(v[2], playerVoApi:getUid()) then
				myRank = k
			end
		end
	end
	if myRank and self:checkCanRankReward() == true and self:checkIsDisplayStatus() == true then
		return true
	end
	return false
end

function acTwldVoApi:getRankList()
	return self.rankList or {}
end

function acTwldVoApi:getMyRankScore()
    -- local myRank, myRankScore = self:getMyRank()
    return self:getMyDmg()
end

function acTwldVoApi:getMyRank()
	local bRet = nil
	local num = nil
	local list = self:getRankList()
	if list then
		for k, v in pairs(list) do
			if G_checkIsSameNumber(v[1], base.curZoneID) and G_checkIsSameNumber(v[2], playerVoApi:getUid()) then
				bRet = k
				num = v[7]
				do break end
			end
		end
	end
	return bRet, num
end

function acTwldVoApi:checkCanRankReward()
	local vo = self:getAcVo()
	if vo and vo.rankFlag == nil then
		return true
	end
	return false 
end

function acTwldVoApi:getBossCurHp()
	local bRet = self:getVoData("blood") or 0
	return bRet
end

function acTwldVoApi:getMyDmg()
	return self:getVoData("myDmg") or 0
end

function acTwldVoApi:checkBoxCanReward(idx)
	local boxRwdIdx = self:getVoData("boxRwdIdx") or 0
	local cfg = self:getCfg("progressList")[idx]
	if idx > boxRwdIdx and self:getMyDmg() >= cfg.n then
		return true
	end
	return false
end

function acTwldVoApi:checkBoxHasCanReward()
	local cfg = self:getCfg("progressList")
	for k, v in pairs(cfg) do
		if self:checkBoxCanReward(k) == true then
			return true
		end
	end
	return false
end

function acTwldVoApi:showBuyPropSD(layerNum, rCallBack)
	local function selectNumCallBack(selectNum)
		self:requestBuyProp(rCallBack,selectNum)
	end
	local params = {} -- newSmall的基础参数
	params.layerNum = layerNum
	params.titleStr = getlocal("buy")
	params.width = 540
	params.height = 450
	params.jpgBg = true

	params.dataTb = {} -- newSmall的特殊处理参数
	params.dataTb.selectCallBack = selectNumCallBack
	params.dataTb.item = FormatItem(self:getCfg("drawProp"), nil, true)[1]
	params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
	params.dataTb.selectMax = 99
	params.dataTb.selectMin = 1
	params.dataTb.costItem = { pic = "IconGold.png", num = self:getCfg("gem"), scale = 1}
	
	G_showSelectNumNewSD(params)
end

function acTwldVoApi:getExploreNum()
	local bRet = self:getVoData("exploreNum") or 0
	local initTime = self:getVoData("initTime")
	if initTime and G_isToday(initTime) == false then
		bRet = 0
	end
	return bRet
end

function acTwldVoApi:checkTaskCanReward()
	local cfg = self:getCfg("taskList")
	for k, v in pairs(cfg) do
		local curSch = self:getTaskCurValue(v.i)
		if curSch >= v.v and self:getTaskHadReward(v.i) == false then
			return true
		end
	end
	return false
end