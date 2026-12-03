TDCellVoApi = {
    
}

-- 根据行列获取坐标点
function TDCellVoApi:getCellPos(hNum, lNum)
	local cellW=TDMapSceneVoApi:getCurMapData().mapGridW
	local cellH=TDMapSceneVoApi:getCurMapData().mapGridH
	-- local mapH=TDMapSceneVoApi:getCurMapData().mapH
	local pos=ccp(lNum*cellW-cellW*0.5, hNum*cellH+cellH*0.5)
	return pos
end

-- 根据行和列获取对应格子
function TDCellVoApi:getCellByHL(hNum, lNum)
	local allCellTb=TDMapVoApi:getMapCell()
	local id=self:getIdByHL(hNum, lNum)
	return allCellTb[id]
end

-- 根据行列获取id
function TDCellVoApi:getIdByHL(hNum, lNum)
	local totalLNum=TDMapSceneVoApi:getMapLNum()
    local id=(hNum-1)*totalLNum+lNum
    -- print("lll.....", hNum, lNum, totalLNum, id)
    return id
end

-- 根据id获取行列
function TDCellVoApi:getHLById(id)
	local totalLNum=TDMapSceneVoApi:getMapLNum()
	local hNum=math.ceil(id/totalLNum)
    local lNum=id%totalLNum
    if lNum==0 then
    	lNum=totalLNum
    end
    return hNum, lNum
end

function TDCellVoApi:getPathVoTb(cellSp)
	local pathCellTb={cellSp}

	-- 检查周围的下一个路块，九宫格式搜索
	-- 1 2 3
	-- 4 5 6
	-- 7 8 9
	local function checkRound(curCell)
		local hNum=curCell.vo.hNum
		local lNum=curCell.vo.lNum
		
		local cellTb={}
		local c1=self:getCellByHL(hNum+1, lNum-1)
		local c2=self:getCellByHL(hNum+1, lNum)
		local c3=self:getCellByHL(hNum+1, lNum+1)
		local c4=self:getCellByHL(hNum, lNum-1)
		local c6=self:getCellByHL(hNum, lNum+1)
		local c7=self:getCellByHL(hNum-1, lNum-1)
		local c8=self:getCellByHL(hNum-1, lNum)
		local c9=self:getCellByHL(hNum-1, lNum+1)
		-- 先找上下左右，防止直角的时候直接找斜方向的格子了
		cellTb={c2,c4,c8,c6, c1,c3,c7,c9}

		-- print("cur.......", curCell.vo.id, curCell.vo.type, curCell.vo.hNum, curCell.vo.lNum)
		for k,v in pairs(cellTb) do
			-- print("find.......", k, v.vo.id, v.vo.type, v.vo.hNum, v.vo.lNum)
			if v~=nil and curCell.vo.type==v.vo.type or curCell.vo.type==v.vo.type*10 or curCell.vo.type==v.vo.type/100 or v.vo.type==999 or v.vo.type==998 then
				-- print("next.......", preCell, preCell and preCell.vo.id~=v.vo.id)
				
				local isFind=false
				for k2,v2 in pairs(pathCellTb) do
					if v2.vo.id==v.vo.id then
						isFind=true
					end
				end

				-- 如果当前是998，查看是否有999，当998接999的时候，应该往999方向走
				if v.vo.type==998 then
					local has999=false
					for k2,v2 in pairs(cellTb) do
						if v2.vo.type==999 then
							return v2
						end
					end
				end

				if isFind==false then
					return v
				end
			end
		end
		return nil
	end

	local preCell=nil
	while true do
		local nextCell=checkRound(cellSp)
		if nextCell then
			table.insert(pathCellTb, nextCell)
			preCell=cellSp
			cellSp=nextCell
		else
			return pathCellTb
		end
	end
	return pathCellTb
end

-- 0是不可操作地块
-- 1是可建造地块
-- 2-9是路比如2， 起点是2*10 终点是2*100
function TDCellVoApi:getCellPic(type)
	if type==0 then
		return ""
	elseif type==1 then
		return "td_icon_bkg1.png"
	elseif (type>=2 and type<=9) or type==999 or type==998 then
		return ""--"td_cell.png"
	elseif type>=20 and type<=90 then
		return ""
	elseif type>=200 and type<=900 then
		return ""
	end
end
