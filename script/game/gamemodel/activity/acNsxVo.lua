acNsxVo = activityVo:new()

function acNsxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/nsxCfg"
    return nc
end

function acNsxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = nsxCfg["cfg"..data.cfg]
            self.appear = nsxCfg["cfg"..data.cfg].version
        end

        if self.lastResult == nil then
            self.lastResult = {1,1,1}
        end

        if data.task then
            self.task=data.task --// 两个任务，包括任务进度和领取次数
        end

        if data.nsx_p1 then
            self.nsx_p1=data.nsx_p1 --// 代币p1 抽奖用道具
        end

        if data.nsx_p2 then
            self.nsx_p2=data.nsx_p2 --// 代币p2 排名用道具
        end

        if data.nsx_p3 then
            self.nsx_p3=data.nsx_p3 --// 代币p3 商店用道具
        end

        if data.rr then
            self.rr=data.rr --// 排行榜奖励 0未领取
        end

        if data.shop then
            self.shop=data.shop --// 商店,存放物品的已购买次数
        end

        if data.l then
            self.l=data.l --// 每日免费时间戳
        end

        if data.f then
            self.f=data.f --// 今日已抽免费次数
        end

        if data.rank then
            self.rank=data.rank --//uid//分数// 名字// 服务器
        end

    end
end