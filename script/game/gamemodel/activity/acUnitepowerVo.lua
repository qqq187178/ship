acUnitepowerVo = activityVo:new()

function acUnitepowerVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	self.redBagList={}
	return nc
end

--解析来自服务器的活动配置数据
function acUnitepowerVo:updateSpecialData(data)
	if data.ascore then
		self.jf_jt=data.ascore----当前军团总积分
	end
	if data.unitepower_a1 then
		self.jf_zj=data.unitepower_a1
	end
	if data.rewardTb then
		self.taskList=data.rewardTb.taskList
		self.gift=data.rewardTb.gift
		self.shopList=data.rewardTb.shopList
	end
	if data.task then
		self.task=data.task
	end
	if data.scoreNeed1 then
		self.scoreNeed1=data.scoreNeed1
	end
	if data.scoreNeed2 then
		self.scoreNeed2=data.scoreNeed2
	end
	if data.discount then
		self.discount=data.discount
	end
	if data.shop then
		self.shop=data.shop
	end
	if data.sgift then
		self.sgift=data.sgift
	end
	if data.scoreCost then
		self.scoreCost=data.scoreCost
	end
	if data.bagValue then
		self.bagValue=data.bagValue
	end
	if data.bagNum then
		self.bagNum=data.bagNum
	end
	if data.list then
		self.redNum=0

		local drawTb={}
		local drawedTb={}
		for k,v in pairs(data.list) do
			if v[8]==0 then
				self.redNum=self.redNum+1
				table.insert(drawTb,v)
			else
				table.insert(drawedTb,v)
			end
		end
		local function sortFunc(a,b)
            if a and b then
            	if a[6]<b[6] then
	            	return true
	            end
            end
        end
        table.sort(drawTb,sortFunc)
        table.sort(drawedTb,sortFunc)
        self.redBagList=drawedTb
        for k,v in pairs(drawTb) do
        	table.insert(self.redBagList,v)
        end
	end
	if data.quan then
		self.quan=data.quan
	end
	if data.rank then
		self.rank=data.rank
	end
end