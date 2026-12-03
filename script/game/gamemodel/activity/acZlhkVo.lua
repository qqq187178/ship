acZlhkVo=activityVo:new()
function acZlhkVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acZlhkVo:updateSpecialData(data)
    if data~=nil then
        -- {"c":0,"gems":36,"step":{"ax4":0,"ax1":0,"ax2":0,"ax3":0},"v":0,"bnum":[6,0,0,0,0,0,0,0,0,0,0],"type":1,"cfg":1,"score":0,"t":0}
        if data.cfg then
            self.version=data.cfg
        end
        if self.version then
            self:updateCfgData()
        end

        --道具购买数量+购买时间集合
        if data.bnum then 
            self.buyTb=data.bnum
        end
        --钻石消耗数量
        if data.gems then
            self.gemCost=data.gems
        end
        if data.times then
            --钻石消耗领奖次数
            self.rewardTimes=data.times[1]
            --是否领取个人积分排名奖励
            self.hadRankReward = data.times[2] == 1
            --是否领取军团积分排名奖励
            self.hadAllianceRankReward = data.times[3] == 1
        end

        --玩家个人活动积分
        if data.score then
            self.score = data.score
        end
        if data.prank then
            --个人积分排名
            self.myRank=data.prank
        end

        --玩家给当前所在军团提供的积分(前端不用)
        -- self.alliancePoint=22
        
        if data.arank then
            --玩家所在军团积分排名
            self.myAllianceRank = data.arank
        end

        --当前所在军团已领取军团排名奖励人数
        if data.anum then
            self.allianceHadRewardNum = data.anum
        end
    end
end

-- function acZlhkVo:initRefresh()
--     self.needRefresh = true -- 跨天需要刷新
--     self.refresh = false --循环刷新，非一次性
--     self.refreshTs = G_getWeeTs(base.serverTime)+86400+60 -- 刷新时间（跨天刷新，包括每日领奖和排行榜）
-- end

function acZlhkVo:updateCfgData()
    require "luascript/script/config/gameconfig/zlhkCfg"
    self.cfg = zlhkCfg["cfg"..self.version]
    --开启等级限制
    if self.cfg then
        self.levelLimit=self.cfg.levelLimit or 0
    else
        self.levelLimit = 0
    end
end