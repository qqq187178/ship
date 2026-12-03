-- 活动 海钓时光
acHdsgVoApi={
	rankList = nil,
}

function acHdsgVoApi:getAcVo()
	return activityVoApi:getActivityVo("hdsg")
end

function acHdsgVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHdsgVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acHdsgVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acHdsgVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHdsgVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHdsgVoApi:canReward()
	if self:checkBookCanFirstRwd() == true then
		return true
	end
	if self:checkHelpCanReward() == true then
		return true
	end
	if self:checkTaskListCanReward() == true then
		return true
	end
	if self:checkRankCanReward() == true then
		return true
	end
	return false
end

function acHdsgVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHdsgVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st, G_getWeeTs(vo.et-40000)
end

function acHdsgVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acHdsgVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acHdsgVoApi:requestTaskRwd(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
			if sData.data.hdsg.reward then
				FormatItem2(sData.data.hdsg.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hdsg_taskRwd(requestCallBack)
end

function acHdsgVoApi:requestBpReward(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
			if sData.data.hdsg.reward then
				FormatItem2(sData.data.hdsg.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hdsg_helpRwd(requestCallBack)
end

function acHdsgVoApi:requestRankList(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			self.rankList = sData.data.rlist or {}
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hdsg_rankList(requestCallBack)
end

function acHdsgVoApi:requestRankReward(callBack,rank)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
			if sData.data.hdsg.reward then
				FormatItem2(sData.data.hdsg.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hdsg_rankReward(requestCallBack,rank)
end

function acHdsgVoApi:requestLottery(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
            if callBack then
            	callBack(sData.data.hdsg.clintres)
            end
        end
    end
    socketHelper:hdsg_lottery(requestCallBack,num)
end

function acHdsgVoApi:requestLotteryLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:hdsg_lotteryLog(requestCallBack)
end

function acHdsgVoApi:requestGearUpgrade(callBack,eid,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:hdsg_gearUpgrade(requestCallBack,eid,num)
end

function acHdsgVoApi:requestBuyProp(callBack,pid,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:hdsg_buyProp(requestCallBack,pid,num)
end

function acHdsgVoApi:requestGameStart(callBack,id,mul,pids)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:hdsg_gameStart(requestCallBack,id,mul,pids)
end

function acHdsgVoApi:requestBookReward(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
			if sData.data.hdsg.reward then
				FormatItem2(sData.data.hdsg.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:hdsg_bookRwd(requestCallBack)
end

function acHdsgVoApi:requestGameOver(callBack,i,ii)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
            if callBack then
            	callBack()
            end
		else
			-- 数据异常，结算数据作废，退出游戏，显示继续钓鱼
			if sData.ret == -1890 then
				if callBack then
					callBack(false)
				end
			end
        end
    end
	socketHelper:hdsg_gameOver(requestCallBack,i,ii)
end

function acHdsgVoApi:requestGameReward(callBack,mcp)
	local vo = self:getAcVo()
	if vo then
		vo:clearGameData()
	end
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
			if sData.data.hdsg.reward then
				FormatItem2(sData.data.hdsg.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:hdsg_gameReward(requestCallBack,mcp)
end

function acHdsgVoApi:requestGameCancel(callBack)
	local vo = self:getAcVo()
	if vo then
		vo:clearGameData()
	end
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:hdsg_gameCancel(requestCallBack)
end

function acHdsgVoApi:requestGet(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.hdsg then
			self:updateData(sData.data.hdsg)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:hdsg_get(requestCallBack)
end

-- 主界面
function acHdsgVoApi:showDialog(layerNum)
	local function showDialog()
		local vo = self:getAcVo()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgDialog"
		local td=acHdsgDialog:new()
		local tabs = {getlocal("ac_hdsg_tab1"),getlocal("ac_hdsg_tab2")}
		if vo and vo.version > 1 then
			tabs = {getlocal("ac_hdsg_tab1_v"..vo.version), getlocal("ac_hdsg_tab2_v"..vo.version)}
		end
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabs,nil,nil,getlocal("activity_hdsg_title_v2"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
	end
	showDialog()
end

-- 钓鱼游戏界面
function acHdsgVoApi:showGameDialog(layerNum,stageKey,times,pids,flag)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgGameDialog"
        local td=acHdsgGameDialog:new(stageKey)
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,"",nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
	-- 扣道具开始游戏
	if flag == true then
		self:requestGameStart(showDialog,stageKey,times,pids)
	else
		-- 不扣道具重新游戏
		showDialog()
	end
end

function acHdsgVoApi:showBookSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgBookSD"
        local td=acHdsgBookSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_hdsg_btnBook"), width=540, height=720}
        td:init(params)
    end
	showDialog()
end

function acHdsgVoApi:showBookDetailSD(layerNum,parent,key,showType,cb)
    local function showDialog()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgBookDetailSD"
		local td = acHdsgBookDetailSD:new()
		local initData = {layerNum = layerNum, parent=parent, width=405, height=570, bkg="acHdsg_detailBg1.png", bkgRect=CCRect(0, 0, 405, 570), fishKey=key, showType=showType, rwCb=cb}
		td:init(initData)
    end
	showDialog()
end

function acHdsgVoApi:showTaskSD(layerNum,parent)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgTaskSD"
        local td=acHdsgTaskSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("lldj_task_cj_btn"), width=540, height=750}
        td:init(params)
    end
	showDialog()
end

function acHdsgVoApi:showRankDialog(layerNum)
    local function showDialog()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgRankDialog"
		local td=acHdsgRankDialog:new()
		local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("mainRank"),nil,layerNum)
		sceneGame:addChild(dialog,layerNum)
    end
	self:requestRankList(showDialog)
end

function acHdsgVoApi:showRankRwdSD(layerNum,parent,myRank)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgRankRwdSD"
    local td=acHdsgRankRwdSD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=540, height=760, myRank=myRank}
    td:init(params)
end

function acHdsgVoApi:showHelpDialog(layerNum)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgHelpDialog"
        local td=acHdsgHelpDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("ac_hdsg_btnHelp"),nil,layerNum)
        sceneGame:addChild(dialog,layerNum)
    end
	showDialog()
end

function acHdsgVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgLotteryLogSD"
        local td=acHdsgLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_hdsg_lotteryLog"), width=530, height=650, logList=list}
        td:init(params)
    end
	self:requestLotteryLog(showDialog)
end

function acHdsgVoApi:showGearUpgradeSD(layerNum,parent,cb)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgGearUpgradeSD"
        local td=acHdsgGearUpgradeSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_hdsg_gearUpgrade"), width=540, height=370, operateCb=cb}
        td:init(params)
    end
	showDialog()
end

function acHdsgVoApi:showBeforeGameSD(layerNum,parent,stageKey,selectPropList,cb)
    local function showDialog()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgBeforeGameSD"
        local td=acHdsgBeforeGameSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_hdsg_beforeGame"), width=530, height=570, selectPropList=selectPropList, operateCb=cb, stageKey=stageKey, jpgBg=true}
        td:init(params)
    end
	showDialog()
end

function acHdsgVoApi:showResultSD(layerNum,parent,i,ii,cb)
    local function showDialog(flag)
		if flag == false then
			if cb then
				cb()
			end
			do return end
		end
		require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgResultSD"
		local td = acHdsgResultSD:new()
		local initData = {layerNum = layerNum, parent=parent, width=G_SW, height=G_SH, bkg="BlackBg.png", bkgRect=CCRect(4, 4, 2, 2), cb=cb, noTouch=true}
		td:init(initData)
    end
	if i and ii then
		acHdsgVoApi:requestGameOver(showDialog,i,ii)
	else
		showDialog()
	end
end

function acHdsgVoApi:getVoData(key)
	local vo=self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

function acHdsgVoApi:getGearLv(idx)
	local bRet = 1
	local vo = self:getAcVo()
	if vo and vo.gearData and vo.gearData[idx] then
		bRet = vo.gearData[idx]
	end
	return bRet
end

function acHdsgVoApi:checkGearMaxLv(idx)
	local cfg = self:getCfg("fishingGear")[idx]
	return self:getGearLv(idx) >= #cfg
end

function acHdsgVoApi:checkGearCanLvUp(idx)
	if self:checkGearMaxLv(idx) == true then
		return false
	end
	local cfg = self:getCfg("fishingGear")[idx][self:getGearLv(idx)]
	local costItem = self:getGearUpgradeCostItem()
	if self:getGearLv(cfg.e) >= cfg.elv and self:getPropNum(costItem.key) >= cfg.c then
		return true
	end
	return false
end

function acHdsgVoApi:getPropItemByCfgKey(key)
	local cfg = self:getCfg(key)
	return FormatItem(cfg, nil, true)[1]
end

-- 获取垂钓物配置
function acHdsgVoApi:getFishCfg(key)
	local cfg = self:getCfg("npcList")
	if key ~= nil then
		return cfg[key]
	end
	return cfg
end

function acHdsgVoApi:getBookList(tType)
	local cfg = self:getFishCfg()
	local list = {}
	for	k, v in pairs(cfg) do
		if v.t == tType then
			table.insert(list, k)
		end
	end
	local sortFunc = function(a, b)
		local aCfg = acHdsgVoApi:getFishCfg(a)
		local bCfg = acHdsgVoApi:getFishCfg(b)
		if aCfg.s == bCfg.s then
			local aid = tonumber(RemoveFirstChar(a))
			local bid = tonumber(RemoveFirstChar(b))
			return aid < bid
		end
		return aCfg.s < bCfg.s
	end
	table.sort(list, sortFunc)
	return list
end

-- 获取图鉴中垂钓物的状态 0=未获得 1=已获得未领奖 2=已获得已领奖
function acHdsgVoApi:getBookFishStatus(key)
	local bRet = 0
	local vo = self:getAcVo()
	if vo and vo.bookFlag and vo.bookFlag[key] ~= nil then
		if vo.bookFlag[key] > 0 then
			bRet = 1
		else
			bRet = 2
		end
	end
	return bRet
end

function acHdsgVoApi:checkBookCanFirstRwd(key)
	local bRet = false
	if key then
		return self:getBookFishStatus(key) == 1
	else
		local vo = self:getAcVo()
		if vo and vo.bookFlag then
			for k, v in pairs(vo.bookFlag) do
				if v > 0 then
					bRet = true
					do break end
				end
			end
		end
	end
	return bRet
end

function acHdsgVoApi:getFishPhotoStr(key, isIcon, isPic)
	local vo = self:getAcVo()
	local str = "acHdsg_fishPhoto_"..key..".png"
	if isIcon == true then
		str = "acHdsg_fishIcon_"..key..".png"
	end
	if isPic == true then
		str = "acHdsg_fishPic_"..key..".png"
	end
	if vo and vo.version == 2 then
		if key == "n1" or key == "n8" or key == "n12" or key == "n13" then
			str = "acHdsg_fishPhoto_"..key.."_v"..vo.version..".png"
			if isIcon == true then
				str = "acHdsg_fishIcon_"..key.."_v"..vo.version..".png"
			end
			if isPic == true then
				str = "acHdsg_fishPic_"..key.."_v"..vo.version..".png"
			end
		end
	end
	return str
end

function acHdsgVoApi:getFishNameStr(key)
	local vo = self:getAcVo()
	local nameStr = getlocal("ac_hdsg_fishName_"..key)
	local descStr = getlocal("ac_hdsg_fishDesc_"..key)
	if vo and vo.version == 2 then
		if key == "n1" or key == "n8" or key == "n12" or key == "n13" then
			nameStr = getlocal("ac_hdsg_fishName_"..key.."_v"..vo.version)
			descStr = getlocal("ac_hdsg_fishDesc_"..key.."_v"..vo.version)
		end
	end
	return nameStr, descStr
end

-- 当前数据是否已经跨天
function acHdsgVoApi:checkIsToday()
	local vo = self:getAcVo()
	if vo and vo.t and G_isToday(vo.t) == true then
		return true
	end
	return false
end

function acHdsgVoApi:getScore()
	local item = self:getPropItemByCfgKey("sProp")
	return self:getPropNum(item.key, true)
end

-- 钓鱼积分（跨天重置）
function acHdsgVoApi:getDailyScore()
	local vo = self:getAcVo()
	local bRet = 0
	if vo and vo.score then
		bRet = vo.score
	end
	if self:checkIsToday() == false then
		bRet = 0
	end
	return bRet
end

function acHdsgVoApi:getTaskRwdFlag()
	local vo = self:getAcVo()
	local bRet = nil
	if vo and vo.taskRwdFlag then
		bRet = vo.taskRwdFlag
	end
	if self:checkIsToday() == false then
		bRet = nil
	end
	return bRet
end

-- 任务是否已经领奖
function acHdsgVoApi:getTaskHadReward(taskIdx)
	local taskRwdFlag = self:getTaskRwdFlag()
	if taskRwdFlag then
		for k, v in pairs(taskRwdFlag) do
			if v == taskIdx then
				return true
			end
		end
	end
	return false
end

function acHdsgVoApi:checkTaskCanReward(taskIdx)
	local cfg = self:getCfg("taskList")[taskIdx]
	if self:getDailyScore() >= cfg.v and self:getTaskHadReward(taskIdx) == false then
		return true
	end
	return false
end

function acHdsgVoApi:getRankList()
	return self.rankList or {}
end

function acHdsgVoApi:getMyRank()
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

function acHdsgVoApi:getMyRankScore()
    local myRank, myRankScore = self:getMyRank()
	if myRankScore == nil then
		myRankScore = self:getScore()
	end
    return myRankScore
end

function acHdsgVoApi:checkCanRankReward()
	local vo = self:getAcVo()
	if vo and vo.rankFlag == nil then
		return true
	end
	return false 
end

function acHdsgVoApi:getPropNum(key, flag)
	local bRet = 0
	local vo = self:getAcVo()
	if vo and vo[key] then
		bRet = vo[key]
		if flag ~= true and G_checkIsSameString(key, "p2") == true then
			bRet = bRet - (vo.gp2 or 0)
		end
	end
	return bRet
end

function acHdsgVoApi:checkRankCanReward()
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

function acHdsgVoApi:getZlLevel()
	local bRet = 0
	local score = self:getScore()
	local cfg = self:getCfg("battlePass")
	for k, v in pairs(cfg) do
		if score >= v.s then
			bRet = k
		else
			break
		end
	end
	return bRet
end

--0 未完成 1可领奖 2已领奖
-- 获取战令奖励状态
-- @param index: 关卡索引
-- @return table: {basic=状态, advanced=状态, extra=状态}
--   状态值: 0=未通关, 1=可领取, 2=已领取, 3=需购买战令
function acHdsgVoApi:getZlState(index)

	local result = {
        basic = 0,      -- 基础奖励状态
        advanced = 0,   -- 进阶奖励状态
        extra = 0       -- 额外奖励状态
    }

	local level = self:getZlLevel()           -- 已通关关卡
	local vo = self:getAcVo()
	if vo == nil then
		return result
	end
    local bp1 = vo.gbFlag or 0               -- 进阶战令购买状态
    local bp2 = vo.zgFlag or 0               -- 额外战令购买状态
    local bprd = vo.zgFlagTb or {0, 0, 0}     -- 战令奖励领取情况
    
    -- 检查是否通关
    local isCleared = level >= index
    
    -- 1. 基础奖励（普通奖励）- 通关即可领取
    if not isCleared then
        result.basic = 0  -- 未通关
    elseif (bprd[1] or 0) >= index then
        result.basic = 2  -- 已领取
    else
        result.basic = 1  -- 可领取
    end
    
    -- 2. 进阶奖励（钻石解锁）
    if not isCleared then
        result.advanced = 0  -- 未通关
    elseif bp1 ~= 1 then
        result.advanced = 3  -- 需购买进阶战令
    elseif (bprd[2] or 0) >= index then
        result.advanced = 2  -- 已领取
    else
        result.advanced = 1  -- 可领取
    end
    
    -- 3. 额外奖励（直购解锁）
    if not isCleared then
        result.extra = 0  -- 未通关
    elseif bp2 ~= 1 then
        result.extra = 3  -- 需购买额外战令
    elseif (bprd[3] or 0) >= index then
        result.extra = 2  -- 已领取
    else
        result.extra = 1  -- 可领取
    end
    
    return result
end



-- 获取战令按钮状态
-- @param btnType: 1=一键领取, 2=钻石购买进阶奖励, 3=直购购买额外奖励
-- @return 状态值: 
--   type=1: 0=不可点击(无可领奖励), 1=可点击(有可领奖励)
--   type=2/3: 0=未购买(显示购买按钮), 1=已购买(显示已解锁)
function acHdsgVoApi:getZlBtnState(btnType)
    if btnType == 1 then
        -- 一键领取按钮：检查所有关卡是否有任何可领取的奖励
        local level = self:getZlLevel()  or 0
        if level <= 0 then
            return 0  -- 未通关任何关卡，不可点击
        end
		
        -- 遍历所有已通关关卡，检查是否有可领取奖励
        for i = 1, level do
            local zlState = self:getZlState(i)
            -- 任何类型的奖励只要有一个可领取，就返回可点击
            if zlState.basic == 1 or zlState.advanced == 1 or zlState.extra == 1 then
                return 1  -- 有可领取奖励，可点击
            end
        end
        return 0  -- 没有可领取奖励，不可点击
    elseif btnType == 2 then
        -- 钻石购买进阶战令按钮
        local bp1 = 0
		local vo = self:getAcVo()
		if vo and vo.gbFlag then
			bp1 = vo.gbFlag
		end
        return bp1 == 1 and 1 or 0  -- 1=已购买(已解锁), 0=未购买(显示购买)
    elseif btnType == 3 then
        -- 直购购买额外战令按钮
        local bp2 = 0
		local vo = self:getAcVo()
		if vo and vo.zgFlag then
			bp2 = vo.zgFlag
		end
        return bp2 == 1 and 1 or 0  -- 1=已购买(已解锁), 0=未购买(显示购买)
    end
    
    return 0  -- 默认返回不可点击/未购买状态
end

function acHdsgVoApi:getZlLevelSchedule()
	local cur, need = 0, 0
	local score = self:getScore()
	local cfg = self:getCfg("battlePass")
	local lv = self:getZlLevel()
	local curCfg = cfg[lv]
	if curCfg == nil or lv == 0 then
		need = cfg[1].s - 0
		cur = score - 0
	else
		local nextCfg = cfg[lv+1]
		if nextCfg == nil then
			need = curCfg.s
			cur = need
		else
			need = nextCfg.s - curCfg.s
			cur = score - curCfg.s
		end
	end
	return cur, need
end

function acHdsgVoApi:getStageCostItem(sid)
	local stageCfg = self:getCfg("stageList")[sid]
	return FormatItem(stageCfg.c, nil, true)[1]
end

function acHdsgVoApi:getJumpFlag()
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "acHdsg_jump@"..zoneId.."@"..uid
	local str= CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
	return str
end

-- flag  -- 0 不跳过 1 跳过
function acHdsgVoApi:setJumpFlag(flag)
	local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() --玩家uid
	local cacheKey = "acHdsg_jump@"..zoneId.."@"..uid
	CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flag)
	CCUserDefault:sharedUserDefault():flush()
end

function acHdsgVoApi:getLotteryTotalTimes()
	local vo = self:getAcVo()
	if vo and vo.lotteryTimes then
		return vo.lotteryTimes
	end
	return 0
end

function acHdsgVoApi:getGearUpgradeCostItem()
	return self:getPropItemByCfgKey("sProp")
end

-- gearIdx升级，检查是否有可升级其他渔具
function acHdsgVoApi:checkGearUnlockUp(gearIdx)
	local bRet = {}
	local cfg = self:getCfg("fishingGear")
	for k, v in pairs(cfg) do
		table.insert(bRet, k)
	end
	return bRet
end

function acHdsgVoApi:showBuyHelpPropSD(layerNum, rCallBack, propIdx)
	local function selectNumCallBack(selectNum)
		self:requestBuyProp(rCallBack,propIdx,selectNum)
	end
	local params = {} -- newSmall的基础参数
	params.layerNum = layerNum
	params.titleStr = getlocal("buy")
	params.width = 540
	params.height = 450
	params.jpgBg = true

	local cfg = self:getCfg("propList")[propIdx]
	params.dataTb = {} -- newSmall的特殊处理参数
	params.dataTb.selectCallBack = selectNumCallBack
	params.dataTb.item = FormatItem(cfg.p, nil, true)[1]
	params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
	params.dataTb.selectMax = cfg.l - self:getHelpPropBuyTimes(propIdx)
	params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
	params.dataTb.costItem = { pic = "IconGold.png", num = cfg.c, scale = 1}
	
	G_showSelectNumNewSD(params)
end

function acHdsgVoApi:getNormalPropBuyTimes()
	local bRet = 0
	local vo = self:getAcVo()
	if vo and vo.buyTimes then
		bRet = vo.buyTimes
	end
	if self:checkIsToday() == false then
		bRet = 0
	end
	return bRet
end

function acHdsgVoApi:getHelpPropBuyTimes(idx)
	local bRet = 0
	local vo = self:getAcVo()
	if vo and vo.propTimesTb and vo.propTimesTb["i"..idx] then
		bRet = vo.propTimesTb["i"..idx]
	end
	if self:checkIsToday() == false then
		bRet = 0
	end
	return bRet
end

function acHdsgVoApi:showBuyProp1SD(layerNum, rCallBack)
	local function selectNumCallBack(selectNum)
		self:requestBuyProp(rCallBack,nil,selectNum)
	end
	local params = {} -- newSmall的基础参数
	params.layerNum = layerNum
	params.titleStr = getlocal("buy")
	params.width = 540
	params.height = 450
	params.jpgBg = true

	params.dataTb = {} -- newSmall的特殊处理参数
	params.dataTb.selectCallBack = selectNumCallBack
	params.dataTb.item = FormatItem(self:getCfg("nProp"), nil, true)[1]
	params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
	params.dataTb.selectMax = self:getCfg("bLimit") - self:getNormalPropBuyTimes()
	params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
	params.dataTb.costItem = { pic = "IconGold.png", num = self:getCfg("bCost"), scale = 1}
	
	G_showSelectNumNewSD(params)
end

-- 当前是否有钓鱼游戏进行中
function acHdsgVoApi:checkGameIsStart()
	local vo = self:getAcVo()
	if vo and vo.gameData and next(vo.gameData) ~= nil then
		return true
	end
	return false
end

function acHdsgVoApi:getGearValue(gearIdx)
	local cfg = self:getCfg("fishingGear")[gearIdx][self:getGearLv(gearIdx)]
	return cfg.v, cfg.s
end

function acHdsgVoApi:getFishList()
	local vo = self:getAcVo()
	if vo and vo.gameData and vo.gameData[2] then
		return vo.gameData[2]
	end
	return nil
end

-- 获取鱼的随机深度（米）
-- checkList: 校验列表(哈希表)，当前已存在的鱼深度
function acHdsgVoApi:getFishRandDeep(fishKey, checkList)
	local bRet = nil
	local minDeep = self:getCfg("mRange")[1]
	local maxDeep = self:getCfg("mRange")[2]
	local fishCfg = self:getFishCfg(fishKey)
	while bRet == nil do
		local tmp = math.random(math.max(minDeep, fishCfg.m), maxDeep)
		if checkList and checkList[tostring(tmp)] ~= nil then -- 这个深度游鱼了，重新随机
		else
			bRet = tmp
		end
	end
	return bRet
end

function acHdsgVoApi:getGamePropList(propKey)
	local vo = self:getAcVo()
	if vo and vo.gamePropList and next(vo.gamePropList) ~= nil then
		if propKey then
			return vo.gamePropList["props_"..propKey]
		else
			return vo.gamePropList
		end
	end
end

function acHdsgVoApi:getGamePropValue(propIdx)
	local bRet = 0
	local cfg = self:getCfg("propList")[propIdx]
	if cfg then
		local item = FormatItem(cfg.p, nil, true)[1]
		local num = self:getGamePropList(item.key)
		if num and num > 0 then
			bRet = cfg.v
		end
	end
	return bRet
end

function acHdsgVoApi:getHistoryData(key)
	local bRet = nil
	local vo = self:getAcVo()
	if vo and vo.historyData and vo.historyData[key] then
		bRet = vo.historyData[key]
	end
	return bRet
end

function acHdsgVoApi:getTempData(key)
	local bRet = nil
	local vo = self:getAcVo()
	if vo and vo.tempData and vo.tempData[key] then
		bRet = vo.tempData[key]
	end
	return bRet
end

-- 获取当前关卡结算深度
function acHdsgVoApi:getCurDeep()
	return self:getTempData("cd") or 0
end

-- 历史最大深度
function acHdsgVoApi:getHistoryDeep()
	return self:getHistoryData("hd") or 0
end

function acHdsgVoApi:getResultCoinAndScore()
	local coin, score = 0, 0
	local vo = self:getAcVo()
	if vo and vo.resultRwd then
		local scoreItem = self:getPropItemByCfgKey("sProp")
		local coinItem = self:getPropItemByCfgKey("dcp")
		local rwdTb = FormatItem(vo.resultRwd, nil, true)
		for k, v in pairs(rwdTb) do
			if G_checkIsSameString(v.key, scoreItem.key) == true then
				score = v.num
			elseif G_checkIsSameString(v.key, coinItem.key) == true then
				coin = v.num
			end
		end
	end
	return coin, score
end

function acHdsgVoApi:getResultFishList(noSort)
	local bRet = {}
	local tb = self:getTempData("f")
	for k, v in pairs(tb) do
		table.insert(bRet, {k, v})
	end

	if noSort ~= true then
		local newTb = {}
		local oldTb = {}
		for k, v in pairs(bRet) do
			if self:checkFishIsFirst(v[1]) == true then
				table.insert(newTb, v)
			else
				table.insert(oldTb, v)
			end
		end

		local function sortFunc(a,b)
			local aCfg = self:getFishCfg(a[1])
			local bCfg = self:getFishCfg(b[1])
			if aCfg.s == bCfg.s then
				local aid = tonumber(RemoveFirstChar(a[1]))
				local bid = tonumber(RemoveFirstChar(b[1]))
				return aid < bid
			else
				return aCfg.s > bCfg.s
			end
		end

		table.sort(newTb, sortFunc)
		table.sort(oldTb, sortFunc)

		for k, v in pairs(oldTb) do
			table.insert(newTb, v)
		end

		bRet = newTb
	end
	return bRet
end

function acHdsgVoApi:getBuffTypeAndValue()
	local bType, bValue = nil, nil
	local buffData = self:getTempData("b")
	if buffData then
		if buffData.t and buffData.v then
			bType = buffData.t
			bValue = buffData.v
		end
	end
	return bType, bValue
end

-- 是否是当前关卡首次钓起
function acHdsgVoApi:getFirstFishList(fishTb)
	local bRet = {}
	local vo = self:getAcVo()
	for k, v in pairs(fishTb) do
		-- 存在，不是首次
		if vo and vo.bookFlag and vo.bookFlag[k] ~= nil then
		else
			table.insert(bRet, k)
		end
	end
	return bRet
end

function acHdsgVoApi:getGameTimes()
	local vo = self:getAcVo()
	if vo and vo.gameTimes then
		return vo.gameTimes
	end
	return 1
end

function acHdsgVoApi:checkFishIsFirst(fishKey)
	local tb = self:getTempData("ff")
	for k, v in pairs(tb) do
		if G_checkIsSameString(v, fishKey) then
			return true
		end
	end
	return false
end

-- 是否有已结算未领奖的关卡
function acHdsgVoApi:checkShowGameResult()
	local vo = self:getAcVo()
	if vo and vo.tempData and next(vo.tempData) ~= nil then
		return true
	end
	return false
end

function acHdsgVoApi:getCurStageKey()
	local vo = self:getAcVo()
	if vo and vo.gameData and vo.gameData[1] then
		return vo.gameData[1]
	end
	return nil
end

-- 获取当前钓鱼游戏的咸鱼币位置间隔（米）
function acHdsgVoApi:getGameCoinDiff()
	local stageKey = self:getCurStageKey()
	if stageKey then
		local stageCfg = self:getCfg("stageList")[stageKey]
		return stageCfg.n1r
	end
	return 10
end

-- 获取任务列表
function acHdsgVoApi:getTaskList()
	local bRet1, bRet2, bRet3 = {}, {}, {}
	local curSch = self:getDailyScore()
	local cfg = self:getCfg("taskList")
	for k, v in pairs(cfg) do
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

-- 是否显示多倍游戏
function acHdsgVoApi:checkShowGameTimes()
	local vo = self:getAcVo()
	if vo and vo.gameStartNum and vo.gameStartNum >= self:getCfg("unlockMult") then
		return true
	end
	return false
end

-- 海钓助力是否可以领奖
function acHdsgVoApi:checkHelpCanReward()
	local cfg = acHdsgVoApi:getCfg("battlePass")
	for k, v in pairs(cfg) do
		local zlState = acHdsgVoApi:getZlState(k)
		if zlState then
			if zlState.basic == 1 or zlState.advanced == 1 or zlState.extra == 1 then
				return true
			end
		end
	end
	return false
end

-- 是否有任务可以领奖
function acHdsgVoApi:checkTaskListCanReward()
	local cfg = self:getCfg("taskList")
	for k, v in pairs(cfg) do
		if self:checkTaskCanReward(v.i) == true then
			return true
		end
	end
	return false
end