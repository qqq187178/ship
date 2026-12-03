acShjx2VoApi={
	name="sjhx2"
}

function acShjx2VoApi:getAcVo()
	return activityVoApi:getActivityVo("sjhx2")
end

function acShjx2VoApi:getCfg()
	require("luascript/script/config/gameconfig/sjhx2Cfg")
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return sjhxgCfg.cfg1
	end
end

function acShjx2VoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acShjx2VoApi:getDuration()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.duration
	end
	return 1
end

function acShjx2VoApi:getActivateLimit()
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg.activateLimit
	end
	return 0
end

function acShjx2VoApi:getBuffListByQuality()
	local list = {}
	local vo=self:getAcVo()
	if vo and vo.acCfg and vo.acCfg.buffList then
		for i=1,SizeOfTable(vo.acCfg.buffList) do
            local quality = vo.acCfg.buffList[i].quality
            local hadIndex
			for k,v in pairs(list) do
				if v and v[1] == quality then
					hadIndex = k
					break
				end
			end
			if hadIndex == nil then
				hadIndex = SizeOfTable(list)+1
				list[hadIndex] = {}
				list[hadIndex][1] = quality
				list[hadIndex][2] = {}
			end
			table.insert(list[hadIndex][2],vo.acCfg.buffList[i].index)
		end
		local function sortFunc(a,b)
            if a and b then
                return a[1]<b[1]
            end
        end
        table.sort(list,sortFunc)
	end
	-- print("~~~~~~~~~list: ")
	-- G_dayin(list)
	return list
end

function acShjx2VoApi:updateData(data)
	local vo=self:getAcVo()
	if vo then
		self.refreshTs =  base.serverTime
		vo:updateData(data)
		activityVoApi:updateShowState(vo)
	end
end

--是否需要重新请求活动数据
function acShjx2VoApi:checkIfNeedRefreshAcData()
	if self.refreshTs and base.serverTime > G_getWeeTs(self.refreshTs) + 86400 then
		return true
	end
	return false
end

function acShjx2VoApi:setRefreshTs()
	self.refreshTs =  base.serverTime
end

function acShjx2VoApi:canReward()
	if self:checkIfCanRefresh() == true then
		local needGems  = self:getRefreshCost()
		if needGems and needGems == 0 then
			return true
		end
	end
	return false
end

function acShjx2VoApi:getVersion( )
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

--是否可以刷新buff
function acShjx2VoApi:checkIfCanRefresh()
	local vo = self:getAcVo()
	if vo then
		--buff有效期间不能刷新，没有激活次数时也不能刷新
		if (vo.buffIndex and vo.buffIndex > 0 and vo.buffEndTs and vo.buffEndTs > base.serverTime) or self:getCanActivitionNum() <= 0 then
			return false
	    end 
		return true
    end
    return false
end

--刷新buff花费钻石
function acShjx2VoApi:getRefreshCost()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.refreshNum then
        return vo.acCfg.refreshCost[math.min(vo.refreshNum+1,SizeOfTable(vo.acCfg.refreshCost))]
	end
	return nil
end

--是否可以激活buff
function acShjx2VoApi:checkIfCanActivition()
	local vo = self:getAcVo()
	local num = self:getCanActivitionNum()
	if vo and vo.buffIndex and vo.buffIndex > 0 and vo.buffEndTs and vo.buffEndTs == 0 and num > 0 then
		return true
    end
    if num > 0 then
	    return false,1--未刷新buff
	end
	return false,2--激活次数不足
end

--当日可激活次数
function acShjx2VoApi:getCanActivitionNum()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.activationNum and vo.activationTs then
		if G_isToday(vo.activationTs) == true then
			return math.max(0,vo.acCfg.activateLimit - vo.activationNum)
		end
		return vo.acCfg.activateLimit
	end
	return 0
end

--刷新出来的buffIndex
function acShjx2VoApi:getCurBuffCfg()
	local vo = self:getAcVo()
	if vo and vo.acCfg and vo.buffIndex and vo.buffIndex > 0  and vo.buffIndex <= SizeOfTable(vo.acCfg.buffList) then
		if vo.buffEndTs == 0 or vo.buffEndTs > base.serverTime then
			return vo.acCfg.buffList[vo.buffIndex]
		end
	end
	return nil
end

--生效中的buffIndex
-- function acShjx2VoApi:getEffectBuffId()
-- 	local vo = self:getAcVo()
-- 	if vo and vo.buffIndex and vo.buffIndex > 0 and vo.buffEndTs and vo.buffEndTs > base.serverTime then
-- 		return vo.buffIndex
-- 	end
-- 	return nil
-- end

function acShjx2VoApi:getAcData(callback)
	local function getSuccess(fn,data)
		local ret,sData=base:checkServerData(data)
		G_cancleLoginLoading()
        if ret==true then
        	if sData and sData.data and sData.data.sjhx then
		        self:updateData(sData.data.sjhx)
		    end
		    if callback ~= nil then
	        	callback()
	        end
        end
    end
    G_showLoginLoading()
    socketHelper:sjhx_refresh(getSuccess)
end

--刷新buff
function acShjx2VoApi:refreshBuff(callback,layerNum)
	if self:checkIfCanRefresh() == false then
		do return end
	end
	local needGems  = self:getRefreshCost()
	if needGems then
	    if playerVoApi:getGems() >= needGems then
			local function refreshSuccess(fn,data)
				local ret,sData=base:checkServerData(data)
				G_cancleLoginLoading()
		        if ret==true then
		        	if sData and sData.data and sData.data.sjhx then
				        self:updateData(sData.data.sjhx)
				    end
				    playerVoApi:setGems(playerVoApi:getGems()-needGems)
				    if needGems > 0 then
				    	self:daDian(1,1)--更改次数（去免费）
				    	self:daDian(2,needGems)--更改总花费钻石数
				    end
				    if callback ~= nil then
			        	callback()
			        end
		        end
		    end
		    G_showLoginLoading()
		    socketHelper:sjhx_refreshBuff(needGems,refreshSuccess)
		else
			GemsNotEnoughDialog(nil,nil,needGems-playerVoApi:getGems(),layerNum,needGems)
		end
	end
end

--激活buff
function acShjx2VoApi:activitionBuff(callback)
	local can,flag = self:checkIfCanActivition()
	if can == true then
		local function activitionSuccess(fn,data)
			local ret,sData=base:checkServerData(data)
			G_cancleLoginLoading()
	        if ret==true then
	        	if sData and sData.data and sData.data.sjhx then
			        self:updateData(sData.data.sjhx)
			    end
			    self:daDian(3,1)--激活次数
			    if callback ~= nil then
		        	callback()
		        end
	        end
	    end
	    G_showLoginLoading()
	    socketHelper:sjhx_activitionBuff(activitionSuccess)
	else
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sjhx_activation_fail_"..flag),30)
	end
end

function acShjx2VoApi:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = "ac_sjhx_"..type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

function acShjx2VoApi:getIdxByBid(bid)
	local cfg = self:getCfg()
    local buffList = {}
    for k,v in pairs(cfg.optionalReward2) do
        table.insert(buffList,k)
    end
	
    local comp = function(a,b)
        local a1 = tonumber(string.sub(a,2))
        local b1 = tonumber(string.sub(b,2))
        return a1 < b1
    end
    table.sort(buffList,comp)
	for k,v in pairs(buffList) do
		if v == bid then
			return k
		end
	end
end

function acShjx2VoApi:getCurBuff()
	local vo = self:getAcVo()
	if vo and vo.ab and vo.buffTime and vo.buffTime > base.serverTime then
		return vo.ab
	else
		return nil
	end
end

function acShjx2VoApi:dispose()
end