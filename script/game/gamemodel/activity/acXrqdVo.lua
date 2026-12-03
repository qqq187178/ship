acXrqdVo = activityVo:new()

function acXrqdVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/xrqdCfg"
    return nc
end

function acXrqdVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = xrqdCfg["cfg"..data.cfg]
        end

        if data.xrqd_a1 then
            self.xrqd_a1=data.xrqd_a1 --荷花灯
        end
        if data.xrqd_a2 then
            self.xrqd_a2=data.xrqd_a2 --金鱼灯
        end
        if data.xrqd_a3 then
            self.xrqd_a3=data.xrqd_a3 --夏日奖章
        end
        if data.shop then
            self.shop=data.shop --商店购买次数
        end
        if data.rlog1 then
            self.rlog1=data.rlog1 --军团领取排行榜次数
        end

        if data.maxrank then
            self.maxrank=data.maxrank --四个榜中最高排行  0未进榜 某些商品需要根据排名判断
        end
        if data.score then
            self.score=data.score --军团四个榜的积分
        end
        if data.tscore then
            self.tscore=data.tscore --个人四个榜的积分
        end
        if data.rlog2 then
            self.rlog2=data.rlog2 --个人领取排行榜奖励
        end
        if data.scoreflag then
            self.scoreflag=data.scoreflag --本次捐献否获得军团积分
        end
        if data.rankingList then
            self.rankingList=data.rankingList --排行榜 .r1 .r2 .r3 .r4 [ [1,//所在服 军团id 积分 军团名] ]
        end
        if data.tk then
            self.tk=data.tk
        end

        if data.poolscore then
            self.poolscore=data.poolscore
        end

    end
end
