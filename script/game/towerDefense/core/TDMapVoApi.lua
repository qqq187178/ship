TDMapVoApi={
	cellTb=nil,
	effLayer=nil,
	mapCellNode=nil,
	mapMainNode=nil,
	mapEffNode=nil,
	mapTowerNode=nil,
}

-- 获取地图所有的格子数据
function TDMapVoApi:getMapCell()
	return self.cellTb
end

function TDMapVoApi:setMapCell(cellTb)
	self.cellTb=cellTb
end

function TDMapVoApi:getPathTb()
	local scTb=TDMapSceneVoApi:getStartCellTb()
	local pathCellTb={}
	for k,v in pairs(scTb) do
		local path=TDCellVoApi:getPathVoTb(v)
		v:setPathTb(path)
		table.insert(pathCellTb, path)
	end
	return pathCellTb
end

-- 优化层-最底层，比如格子，路线
function TDMapVoApi:setMapCellNode(node)
	self.mapCellNode=node
end

function TDMapVoApi:getMapCellNode()
	return self.mapCellNode
end

-- 主要层，基本都放在了这里，未用优化(需要多个plist，优化会有层级问题)
function TDMapVoApi:setMapMainNode(node)
	self.mapMainNode=node
end

function TDMapVoApi:getMapMainNode()
	return self.mapMainNode
end

-- 优化层-塔层，塔,塔升级效果和血条等
function TDMapVoApi:setMapTowerNode(node)
	self.mapTowerNode=node
end

function TDMapVoApi:getMapTowerNode()
	return self.mapTowerNode
end

-- 最上层，放些永远置顶的特效啥的
function TDMapVoApi:setMapEffNode(node)
	self.mapEffNode=node
end

function TDMapVoApi:getMapEffNode()
	return self.mapEffNode
end

-- 检查塔是否可以升级
function TDMapVoApi:towerCanLevelUp()
	local mapLayer=TDMapVoApi:getMapMainNode()
	local towerTb=TDMapSceneVoApi:getTdspTb()
	local cMaxLv=TDMapSceneVoApi:getCurChapterCfg().cMaxLv
	local mapResNum=TDMapSceneVoApi:getResNum()
	for k,v in pairs(towerTb) do
		local maxLv=cMaxLv[v.vo.type] or 1
		if v.vo.lv<maxLv and mapResNum>=v.vo.lvUpNeedRes then
			v:showlevelUpEff()
		else
			v:hidelevelUpEff()
		end
	end
end


function TDMapVoApi:dispose()
	self.cellTb=nil
	self.effLayer=nil
	self.mapCellNode=nil
	self.mapMainNode=nil
	self.mapEffNode=nil
	self.mapTowerNode=nil
end

