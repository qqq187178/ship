acSilentHunterVoApi = {}

function acSilentHunterVoApi:getAcVo()
	return activityVoApi:getActivityVo("silentHunter")
end

function acSilentHunterVoApi:canReward()
	local acVo=self:getAcVo()
	local reNum=acSilentHunterVoApi:getRecharge()
    local drawEdNum=acSilentHunterVoApi:getDrawEdNum()
    local totalGoldNum=acSilentHunterVoApi:getPayGoldNum()
    local curGoldNum=totalGoldNum-reNum*drawEdNum
    if curGoldNum>=reNum then
    	return true
    end

    if acVo.tk then
	    for k,v in pairs(acVo.tk) do
	    	if v.r==1 then
	    		return true
	    	end
		end
	end

	return false
end

function acSilentHunterVoApi:getFlash1()
	local vo=self:getAcVo()
	if vo and vo.flash1 then
		return vo.flash1
	end
	return {}
end

function acSilentHunterVoApi:getFlash2()
	local vo=self:getAcVo()
	if vo and vo.flash2 then
		return vo.flash2
	end
	return {}
end

function acSilentHunterVoApi:getFlash_task()
	local vo=self:getAcVo()
	if vo and vo.taskFlashList then
		return vo.taskFlashList
	end
	return {}
end

function acSilentHunterVoApi:getRward1()
	local vo=self:getAcVo()
	if vo and vo.reward1 then
		return vo.reward1
	end
	return {}
end
function acSilentHunterVoApi:getLimit()
	local vo=self:getAcVo()
	if vo and vo.limit then
		return vo.limit
	end
	return 0
end
function acSilentHunterVoApi:getRecharge()
	local vo=self:getAcVo()
	if vo and vo.recharge then
		return vo.recharge
	end
	return 0
end
function acSilentHunterVoApi:getGoods()
	local vo=self:getAcVo()
	if vo and vo.goods then
		return vo.goods
	end
	return {}
end
function acSilentHunterVoApi:getCost()
	local vo=self:getAcVo()
	if vo and vo.cost then
		return vo.cost
	end
	return 0
end
function acSilentHunterVoApi:getCanBuyNum()
	local vo=self:getAcVo()
	if vo and vo.buylimit then
		return vo.buylimit-(vo.sell or 0)
	end
	return 0
end
function acSilentHunterVoApi:getPrice()
	local vo=self:getAcVo()
	if vo and vo.price then
		return vo.price
	end
	return 0
end
function acSilentHunterVoApi:getDrawEdNum()
	local vo=self:getAcVo()
	if vo and vo.drawEdNum then
		return vo.drawEdNum
	end
	return 0
end
function acSilentHunterVoApi:getPayGoldNum()
	local vo=self:getAcVo()
	if vo and vo.payGoldNum then
		return vo.payGoldNum
	end
	return 0
end

function acSilentHunterVoApi:updateSpecialData(data)
	local vo=self:getAcVo()
	vo:updateSpecialData(data)
end

function acSilentHunterVoApi:addTotalMoney(goldNum)
	local vo=self:getAcVo()
	vo.payGoldNum=(vo.payGoldNum or 0)+goldNum
	vo.stateChanged = true
end

function acSilentHunterVoApi:getCurrentTaskState()
	local acVo=self:getAcVo()
	local taskTb={}
	for k,v in pairs(acVo.taskList) do
		local index=v.index+1000
		local haveNum=0

		if acVo.tk then
			for kk,vv in pairs(acVo.tk) do
				if k==kk then
					-- 0未完成 1可领取2已领取
					if vv.r==0 then
						index=v.index+1000
					elseif vv.r==1 then
						index=v.index
					elseif vv.r==2 then
						index=v.index+10000
					end
					haveNum=vv.n
				end
			end
		end

		-- 完成（已领取） index=v.index+10000
		-- 未完成 index=v.index+1000
		-- 可领取 index=v.index
		table.insert(taskTb,{index=index,value={key=k,needNum=v.num,reward=v.reward},haveNum=haveNum})
		
	end

	local function sortFunc(a,b)
		return a.index<b.index
	end
	table.sort(taskTb,sortFunc)
	return taskTb
end
