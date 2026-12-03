acBjwzVo = activityVo:new()

function acBjwzVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/bjwzCfg"
    return nc
end

function acBjwzVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = bjwzCfg["cfg"..data.cfg]
            self.appear = self.acCfg.version
        end

        if data.task then
            self.task=data.task --// 任务 1进度 2领取次数
        end

        if data.td then
            self.td=data.td --// 累计抽奖次数
        end

        if data.bjwz_p1 then
            self.bjwz_p1=data.bjwz_p1 --// 代币数量
        end

        if data.d then
            self.d=data.d --// 本轮抽奖次数
        end

        if data.dn then
            self.dn=data.dn --// 已抽奖轮数
        end

        if data.p then
            self.p=data.p --// 奖池抽奖情况 // 0未抽中 1已抽中
        end

        if data.shop then
            self.shop=data.shop --//商店物品购买情况 shop[0]存放每种道具购买的总数量，1、2、3分别对应不同折扣的购买数量
            self.shop[0]={}
            for m,n in pairs(data.shop) do
                if m ~= 0 then
                    self.shop[0][m] = 0
                end
            end
            for k,v in pairs(data.shop) do
                if k~=0 then
                    for m,n in pairs(v) do
                        self.shop[0][k] = self.shop[0][k] + n
                    end
                end
            end
        end
    end
end