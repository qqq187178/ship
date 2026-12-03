acBbwVoApi={}

function acBbwVoApi:getAcVo()
	return activityVoApi:getActivityVo("bbw")
end

function acBbwVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
	end
	return str
end

function acBbwVoApi:getRewardTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.et-86400, vo.et)
	end
	return str
end


function acBbwVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		self.refreshTs =  base.serverTime
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

--是否需要重新请求活动数据
function acBbwVoApi:checkIfNeedRefreshAcData()
	if self.refreshTs == nil then
		return true
	end
	if base.serverTime > self.refreshTs + 60 * 3 or base.serverTime > G_getWeeTs(self.refreshTs) + 86400 then
		return true
	end
	return false
end

function acBbwVoApi:setRefreshTs()
	self.refreshTs =  base.serverTime
end

--是否在排行榜领奖时间
function acBbwVoApi:checkIsRankRewardTime()
	local vo = self:getAcVo()
	if vo and base.serverTime > vo.et - 86400 and base.serverTime < vo.et then
		return true
	end
	return false
end

function acBbwVoApi:canReward()
	return false
end

function acBbwVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end


-- 从前一天过度到后一天时重新获取数据
function acBbwVoApi:refresh()
	-- local vo = self:getAcVo()
	-- if vo ~= nil then
	-- 	vo.refreshTs = G_getWeeTs(base.serverTime)+86400+60
	-- 	local function getSuccess()
	-- 		activityVoApi:updateShowState(vo)
	-- 		vo.stateChanged = true
	-- 	end
	-- 	self:getAcData(getSuccess)		
	-- end
end

function acBbwVoApi:getSectionNumCfg()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return {vo.acCfg.sectionNum1,vo.acCfg.sectionNum2,vo.acCfg.sectionNum3,vo.acCfg.sectionNum4}
	end
	return {0,0,0,0}
end

function acBbwVoApi:taskGetLimit()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.getLimit
	end
	return 0
end

--抽奖列表长度
function acBbwVoApi:getTaskListSize()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return SizeOfTable(vo.acCfg.taskList)
	end
	return 0
end

--抽奖列表配置
function acBbwVoApi:getTaskCfgByIndex(taskIndex)
	local vo = self:getAcVo()
	if vo and vo.acCfg and taskIndex then
		return vo.acCfg.taskList[taskIndex]
	end
	return nil
end

--抽奖列表配置
function acBbwVoApi:getTaskRewardCfgByIndex(taskIndex)
	local vo = self:getAcVo()
	if vo and vo.acCfg and taskIndex then
		local cfg = vo.acCfg.taskList[taskIndex]
		if cfg and cfg.r then
            return FormatItem(cfg.r,nil,true),cfg.chanceNum
        end
	end
	return nil
end

--总送礼数（全服/全平台）
function acBbwVoApi:getTotalNum()
	local vo = self:getAcVo()
	if vo and vo.giftNumTotal then
		return vo.giftNumTotal
	end
	return 0
end


function acBbwVoApi:getDmTbBySize()
	local vo = self:getAcVo()
	if vo and vo.dmTb then
		return SizeOfTable(vo.dmTb)
	end
	return 0
end

function acBbwVoApi:getDmTbByIndex(dmIndex)
	local vo = self:getAcVo()
	if vo and vo.dmTb and dmIndex then
		return vo.dmTb[dmIndex]
	end
	return nil
end

--我的抽奖券{当天的，前一天的}
function acBbwVoApi:getMyTicket()
	local vo = self:getAcVo()
	if vo and (vo.ticketTb or vo.ticketPreTb) then
		return vo.ticketTb,vo.ticketPreTb
	end
	return nil
end

--我今日的抽奖次数
function acBbwVoApi:getTaskNum()
	local vo = self:getAcVo()
	if vo and vo.giftNum then
		if G_isToday(vo.giftTs) == true then
			return vo.giftNum
		end 
	end
	return 0
end

--我今日的剩余抽奖次数
function acBbwVoApi:getTaskLeftNum()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.giftNum then
		if G_isToday(vo.giftTs) == true then
			if vo.giftNum < vo.acCfg.getLimit then
				return vo.acCfg.getLimit - vo.giftNum
			end
			return 0
		end
		return vo.acCfg.getLimit 
	end
	return 0
end

--等级奖励配置长度
function acBbwVoApi:getGiftCfgSize()
    local vo = self:getAcVo()
	if vo and vo.acCfg then
		return SizeOfTable(vo.acCfg.giftList)
	end
	return 0
end

----等级奖励配置
function acBbwVoApi:getGiftCfgByIndex(rankIndex)
	local vo = self:getAcVo()
	if vo and vo.acCfg and rankIndex then
		return FormatItem(vo.acCfg.giftList[rankIndex].r,nil,true)
	end
	return nil
end

--是否需要刷新排行数据
function acBbwVoApi:checkIfNeedRefreshRankData()
	local vo = self:getAcVo()
	if vo and vo.luckListTs and G_isToday(vo.luckListTs) == true then
		return false
	end
	return true
end

function acBbwVoApi:getGiftPeopleTb(rankIndex)
	local vo = self:getAcVo()
	if vo and vo.luckList and rankIndex then
		local list = {}
		for i=1,SizeOfTable(vo.luckList) do
			if vo.luckList[i] and vo.luckList[i][4] == rankIndex then
				table.insert(list,vo.luckList[i])
			end
		end
		return list
	end
	return nil
end

function acBbwVoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.bbw then
		        self:updateData(sData.data.bbw)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:bbw_refresh(getSuccess)
end

function acBbwVoApi:buy(taskIndex,callback)
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		local costGems = vo.acCfg.taskList[taskIndex].cost
		if playerVoApi:getGems() >= costGems then
			local function buySuccess(fn,data)
				local ret,sData=base:checkServerData(data)
				G_cancleLoginLoading()
		        if ret==true then
		        	playerVoApi:setGems(playerVoApi:getGems()-costGems)
		        	if sData and sData.data and sData.data.bbw then
				        self:updateData(sData.data.bbw)
				        if sData.data.bbw.r then
		                    local reward=FormatItem(sData.data.bbw.r)
		                    for k,v in pairs(reward) do
		                        G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),false,true)
		                    end
		                    G_showRewardTip(reward,true)
					    end
					    local vo = self:getAcVo()
						if vo then
							local picBox = playerVoApi:getPicOther()
							local apic = ""
							local bpic = ""
							if picBox then
								apic = picBox[1] or ""
								bpic = picBox[2] or ""
							end

							local mydm = {playerVoApi:getUid(),playerVoApi:getPlayerName(),taskIndex,playerVoApi:getPic(),apic,bpic,base.serverTime}
							if vo.dmTb then
								table.insert(vo.dmTb,1,mydm)
							else
								vo.dmTb={mydm}
							end
						end
				    end
				    G_dadian2("ac_bbw_buy_"..taskIndex,1)
				    if callback ~= nil then
			        	callback()
			        end
		        end
		    end
		    G_showLoginLoading()
		    socketHelper:bbw_gift(taskIndex,buySuccess)
		end
	end
end

function acBbwVoApi:getRankData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true and sData and sData.data and sData.data.bbw then
        	self:updateData(sData.data.bbw)
        	if callback then
        		callback()
        	end
        end
    end
    G_showLoginLoading()
    socketHelper:bbw_getRank(getSuccess)
end

function acBbwVoApi:showDialog(layerNum)
	local openDialog=acBbwDialog:new()
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("ac_bbw_title"),true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function acBbwVoApi:showCommonDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acBbwCommonDialog"
	require "luascript/script/game/scene/gamedialog/activityAndNote/acBbwTab1"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acBbwTab2"
    local td = acBbwCommonDialog:new(true)
	local tbArr = {getlocal("ac_bbw_tab1"), getlocal("ac_bbw_tab2")}
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("ac_bbw_title"), true, layerNum)
    sceneGame:addChild(dialog, layerNum)
end

-- 上榜玩家列表
function acBbwVoApi:showLuckerListSD(parent, layerNum, titleStr, peopleTb)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acBbw/acBbwLuckerSDNew"
	local td = acBbwLuckerSDNew:new()
	local params = {layerNum = layerNum+1, parent=parent, titleStr = titleStr, width = 540, height = 700, dataTb={peopleTb=peopleTb}}
	td:init(params)
end

function acBbwVoApi:dispose()

end