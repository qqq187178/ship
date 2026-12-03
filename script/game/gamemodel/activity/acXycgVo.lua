acXycgVo = activityVo:new()

function acXycgVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xycgCfg"
    return nc
end

function acXycgVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xycgCfg["cfg"..data.cfg]
        end

        if data.zg then -- 各个种类礼包的购买信息
            self.zg = data.zg
        end

        if data.shop then -- 商品购买数据
            self.shop  = data.shop
        end

        if data.p1 then -- 商店代币
            self.p1  = data.p1
        end
    end
end