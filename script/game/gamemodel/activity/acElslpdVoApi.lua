acElslpdVoApi = {

}

function acElslpdVoApi:getAcVo()
	return activityVoApi:getActivityVo("elslpd")
end

function acElslpdVoApi:getCfg()
	require "luascript/script/config/gameconfig/elslpdCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return elslpdCfg.cfg1
	end
end

function acElslpdVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acElslpdVoApi:canReward()
	local vo = self:getAcVo()
	if vo == nil or vo.acCfg == nil or vo.roundNum == nil then
		return false
	end
	for i=1, #vo.acCfg.times do
		local need = vo.acCfg.times[i]  +  vo.acCfg.times[#vo.acCfg.times] * (vo.roundNum - 1)
		if need > vo.totalDraw or vo.drawList[i] > 0 then
		else
			return true
		end
	end
    return false
end

function acElslpdVoApi:showDialog(layerNum)
	local acTitle = "activity_elslpd_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acElslpdDialog")
    local openDialog = acElslpdDialog:new()
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end