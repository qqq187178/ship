acArmorCollectVo=activityVo:new()

function acArmorCollectVo:updateSpecialData(data)

	if self.openLv == nil then
		self.openLv = armorCfg.openLvLimit
	end

	if data.OpenLevel then
		self.openLv=data.OpenLevel
	end

	if data.rw then
		self.rewardData = data.rw
	end
end
