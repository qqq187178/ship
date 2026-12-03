acHwlkVo = activityVo:new()

function acHwlkVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/hwlkCfg"

    self.curChapterId = 1
    self.p1 = 0
    self.p2 = 0
    self.b = 0
    return nc
end

function acHwlkVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = hwlkCfg["cfg"..data.cfg]
        end

        if data.p1 then
            self.p1 = data.p1 --抽奖道具
        end
        if data.p2 then
            self.p2 = data.p2 --兑换道具
        end
        if data.gz then
            self.gz = data.gz --格子
        end
        if data.cid then
            self.cid = data.cid --大奖
        end
        if data.b then
            self.b = data.b --购买次数
        end
        if data.flow then
            self.flow = data.flow --溢出奖励
        end
        if data.f then
            self.f = data.f --免费状态 0 = 有免费
        end
        if data.aw then
            self.aw = data.aw --格子领取状态
        end
        if data.n then
            self.curChapterId = data.n --当前第几轮
        end
        if data.shop then
            self.shop = data.shop --商店兑换
        end
    end
end


