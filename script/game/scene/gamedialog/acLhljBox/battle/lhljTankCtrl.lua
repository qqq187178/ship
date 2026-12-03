local lhljTankCtrl = class("lhljTankCtrl")

--"z11-21-46767-0-@-c",  第5位 是11的攻击特效 第6位是 21的攻击特效 如果没有 用@占位  如果有多个 用,连接
--攻击方的1号位 攻击了防守方的1号位 打了46767点血 防守方剩余0滴血 攻击方没触发攻击特效  防守方触发了 c 特效
function lhljTankCtrl:ctor()
	self.tankTb = {{}, {}}
end

function lhljTankCtrl:getInstance()
	if not self.instance then
		self.instance = lhljTankCtrl:create()
	end
	return self.instance
end

function lhljTankCtrl:createTank(tankId, hp, area, stationId, battleType, role)
	local Tank = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljBoxTank")
	self.tankTb[area][stationId] = Tank:create(tankId, hp, area, stationId, battleType, role)

	return self.tankTb[area][stationId]
end

function lhljTankCtrl:getTank(area, stationId)
	return self.tankTb[area][stationId]
end

function lhljTankCtrl:getAllTanks()
	return self.tankTb
end

return lhljTankCtrl