acYjxdVo = activityVo:new()

function acYjxdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/yjxdCfg"
    return nc
end

function acYjxdVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = yjxdCfg["cfg"..data.cfg]
        end

        if data.troops then --阵容
            self.troops = data.troops
        end
        if data.buff then --buff
            self.buff = {}
            for k,v in pairs(data.buff) do
                table.insert(self.buff,k)
            end
            self.buff = acYjxdVoApi:sortMyTroopsBuff()
        end

        if data.ships then --船
            self.ships = {}
            for k,v in pairs(data.ships) do
                table.insert(self.ships,k)
            end
            self.shipsNum = data.ships
            self.ships = acYjxdVoApi:sortMyTroopsShip() 
        end
        if data.ships then --船
            self.shipsNum = data.ships
        end
        if data.hero then --将领
            self.hero = {}
            for k,v in pairs(data.hero) do
                table.insert(self.hero,k)
            end
            self.hero = acYjxdVoApi:sortMyTroopsHero()
        end

        if data.status then --游戏当前状态 0 未开始 1 已经开始
            self.status = data.status
        end

        if data.themeInfo then --处于哪一层的那一关 的所有
            self.themeInfo = data.themeInfo
        end

        if data.boatskin then --船的皮肤
            self.boatskin = data.boatskin
        end

        if data.themeScore then --主题分数以及领奖
            self.themeScore = data.themeScore
        end

        if data.themeId then --当前主题
            self.themeId = data.themeId
        end

        if data.task then  --任务
            self.task = data.task
        end

        if data.selectNum then  --选了几次飞机
            self.selectNum = data.selectNum
        end

        if data.buyTicketNum then  --用钻石购买的重新开始次数
            self.buyTicketNum = data.buyTicketNum
        end

        if data.item and data.item.yjxd_p1 then
            if data.item.yjxd_p1 then  --行动授权书数量
                self.yjxd_p1 = data.item.yjxd_p1
            end
        end

        if data.item and data.item.yjxd_p2 then
            if data.item.yjxd_p2 then  --物资 数量
                self.yjxd_p2 = data.item.yjxd_p2
            end
        end

        if data.item and  data.item.yjxd_p3  then
            if data.item.yjxd_p3 then  --排行榜积分 数量
                self.yjxd_p3 = data.item.yjxd_p3
            end
        end

        if data.item and data.item.yjxd_p4 then
            if data.item.yjxd_p4 then  --保命卡 数量
                self.yjxd_p4 = data.item.yjxd_p4
            end
        end

        if data.showShip then
            if data.showShip then  --随机出来的船
                self.showShip = data.showShip
            end
        end
    end
end