acBsjzzzVo = activityVo:new()

function acBsjzzzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/bsjzzzCfg"
    return nc
end

function acBsjzzzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = bsjzzzCfg["cfg"..data.cfg]
        end

        if data.j then -- 宝石id
            self.j = data.j
        end

        if data.num then -- 上次转置后没保存的宝石属性值
            self.num = data.num
        end

        if data.co then -- 宝石颜色
            self.co = data.co
        end
        if data.s then -- 宝石技能
            self.s = data.s
        end
    end
end