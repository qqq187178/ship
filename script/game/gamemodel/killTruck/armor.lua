--弹药
local killTruckMath = G_requireLua("game/gamemodel/killTruck/killTruckMath")
local enemy = G_requireLua("game/gamemodel/killTruck/enemy")
local armor = class("armor", enemy)

function armor:ctor(kind, row, col)
	self.super.ctor(self, 2, kind, row, col)

	self.hp = 1 --弹药设定为1点血

	self:updateTex()
end

function armor:getPic()
	return string.format("acHhjs_AI%d.png", self.kind)
end


function armor:updateTex()
	self.sprite = CCSprite:createWithSpriteFrameName(self:getPic())
	self.sprite:setTag(self.kind)
end

--受到攻击
function armor:beAttacked(dmg, fromTank)
	self.super.beAttacked(self, fromTank)
	if dmg > self.hp then
		dmg = dmg - self.hp	
		self.hp = 0
	else
		self.hp = self.hp - dmg
		dmg = 0
	end
	if self.hp <= 0 then
		--弹药死亡后触发生成新的攻击坦克
		eventDispatcher:dispatchEvent("killtruck.refresh", {action = "born", kind = self.kind})

		--死亡
		self:die()

		return true, dmg
	end
	return false, dmg
end

function armor:moveForward()
	if not self.super.moveForward(self) then
		self:die()
	end
end

function armor:die()
	self.super.die(self)
end

return armor