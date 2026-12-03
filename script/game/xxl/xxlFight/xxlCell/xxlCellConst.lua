-- xxlcell
XC_type_defTb={1,2,3,4,5}
XC_type_zdTb={101,102,103,104,105}
XC_type_hdTb={201,202,203,204,205}
XC_hNum=5 --几行
XC_lNum=7 --几列
XC_cellW=80
XC_time_xc_move=0.2 --消除时间

-- 根据行列获取id
function XC_getCellType(type)
	return "xxl_cell_type_"..type..".png"
end

-- 根据id获取行列
function XC_getHLById(id)
	local hNum=math.ceil(id/XC_lNum)
    local lNum=id%XC_lNum
    if lNum==0 then
    	lNum=XC_lNum
    end
    return hNum, lNum
end


function XC_getCellByPos(posTb)
	local allTb=xxlCellMag:ins():getCellTb()
	for k,v in pairs(allTb) do
		local isIn=v.vo.tRect:containsPoint(posTb)
		if isIn then
			return v
		end
	end
	return nil
end
