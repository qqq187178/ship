acyurenjieVo = activityVo:new()

function acyurenjieVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	--三种道具
	self.iconTb={foolday={{foolday_a1=1,index=1},{foolday_a2=1,index=2},{foolday_a3=1,index=3}}}
	--物品当前数量
	self.curNum_a1=0
	self.curNum_a2=0
	self.curNum_a3=0
	self.jifen=0
	--是否领取过物品奖励
	self.draw_a1=false
	self.draw_a2=false
	self.draw_a3=false
	--是否领取过大奖
	self.draw_b4=false
	--是否领取过军团任务
	self.draw_j5=false
	--是否领取过排行榜奖励
	self.draw_r6=false
	self.tn=0
	self.gem=0
	self.atask={id=1,num=0,r=0}
	self.task={id=1,num=0}
	self.rankingList=999
	self.c=0
	self.rn=0
	self.r=0
	self.dnr={0,0,0,0}
	return nc
end

function acyurenjieVo:dec2Bin(dec)
    local temp = {}
    local result = {}
    while (dec>0) do
        quo = dec % 2
        dec = math.floor(dec / 2)
        table.insert(temp,quo)
    end
    return temp
end

--解析来自服务器的活动配置数据
function acyurenjieVo:updateSpecialData(data)
	if data.cfg then
		self.cfg=data.cfg
	end
	------------------------------tab1--------------------------------------
	if data.rd then
		local tb=self:dec2Bin(data.rd)
		--是否领取过物品奖励
		self.draw_a1=tb[1]==1
		self.draw_a2=tb[2]==1
		self.draw_a3=tb[3]==1
		--是否领取过大奖
		self.draw_b4=tb[4]==1
		--是否领取过军团任务
		self.draw_r5=tb[5]==1
		--是否领取过排行榜奖励
		self.draw_r6=tb[6]==1
		G_dayin(tb)
		print("draw_r......",self.draw_a1,self.draw_a2,self.draw_a3,self.draw_b4,self.draw_r5,self.draw_r6)
	end
	--军团总积分
	if data.p then
		self.jifen=data.p
	end
	--任务刷新的次数
	if data.rn then
		self.rn=data.rn
	end
	-- 今日已完成任务总数
	if data.c then
		self.c=data.c
	end
	--个人任务信息
	if data.task then
		self.task=data.task
	end
	--物品积分
	if data.itemPoint then
		self.itemPoint=data.itemPoint
	end
	--道具数量
	if data.items then
		self.curNum_a1=data.items.foolday_a1
		self.curNum_a2=data.items.foolday_a2
		self.curNum_a3=data.items.foolday_a3
	end
	------------------------------tab2--------------------------------------
	--当前任务索引
	if data.atask then
		self.atask=data.atask
	end
	--可领取数量
	if data.canDrawNum then
		self.canDrawNum=data.canDrawNum
	end
	--充值奖励已经领取数量
	if data.tn then
		self.tn=data.tn
	end
	--充值奖励当前进度
	if data.gem then
		self.gem=data.gem
	end
	------------------------------tab3--------------------------------------
	--排行榜当前领取了多少个
	if data.r then
		self.r=data.r
	end
	--当前军团积分
	if data.ascore then
		self.ascore=data.ascore
	end
	if data.dnr then
		self.dnr=data.dnr
	end
	--排行榜信息
	if data.rankingList then
		self.rankingList=data.rankingList
		self.currank=999
		for k,v in pairs(data.rankingList) do
			-- print(v[1],base.curZoneID,v[2],playerVoApi:getPlayerAid(),"999999xxx")
			if tonumber(v[1])==tonumber(base.curZoneID) and tonumber(v[2])==playerVoApi:getPlayerAid() then
				self.currank=k
				break
			end
		end
	end
end