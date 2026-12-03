acWxtmVo = activityVo:new()

function acWxtmVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/wxtmCfg"
    return nc
end

function acWxtmVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = wxtmCfg["cfg"..data.cfg]
        end

        if data.ainfo then -- 军团数据
            self.ainfo = data.ainfo
        end

        if data.binfo then -- boss和基地剩余血量
            self.binfo = data.binfo
        end

        if data.sinfo then -- 本组跨服的服务器数量
            self.sinfo = data.sinfo
        end

        if data.f then -- 今日是否攻击
            self.f = data.f
        end

        if data.p then -- 活动道具数量
            self.p = data.p
        end

        if data.task then -- 任务数据
            self.task = data.task
        end

        if data.rank then -- 排行榜奖励
            self.rank = data.rank
        end

        if data.l then -- 每日重置任务时间戳
            self.l = data.l
        end

        if data.recRank then -- 回复榜
            self.recRank = data.recRank
        end

        if data.aRank then -- 贡献榜
            self.aRank = data.aRank
        end

        if data.decRank then -- 伤害榜
            self.decRank = data.decRank
        end

        if data.shop then -- 守卫商店数据
            self.shop = data.shop
        end
    end
end