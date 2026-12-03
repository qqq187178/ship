acHbyVoApi={
	name="hby"
}

function acHbyVoApi:getAcVo()
	return activityVoApi:getActivityVo(self.name)
end

function acHbyVoApi:getName()
	return self.name
end

function acHbyVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acHbyVoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		vo:updateData(data)
	end
end

function acHbyVoApi:canReward()
	local index = self:getRainingIndex()
    --红包雨期未抢到且未抢光
    if index > 0 and self:isGrabedByIndex(index) == false and self:isNotGrabedAllByIndex(index) == true then
	    return true
	end
	return false
end

function acHbyVoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

--活动开始的0点时间戳
function acHbyVoApi:getStartZeroTs()
	local vo=self:getAcVo()
	if vo and vo.st then
		return G_getWeeTs(vo.st)
	end
	return nil
end

--是否抢到某红包
function acHbyVoApi:isGrabedByIndex(index)
	local vo=self:getAcVo()
	if vo and vo.status and index > 0 and index <= SizeOfTable(vo.status) then
		return vo.status[index] == 1
	end
	return false
end

--某红包是否未被抢光
function acHbyVoApi:isNotGrabedAllByIndex(index)
	local vo=self:getAcVo()
	if vo and vo.grabedTb and index > 0 and index <= SizeOfTable(vo.grabedTb) then
		local cfg = self:getRewardCfgByIndex(index)
		if cfg and vo.grabedTb[index] < cfg.limit then
			return true
		end
	end
	return false
end

--玩家等级限制
function acHbyVoApi:getPermitLevel()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.levelLimit
	end
	return nil
end

--获取红包持续时间
function acHbyVoApi:getRedBagDuration()
	local vo = self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.duration
	end
	return 0
end

--返回奖励配置的大小
function acHbyVoApi:getRewardCfgSize()
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardList then
		return SizeOfTable(vo.acCfg.rewardList)
	end
	return 0
end

--根据index返回奖励配置
function acHbyVoApi:getRewardCfgByIndex(index)
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardList then
		return vo.acCfg.rewardList[index]
	end
	return nil
end

--根据奖池id返回格式化后的奖励集合
function acHbyVoApi:getRewardTbByPool(poolId)
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.acCfg[poolId] then
		return FormatItem(vo.acCfg[poolId].reward,nil,true)
	end
	return nil
end

--显示当前需要展示的index
function acHbyVoApi:getCurIndexForShow()
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardList then
		local len = SizeOfTable(vo.acCfg.rewardList)
		local ts = G_getWeeTs(vo.st)--活动开始的0点时间戳
		local cfg,curTs,startTs,endTs
		for i=1,len do
			cfg = vo.acCfg.rewardList[i]
	        curTs = ts+86400*(cfg.day-1)--此次红包雨当天的0点时间戳
	        startTs = curTs + cfg.openTime * 3600--此次红包雨的开始时间戳
	        endTs = startTs + vo.acCfg.duration--此次红包雨的结束时间戳
	        if base.serverTime < endTs then
	           return i
	        end	 	
		end
        return len
	end
	return 1
end

--返回当前所在红包雨期间Index，可以用来判断当前是否在红包雨期间
function acHbyVoApi:getRainingIndex()
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardList then
		local ts = G_getWeeTs(vo.st)--活动开始的0点时间戳
		local cfg,curTs,startTs,endTs
		for i=1,SizeOfTable(vo.acCfg.rewardList) do
			cfg = vo.acCfg.rewardList[i]
	        curTs = ts+86400*(cfg.day-1)--此次红包雨当天的0点时间戳
	        startTs = curTs + cfg.openTime * 3600--此次红包雨的开始时间戳
	        endTs = startTs + vo.acCfg.duration--此次红包雨的结束时间戳
	        if base.serverTime > startTs and base.serverTime < endTs then
	           return i
	        end	 	
		end 
	end
	return 0
end

--根据时间戳判断是当天第几次奖励
function acHbyVoApi:getRainingIndexByTime(time)
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.rewardList then
		local ts = G_getWeeTs(vo.st)--活动开始的0点时间戳
		local cfg,curTs,startTs,endTs
		for i=1,SizeOfTable(vo.acCfg.rewardList) do
			cfg = vo.acCfg.rewardList[i]
	        curTs = ts+86400*(cfg.day-1)--此次红包雨当天的0点时间戳
	        startTs = curTs + cfg.openTime * 3600--此次红包雨的开始时间戳
	        endTs = startTs + vo.acCfg.duration--此次红包雨的结束时间戳
	        if time >= startTs - 600 and time <= endTs + 600 then--时间范围扩大10分钟，防止前后端时间延迟
	           return cfg.times
	        end	 	
		end 
	end
	return 0
end

function acHbyVoApi:showMainDialog(layerNum)
	local permitLevel = self:getPermitLevel()
	if permitLevel and playerVoApi:getPlayerLevel() < permitLevel then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{permitLevel}),28)
        do return end
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acHbyDialog"
	local openDialog=acHbyDialog:new()
    openDialog:initTableView(layerNum)
end

function acHbyVoApi:showRewardDialog(layerNum,rewardTb,playEffect)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acHbyRewardSDialog"
    local td=acHbyRewardSDialog:new()
    td:init(layerNum,getlocal("ac_hby_reward"), rewardTb, playEffect)
end

function acHbyVoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		-- G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.hby then
		        self:updateData(sData.data.hby)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    -- G_showLoginLoading()
    socketHelper:hby_refresh(getSuccess)
end

--抢购红包
function acHbyVoApi:getReward(callback)
	local index = self:getRainingIndex()
	if index > 0 and self:isGrabedByIndex(index) == false then
		if self:isNotGrabedAllByIndex(index) == true then
			local function getSuccess(fn,data)
				local ret,sData=base:checkServerData(data)
				G_cancleLoginLoading()
		        if ret==true then
		        	if sData and sData.data and sData.data.hby then
				        self:updateData(sData.data.hby)
				        if sData.data.hby.reward then
							accessoryVoApi:justRefreshData(function ()end)
				        	local cfg = self:getRewardCfgByIndex(index)--此次红包雨的配置
							local extraRewardTb = self:getRewardTbByPool(cfg.pool)
							local flashReward--大奖
							if extraRewardTb then
								for k,v in pairs(extraRewardTb) do
									if v and v.isflash then
										flashReward = v
										break
									end
								end
							end
				        	local award=FormatItem(sData.data.hby.reward) or {}
							for k,v in pairs(award) do
								G_addPlayerAward(v.type,v.key,v.id,v.num)
								if flashReward then
									if v.type == flashReward.type and v.key == flashReward.key and v.num == flashReward.num then
										local message={key="ac_hby_msg",param={playerVoApi:getPlayerName(),v.name.." x"..v.num}}
						                chatVoApi:sendSystemMessage(message)
									end
								end
							end
							if callback ~= nil and SizeOfTable(award) > 0 then
					        	callback(award)
								self:daDian(index,1)
							else
								smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hby_noTip"),30)
					        end
			            elseif sData.data.hby.success == 0 then
			            	if callback ~= nil then
					        	callback()
					        end
			            	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hby_noTip"),30)
				        end
				    end
		        end
		    end
		    G_showLoginLoading()
		    socketHelper:hby_getReward(getSuccess)
		else
			if callback ~= nil then
	        	callback()
	        end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hby_noTip"),30)
		end
    end
end

function acHbyVoApi:daDian(index, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_hby_"..index
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

function acHbyVoApi:dispose()
end
