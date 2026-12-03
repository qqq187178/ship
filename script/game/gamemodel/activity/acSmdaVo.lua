-- 神秘档案
acSmdaVo = activityVo:new()

function acSmdaVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/smdaCfg"
    return nc
end

function acSmdaVo:updateSpecialData(data)
    print("acSmdaVo:updateSpecialData")
    G_dayin(data)
    if data.cfg then
        self.version = data.cfg
        self.acCfg = smdaCfg["cfg"..data.cfg]
        self.appear = self.acCfg.version
    end

    if data.r then
        self.rewardFlag = data.r
    end

    if self.acCfg and self.acCfg.pointProp then
        local propKey = FormatItem(self.acCfg.pointProp)[1].key
        if data[propKey] then
            self.score = data[propKey]
        end
    end
end