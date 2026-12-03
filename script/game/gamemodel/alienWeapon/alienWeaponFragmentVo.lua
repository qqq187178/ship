alienWeaponFragmentVo={}--异星武器碎片
function alienWeaponFragmentVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function alienWeaponFragmentVo:initWithData(ID,num)
	self.id=ID 		--碎片的ID，因为碎片是必然堆叠，不会有重复ID，所以ID就是配置文件中的ID
	self.num=tonumber(num) 		--碎片的数目
end