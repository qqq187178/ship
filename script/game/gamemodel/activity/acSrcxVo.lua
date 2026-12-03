acSrcxVo = activityVo:new()

function acSrcxVo:new()
    local nc = {
        orderFData = {}, --每个订单的全服总拼单数，假数据
        orderLimitTb = {}, --玩家自身每个订单的购买数量
        orderListTb = {}, --玩家身上的历史订单
    }
    setmetatable(nc, self)
    self.__index = self
    
    -- require "luascript/script/config/gameconfig/srcx"
    return nc
end

function acSrcxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg

            local srcx = G_requireLua("config/gameconfig/srcx")
            self.acCfg = srcx[self.version]
        end

        if data.all then
            self.orderFData = data.all
        end

        if data.srcx then
            if data.srcx.o then
                self.orderListTb = data.srcx.o
            end

            if data.srcx.b then
                self.orderLimitTb = data.srcx.b
            end
        end
    end
end