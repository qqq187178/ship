alienWeaponVo={}
function alienWeaponVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function alienWeaponVo:initWithData(ID,param)
	self.id=ID			--异星武器的唯一ID

	self.lv=tonumber(param[1] or 0) 		--异星武器的当前等级,number

	self.sLv=tonumber(param[2] or 0) 			--异星武器的强化等级,number
end