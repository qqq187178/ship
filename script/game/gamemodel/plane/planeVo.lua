planeVo={}

function planeVo:new(cfg)
	local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.cfg=cfg
	return nc
end

function planeVo:initWithData(pData,idx)
	self.pid=pData[1] --飞机id
	self.aSkillTb=pData[2] or {}
	self.pSkillTb=pData[3] or {}
	self.idx=idx
end

function planeVo:addSkill(idx,sid,activeFlag)
	local skills=self:getSkills(activeFlag)
	skills[idx]=sid
end

function planeVo:replaceSkill(idx,sid,activeFlag)
	local skills=self:getSkills(activeFlag)
	skills[idx]=sid
end

function planeVo:removeSkill(idx,sid,activeFlag)
	local skills=self:getSkills(activeFlag)
	skills[idx]=0
end

function planeVo:getSkills(activeFlag)
	if activeFlag and activeFlag==true then
		return self.aSkillTb
	end
	return self.pSkillTb
end

function planeVo:isSkillSlotEquiped(pos,activeFlag)
	local skills=self:getSkills(activeFlag)
	local sid=skills[pos]
	-- print("pos,sid---------->",pos,sid)
	if sid and tonumber(sid)~=0 then
		return true,sid
	end
	return false,sid
end

function planeVo:getName()
	return getlocal("plane_name_"..self.pid)
end

function planeVo:getDesc()
	local restrainQueCfg = self.cfg.restrainQue[planeVoApi:getPlaneLevel()] or 0
	local restrainQue=(restrainQueCfg*100).."%%"
	return getlocal("plane_desc_"..self.pid,{restrainQue})
end

function planeVo:getPic()
	return "plane_icon_"..self.pid..".png"
end

function planeVo:getASkills()
	return self.aSkillTb
end

function planeVo:getPSkills()
	return self.pSkillTb
end

--noSkill 是否包含技能 noZjgx 是否包含战机革新技能强度
function planeVo:getStrength(noSkill, noZjgx)
	local value=0
	if self.cfg then
		value=self.cfg.strength[planeVoApi:getPlaneLevel()] or 0
	end
	if noSkill==true then
	else
		local aSkills=self.aSkillTb
		local pSkills=self.pSkillTb
		if aSkills then
			for m,sid in pairs(aSkills) do
				if sid and sid~=0 then
					local gcfg=planeGrowCfg.grow[sid]
					if gcfg and gcfg.skillStrength then
						value=value+gcfg.skillStrength
					end
				end
			end
		end
		if pSkills then
			for m,sid in pairs(pSkills) do
				if sid and sid~=0 then
					local gcfg=planeGrowCfg.grow[sid]
					if gcfg and gcfg.skillStrength then
						value=value+gcfg.skillStrength
					end
				end
			end
		end
	end
	if noZjgx == true then
	else
		-- 战机革新附加的强度值
		if planeZjgxVoApi and planeZjgxVoApi:isSkillTreeSystemOpen() == true then
			local strength = planeZjgxVoApi:getAddStrengthByPlaneId(self.pid)
			value=value+strength
		end
	end
	return value
end
