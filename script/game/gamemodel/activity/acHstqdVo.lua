acHstqdVo = activityVo:new()

function acHstqdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hstqdCfg"
    return nc
end

function acHstqdVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = hstqdCfg["cfg"..data.cfg]
        end

        -- 活动抽奖道具
        if data.p1 then
            self.p1 = data.p1
        end

        -- 可以免费抽奖的次数
        if data.freenum then
            self.freeDrawNum = data.freenum
        end

        -- 循环充值的任务信息
        if data.tasklist and data.tasklist[1] then
            self.task = data.tasklist[1]
        end

        -- 单笔充值的最大进度
        if data.maxgem then
            self.maxSch = data.maxgem
        end

        -- 两个特权的解锁状态
        if data.privilegelist then -- {0, 0} 0 未激活 1 已激活
            self.priUnlockState = data.privilegelist
        end

        -- 当前选择的奖励
        if data.optionalRewardIdx then
            self.rIndex = data.optionalRewardIdx
        end

        -- 当前移动到的位置
        if data.curidx then
            self.curidx = data.curidx
            -- self.curidx = 99
        end
    end
end