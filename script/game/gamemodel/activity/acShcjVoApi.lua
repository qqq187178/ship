acShcjVoApi = {

}
function acShcjVoApi:getAcVo()
	return activityVoApi:getActivityVo("shcj")
end

function acShcjVoApi:getCfg()
	require "luascript/script/config/gameconfig/shcjCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return shcjCfg.cfg1
	end
end

function acShcjVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acShcjVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acShcjVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acShcjVoApi:canReward()
	local vo = self:getAcVo()
	local cfg = self:getCfg()
	if vo then
		local task = vo.task
		for k,v in pairs(task) do
			for k1,v1 in pairs(v) do
				local taskCfg = cfg.taskList[k][k1]
				if v1[1] >= taskCfg.value1 then
					local flag = vo.buyFlag
					if v1[2] == 0 or (v1[3] == 0 and flag == 1) then
						return true
					end
				end
			end
		end
	end
	return false
end

function acShcjVoApi:showDialog(layerNum,refreshCallFunc)
    local acTitle = "activity_shcj_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acShcjDialog")
    local openDialog = acShcjDialog:new(refreshCallFunc)
	local tabTb = {getlocal("ac_shcj_tab1"),getlocal("ac_shcj_tab2")}
    local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end