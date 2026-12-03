acXpyfsVoApi={}

function acXpyfsVoApi:getAcVo()
	return activityVoApi:getActivityVo("xpyfs")
end

function acXpyfsVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXpyfsVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acXpyfsVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXpyfsVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	
	return false
end

function acXpyfsVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXpyfsVoApi:get(callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.xpyfs then
				self:updateData(sData.data.xpyfs)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acXpyfs_get(realSwitchSubTab)
end

function acXpyfsVoApi:buy(id,callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			local vo = self:getAcVo()
			local cfg=self:getCfg()


			if sData.data.xpyfs.reward then
				FormatItem2(sData.data.xpyfs.reward,true,true)
			end

			if sData.data.xpyfs then
				self:updateData(sData.data.xpyfs)
			end
			if callBack then
				callBack(sData.data.xpyfs)
			end
		end
	end
	socketHelper:acXpyfs_buy(id,realSwitchSubTab)
end

function acXpyfsVoApi:acXpyfs_receive(id, callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then

			if sData.data.xpyfs then
				self:updateData(sData.data.xpyfs)
				if sData.data.xpyfs.reward then
					FormatItem2(sData.data.xpyfs.reward,true,true)
				end
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acXpyfs_receive(id,realSwitchSubTab)
end

function acXpyfsVoApi:getTaskState(idx)-- 0 未完成 1 待领取奖励 2 已领取奖励
	local vo = self:getAcVo()
	local cfg=self:getCfg()
	if vo and cfg and vo.task then
		local taskCfg = cfg.task[idx]
		local needValue = taskCfg.para
		local drawNum = vo.task["i"..idx][2]
		local curValue = vo.task["i"..idx][1] - needValue*drawNum
		if drawNum >= (taskCfg.lim or 9999999) then
			return 2
		else
			if math.floor(vo.task["i"..idx][1]/needValue) > drawNum then
				return 1,math.min(math.floor(curValue/needValue),(taskCfg.lim or 99999999) - drawNum)
			else
				-- if taskCfg.key=="dl2" then
				-- 	return 2
				-- else
					return 0
				-- end
			end
		end

		return 2
	end
end

-- 商店兑换弹板
function acXpyfsVoApi:showExchangeSD(layerNum, shopIndex, callBack)
    local td = acXpyfsExchangeSD:new(shopIndex, callBack)
    local titleStr = getlocal("mechaGame_lb_exchange")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 460, noTouch = true, dataTb={}}
    td:init(params)
end

