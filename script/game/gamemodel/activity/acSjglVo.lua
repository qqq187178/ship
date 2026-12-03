acSjglVo = activityVo:new()

function acSjglVo:new()
    local nc = {
        
    }
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/sjglCfg"
    return nc
end

function acSjglVo:updateSpecialData(data)
    if data then
        if data.cfg then
            self.acCfg = sjglCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.speedType then
            self.speedType = data.speedType--选择加成类型
        end
        if data.n then
            self.type1T = data.n--随机转换次数
        end
        if data.an then
            self.type2T = data.an--固定转换次数
        end
    end
end