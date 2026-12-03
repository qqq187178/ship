acCwzjVo = activityVo:new()

function acCwzjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/cwzjCfg"
    return nc
end

function acCwzjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = cwzjCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
                self.textVer = self.acCfg.textVer
            end
        end

        

        if data.color then            --三个颜色的格子自选信息
            self.color = data.color
        end

        if data.b then            --三个颜色的格子自选信息
            self.b = data.b
        end
        if data.task then -- 玩家的任务进度 超过上限前端处理一下。
            self.task = data.task
        end
        if data.r then            --任务的领取记录  后面是次数
            self.r = data.r  
        end
        if data.a4 then            --剩余道具
            self.a4 = data.a4  
        end
    end
end


