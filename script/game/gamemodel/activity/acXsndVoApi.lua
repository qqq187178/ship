acXsndVoApi={
	
}

function acXsndVoApi:getAcVo()
	return activityVoApi:getActivityVo("xsnd")
end

function acXsndVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXsndVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acXsndVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acXsndVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXsndVoApi:canReward()
	return false
end

function acXsndVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间的字符串
function acXsndVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

-- 所有的任务配置数据
function acXsndVoApi:getAllTaskCfg()
	local vo=self:getAcVo()
	local tasks = {}
	if vo and vo.acCfg and vo.acCfg.taskList then
		tasks = vo.acCfg.taskList
	end
	return tasks
end

-- 某项任务的配置数据
function acXsndVoApi:getTaskCfg(taskIndex)
	local allTask = self:getAllTaskCfg()
	local cfg = allTask[taskIndex]
	return cfg
end

-- 刷新
function acXsndVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.xsnd then
			self:updateData(sData.data.xsnd)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:xsnd_refresh(requestCallBack)
end

-- 小试牛刀主界面
function acXsndVoApi:showDialog(layerNum,refreshCallFunc,titleKey)
	local vo=self:getAcVo()
	local acTitle=zdyhdzVoApi:getAcNameByKey("xsnd")
	local openDialog=acXsndDialog:new(refreshCallFunc)

	if titleKey then
		acTitle = titleKey
	end

	local vd
	if vo and vo.version == 4 then
		vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true});
	else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	end

	sceneGame:addChild(vd,layerNum)
end

