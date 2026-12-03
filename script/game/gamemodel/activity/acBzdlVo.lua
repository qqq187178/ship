acBzdlVo = activityVo:new()

function acBzdlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/bzdlCfg"
    return nc
end

function acBzdlVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = bzdlCfg["cfg"..data.cfg]
        end

        if data.gemNum then
            self.gemNum = data.gemNum
        end

        if data.s then
            self.s = data.s
            local showIcon = 0
            for k, v in pairs(data.s) do
                if v[2] > 0 then
                    showIcon = 1
                end
            end
            -- if showIcon == 0 then
            --     G_setCache("ac_bzdl"..self.st,showIcon)
            -- end
            self.showIcon = showIcon
            
        end

        if data.day then
            if data.day > 3 then
                data.day = 3
            end
            self.day = data.day
        end

    end
end