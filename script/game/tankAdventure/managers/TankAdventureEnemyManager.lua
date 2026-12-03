TankAdventureEnemyManager = {
	enemyList = {},
	enemyPool = {},
}

function TankAdventureEnemyManager:createEnemy(id)
	
end

function TankAdventureEnemyManager:delEnemy(id)
	
end

function TankAdventureEnemyManager:putToPool(enemy)
	if not self.enemyPool[enemy.id] then
		self.enemyPool[enemy.id] = {}
	end
	table.insert(self.enemyPool[enemy.id], enemy)
end

function TankAdventureEnemyManager:getFromPool(id)
	
end

function TankAdventureEnemyManager:clear()
	for ek, eobj in pairs(self.enemyList) do
		if eobj and eobj.destroy and type(eobj.destoy) == "function" then
			eobj:destoy()
		end
	end
	for eid, elist in pairs(self.enemyPool) do
		for ek, eobj in pairs(elist) do
			if eobj and eobj.destroy and type(eobj.destoy) == "function" then
				eobj:destoy()
			end	
		end
	end
	self.enemyList = {}
	self.enemyPool = {}
end

