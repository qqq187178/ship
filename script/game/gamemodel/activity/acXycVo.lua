acXycVo = activityVo:new()

function acXycVo:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/xycCfg"
    return nc
end

function acXycVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xycCfg["cfg"..data.cfg]
        end
        self.appear = 1 -- 外观版本
        if self.acCfg and self.acCfg.version then
            self.appear = self.acCfg.version
        end

        if data.f then -- 抽奖道具购买数量
            self.bn = data.f
        end
        if data.rID then -- 当前房间id
            self.rid = data.rID
        end
        if data.roomInfo then -- 当前房间数据
            self.roomInfo = data.roomInfo
        end
        if data.totalNum then -- 房间总数量
            self.totalNum = data.totalNum
        end
        for i = 1, 10, 1 do -- 道具
            if data["a"..i] then
                self["a"..i] = data["a"..i]
            end
        end
    end
end