-- 活动 擦拭神像 
acCssxVo = activityVo:new()

function acCssxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/cssxCfg"
    return nc
end

function acCssxVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = cssxCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end
        if data.p1 then
            self.p1 = data.p1 
        end
        if data.f then
            self.free = data.f 
        end
        if data.c then
            self.refreshTimes = data.c 
        end
        if data.sx then
            self.role = data.sx 
        end
        if data.task then
            self.task = data.task 
        end
    end
end
