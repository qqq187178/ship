acHzdlVo = activityVo:new()

function acHzdlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/hzdlCfg"
    self.cion=0
    return nc
end

function acHzdlVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = hzdlCfg["cfg"..data.cfg]
        end
        if data.appear then
            self.appear=data.appear
        end
        if data.cnum then
            self.cnum=data.cnum--已经兑换的数量
        end
        if data.bnum then
            self.bnum=data.bnum--已购买的数量
        end
        if data.refresh then
            self.refresh=data.refresh--刷新次数
        end
        if data.bigrd then
            self.bigrd=data.bigrd--已领取的最大奖励次数
        end
        if data.coin then
            self.coin=data.coin--幸运碎片
        end
        if data.free then
            self.free=data.free--是否免费
        end
        if data.luck then
            self.luck=data.luck--大奖的key
        end
        if data.times then
            self.times=data.times--抽奖的次数
        end
        if data.pool then
            self.pool=data.pool
            self.cost2Idx=1
            for k,v in pairs(data.pool) do
                if v[2]==1 then
                    self.cost2Idx=self.cost2Idx+1
                end
            end
        end


    end
end
