acArmorRestrictedVo=activityVo:new()

function acArmorRestrictedVo:updateSpecialData(data)
	if data.reward then
		self.reward = data.reward
	end

    if data.price and data.price.armor_exp  then
        self.price = data.price.armor_exp
    end

    if data.rw then
		self.curNumTb = data.rw
	end
    
end