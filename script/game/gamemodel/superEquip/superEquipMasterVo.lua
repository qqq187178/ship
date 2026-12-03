-- 超级装备大师的数据模型
superEquipMasterVo={}

function superEquipMasterVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function superEquipMasterVo:initWithData(mId,data)
	self.id = mId--装备大师唯一ID
	self.type = data[1]--装备大师配置id
	self.posTb = data[2] or {}--对应装配位上的装备{"e1","e2","e3","e4","e5"}  4、5号位就是装备大师进化增加的支援1、2号位
	self.addSavedTb = data[3] or {}--已保存的加成属性{dmg=0.1,maxhp=0.2}
	if data[4] then
		self.lastWashType = data[4][1] or nil
		self.lastWashTb = data[4][2] or {}--未保存的加成属性{x1,{dmg=0.1,maxhp=0.2}}  x1洗练类型
	end
	self.washStrong = data[5] or 0--最大洗练强度
	self.washTimes = data[6] or {} --各洗练保存结果总次数   
    self.upLvInfo = data[7] or {} -- 进化数据
    self.upTechInfo = data[8] or {} -- 进化特殊科技数据  
end

--单次训练
function superEquipMasterVo:updateLastWashTb(washType,washData)
	if washType and washData then
		self.lastWashType = washType
		self.lastWashTb = washData
	end
end

--是否出征
function superEquipMasterVo:checkIfBattled()
	if superEquipVoApi:getBattleNumById(self.id) > 0 then
		return true
	end
	return false
end

--是否洗练过
function superEquipMasterVo:checkIfWashed()
	if self.washTimes then
		for k,v in pairs(self.washTimes) do
			if v and v > 0 then
				return true
			end
		end
	end
	return false
end

--位置装备的颜色集合（显示颜色小图标用）
function superEquipMasterVo:getPosEquipColorTb()
    return superEquipVoApi:getMasterPosEquipColorTbByPosTb(self.posTb)
end

function superEquipMasterVo:getWashStrong()
    return superEquipVoApi:getSEMasterStrongByAtt(self.addSavedTb)
end

function superEquipMasterVo:getMaxWashStrong()
    return self.washStrong
end

function superEquipMasterVo:getWashStrongNotSaved()
    return superEquipVoApi:getSEMasterStrongByAtt(self.lastWashTb)
end


function superEquipMasterVo:getBaseStrong()
    return superEquipVoApi:getSEMasterBaseStrong(self.type)
end

function superEquipMasterVo:getSEMasterStrong()
    return superEquipVoApi:getSEMasterStrongByMasterData(self.type,self.posTb,self.addSavedTb,self.washStrong,self.id)
end


function superEquipMasterVo:getAttValueByType(attType)
    return superEquipVoApi:getMasterAttValue(attType,self.type,self.posTb,self.addSavedTb,self.washStrong,self.id)
end


function superEquipMasterVo:getAttValueTb()
    local attCfg = superEquipVoApi:getSEMasterAttributeType()
    local attTb = {}
    for k,v in pairs(attCfg) do
        local value = self:getAttValueByType(v)
        attTb[v] = value
    end
    return attTb
end

function superEquipMasterVo:getSkillTb()
    return superEquipVoApi:getSEMasterSkillsByPosTb(self.posTb)
end

function superEquipMasterVo:getName()
    return getlocal("superEquip_name_"..self.type)
end

function superEquipMasterVo:getIconPic()
    local unlockIndex = superEquipVoApi:getMasterSUnlockIndex(self.washStrong)
    if unlockIndex > 0 then
        return "superEquip_icon_"..self.type.."_"..unlockIndex..".png"
    end
    return "superEquip_icon_"..self.type..".png"
end

function superEquipMasterVo:getIconWithBg()
    local colorTb = self:getPosEquipColorTb()
    return superEquipVoApi:getMasterIconWithBg(self.type,self:getSEMasterStrong(),self.washStrong,colorTb)
end

--是否有一个提高的未保存的属性
function superEquipMasterVo:checkIfOneAttUp()
    if self.lastWashTb then
        for k,v in pairs(self.lastWashTb) do
            if self.addSavedTb[k] == nil or (self.addSavedTb[k] < v) then
                return true
            end
        end
    end
    return false
end

-- 获取洗练属性(自动洗练显示用)
function superEquipMasterVo:getSuccinct()
    --{hp,dmg,accuracy,evade,crit,anticrit}
    return {self.addSavedTb.hp or 0,
            self.addSavedTb.dmg or 0,
            self.addSavedTb.accuracy or 0,
            self.addSavedTb.evade or 0,
            self.addSavedTb.crit or 0,
            self.addSavedTb.anticrit or 0
        }
end

function superEquipMasterVo:getUpLv(upIdx)
    local bRet = 0
    if self.upLvInfo and self.upLvInfo[upIdx] then
        bRet = self.upLvInfo[upIdx]
    end
    return bRet
end

function superEquipMasterVo:getUpTechInfo()
    return self.upTechInfo
end

