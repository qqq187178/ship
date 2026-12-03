acHdlzVoApi={
	
}

function acHdlzVoApi:getAcVo()
	return activityVoApi:getActivityVo("hdlz")
end

function acHdlzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHdlzVoApi:getTaskCfg()
	local vo=self:getAcVo()
    local cfg=vo.acCfg.taskList
    local info=vo.task

    local cfgTb={}
    for k,v in pairs(cfg) do
	    local curDNum=info[k][2]
	    local maxDNum=v.limit
    	table.insert(cfgTb,{v, info[k], curDNum>=maxDNum and 100+k or k})
    end

    local function sortFunc(a,b)
        if a and b then
            return a[3]<b[3]
        end
    end
    table.sort(cfgTb,sortFunc)
    return cfgTb
end

function acHdlzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHdlzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHdlzVoApi:canReward()
	return false
end

function acHdlzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHdlzVoApi:showDialog(layerNum,title,refreshCallFunc)
	local vo=self:getAcVo()
	local acTitle=title
	local openDialog=acHdlzDialog:new(refreshCallFunc)
	local tabTb = {getlocal("ac_hdlz_tab1_v"..vo.appear),getlocal("ac_hdlz_tab2_v"..vo.appear)}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end
