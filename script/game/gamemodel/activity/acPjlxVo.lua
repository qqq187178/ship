acPjlxVo = activityVo:new()

function acPjlxVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/pjlxCfg"
    return nc
end

function acPjlxVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.acCfg = pjlxCfg["cfg"..data.cfg]
            self.version = self.acCfg.version
        end

        if data.pjlx_a1 then
            self.pjlx_a1=data.pjlx_a1 --荷花灯
        end
        if data.pjlx_a2 then
            self.pjlx_a2=data.pjlx_a2 --金鱼灯
        end
        if data.pjlx_a3 then
            self.pjlx_a3=data.pjlx_a3 --夏日奖章
        end
        self.pjlx_a4=0
        self.pjlx_a5=0
        self.pjlx_a6=0
        if data.pjlx_a4 then
            self.pjlx_a4=data.pjlx_a4 --荷花灯
        end
        if data.pjlx_a5 then
            self.pjlx_a5=data.pjlx_a5 --金鱼灯
        end
        if data.pjlx_a6 then
            self.pjlx_a6=data.pjlx_a6 --夏日奖章
        end
        if data.pjlx_a7 then
            self.pjlx_a7=data.pjlx_a7 --荷花灯
        end
        if data.pjlx_a8 then
            self.pjlx_a8=data.pjlx_a8 --金鱼灯
        end
        if data.pjlx_a9 then
            self.pjlx_a9=data.pjlx_a9 --夏日奖章
        end
        for i = 10, 27, 1 do
            if data["pjlx_a"..i] then
                self["pjlx_a"..i] = data["pjlx_a"..i]
            end

            if self["pjlx_a"..i] == nil then
                self["pjlx_a"..i] = 0
            end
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
            self.rankingList = data.rankingList --排行榜 .r1 .r2 .r3 .r4 [ [1,//所在服 军团id 积分 军团名] ]
        end
        if data.serverRankingList then
            self.serverRankingList = data.serverRankingList --排行榜 .r1 .r2 .r3 .r4 [ [1,//所在服 军团id 积分 军团名] ]
        end
        if data.tk then
            self.tk=data.tk
        end

        if data.poolscore then
            self.poolscore=data.poolscore
        end

    end
end
