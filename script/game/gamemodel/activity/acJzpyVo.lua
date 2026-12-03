acJzpyVo = activityVo:new()

function acJzpyVo:new()
    
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/jzpyCfg"
    return nc
end

function acJzpyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = jzpyCfg["cfg"..data.cfg]
        end
        if data.ifbuy then
            self.canchange = data.ifbuy
        end
        if data.chooseid then
            self.curselect = data.chooseid
        end
        if data.giftlist then
            self.buyState = data.giftlist
        end
    end
end