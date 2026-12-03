local TankCtrl = class("TankCtrl")

function TankCtrl:ctor()
	self.tankTb = {{}, {}}
end

function TankCtrl:getInstance()
	if not self.instance then
		self.instance = TankCtrl:create()
	end
	return self.instance
end

function TankCtrl:createTank(tankId, hp, area, stationId, battleType, role,airShipId)
	local Tank = G_requireLua("game/crazytank/tank/Tank")
	self.tankTb[area][stationId] = Tank:create(tankId, hp, area, stationId, battleType, role,airShipId)

	return self.tankTb[area][stationId]
end

function TankCtrl:getTank(area, stationId)
	return self.tankTb[area][stationId]
end

function TankCtrl:getAllTanks()
	return self.tankTb
end

return TankCtrl