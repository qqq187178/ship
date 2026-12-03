acPjzzVo = activityVo:new()

function acPjzzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/pjzzCfg"
    return nc
end

function acPjzzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = pjzzCfg["cfg"..data.cfg]
        end

        if data.slog then
            self.slog=data.slog
            local buyNum=1
            for k1,v1 in pairs(self.slog) do
                buyNum=buyNum+v1
            end
            local ixs=math.min(buyNum, #self.acCfg.discount)
            self.zheNum=self.acCfg.discount[ixs]
        end

        if data.shop then
            self.shop=data.shop

            self.shopList={}
            for k1,v1 in pairs(self.shop) do
                self.shopList[k1]=self.acCfg[v1[1]][v1[2]]
                self.shopList[k1].isGood= v1[1]=="p1"
            end
        end

        if data.rf then
            self.rf=math.min(data.rf+1, #self.acCfg.refreshPrice)
            self.costNum=self.acCfg.refreshPrice[self.rf]
        end

        if data.blog then
            self.blog=data.blog
        end

    end
end