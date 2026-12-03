acWnmhVo = activityVo:new()

function acWnmhVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/wnmhCfg"
    return nc
end

function acWnmhVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.acCfg = wnmhCfg["cfg"..data.cfg]
            if self.acCfg then
                self.version = self.acCfg.version
            end
        end

        if data.g then -- 分组数据 
            self.g = data.g --（目前一共三个分组，每组三个值: 1 已复制次数; 2 幸运值; 3 上次免费复制时间戳）
        end

    end
end