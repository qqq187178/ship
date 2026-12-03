acNlgcVo = activityVo:new()

function acNlgcVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/nlgcCfg"
    nc.item={nlgc={nlgc_a1=1}}
    return nc
end

function acNlgcVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = nlgcCfg["cfg"..data.cfg]
        end
		if data.gems then
			self.gems =data.gems--累计充值/消费
		end
		if data.times then
            self.times =data.times--购买次数
        end
        if data.rd then
            self.rd =data.rd--领奖的次数
        end
        if data.enery then
            self.enery =data.enery--能量数
        end

    end
end