acDbzbVoApi={
	
}

function acDbzbVoApi:getAcVo()
	return activityVoApi:getActivityVo("dbzb")
end

function acDbzbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acDbzbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acDbzbVoApi:acIsStop()
    local vo=self:getAcVo()
    if vo and base.serverTime<vo.et then
        return false
    end
    return true
end

function acDbzbVoApi:isOver()
    local vo=self:getAcVo()
    if vo and tonumber(base.serverTime)<vo.et-24*3600 then
        return false
    end
    return true
end

function acDbzbVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	local cfg=self:getAcCfg()
	if vo and vo.location then
		-- 3个色子
		for i=1,3 do
	        local curPro=vo.progress[i]
	        local maxPro=cfg.needProgress[i]
	        if curPro>maxPro then
	        	return true
	        end
	    end
	    -- 提升tab1星级
	    local curLevel=vo.level%10
	    local maxStar=#cfg.lvList
    	local curStar=math.min(maxStar, vo.star+1)
   		local maxLevel=#cfg.lvList[curStar]

	    if vo.level<50 then
	    	local curNum=0
	        for i=curLevel+1,maxLevel do
	            if vo.p6>cfg.lvList[curStar][i] then
	                return true
	            end
	        end
	    end
	    -- 有抽奖道具
	    if vo.p1>0 and  acDbzbVoApi:isOver()==false then
	    	return true
	    end
	    if self:canReward_rank() then
	    	return true
	    end
	    if self:canReward_tab2() then
	    	return true
	    end
	    if self:canReward_tab3() then
	    	return true
	    end
	end
	return canReward
end

function acDbzbVoApi:canReward_rank()
end

function acDbzbVoApi:canReward_tab2()
	if acDbzbVoApi:isOver()==true then
		return false
	end

	local vo=self:getAcVo()
    local cfg=self:getAcCfg()
	local tInfo=vo.task --[循环任务在第几组, 循环任务在该组第几个, 循环任务进度, 循环任务是否领奖 0:未领奖]

    if tInfo then
	    local tcfg=cfg.taskList[tInfo[1]][tInfo[2]]
	    local curNum=tInfo[3]
	    if curNum>=tcfg.value and tInfo[4]==0 then
	    	return true
	    end

	    local taskTb=acDbzbVoApi:getAllTaskInfo()
	    for k,v in pairs(taskTb) do
	    	local tInfo=taskTb[k].info --[任务进度,任务领奖次数]
		    local tcfg=taskTb[k].cfg
		    if tInfo[1]>=tcfg.value and tInfo[2]<tcfg.limit then
		    	return true
		    end
	    end
	end
    
end

function acDbzbVoApi:canReward_tab3()
	local vo=self:getAcVo()
    local cfg=self:getAcCfg()
    local curLv=self:getCurLeve()
    if vo and (vo.gift and (curLv>vo.gift[2] or (curLv>vo.gift[3] and vo.gift[1]>0))) or (vo.p5 and cfg.giftRList[curLv+1] and vo.p5>=cfg.giftRList[curLv+1].value) then
    	return true
    end
    return false
end

function acDbzbVoApi:getCurLeve()
    local vo=self:getAcVo()
    local cfg=self:getAcCfg()

    local curLeve=0
    for k,v in pairs(cfg.giftRList) do
        if vo.p5<v.value then
            return k-1
        end
    end
    return #cfg.giftRList
end

-- 活动时间的字符串
function acDbzbVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acDbzbVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end


function acDbzbVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	if vo then
		for k,v in pairs(vo.acCfg.dailyTaskList) do
			local cfg=v
			local info=vo.dailytask[k]
			local sortIdx=cfg.index
			local isLimit=info[2]>=cfg.limit
			if isLimit==true then  -- 完成的
				sortIdx=cfg.index+10000
			elseif info[1]>=cfg.value and info[2]==0 then -- 可领奖的
				sortIdx=cfg.index+10
			else -- 没完成的
				sortIdx=cfg.index+1000
			end
			table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx})
		end
	
		local function sortFun(a,b)
			return a.sortIdx<b.sortIdx
		end
		table.sort(tb, sortFun)
	end
	return tb
end

function acDbzbVoApi:showDialog(layerNum, callBack)
	local acTitle="activity_dbzb_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acDbzbDialog")
	local openDialog=acDbzbDialog:new(callBack)
	local tabTb = {getlocal("activity_dbzb_tab1"),getlocal("activity_dbzb_tab2"),getlocal("activity_dbzb_tab3")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum+1);
	sceneGame:addChild(vd,layerNum+1)
end
