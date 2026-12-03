acJtzgVo = activityVo:new()

function acJtzgVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.rankingList={}
    self.currank=0
    self.score=0
    return nc
end

--解析来自服务器的活动配置数据
function acJtzgVo:updateSpecialData(data)
	if data.charge then
		self.charge = data.charge
	end
	if data.ex then
		self.ex = data.ex
	end
	if data.rewardTb then
		self.gift=data.rewardTb.gift
		self.rank=data.rewardTb.rank
		self.trank=data.rewardTb.trank
		self.shopList=data.rewardTb.shopList
	end

    if data.rt1 then
        self.rt1=data.rt1
    end
    if data.rt2 then
        self.rt2=data.rt2
    end
	if data.jtzg_a1 then
		self.jf1=data.jtzg_a1
	end
    if data.jtzg_a2 then
		self.jf2=data.jtzg_a2
	end
	if data.score then
		self.score=data.score
	end
	if data.shop then
		self.shop=data.shop
	end
    if data.rLimit then
        self.rLimit=data.rLimit--排行榜上榜限制
    end
    if data.section then
        self.section=data.section--排名区间
    end
    if data.rGetLimit then
        self.rGetLimit=data.rGetLimit--排行榜奖励限制领取人数
    end
    if data.rLeaderLimit then
        self.rLeaderLimit=data.rLeaderLimit--排行榜团长奖励限制领取人数
    end
    if data.rankingList then
        self.rankingList=data.rankingList

        for k,v in pairs(data.rankingList) do
            if tonumber(v[2])==tonumber(playerVoApi:getPlayerAid()) and tonumber(v[1])==tonumber(base.curZoneID) then
                self.currank=k
                self.score = v[3]
            end
        end
    end
    if data.r then
        self.r=data.r
    end
end