acSjbqdVo = activityVo:new()

function acSjbqdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc 
end

function acSjbqdVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            require("luascript/script/config/gameconfig/sjbqdCfg")
            self.acCfg = sjbqdCfg["cfg"..data.cfg]
        end
        if data.qd ~= nil then
            self.qdTimes = data.qd[1]
            self.last = data.qd[2]
            self.bqTimes = data.qd[3]
        end

        -- 特权购买 {礼包id，1, 2}
        if data.zg then
            self.zg = data.zg
        end
        -- 已领取礼包id
        if data.r then
            self.r = data.r
        end
    end
end