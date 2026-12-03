acCpemVo=activityVo:new()

function acCpemVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acCpemVo:updateSpecialData(data)
	if data.rGetLimit then
		self.rGetLimit = data.rGetLimit----排行榜奖励领取数量限制
	end
	if data.rLimit then
        self.rLimit = data.rLimit--排行榜上榜限制
    end
    if data.rLeaderLimit then
        self.rLeaderLimit = data.rLeaderLimit--排行榜最高伤害奖励限制领取人数
    end
	if data.rGetLimit then
		self.rGetLimit = data.rGetLimit --排行榜上榜限制
	end
	if data.rNumLimit then
		self.rNumLimit = data.rNumLimit--排行榜排名上限（因为是跨服所以需要有个限制）
	end
	if data.section then
		self.section = data.section--排名区间
	end
	if data.rewardTb then
		self.taskList = data.rewardTb.taskList
		self.pool1 = data.rewardTb.pool1--普通炮弹奖池
		self.pool2 = data.rewardTb.pool2--特殊炮弹奖池
		self.rank = data.rewardTb.rank
		self.trank = data.rewardTb.trank
	end
    if data.changeSpace then
        self.changeSpace = data.changeSpace--N轮boss被清除后转换形态
    end
    if data.rankingList then
        self.rankingList = data.rankingList
        for k,v in pairs(data.rankingList) do
            if tonumber(v[2])==tonumber(playerVoApi:getPlayerAid()) and tonumber(v[1])==tonumber(base.curZoneID) then
                self.currank=k
            end
        end
    end
    if data.damage then
    	self.damage=data.damage---当前军团伤害
    end
    if data.r then
    	self.r=data.r---当前玩家有没有领取排行榜奖励
    end
    if data.rt then
    	self.rt=data.rt---当前军团排行领取次数
    end
   	if data.pr then
    	self.pr=data.pr---排行特殊奖励是否领取
    end
    if data.tk then
    	self.tk=data.tk
    end

    ------tab1
    if data.cpem_a1 then
    	self.cpem_a1=data.cpem_a1---炮弹1
    end
    if data.cpem_a2 then
    	self.cpem_a2=data.cpem_a2---炮弹2
    end
    if data.cpem_a3 then
    	self.cpem_a3=data.cpem_a3---炮弹3
    end
    if data.cpem_a4 then
    	self.cpem_a4=data.cpem_a4--万能炮弹
    end
    if data.pdamage then
    	self.pdamage=data.pdamage--个人伤害
    end

    if data.HP then
    	self.HP=data.HP--boss总血量
    end
    if data.bossnum then
    	self.bossnum=data.bossnum--第x轮
    end
    if data.LEFTHP then
    	self.LEFTHP=data.LEFTHP--boss剩余血量
    end
    if data.adamage then
    	self.adamage=data.adamage--军团总伤害
    end
    if data.bosstype then
    	self.bosstype=data.bosstype--boss类型
    end
    if data.list then
        self.list=data.list
    end

end
