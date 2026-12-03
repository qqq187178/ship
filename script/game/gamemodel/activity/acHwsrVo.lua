acHwsrVo = activityVo:new()

function acHwsrVo:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hwsrCfg"
    return nc
end

function acHwsrVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = hwsrCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.b then
            self.shopList = data.b
        end
        if data.by then
            self.buyList = data.by
        else
            self.buyList = nil
        end
        if data.d then
            self.discountList = data.d
        else
            self.discountList = nil
        end

        if data.a1 then
            self.a1 = data.a1
        end
        if data.v then
            self.freeFlag = data.v
        end
        if data.task then
            self.task = data.task
        end
        if data.tr then
            self.taskLog = data.tr
        end
    end
end