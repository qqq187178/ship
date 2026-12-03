acGxhyVo = activityVo:new()

function acGxhyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/gxhyCfg"
    return nc
end

function acGxhyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = gxhyCfg["cfg"..data.cfg]
        end

        if data.gxhy_p1 then -- 积分
            self.s = data.gxhy_p1
        end

        if data.sr then -- 积分宝箱领取状况
            self.r = data.sr
        end

        if data.task then -- 任务数据
            self.task = data.task
        end

        if data.l then -- 上次重置时间戳
            self.l = data.l
        end

    end
end