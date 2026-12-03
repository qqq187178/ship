acTbdzzVo = activityVo:new()

function acTbdzzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/tbdzzCfg"
    return nc
end

function acTbdzzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = tbdzzCfg["cfg"..data.cfg]
            self.appear = self.acCfg.version
        end

        if data.box then -- 累计抽奖次数奖励 {0,0,0,0} 0未领取 1已领取
            self.box = data.box
        end

        if data.l then -- 每日任务重置时间戳
            self.l = data.l
        end

        if data.n then -- 累计抽奖次数
            self.n = data.n
        end

        if data.task then -- 任务数据 {{0, 0},{0, 0}}  完成进度，是否领取（未领取 1已领取）
            self.task = data.task
        end

        if data.tbdzz_p1 then -- 货币数量
            self.tbdzz_p1 = data.tbdzz_p1
        end

    end
end