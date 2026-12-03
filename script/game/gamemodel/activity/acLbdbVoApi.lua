acLbdbVoApi = {}

function acLbdbVoApi:getAcVo()
    return activityVoApi:getActivityVo("lbdb")
end

function acLbdbVoApi:updateData(data)
    local vo = self:getAcVo()
    vo:updateSpecialData(data)
    activityVoApi:updateShowState(vo)
end

function acLbdbVoApi:isOpen()
	local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acLbdbVoApi:isToday()
    local isToday=false
    local vo = self:getAcVo()
    if vo and vo.t then
        isToday=G_isToday(vo.t)
    end
    return isToday
end

--是否有可领奖的
function acLbdbVoApi:canReward() 
    return self:canReward_tab1() or self:canReward_tab2() or self:canReward_tab3()
end

function acLbdbVoApi:canReward_tab1() 
    return false
end

function acLbdbVoApi:canReward_tab2() 
    return false
end

function acLbdbVoApi:canReward_tab3()
    return self:checkIfCanRankReward()
end

function acLbdbVoApi:checkIfCanRankReward()
    local vo = self:getAcVo()
    if vo and vo.myRank then
        local inTime = base.serverTime>(vo.et-86400) and base.serverTime<vo.et
        local inRank = vo.myRank<=vo.acCfg.rankList[#vo.acCfg.rankList].range[2]
        if inTime and inRank and (vo.rw==nil or vo.rw==0) then
            return true
        end
    end
    return false
end

-- 根据获取当前完成进度
function acLbdbVoApi:getTaskColorNumTb()
    local vo = self:getAcVo()
    local taskProTb = {0,0,0,0,0,0,0,0,0,0,0,0,0,0}
    for k,v in pairs(vo.rLog) do
        local color = v[1]
        taskProTb[color] = taskProTb[color] + 1
    end
    return taskProTb
end

-- 获取10连抽每次展示的数据tb
-- function acLbdbVoApi:getTaskColorNumTb(data)
--     local vo = self:getAcVo()
--     local posTb = data.posTb
--     local bpoolTb = data.bpoolTb
--     local rewardTb = data.reward
--     local taskTb = data.taskTb
--     local tenTb={}
--     -- levelIdx 连抽里第几关 levelPosTb 第几关抽奖的位置数据
--     for levelIdx,levelPosTb in pairs(posTb) do
--         local taskProTb = {0,0,0,0,0,0,0,0,0,0,0,0,0,0}
--         if levelIdx==1 then
--             taskProTb = self:getTaskColorNumTb() --第一回合的任务进度是用当前的，
--         end
--         local curLevelId = vo.level + (levelIdx-1) --当前关
--         -- oneIdx 单次次抽奖第几次 oneData 单次抽奖位置数据
--         for oneIdx,oneData in pairs(levelPosTb) do
--             local oneTb = {} --单次抽奖数据
--             oneTb.taskTb = taskTb[levelIdx] --当前任务数据
--             oneTb.poolTb = bpoolTb[levelIdx] --当前棋盘数据
--             oneTb.rewardTb = rewardTb[levelIdx][oneIdx] --当次奖励，可能是1个或2个TB 注意 可能1抽中2个格子，每个格子可能有多个道具
--             oneTb.posTb = posTb[levelIdx][oneIdx] --当次抽奖位置，可能是1个或2个
--             -- 通过位置去棋盘数据里找颜色，更新任务进度数据
--             for k3,posIdx in pairs(oneTb.posTb) do
--                 local color = oneTb.poolTb[posIdx]
--                 taskProTb[color] = taskProTb[color] + 1
--             end
--             oneTb.taskPro = taskProTb
--         end
--     end
-- end

