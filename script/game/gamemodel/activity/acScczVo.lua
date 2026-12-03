acScczVo = activityVo:new()
function acScczVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/scczCfg"
    self.initLocalCfg = 0 -- 是否已加载本地配置
    
    return nc
end

function acScczVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acScczVo")
        
        if(data.cfg and scczCfg["cfg"..data.cfg] and self.initLocalCfg == 0)then
            local cfg = scczCfg["cfg"..data.cfg]

            --商店：value：价格。R:固定奖励。Pool：绑定奖池。Limit：次数限制。
            self.shopList = cfg.rewardTb.shopList
            self.initLocalCfg = 1
        end
        
        --------------------------------------
        -- 已购买数量
        if data.bnum then
            self.bnum = data.bnum
        end
    end
end

function acScczVo:resetData()
    self.v = 0
end
