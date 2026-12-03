fightCompensateVoApi=
{
	
}
require "luascript/script/config/gameconfig/fightCompensateCfg"

function fightCompensateVoApi:setRewardState(param)
	self.haveRewardP = param
end

function fightCompensateVoApi:haveReward()
	if self.haveRewardP and self.haveRewardP == 1 then
		return true
	end
	return false
end

function fightCompensateVoApi:showDialog(layerNum,params,closeCallBack)
	require "luascript/script/game/scene/gamedialog/fightCompensate/fightCompensateSmallDialog"
    local td=fightCompensateSmallDialog:new()
    td:init(layerNum,params,closeCallBack)
end

function fightCompensateVoApi:setData(data)
	self.fdata = {}
	for k, v in pairs(data) do
		local tempdata = {st=0,et=0,r={}}
		tempdata.st = v.st-- + fightCompensateCfg.waitSeconds
		tempdata.et = v.st + v.rs-- + fightCompensateCfg.waitSeconds
		tempdata.r = v.rewards
		self.fdata[k] = tempdata
	end
end

function fightCompensateVoApi:getData()
	if self.fdata then
		return self.fdata
	end
	return 0
end