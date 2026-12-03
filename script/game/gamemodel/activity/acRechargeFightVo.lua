acRechargeFightVo=activityVo:new()
function acRechargeFightVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.over = false
	self.canDrawNum = 0 --可以领的
	self.drawedNum = 0 --领过的
	self.curNum = 0 --当前的
	self.maxNum = 0 --上限
	return nc
end

function acRechargeFightVo:updateSpecialData(data)
	if(data.rechargeUppLimit) then
		self.maxNum = data.rechargeUppLimit
	end
	if data.v then
		self.drawedNum = data.v
	end
	if data.c then
		self.curNum = data.c
	end
	self.canDrawNum = self.curNum - self.drawedNum;

	local vo=activityVoApi:getActivityVo("firstRecharge")
	if(vo and vo.hasData==true and activityVoApi:isStart(vo))then
		self.over=true
	else
		self.over=false
	end
	if(self.drawedNum >= self.maxNum) then
		self.over = true
	end

	if(eventDispatcher:hasEventHandler("activity.firstRechargeComplete",self.onActivityChangeListener)==false)then
		eventDispatcher:addEventListener("activity.firstRechargeComplete",self.onActivityChangeListener)
	end
end

function acRechargeFightVo:onActivityChangeListener(event,data)
	local vo=activityVoApi:getActivityVo("firstRecharge")
	local selfVo=acRechargeFightVoApi:getAcVo()
	if(vo and vo.hasData==true and activityVoApi:isStart(vo))then
		selfVo.over=true
	else
		selfVo.over=false
	end
end

function acRechargeFightVo:onRechargeSuccess(gem)
	if(gem and gem>0)then
		activityVoApi:updateShowState(self)
		self.stateChanged = true -- 强制更新数据
	end
end

function acRechargeFightVo:clear()
	eventDispatcher:removeEventListener("activity.firstRechargeComplete",self.onActivityChangeListener)
end
