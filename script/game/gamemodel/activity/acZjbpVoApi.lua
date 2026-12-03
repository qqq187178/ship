acZjbpVoApi = {}

function acZjbpVoApi:getAcVo()
    return activityVoApi:getActivityVo("zjbp")
end

function acZjbpVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function acZjbpVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acZjbpVoApi:getZjbpScore()
	local vo = self:getAcVo()
    return vo.p1 or 0
end

-- 是否是领奖时间
function acZjbpVoApi:acIsStop()
    local vo = self:getAcVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function acZjbpVoApi:getTaskEndTime()
    local endTime = self:getAcVo().et or 0
    local time = endTime - (24*3600)
    return time
end


function acZjbpVoApi:showRewardDialog(params)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acZjbpRewardDialog"
    local td = acZjbpRewardDialog:new()
    local initData = {
        layerNum = params.layerNum,
        titleStr = getlocal("ac_zjbp_reward_title"),
        noTouch=true
    }
    td:init(initData)
end

-- 1未完成 2可领取
function acZjbpVoApi:checkTaskState(id)
    local vo = self:getAcVo()
    if not vo.task then 
        return 1
    end
    local max = vo.acCfg.taskList[id].value
    local cur = vo.task[id][1]
    if cur < max then
        return 1
    else
        return 2
    end
end

--获取领奖次数
function acZjbpVoApi:getTaskRewardNum(id)
    local vo = self:getAcVo()
    if not vo.task then 
        return 0
    end
    return vo.task[id][2]
end

--是否有可领奖的
function acZjbpVoApi:canReward()
    local able = false
    --任务
    local vo = self:getAcVo()
    for key, value in pairs(vo.acCfg.taskList) do
        local state = self:checkTaskState(key)
        if state == 2 then
            able = true
        end
    end
    return able
end

--比拼任务请求
function acZjbpVoApi:getZjbpTaskData(callback)
    local function zjbpRefreshCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.zjbp then
            self:updateData(sData.data.zjbp)
            if callback then
				callback()
			end
        end
    end
    socketHelper:zjbp_refresh(zjbpRefreshCallBack)
end

--比拼排行请求
function acZjbpVoApi:getZjbpRankData(callback)
    local function zjbpRanklinstCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.zjbp then
            self:updateData(sData.data.zjbp)
            if callback then
                callback()
            end
        end
    end
    socketHelper:zjbp_ranklist(zjbpRanklinstCallBack)
end

--任务领奖需求
function acZjbpVoApi:getTaskRewardData(idx,callback)
     local function zjbpTaskCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.zjbp then
            self:updateData(sData.data.zjbp)
            if callback then
                callback(sData.data.zjbp.reward)
            end
        end
    end
    socketHelper:zjbp_task(idx,zjbpTaskCallBack)
end


