local killTruckMath = {
	kind = {1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048},
	kindMax = 9,
	row = 6,
	col = 5,
	gridSize = CCSize(G_is5x(110,118), G_is5x(116,82)), --格子大小
	gridSpace = CCPointMake(G_is5x(14,10), 34), --格子间距
	offset = CCPointMake(G_is5x(16,13), G_SH - G_is5x(738,655)), --坦克初始位置偏移量
	bornPos = ccp(G_SW * 0.5, 50),

	gridPosTb = { --敌人网格坐标
		[0] = {ccp(178, G_SH - 168),ccp(252, G_SH - 167),ccp(330, G_SH - 168),ccp(404, G_SH - 167),ccp(479, G_SH - 168)}, 
		[1] = {ccp(169, G_SH - 214),ccp(248, G_SH - 213),ccp(330, G_SH - 214),ccp(408, G_SH - 213),ccp(488, G_SH - 214)},
		[2] = {ccp(156, G_SH - 269),ccp(242, G_SH - 268),ccp(330, G_SH - 270),ccp(414, G_SH - 268),ccp(500, G_SH - 269)},
		[3] = {ccp(139, G_SH - 337),ccp(233, G_SH - 335),ccp(330, G_SH - 336),ccp(423, G_SH - 334),ccp(516, G_SH - 336)},
		[4] = {ccp(126, G_SH - 413),ccp(227, G_SH - 411),ccp(331, G_SH - 412),ccp(431, G_SH - 411),ccp(532, G_SH - 413)},
		[5] = {ccp(109, G_SH - 503),ccp(218, G_SH - 501),ccp(330, G_SH - 503),ccp(437, G_SH - 501),ccp(546, G_SH - 503)},
		[6] = {ccp(87, G_SH - 599),ccp(206, G_SH - 598),ccp(329, G_SH - 600),ccp(446, G_SH - 597),ccp(565, G_SH - 600)},
	},

	enemyPosOffset = { --因敌方单位模型体积的大小，坐标和网格的中心点有偏移
		{[0] = ccp(-1.5, 17.5), [1] = ccp(-1.5, 17.5), [2] = ccp(-1.5, 16.5), [3] = ccp(0.5, 26.5), [4] = ccp(-0.5, 17.5), [5] = ccp(1.5, 17.5), [6] = ccp(1.5, 19.5),},
		{[0] = ccp(38, 30.5), [1] = ccp(38, 30.5), [2] = ccp(46, 36.5), [3] = ccp(52, 43.5), [4] = ccp(54, 36.5), [5] = ccp(61.5, 36.5), [6] = ccp(67.5, 37.5),},
	},

	propType = {
	    ENEMY_TAKEEFFECT = 1, --敌方区域生效后，敌人静止两回合，不出生新的敌人或弹药
	    OWNSIDE_TAKEEFFECT = 2, --己方区域生效后，己方坦克所有伤害变为都变为当前坦克的最大伤害，生效一回合
	},

	tankPosOffset = {6, 9, 6.5, -1.5, 3.5, 3, -1, -9.5, 2, 0}, --坦克在格子里的坐标偏移量
}

--获取地方单位尺寸，即占几列
function killTruckMath:getEnemySize(kind)
	return kind
end

function killTruckMath:getTankDamage(kind)
	return self.kind[kind] or 1
end

function killTruckMath:getTankGridPos(row, col, kind)
    if row == 0 and col == 0 then
    	self.bornPos.y = G_is5x(80,50)
        return self.bornPos
    end
    local pos = ccp(self.offset.x + (2 * col - 1) * self.gridSize.width * 0.5 + (col - 1) * self.gridSpace.x, self.offset.y - (2 * row - 1) * self.gridSize.height * 0.5 - (row - 1) * self.gridSpace.y)
    if kind then
    	return ccp(pos.x, pos.y + (self.tankPosOffset[kind] or self.tankPosOffset[self.kindMax]))
    end
    return pos
end

--isOffset 是否加偏移量
function killTruckMath:getEnemyGridPos(row, col, kind, isOffset, tag)
	local pos = ccp(0, 0)
	if kind == 2 and tag == 1 then
		pos = ccp(self.gridPosTb[row][col].x + (self.gridPosTb[row][col + 1].x - self.gridPosTb[row][col].x) * 0.5, self.gridPosTb[row][col].y)
	else
		pos = self.gridPosTb[row][col]
	end
	if isOffset then
		pos = ccp(pos.x, pos.y + (tag == 1 and self.enemyPosOffset[kind][row].y or 15))
	end
	return pos
end

function killTruckMath:getBulletNum(kind)
	if kind <= 3 then
		return self.kind[kind]
	else
		return 4
	end
end

return killTruckMath