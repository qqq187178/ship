-- 活动 幽灵船
acYlcVo = activityVo:new()

function acYlcVo:new()
    local nc = {
        taskInfo = {},
        retask = {0,0},
        sp = {},
        p1 = 0,
        p2 = 0,
        p3 = 0,
        ss = 0,
    }
    setmetatable(nc, self)
    self.__index = self
    self:initRadius()
    
    require "luascript/script/config/gameconfig/ylcCfg"
    return nc
end

function acYlcVo:initRadius()
    local degTb = {0,36,72,108,144,180,225,315}
    self.degTb = {}
    self.radiusTb = {}
    for i = 1, 8, 1 do
        local tempIdx = math.random(1,#degTb)
        self.degTb[i] = degTb[tempIdx]
        table.remove(degTb, tempIdx)
        self.radiusTb[i] = math.random(130,250)
    end
end

function acYlcVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = ylcCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        -- [
        --     0,  -- 是否完成或完成次数
        --     [  -- 信息
        --         3,  -- 情报类型 1任务 2打怪 3宝箱
        --         "m25",  -- 任务id
        --         [  -- 坐标
        --             4,
        --             464
        --         ],
        --         [  -- 坐标对应map id
        --             277804
        --         ],
        --         1  -- idx 任务序号
        --     ],
        --     0  -- 是否领取过奖励或领取次数
        -- ],
        if data.rinfo then
            self.taskInfo = data.rinfo
        end

        if data.retask then
            self.retask = data.retask
        end

        if data.p1 then
            self.p1 = data.p1
        end
        if data.p2 then
            self.p2 = data.p2
        end
        if data.p3 then
            self.p3 = data.p3
        end
        if data.sp then
            self.sp = data.sp
        end
        if data.ss then
            self.ss = data.ss
        end
    end
end
