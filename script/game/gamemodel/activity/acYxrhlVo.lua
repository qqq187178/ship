acYxrhlVo = activityVo:new()

function acYxrhlVo:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/yxrhlCfg"
    return nc
end

function acYxrhlVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = yxrhlCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if self.p1==nil then
            self.p1=0
        end
        if self.p2==nil then
            self.p2=0
        end
        if self.p3==nil then
            self.p3=0
        end

        if data.task then
            self.task = data.task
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
    end
end