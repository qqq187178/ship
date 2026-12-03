acAliencardVo = activityVo:new()

function acAliencardVo:new()
	local nc={}

	setmetatable(nc,self)
	self.__index=self

	return nc
end

--解析来自服务器的活动配置数据
function acAliencardVo:updateSpecialData(data)
	if data.showlist then
		self.showAward=data.showlist
	end
	if data.cost then
		self.cost1=data.cost
	end
	if data.cost5 then
		self.cost2=data.cost5
	end
	if data.sale then
		self.openId1=data.sale
	end
	if data.alienTree then
		self.openIdTb2=data.alienTree
	end
	if data.discount then
		self.zheNumTb=data.discount
	end
	-- if data.consume then
	-- 	self.consume=data.consume
	-- end
	if data.numPool and data.numPool[3] then
		self.numPool=data.numPool[3]
	end
	if data.pos then
		self.pos=data.pos
	end
	-- if data.nextRequire then
	-- 	self.nextRequire=data.nextRequire
	-- end
	if data.reform then
		self.gaiZaoZheNum=data.reform
	end
	if data.pic then
		self.pic=data.pic
	end
end