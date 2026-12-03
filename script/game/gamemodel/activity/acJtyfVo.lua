-- 活动 军团研发
acJtyfVo = activityVo:new()

function acJtyfVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    

    require "luascript/script/config/gameconfig/jtyfCfg"
    return nc
end

function acJtyfVo:updateSpecialData(data)
    if data then

        if data.cfg then
            self.acCfg = jtyfCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.t then -- 免费次数使用时间戳
            self.freeTime = data.t
        end

        if data.b then -- 兑换记录
            self.exchangeNum = data.b
        end

        if data.apoint then -- 军团积分
            self.aScore = data.apoint
        end

        if data.rt1 then -- 军团成员已领取次数
            self.rt1 = data.rt1
        end

        if data.rt2 then -- 军团长已领取次数
            self.rt2 = data.rt2
        end

        if data.c then -- 个人积分
            self.pScore = data.c
        end

        if data.i then -- 每个军团贡献过的积分
            self.scoreList = data.i
        end

        if data.r then -- 贡献奖励领取到的下标
            self.donateRwdFlag = data.r
        end

        if data.rd then -- 排行榜奖励领取标识
            self.rankFlag = data.rd
        end

        for i = 1, 2, 1 do
            if data["p"..i] then -- 道具
                self["p"..i] = data["p"..i]
            end
        end
        
    end
end

function acJtyfVo:clearAllianceData()
    self.aScore = 0
    self.rt1 = 0
    self.rt2 = 0
end

