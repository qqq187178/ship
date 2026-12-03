acLbdbVo = activityVo:new()

function acLbdbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/lbdbCfg"
    self.p1=0
    self.zjf = 0
    return nc
end

function acLbdbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = lbdbCfg["cfg"..data.cfg]
        end

        if data.p1 then
            self.p1 = data.p1 --商店货币
        end
        if data.rLog then
            self.rLog = data.rLog --抽奖记录
        end
        if data.cid then
            self.cid = data.cid --选择的大奖序号
        end
        if data.bpool then
            self.bpool = data.bpool --格子 0对应已抽奖 6是大奖
        end
        if data.f then
            self.f = data.f --使用过的免费抽奖的次数 初始为0
        end
        if data.shop then
            self.shopDataList = data.shop -- 商店购买记录
        end
        if data.score then
            self.zjf = data.score -- 排行榜用积分
        end
        if data.gid then
            self.gid = data.gid -- 当前所在关卡对应的levelGroupList
        end
        if data.level then
            self.level = data.level -- 当前所在关卡数
        end
        if data.task then
            self.task = data.task -- 进入下一关所需完成的任务
        end
        if data.myRank then
            self.myRank = tonumber(data.myRank)
        end
        if data.rlist then
            self.rankDataList = data.rlist
        end
        if data.rw then
            self.rw = data.rw --领奖标识
        end
    end
end


