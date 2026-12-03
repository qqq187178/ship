acJlbyVo = activityVo:new()

function acJlbyVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/jlbyCfg"

    self.a1 = 0
    self.a2 = 0
    self.a3 = 0
    self.a4 = 0
    self.a5 = 0
    self.a6 = 0
    self.a7 = 0
    self.a8 = 0
    self.a9 = 0
    self.rt = 0
    self.gb = 0
    return nc
end

function acJlbyVo:setBagNum(bagNum)
    self.bagNum = bagNum
end

function acJlbyVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = jlbyCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
                self.textVer = self.acCfg.textVer
            end
        end

        

        if data.f then
            self.f = data.f --当日剩余的免费抽奖次数
        end
        if data.reward then
            self.reward = data.reward --抽奖结果
        end
        if data.shopList then
            self.shopList = data.shopList
        end
        if data.buyList then
            self.buyList = data.buyList
        end
        if data.rt then
            self.rt = data.rt --已领取奖励次数
        end
        if data.rst then
            self.rst = data.rst --商店刷新次数
        end
        if data.rFlag then
            self.rFlag = data.rFlag --商店刷新不免费就是true
        end
        if data.gb then
            self.gb = data.gb --当前已充值数量
        end
        if data.a1 then
            self.a1 = data.a1
        end
        if data.a2 then
            self.a2 = data.a2
        end
        if data.a3 then
            self.a3 = data.a3
        end
        if data.a4 then
            self.a4 = data.a4
        end
        if data.a5 then
            self.a5 = data.a5
        end
        if data.a6 then
            self.a6 = data.a6
        end
        if data.a7 then
            self.a7 = data.a7
        end
        if data.a8 then
            self.a8 = data.a8
        end
        if data.a9 then
            self.a9 = data.a9
        end
        if data.f then
            self.f = data.f --当日剩余的免费抽奖次数
        end
    end
end


