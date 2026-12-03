acZshpVo = activityVo:new()

function acZshpVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/zshpCfg"
    return nc
end

function acZshpVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = zshpCfg["cfg"..data.cfg]
        end

        if data.chargeGem then --充值的钻石
            self.chargeGem = data.chargeGem
        end

        if data.curr then --牌值和状态
            self.curr = data.curr
        end

        if data.cnumlimit then --领取钻石的次数
            self.cnumlimit = data.cnumlimit
        end

        if data.fnunlimit then --翻牌次数
            self.fnunlimit = data.fnunlimit
        end

        if data.seq then --翻牌顺序
            self.seq = data.seq
        end

        if data.gemPai then --是否购买了后两张牌
            self.gemPai = data.gemPai
        end

        if data.status then  -- 开始翻牌状态
            self.status = data.status
        end


    end
end