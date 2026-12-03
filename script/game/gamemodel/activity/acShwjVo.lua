acShwjVo = activityVo:new()

function acShwjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/shwjCfg"

    self.bz1 = 0
    self.rlist = {}
    self.buy = {}
    self.r1 = {}
    self.rw = 0
    return nc
end

function acShwjVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = shwjCfg["cfg"..data.cfg]
        end

        -- 排行榜
        if data.rlist then
            self.rlist = data.rlist
        end

        if data.bz1 then
            self.bz1 = data.bz1
        end

        if data.buy then
            self.buy = data.buy
        end

        if data.rw then
            self.rw = data.rw
        end

        if data.r1 then
            self.r1 = data.r1
        end

        if data.t2 then
            self.t2 = data.t2
        end

    end

end
