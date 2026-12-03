acZsfdVo = activityVo:new()

function acZsfdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zsfdCfg"
    return nc
end

function acZsfdVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.acCfg = zsfdCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end
        if data.task then
            self.task = data.task
        end

        if data.fudaiNum then --拥有的福袋数量
            self.fudaiNum = data.fudaiNum
        end
        if data.limit then --可领取次数上限
            self.limit = data.limit
        end

        if data.proList then --福袋领取状况
            self.proList = data.proList
        end

        if data.sendNum then --福袋发送数量 
            self.sendNum = data.sendNum
        end

    end
end