acJyzdyVo = activityVo:new()

function acJyzdyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/jyzdyCfg"
    return nc
end

function acJyzdyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = jyzdyCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if data.t and data.t > 0 then -- 当天的临晨时间戳跨天清除数据
            self.lastTime=data.t
        end

        if (data.task) then         -- [1]进度[2]领取奖励标识大于0是领取过了
            self.task = data.task
        end

        if (data.p1) then           --积分
            self.p1 = data.p1
        end

        if (data.p2) then           --积分2
            self.p2 = data.p2
        end

        if (data.r) then            --领取进度的标识  存的rlist的key
            self.r = data.r
        end
       
    end
end


