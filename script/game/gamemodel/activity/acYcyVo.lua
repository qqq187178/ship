-- 活动 云春游
acYcyVo = activityVo:new()

function acYcyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/ycyCfg"
    return nc
end

function acYcyVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = ycyCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
            self.cfgVersion = data.cfg
        end
        if data.p1 then -- 颜料数量
            self.ycy_p1 = data.p1
        end
        if data.p2 then -- 颜料数量
            self.ycy_p2 = data.p2
        end
        if data.p3 then -- 颜料数量
            self.ycy_p3 = data.p3
        end
        if data.p4 then -- 颜料数量
            self.ycy_p4 = data.p4
        end
        if data.p5 then -- 颜料数量
            self.ycy_p5 = data.p5
        end
        if data.r1 then -- 个人奖励领取次数
            self.pRewardFlag = data.r1 
        end
        if data.r2 then -- 军团奖励领取次数
            self.aRewardFlag = data.r2
        end
        if data.use then -- 个人总消耗
            self.myColorUse = data.use
        end
        if data.last then -- 上次任务刷新时间
            self.last = data.last
        end
        if data.task then -- 任务进度
            self.taskSchedule = data.task 
            self.taskInfo = acYcyVoApi:initTaskInfo()
        end
        if data.ainfo then -- 军团数据
            self.allianceInfo = data.ainfo
            self.picLightTb,self.lightPicNum = acYcyVoApi:initPicLightTb()
            self.joinActiveNum = self.allianceInfo[2] -- 活动已参加人数
            self.myJoinFlag = self.allianceInfo[3] -- 本人是否参加
            self.aRewardGetNum = self.allianceInfo[4] -- 军团奖励领取份数
            self.rewardStatus = acYcyVoApi:initRewardStatus()
        end
    end
end
