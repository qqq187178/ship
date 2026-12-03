acOneshotVo=activityVo:new()

function acOneshotVo:updateSpecialData(data)
	if data.task then
		self.task = data.task
	end
	if data.numLimit1 then
		self.numLimit1=data.numLimit1
	end
	if data.numLimit2 then
		self.numLimit2=data.numLimit2
	end
	if data.numLimit3 then
		self.numLimit3=data.numLimit3
	end
	if data.curday then
		self.curDay=data.curday
	end
	if data.ch then
		self.ch=data.ch
	end
	if data.dg then
		self.dg=data.dg
	end
	if data.consumeNum then
		self.consumeNum=data.consumeNum
	end
	if data.giftLimit then
		self.giftLimit=data.giftLimit
	end
	if data.rewardTb then
		self.candyGet=data.rewardTb.candyGet
		self.gift=data.rewardTb.gift
	end
end