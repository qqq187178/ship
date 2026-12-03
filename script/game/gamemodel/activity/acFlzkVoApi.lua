acFlzkVoApi={
	
}

function acFlzkVoApi:getAcVo()
	return activityVoApi:getActivityVo("flzk")
end

function acFlzkVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFlzkVoApi:canReward()
	local vo=self:getAcVo()
    if vo and vo.task ~= nil then 
        for k,v in pairs(vo.acCfg.taskList) do
            local cfg = v
            local info = vo.task[cfg.index]
            if info[1] >= cfg.value  and info[2] <= 0 then
                return true
            end
        end
    end
	return false
end

function acFlzkVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end

function acFlzkVoApi:getTaskInfo()
	local vo = self:getAcVo()

	local tb = {}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg = v
		local info = vo.task[cfg.index]
		local sortIdx = cfg.index
		if info[2] > 0 then
			sortIdx = cfg.index + 1000
		elseif info[1] >= cfg.value then
			sortIdx = cfg.index + 10
		else
			sortIdx = cfg.index + 100
		end
		table.insert(tb, {cfg = cfg, info = info, sortIdx = sortIdx})
	end
    
    local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

function acFlzkVoApi:showDialog(layerNum,version,titleKey)
	local vo=self:getAcVo()
	local acTitle="activity_flzk_title"
	if titleKey then
		acTitle = titleKey
	end
    require("luascript/script/game/scene/gamedialog/activityAndNote/acFlzkDialog")
	local openDialog=acFlzkDialog:new()
	self.opendl = openDialog
	local tabTb = {getlocal("ac_flzk_tab1"),getlocal("ac_flzk_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end

