acWqyfVo=activityVo:new()

function acWqyfVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.g=0
	self.gn=0
	self.cn=0
	self.a1=0
	self.b1=0
	return nc
end

function acWqyfVo:updateSpecialData(data)
    if data then
    	if data.rewardTb then
    		local info=data.rewardTb
	        self.showList=info.showList
	        self.flashTb=info.flash
	        self.awId=FormatItem(info.weaponShow)[1].key
	        self.flashItem=info.flashItem
	        self.combinNeed=info.combinNeed
	        self.pieces=info.pieces
	        self.chargereward=info.chargereward
	        self.extrareward=info.extrareward
	    end
		if data.cfg then
			self.cfg = data.cfg
		end

	    if data.cost1 then
	    	self.cost1=data.cost1
	    end
	    if data.cost2 then
	    	self.cost2=data.cost2
	    end
	    if data.gems then
	    	self.gems=data.gems
	    end
	    if data.a1 then
	    	self.a1=data.a1
	    end
	    if data.b1 then
	    	self.b1=data.b1
	    end
	    if data.cn then
	    	self.cn=data.cn
	    end
	    if data.g then
	    	self.g=data.g
	    end
	    if data.gn then
	    	self.gn=data.gn
	    end
	    if data.combinLimit then
	    	self.combinLimit=data.combinLimit
	    end
    end
end