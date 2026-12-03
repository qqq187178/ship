acQghdVoApi={}

function acQghdVoApi:getAcVo()
	return activityVoApi:getActivityVo("qghd")
end

function acQghdVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acQghdVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		self.refreshTs = base.serverTime
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

--是否需要重新请求活动数据
function acQghdVoApi:checkIfNeedRefreshAcData()
	if self.refreshTs == nil then
		return true
	end
	if base.serverTime > G_getWeeTs(self.refreshTs) + 86400 then
		return true
	end
	return false
end

function acQghdVoApi:setRefreshTs()
	self.refreshTs =  base.serverTime
end

--玩家购买成功后重新请求数据
function acQghdVoApi:resetRefreshTs()
	self.refreshTs = nil
end

function acQghdVoApi:canReward()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.status then
		for i=1,vo.acCfg.openDay do
			if vo.status[i][1] > vo.status[i][2] then
				return true
			end
		end
	end
	return false
end

function acQghdVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

-- 从前一天过度到后一天时重新获取数据
function acQghdVoApi:refresh()
end

function acQghdVoApi:getPermitLevel()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.levelLimit
	end
	return nil
end

function acQghdVoApi:getOpenDays()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.openDay
	end
	return nil
end


--获得商店兑换配置
function acQghdVoApi:getExtraRewardTbById(rewardId)
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg[rewardId] then
		return FormatItem(vo.acCfg[rewardId].reward,nil,true)
	end
	return nil
end


function acQghdVoApi:getSureRewardCfgByDay(dayIndex)
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardList then
		for k,v in pairs(vo.acCfg.rewardList) do
			if v and v.day == dayIndex then
				return v
			end
		end
	end
	return nil
end


--是否某天的抢购已开启
function acQghdVoApi:checkIfOpened(dayIndex)
	local st = self:getStartZeroTs()
	if base.serverTime > st + (dayIndex-1) * 86400 then
		return true
	end
	return false
end

--  -1 不可购买 0 可购买(只有当天可以购买，过期不可以购买，但是过期可以领取奖励) 1 已购买 2已领取全部奖励
function acQghdVoApi:getStatusByDay(dayIndex)
	local vo=self:getAcVo()
	if vo and vo.status and vo.status[dayIndex] then
		if vo.status[dayIndex][1] > 0 then
			if vo.status[dayIndex][1] > vo.status[dayIndex][2] then
				return 1
			end
			return 2
		else
			local st = self:getStartZeroTs()
			if base.serverTime > st + (dayIndex-1) * 86400 and base.serverTime < st + dayIndex * 86400 then
				return 0
			end
            return -1
		end
	end
	return -1 
end

--获取某天已经获得的额外奖励
function acQghdVoApi:getHadExtraReward(dayIndex)
	local vo=self:getAcVo()
	if vo and vo.status and vo.status[dayIndex] then
		if vo.status[dayIndex][3] and type(vo.status[dayIndex][3]) == "table"  then
			return FormatItem(vo.status[dayIndex][3])[1]
		end
	end
	return nil
end

function acQghdVoApi:getStartZeroTs()
	local vo=self:getAcVo()
	if vo and vo.st then
		return G_getWeeTs(vo.st)
	end
	return nil
end


function acQghdVoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.qghd then
		        self:updateData(sData.data.qghd)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:qghd_refresh(getSuccess)
end


--领取奖励
function acQghdVoApi:getReward(dayIndex,callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
            if sData and sData.data and sData.data.qghd then
	        	self:updateData(sData.data.qghd)
	        	if sData.data.qghd.reward then
		        	FormatItem2(sData.data.qghd.reward,true,true)
			    end
			    G_dadian2("ac_qghd_get_"..dayIndex,1)
			end
        	if callback then
        		callback()
        	end
        end
    end
    G_showLoginLoading()
    socketHelper:qghd_getReward(dayIndex,getSuccess)
end

function acQghdVoApi:showMainDialog(layerNum)
	local permitLevel = self:getPermitLevel()
	if playerVoApi:getPlayerLevel() < permitLevel then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{permitLevel}),28)
        do return end
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acQghdDialog"
	local openDialog=acQghdDialog:new()
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("ac_qghd_title"),true,layerNum);
    sceneGame:addChild(vd,layerNum)
end


function acQghdVoApi:dispose()

end
