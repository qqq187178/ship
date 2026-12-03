acTzjwVoApi={}

function acTzjwVoApi:getAcVo()
	return activityVoApi:getActivityVo("tzjw")
end

function acTzjwVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acTzjwVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		self.refreshTs =  base.serverTime
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

--是否需要重新请求活动数据
function acTzjwVoApi:checkIfNeedRefreshAcData()
	if self.refreshTs == nil then
		return true
	end
	if base.serverTime > G_getWeeTs(self.refreshTs) + 86400 then
		return true
	end
	return false
end

function acTzjwVoApi:setRefreshTs()
	self.refreshTs =  base.serverTime
end

function acTzjwVoApi:canReward()
	if self:checkIFGetAllLvRe() == 0 then
		return true
	end
	local len = self:getTaskRewardListSize()
	for i=1,len do
		local cfg = self:getTaskRewardItemCfg(i)
		if cfg then
			local infoType = cfg[1].type
	        local infoNum = SizeOfTable(cfg)--任务总层数
	        local infoData,getNum = self:getTaskDataByType(infoType)
	        if getNum < infoNum then
	        	local curInfoCfg = cfg[math.min(getNum+1,infoNum)]
		        if infoData >= curInfoCfg.value1 then
		        	return true
		        end
		    end
	    end
	end
	len = self:getExchangeListSize()
	for i=1,len do
		local cfg = self:getExchangeItemCfg(i)
		if cfg and self:getCheckTb(i) == 0 then
            local getNum = self:getExchangedNum(i)
            if getNum < cfg.limit then
            	local pNumTb = self:getPropNumTb()
	            if (cfg.num1 > 0 and pNumTb[1] < cfg.num1) or (cfg.num2 > 0 and pNumTb[2] < cfg.num2) then
	            else
		            return true
	            end 
            end
		end
	end

	return false
end

function acTzjwVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end


-- 从前一天过度到后一天时重新获取数据
function acTzjwVoApi:refresh()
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

function acTzjwVoApi:getPermitLevel()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.levelLimit
	end
	return 30
end

function acTzjwVoApi:getDonateLimit()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.donateLimit
	end
	return 0
end

--阶段奖励配置
function acTzjwVoApi:getLvRewardListCfg()
    local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.lvRewardList
	end
	return {}
end

-- --返回新加道具的配置
function acTzjwVoApi:getPropCfg()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return FormatItem(vo.acCfg.changeItem2[1])[1], FormatItem(vo.acCfg.changeItem2[2])[1]
	end
	return nil
end

--收集材料 任务配置
function acTzjwVoApi:getCollectListCfg()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.collectList
	end
	return nil
end

function acTzjwVoApi:getCollectListSize()
	local listCfg = self:getCollectListCfg()
	if listCfg then
		return SizeOfTable(listCfg)
	end
	return 0
end

function acTzjwVoApi:getCollectItemCfg(index)
	local listCfg = self:getCollectListCfg()
	if listCfg and listCfg[index] then
		return listCfg[index]
	end
	return nil
end


--维修任务配置
function acTzjwVoApi:getTaskRewardListCfg()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.taskRewardList
	end
	return nil
end

function acTzjwVoApi:getTaskRewardListSize()
	local listCfg = self:getTaskRewardListCfg()
	if listCfg then
		return SizeOfTable(listCfg)
	end
	return 0
end

function acTzjwVoApi:getTaskRewardItemCfg(index)
	local listCfg = self:getTaskRewardListCfg()
	if listCfg and listCfg[index] then
		return listCfg[index]
	end
	return nil
end



--获得商店兑换配置
function acTzjwVoApi:getExchangeListCfg()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.shopList
	end
	return nil
end

--获得商店兑换配置
function acTzjwVoApi:getExchangeListSize()
	local listCfg = self:getExchangeListCfg()
	if listCfg then
		return SizeOfTable(listCfg)
	end
	return 0
end

--获得商店兑换配置项
function acTzjwVoApi:getExchangeItemCfg(exchangeIndex)
	local listCfg = self:getExchangeListCfg()
	if listCfg and listCfg[exchangeIndex] then
		return listCfg[exchangeIndex]
	end
	return nil
end


function acTzjwVoApi:getMyExp()
	local vo=self:getAcVo()
	if vo and vo.myExp then
		return vo.myExp
	end
	return 0 
end


function acTzjwVoApi:getCurLvAndExp()
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.lvRewardList then
		local curExp = vo.totalExp
		local curLv = 0
		local len = SizeOfTable(vo.acCfg.lvRewardList)
		for i=1,len do
			if curExp >= vo.acCfg.lvRewardList[i].exp then
				curLv = vo.acCfg.lvRewardList[i].lv
				--达到最大等级时经验保留最大等级经验
				if i < len then
					curExp= curExp - vo.acCfg.lvRewardList[i].exp
				end
			else
				break
			end
		end
		return curLv,curExp
	end
	return 0,0
end

--返回新加道具的拥有数量
function acTzjwVoApi:getPropNumTb()
	local vo=self:getAcVo()
	local version = self:getVersion()
	if vo then
		if version>1 and version == 2 then
			local prop = vo.acCfg.changeItem1[1]
			if prop == "tzjw_p4" then
				return {vo.prop4, vo.prop5, vo.prop6}
			else
				return {vo.prop7, vo.prop5, vo.prop6}
			end
		elseif version == 3 then
			return {vo.prop8, vo.prop9, vo.prop10}
		elseif version == 4 then
			return {vo.prop11, vo.prop12, vo.prop13}
		else
			return {vo.prop1, vo.prop2, vo.prop3}
		end
	end
	return {0,0,0}
end

function acTzjwVoApi:getJoinNum()
	local vo=self:getAcVo()
	if vo and vo.joinNum then
		return vo.joinNum
	end
	return 0
end

--是否参与捐献（在40个人之中）0未参与  1 参与
function acTzjwVoApi:getJoinFlag()
	local vo=self:getAcVo()
	if vo and vo.joinFlag and vo.joinFlag == 1 then
		return true
	end
	return false
end

--获取某阶段完成奖励的领取状态 2 已领取  1可领取 0 不可领取
function acTzjwVoApi:getLvReStateByLv(lv)
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		if vo.lvReGet and vo.lvReGet[lv] and vo.lvReGet[lv] == 1 then
			return 2
		end
        local curLv,curExp = self:getCurLvAndExp()
		if curLv >= lv then
			return 1
		end
	end
	return 0
end

--当前可领取阶段奖励是否都已领取完
function acTzjwVoApi:checkIFGetAllLvRe()
	local vo=self:getAcVo()
	if vo and vo.lvReGet then
		local curLv,curExp = self:getCurLvAndExp()
		if curLv > 0 then
			for i=1,curLv do
				if vo.lvReGet[i] and vo.lvReGet[i] == 1 then
				else
					return 0
				end
			end
		end
		return 1
	end
	return -1
end

function acTzjwVoApi:getDailyTaskDataByType(tType)
	local vo=self:getAcVo()
	if vo and vo.dailyTaskData and vo.dailyTaskData[tType] and SizeOfTable(vo.dailyTaskData[tType]) > 0 then
		return vo.dailyTaskData[tType][2]
	end
	return 0
end

--返回任务进度，领奖次数
function acTzjwVoApi:getTaskDataByType(tType)
	local vo=self:getAcVo()
	if vo and vo.taskData and vo.taskData[tType] and SizeOfTable(vo.taskData[tType]) > 0 then
		return vo.taskData[tType][1],vo.taskData[tType][2]
	end
	return 0,0
end


function acTzjwVoApi:getTaskShowList()
	local tastList = {}
	local len = self:getTaskRewardListSize()
	for i=1,len do
		local cfg = self:getTaskRewardItemCfg(i)
		if cfg then
			local infoType = cfg[1].type
	        local infoNum = SizeOfTable(cfg)--任务总层数
	        local infoData,getNum = self:getTaskDataByType(infoType)
	        local rewardFlag = 1--是否领完全部奖励
	        if getNum < infoNum then
	        	local curInfoCfg = cfg[math.min(getNum+1,infoNum)]
		        if infoData >= curInfoCfg.value1 then
		        	rewardFlag = 0
		        end
		    end
		    table.insert(tastList,{i,rewardFlag})
	    end
	end

	local function sortFunc(a,b)
        if a and b then
            if a[2] == b[2] then
            	return a[1] < b[1]
            end
            return a[2] < b[2]
        end
    end
    table.sort(tastList,sortFunc)
    return tastList
end

--商店道具已兑换数量
function acTzjwVoApi:getExchangedNum(exchangeIndex)
	local vo=self:getAcVo()
	if vo and vo.exchangeTb and vo.exchangeTb[exchangeIndex] then
        return vo.exchangeTb[exchangeIndex]
	end
	return 0
end

function acTzjwVoApi:getCheckTb(idx)
	local vo=self:getAcVo()
	if vo and vo.et then
		local cacheKey="ac_tzjw_check"..playerVoApi:getUid()..vo.et
		return CCUserDefault:sharedUserDefault():getIntegerForKey(cacheKey..idx)
	end
	return 0
end

function acTzjwVoApi:setCheckTb(idx,flag)
	local vo=self:getAcVo()
	if vo and vo.et then
		local cacheKey="ac_tzjw_check"..playerVoApi:getUid()..vo.et
		CCUserDefault:sharedUserDefault():setIntegerForKey(cacheKey..idx,flag)
	end
end

--是否提示过ac_tzjw_sub1_tip1="当前共筑人数已满，您可以继续共筑，获得共筑奖章，但无法提升共筑阶段值，是否继续？",
function acTzjwVoApi:checkIfShowRepairMaxTip()
	if self.repairMaxFlag and self.repairMaxFlag == 1 then
		return true
	end
	return false
end

function acTzjwVoApi:setAfterShowRepairMaxTip()
	self.repairMaxFlag = 1
end

--是否提示过ac_tzjw_sub1_tip2="当前共筑人数已满，您可以继续捐赠，可以获得废电池道具，但无法提升共筑阶段值，是否继续？",
function acTzjwVoApi:checkIfShowDonateMaxTip()
	if self.donateMaxFlag and self.donateMaxFlag == 1 then
		return true
	end
	return false
end

function acTzjwVoApi:setAfterShowDonateMaxTip()
	self.donateMaxFlag = 1
end



function acTzjwVoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.tzjw then
		        self:updateData(sData.data.tzjw)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:tzjw_refresh(getSuccess)
end

--主动维修(支持多选数量)
function acTzjwVoApi:repair(num,callback,repairCost)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
            if sData and sData.data and sData.data.tzjw then
            	playerVoApi:setGems(playerVoApi:getGems()-repairCost)
	        	self:updateData(sData.data.tzjw)
	        	if sData.data.tzjw.reward then
	        		FormatItem2(sData.data.tzjw.reward,true,true)
	        	end
	        	G_dadian2("ac_tzjw_repair",num)
	        end
        	if callback then
        		callback()
        	end
        end
    end
    G_showLoginLoading()
    socketHelper:tzjw_repair(num,getSuccess)
end
--捐献（1次性全部进行捐献）
function acTzjwVoApi:donate(hadNum,callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
            if sData and sData.data and sData.data.tzjw then
	        	self:updateData(sData.data.tzjw)
	        	if sData.data.tzjw.reward then
	        		FormatItem2(sData.data.tzjw.reward,true,true)
	        	end
	        	G_dadian2("ac_tzjw_donate",hadNum)
	        end
        	if callback then
        		callback()
        	end
        end
    end
    G_showLoginLoading()
    socketHelper:tzjw_donate(getSuccess)
end

--一键领取维修阶段奖励
function acTzjwVoApi:getAllLvReward(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
            if sData and sData.data and sData.data.tzjw then
	        	self:updateData(sData.data.tzjw)
	        	if sData.data.tzjw.reward then
	        		FormatItem2(sData.data.tzjw.reward,true,true)
			    end
			end
        	if callback then
        		callback()
        	end
        end
    end
    G_showLoginLoading()
    socketHelper:tzjw_getAllLvReward(getSuccess)
end

--贡献榜
function acTzjwVoApi:getRankData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
            if sData and sData.data and sData.data.tzjw then
	        	self:updateData(sData.data.tzjw)
	        	if sData.data.tzjw.rank then
	        		if callback then
		        		callback(sData.data.tzjw.rank)
		        	end
		        end
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:tzjw_getRank(getSuccess)
end


--领取某阶段的维修奖励
function acTzjwVoApi:getTaskReward(taskIndex,callback)
	local function buySuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.tzjw then
		        self:updateData(sData.data.tzjw)
		        if sData.data.tzjw.reward then
		        	FormatItem2(sData.data.tzjw.reward,true,true)
			    end
			    G_dadian2("ac_tzjw_task_"..taskIndex,1)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:tzjw_getTaskReward(taskIndex,buySuccess)
end

--商店兑换(支持多选兑换数量)
function acTzjwVoApi:exchange(exchangeIndex,exchangeNum,callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
            if sData and sData.data and sData.data.tzjw then
	        	self:updateData(sData.data.tzjw)
	        	if sData.data.tzjw.reward then
		        	FormatItem2(sData.data.tzjw.reward,true,true)
			    end
			    G_dadian2("ac_tzjw_exchange_"..exchangeIndex,exchangeNum)
			end
        	if callback then
        		callback()
        	end
        end
    end
    G_showLoginLoading()
    socketHelper:tzjw_exchange(exchangeIndex,exchangeNum,getSuccess)
end

function acTzjwVoApi:showMainDialog(layerNum)
	local permitLevel = self:getPermitLevel()
	if playerVoApi:getPlayerLevel() < permitLevel then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{permitLevel}),28)
        do return end
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjwDialog"
	local openDialog=acTzjwDialog:new()
	local titleName = getlocal("ac_tzjw_title")
    local tzjwVersion = self:getVersion( )
    if tzjwVersion>1 then
        titleName = getlocal("ac_tzjw_title_v"..tzjwVersion)
    end
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,titleName,true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function acTzjwVoApi:showSubDialog(subIndex,layerNum,parent)
	local td
	if subIndex == 1 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjw/acTzjwTab1"
	    td = acTzjwTab1:new(parent)
	elseif subIndex == 2 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjw/acTzjwTab2"
	    td = acTzjwTab2:new(parent)
	elseif subIndex == 3 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjw/acTzjwTab3"
	    td = acTzjwTab3:new(parent)
	elseif subIndex == 4 then
		require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjw/acTzjwTab4"
	    td = acTzjwTab4:new(parent)
	elseif subIndex == 5 then
		local acVo = activityVoApi:getActivityVo("zsfd")
		if acVo and acVo.acCfg then
			if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("local_war_level_limit", {acVo.acCfg.levelLimit}), 30)
				do return end
			end
		end
		if acVo == nil or activityVoApi:isStart(acVo) == false then
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
			return
		end
		G_closeAllCommonDialog()
		acZsfdVoApi:showDialog(layerNum)
		return
	elseif subIndex == 6 then
		local acVo = activityVoApi:getActivityVo("pjlx")
		if acVo and acVo.acCfg then
			if acVo.acCfg.levelLimit and (acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() < acVo.acCfg.levelLimit) then
				smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("local_war_level_limit", {acVo.acCfg.levelLimit}), 30)
				do return end
			end
		end
		if acVo == nil or activityVoApi:isStart(acVo) == false then
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage180"), 28)
			return
		end
		G_closeAllCommonDialog()
		acPjlxVoApi:showDialog(layerNum)
		return
	end
	local version = self:getVersion()
	local titleLbName = getlocal("ac_tzjw_sub"..subIndex)
        if version>1 then
            titleLbName = getlocal("ac_tzjw_sub"..subIndex.."_v"..version)
        end
    local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,titleLbName,true,layerNum);
    sceneGame:addChild(vd,layerNum)
    return td
end

function acTzjwVoApi:dispose()

end
