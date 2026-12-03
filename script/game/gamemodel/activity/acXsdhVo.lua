-- 限时兑换
acXsdhVo = activityVo:new()

function acXsdhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xsdhCfg"
    return nc
end

function acXsdhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xsdhCfg["cfg"..data.cfg]
        end

        if data.qp then --气泡标志
             self.qp = data.qp
        end

        if data.shop then --商店数据
            self.shop = data.shop
        end

        if data.xsdh_p1 then --积分道具数量
            self.xsdh_p1 = data.xsdh_p1
        end

        if data.rt then --上次刷新时间
            self.rt = data.rt
        end

        if data.exc then --兑换列表数据
            self.exc = data.exc
        end
    end
end