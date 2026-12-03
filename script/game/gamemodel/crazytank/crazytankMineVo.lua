local crazytankMineVo = class("crazytankMineVo")

function crazytankMineVo:updateSpecialData(data)

	-- dump(data, "crazytankMineVo data ====> ")
	
	if data.attr and next(data.attr) then --挖矿数据
		if data.attr.map then --map 地图
			self.map = data.attr.map
		end
		if data.attr.gj then --gj 最近领取镐头时间
			self.gj = data.attr.gj
		end
		if data.attr.s then --s 深度线
			self.s = data.attr.s
		end		
		if data.attr.g then --g  金币购买镐头 每日清空
			self.g = data.attr.g
		end

		if data.attr.lb then --礼包
			self.lb = data.attr.lb
		end
		if data.attr.r then --已录取奖励的深度
			self.r = data.attr.r
		end
		
	end

	if data.info then
		if data.info.bf then
			self.bf = data.info.bf 
		end
		self.studyData = data.info
	end

	if data.props then
		self.props = data.props
	end
	
end



return crazytankMineVo
