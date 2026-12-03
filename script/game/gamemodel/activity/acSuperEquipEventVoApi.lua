acSuperEquipEventVoApi = {}

function acSuperEquipEventVoApi:getAcVo()
	return activityVoApi:getActivityVo("superEquipEvent")
end

function acSuperEquipEventVoApi:getAcCfg()
    local vo=self:getAcVo()
	return vo.reward
end

function acSuperEquipEventVoApi:getCfgById(id)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil then
		if acCfg[id] ~= nil then
			local award = {}
			if(acCfg[id].p)then
				award.p = acCfg[id].p
			end
			if(acCfg[id].u)then
				award.u = acCfg[id].u
			end
			return award
		end
	end
	return nil
end

function acSuperEquipEventVoApi:isDrawed(idx)
	if self:getIsDraw(idx)==1 then
		return true
	else
		return false
	end
end

function acSuperEquipEventVoApi:canDraw(idx)
	if self:getNumByIdx(idx) >= self:getTargetNumByIdx(idx) then
		return true
	else
		return false
	end
end

function acSuperEquipEventVoApi:canReward()
	local len = SizeOfTable(self:getAcCfg())
	for idx=1,len do
		if(self:canDraw(idx)==true and self:isDrawed(idx)==false)then
			return true
		end
	end
	return false
end

function acSuperEquipEventVoApi:getTargetNumByIdx(idx)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil then
		if acCfg[idx] ~= nil then
			return acCfg[idx].t.n
		end
	end
	return 0
end

function acSuperEquipEventVoApi:getTitleStrByIdx(idx)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil then
		if acCfg[idx] ~= nil then
			local quality = acCfg[idx].t.q
			local gsize = 25
		    if G_getCurChoseLanguage()=="en" then
		        gsize = 20
		    elseif G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="nl" or G_getCurChoseLanguage()=="fr" then
      			gsize = 16
		    end
			local lab = GetTTFLabel(getlocal("activity_superEquipEvent_color"..quality),gsize)
			local color = G_ColorWhite
			local str
			if(quality==1)then
				color=G_ColorWhite
			elseif(quality==2)then
				color=G_ColorEquipGreen
			elseif(quality==3)then
				color=G_ColorEquipBlue
			elseif(quality==4)then
				color=G_ColorEquipPurple
			elseif(quality==5)then
				color=G_ColorEquipOrange
			end
		    lab:setColor(color)
		    return lab
		end
	end
	return nil
end

function acSuperEquipEventVoApi:getQuality(idx)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil then
		if acCfg[idx] ~= nil then
			local quality = acCfg[idx].t.q
			return quality
		end
	end
	return 1
end

function acSuperEquipEventVoApi:getNumByIdx(idx)
	--[白 绿 蓝 紫 橙]
	local vo=self:getAcVo()
	local quality = self:getQuality(idx)
	if vo.sv and vo.sv[quality] then
		return vo.sv[quality]
	else
		return 0
	end
end

function acSuperEquipEventVoApi:getIsDraw(idx)
	--[白 绿 蓝 紫 橙]
	local vo=self:getAcVo()
	if vo.f and vo.f[idx] then
		return vo.f[idx]
	else
		return 0
	end
end
