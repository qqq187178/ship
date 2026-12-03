acSjbqdVoApi = {

}
function acSjbqdVoApi:getAcVo()
	return activityVoApi:getActivityVo("sjbqd")
end
function acSjbqdVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end
function acSjbqdVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acSjbqdVoApi:curDay()
	local vo = self:getAcVo()
	return math.ceil((base.serverTime - G_getWeeTs(vo.st))/60/60/24)
end

function acSjbqdVoApi:canReward()
    return not self:isToday()
end

function acSjbqdVoApi:showDialog(layerNum,closeCallFunc)
	local acTitle="activity_sjbqd_title"
	require "luascript/script/game/scene/gamedialog/activityAndNote/acSjbqdDialog"
	local openDialog=acSjbqdDialog:new(closeCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, {"worldCup_close1.png","worldCup_close1.png","worldCup_close1.png"}, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

function acSjbqdVoApi:showBuyDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQsjcBuySD"
    local td = acQsjcBuySD:new()
    local params = {layerNum = layerNum, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 538, height = 720}
    td:init(params)
end

function acSjbqdVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end