acAnniversaryVoApi={
}

function acAnniversaryVoApi:getAcVo()
	if self.vo==nil then
		self.vo=activityVoApi:getActivityVo("anniversary")
	end
	return self.vo
end

function acAnniversaryVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end


function acAnniversaryVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acAnniversaryVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.lastTime then
		isToday=G_isToday(vo.lastTime)
	end
	return isToday
end

function acAnniversaryVoApi:canReward()
	local vo=self:getAcVo()
	if vo==nil then
		return false
	end
	return false
end

function acAnniversaryVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<(vo.et-24*3600) then
		return false
	end
	return true
end

function acAnniversaryVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acAnniversaryVoApi:getExchageList()
	local vo=self:getAcVo()
	if vo.exchange then
		return vo.exchange
	end
	return {}
end

function acAnniversaryVoApi:getExchageCurDrawNumTab1ById(id)
	local vo=self:getAcVo()
	if vo.tbuy then
		for k,v in pairs(vo.tbuy) do
			if k==tostring(id) then
				return v
			end
		end
	end
	return 0
end

function acAnniversaryVoApi:getTabAwardList()
	local vo=self:getAcVo()
	if vo.career then
		return vo.career
	end
	return {}
end

function acAnniversaryVoApi:getTabAwardTitleList()
	local vo=self:getAcVo()
	if vo.carinfo then
		return vo.carinfo
	end
	return {}
end

function acAnniversaryVoApi:getPayNum()
	local vo=self:getAcVo()
	if vo.cnum then
		return vo.cnum
	end
	return 0
end

function acAnniversaryVoApi:getPayState()
	local vo=self:getAcVo()
	if vo.cprz then
		return vo.cprz
	end
	return 0
end

function acAnniversaryVoApi:getPayData()
	local vo=self:getAcVo()
	if vo.costMoney then
		return vo.costMoney
	end
	return 0
end

function acAnniversaryVoApi:getTab2AwardDrawList(id)
	local vo=self:getAcVo()
	if vo.carprz then
		for k,v in pairs(vo.carprz) do
			if k==tostring(id) then
				return 1
			end
		end
	end
	return 0
end

function acAnniversaryVoApi:addMoney(num)
	local vo=self:getAcVo()
	if vo.costMoney then
		if vo.costMoney.needNum==nil then
			vo.costMoney.needNum=0
		end
		vo.costMoney.needNum = vo.costMoney.needNum + num
	end
end

function acAnniversaryVoApi:showSmallDialog(isTouch,isuseami,layerNum,titleStr,bgSrc,dialogSize,bgRect,reward,isXiushi,btnStr,callback)	
	require "luascript/script/game/scene/gamedialog/activityAndNote/acChunjiepanshengSmallDialog"
	local sd=acChunjiepanshengSmallDialog:new()
	sd:init(isTouch,isuseami,layerNum,titleStr,bgSrc,dialogSize,bgRect,reward,isXiushi,btnStr,callback)
end
