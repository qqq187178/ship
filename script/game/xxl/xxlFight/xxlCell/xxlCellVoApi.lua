xxlCellVoApi={}

function xxlCellVoApi:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

-- 获取左侧格子
function xxlCellVoApi:getCellLeft(lNum, id, allTb)
	local leftCell=nil
    if lNum>1 then
    	leftCell=allTb[id-1]
    end
    return leftCell
end

-- 获取右侧格子
function xxlCellVoApi:getCellRight(lNum, id, allTb)
	local leftCell=nil
    if lNum<XC_lNum then
    	leftCell=allTb[id+1]
    end
    return leftCell
end

-- 获取上侧格子
function xxlCellVoApi:getCellUp(hNum, id, allTb)
	local downCell=nil
    if hNum<XC_hNum then
    	downCell=allTb[id+XC_lNum]
    end
    return downCell
end

-- 获取下侧格子
function xxlCellVoApi:getCellDown(hNum, id, allTb)
	local downCell=nil
    if hNum>1 then
    	downCell=allTb[id-XC_lNum]
    end
    return downCell
end

-- 一切的开始，检查移动的消除块
function xxlCellVoApi:checkMove(oldPos, touch)
    local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
    local moveDisPos=ccpSub(curPos,oldPos)
    local dx=moveDisPos.x
    local dy=moveDisPos.y
    local dis=dy
    local curCell=nil
    local exCell=nil
    local isUpOrDown=true
    -- 判断移动方向
    if math.abs(dx)>math.abs(dy) then
        dis=dx
        isUpOrDown=false
    end
    -- 移动距离超过半个格子才算移动
    if math.abs(dis)>XC_cellW*0.5 then
        curCell=XC_getCellByPos(oldPos)
        if curCell then
            if isUpOrDown==true then
                if dis>0 then
                    exCell=curCell.vo.upCell
                else
                    exCell=curCell.vo.downCell
                end
            else
                if dis>0 then
                    exCell=curCell.vo.rightCell
                else
                    exCell=curCell.vo.leftCell
                end
            end
        else
            print("error...nofind..cell")
        end

        -- print("cur..",curCell,"other..",exCell)
        if curCell and exCell then
            self:setMoveState("moving")
            self:moveStart(curCell, exCell)
        else
            self:setMoveState("waitBegan")
        end
    end
end

function xxlCellVoApi:setMoveState(state)
	xxlCellMag:ins().touchState=state
end

function xxlCellVoApi:exOver()
	if self:isMapDie()==true then
		print("......isMapDie.......")
		local curChapter=xxlMag:ins():getCurChapter()
        local chapterCfg=sxrpgCfg.checkpointList[curChapter+1]
		xxlCellMag:ins():resetMap(chapterCfg.colorRate)
	end
	-- 消除结束，可以操作了
	self:setMoveState("waitBegan")
end

-- 移动两个格子
function xxlCellVoApi:moveStart(curCell, exCell)
    local function callFun()
        -- 交换完成，检查是否可以消除
        self:getXcTb_ex(curCell, exCell)
    end
    -- 交换格子的图片及图片数据
    self:exCell(curCell, exCell, callFun)
end

-- 随机获取格子类型，避免生成地图的时候有可消除块
-- 判断左侧和下方两个方向如果有连续2个相同类型，随机的时候去掉这个类型(因为地图是从左从下开始生成的)
function xxlCellVoApi:getCellType(leftCell, downCell)
	local leftType=-1
	-- 如果左侧有两个格子
	if leftCell and leftCell.vo and leftCell.vo.leftCell then
		-- 如果左侧两个格子类型一样
		if leftCell.vo.type == leftCell.vo.leftCell.vo.type then 
			leftType=leftCell.vo.type
		end
	end

	local downType=-1
	-- 如果下方有两个格子
	if downCell and downCell.vo and downCell.vo.downCell then
		-- 如果下方两个格子类型一样
		if downCell.vo.type == downCell.vo.downCell.vo.type then 
			downType=downCell.vo.type
		end
	end

	local rtb={}
	local randomTb=xxlCellMag:ins():getGlTb()
	for k,v in pairs(randomTb) do
		if v~=leftType and v~=downType then
			table.insert(rtb, v)
		end
	end
	local randomType = rtb[math.random(1, #rtb)]
	return randomType
end

-- 交换格子的图片及图片数据
function xxlCellVoApi:exCell(curCell, exCell, callFun, isOnlyExData)
	if isOnlyExData==nil then
		XE_moveTo(curCell.cellSp, exCell.vo.posTb, XC_time_xc_move)
	    XE_moveTo(exCell.cellSp, curCell.vo.posTb, XC_time_xc_move, callFun)
	end
    local curCell_new=G_clone(curCell)
    local exCell_new=G_clone(exCell)
    local curId=curCell.vo.id
    local exId=exCell.vo.id
    local allTb=xxlCellMag:ins():getCellTb()

	allTb[curId].cellSp=exCell_new.cellSp
    allTb[curId].vo:setType(exCell_new.vo.type)
    allTb[curId].vo.pic=exCell_new.vo.pic
    allTb[curId]:excEff()

    allTb[exId].cellSp=curCell_new.cellSp
    allTb[exId].vo:setType(curCell_new.vo.type)
    allTb[exId].vo.pic=curCell_new.vo.pic
    allTb[curId]:excEff()
end

-- 获取跟此格子关联的所有可消除块id 
function xxlCellVoApi:getXcTbByCell(cell)
	-- ct=leftCell/downCell/rightCell/upCell
	-- 向某个方向查找相同的颜色块
	local function getOneCellTb(ct)
		local curType=cell.vo.type
		local leftCell=cell.vo[ct]
		local xcTb={}
		while (leftCell and leftCell.vo) do
			if (leftCell.vo.type%10)==(curType%10) then
				table.insert(xcTb, leftCell)
				leftCell=leftCell.vo[ct]
			else
				leftCell=nil
			end
		end
		return xcTb
	end
	local leftTb=getOneCellTb("leftCell")
	local rightTb=getOneCellTb("rightCell")
	local upTb=getOneCellTb("upCell")
	local downTb=getOneCellTb("downCell")

	local allXcTb={}
	table.insert(allXcTb, cell)
	-- 横向相连同色块
	if SizeOfTable(leftTb)+SizeOfTable(rightTb)>=2 then
		for k,v in pairs(leftTb) do
			table.insert(allXcTb, v)
		end
		for k,v in pairs(rightTb) do
			table.insert(allXcTb, v)
		end
	end
	-- 纵向相连同色块
	if SizeOfTable(upTb)+SizeOfTable(downTb)>=2 then
		for k,v in pairs(upTb) do
			table.insert(allXcTb, v)
		end
		for k,v in pairs(downTb) do
			table.insert(allXcTb, v)
		end
	end

	-- 3个以下不消除
	if #allXcTb<3 then
		allXcTb={}
	end

	return allXcTb
end

-- 是不是炸弹
function xxlCellVoApi:isZd(cellType)
	for k,v in pairs(XC_type_zdTb) do
		if v==cellType then
			return true
		end
	end
	return false
end

-- 获取炸弹的消除块
function xxlCellVoApi:getZdCell(cell)
	print("iszd....", cell.vo.id, self:isZd(cell.vo.type), cell.vo.type)
	if self:isZd(cell.vo.type)==false then
		return {}
	end
	local xcTb={}
	local function addFun(type)
		local cell=cell.vo[type]
		if cell then
			table.insert(xcTb, cell)
		end
	end
	addFun("leftCell")
	addFun("downCell")
	addFun("rightCell")
	addFun("upCell")

	return xcTb
end

-- 是不是核弹
function xxlCellVoApi:isHd(cellType)
	for k,v in pairs(XC_type_hdTb) do
		if v==cellType then
			return true
		end
	end
	return false
end

-- 获取核弹的消除块
function xxlCellVoApi:getHdCell(cell)
	print("ishd....", cell.vo.id, self:isHd(cell.vo.type), cell.vo.type)
	if self:isHd(cell.vo.type)==false then
		return {}
	end
	local xcTb={}
	-- 找出核弹消除的方块
	local allTb=xxlCellMag:ins():getCellTb()
	for k,v in pairs(allTb) do
		if (v.vo.type%10)==(cell.vo.type%10) then
			v.vo.zType=nil
			table.insert(xcTb, v)
		end
	end
	return xcTb
end

-- 获取地图上可以消除的块id，两个格子交换使用
function xxlCellVoApi:getXcTb_ex(curCell, exCell)
	local xcTb=self:getXcCellTb({curCell, exCell})
	-- 如果交换后两个格子有消除块形成
	if #xcTb>2 then
	   -- 回合开始
	   self:xcCellTb(xcTb)
	else
		local function callFun()
			self:exOver()
		end
	   self:exCell(curCell, exCell, callFun)
	end
end

-- 获取地图上可以消除的块id
function xxlCellVoApi:getXcCellTb(findTb)
	-- 设置特殊的格子
	local function setSpecialType(xcTb, maxTb)
		if xcTb==nil or maxTb[2]<4 then
			return
		end
		local curCell=xcTb[maxTb[1]]
		local maxNum=maxTb[2]

		if maxNum>4 then
			curCell.vo.zType=XC_type_hdTb[curCell.vo.type]
		elseif maxNum==4 then
			curCell.vo.zType=XC_type_zdTb[curCell.vo.type]
		end
	end

	local allTb=findTb or xxlCellMag:ins():getCellTb()
	local xcTb,idTb,maxTb=nil
	for k,v in pairs(allTb) do
		local maxTb = {1,1}
		xcTb,idTb,maxTb=self:getXcTb(v,xcTb,idTb,maxTb)

		setSpecialType(xcTb, maxTb)
	end

	print("..........start..........")
	if xcTb then
		local s1="第一波：。。。。。"
		for k,v in pairs(xcTb) do
			s1=s1..".."..v.vo.id
		end
		print(s1)
	end
	-- 查找所有消除块中的特殊模块造成的关联消除
	local xcTb2=xcTb
	while xcTb2 and #xcTb2>0 do
		for k,v in pairs(xcTb2) do
			local hdTb=self:getHdCell(v)
			xcTb,addTb1=self:addXcNoDouble(xcTb, hdTb)

			local zdTb=self:getZdCell(v)
			xcTb,addTb2=self:addXcNoDouble(xcTb, zdTb)

			print("sljfsljfs.....", #xcTb, #xcTb2)
			xcTb2=self:addXcNoDouble(addTb1, addTb2)
			print("a.....", #xcTb, #xcTb2)

			local s2="新增：。。。。。"
			for k,v in pairs(xcTb2) do
				s2=s2..".."..v.vo.id
			end
			print(s2)
		end
	end

	if xcTb then
		local s1="最终：。。。。。。"
		for k,v in pairs(xcTb) do
			s1=s1.."/.."..v.vo.id
		end
		print(s1)
	end
	return xcTb or {}
end

-- 添加cell并去重
function xxlCellVoApi:addXcNoDouble(tb1, tb2)
	local idTb={}
	local addTb={}
	for k,v in pairs(tb1) do
		idTb["a"..v.vo.id]=1
	end
	for k,v in pairs(tb2) do
		if idTb["a"..v.vo.id]==nil then
			table.insert(tb1, v)
			table.insert(addTb, v)
		end
	end
	return tb1,addTb
end

-- 获取关联的消除格子
function xxlCellVoApi:getXcTb(cell, xcTb, idTb, maxTb)
	-- 未形成消除块
	local cellTb=self:getXcTbByCell(cell)
	if #cellTb<1 then
		return xcTb, idTb, maxTb
	end

	-- 已经检查过
	local idTb=idTb or {}
	if idTb["a"..cell.vo.id]~=nil then
		return xcTb, idTb, maxTb
	end

	idTb["a"..cell.vo.id]=1
	local xcTb=xcTb or {}
	table.insert(xcTb, cell)
	local maxTb=maxTb or {1,1} --[xcTb索引， 最大值]

	-- 记录消除分值最大的
	if #cellTb>maxTb[2] then
		maxTb[1]=#xcTb
		maxTb[2]=#cellTb
	end

	for k,v in pairs(cellTb) do
		-- 此次查找消除的格子，清除之前的特殊合成，只找个积分最高的合成
		cell.vo.zType=nil
		if idTb["a"..v.vo.id]==nil then
			idTb["a"..v.vo.id]=1
			table.insert(xcTb, v)
			local midTb=self:getXcTbByCell(v)
			
			if #midTb>maxTb[2] then
				maxTb[1]=#xcTb
				maxTb[2]=#midTb
			end

			if #midTb>0 then
				self:getXcTb(v, xcTb, idTb, maxTb)
			end
		end
	end
	return xcTb, idTb, maxTb
end

-- 消除
function xxlCellVoApi:xcCellTb(xcTb)
	-- 将特殊生成块生成好，然后统计其他消除模块
	for k,v in pairs(xcTb) do
		print("make........", v.vo.id, v.vo.type, v.vo.zType)
		if v.vo.zType then
			v.vo.type=v.vo.zType
			v.vo.pic=XC_getCellType(v.vo.type)
			v:updateCellSp()
			v.vo.zType=nil
			v.vo.isHc=true
		end
	end

	-- 开始消除
	xxlFightSceneVoApi:startXc(xcTb)
end

-- 消除后，向上移动格子，填补空缺
function xxlCellVoApi:cellUp(xcTb)
	-- 排序下，从大到小，不然重置位置是反的
	for k,v in pairs(xcTb) do
		local function sortFun(a,b)
			if a and b then
				return a.vo.id>b.vo.id
			end
		end
		table.sort(xcTb, sortFun)
	end

	local s1="cellUp"
	for k,v in pairs(xcTb) do
		s1=s1.."/.."..v.vo.id..".."..v.vo.type
	end
	print(s1)

	local function findDown(cell)
		local downCell=cell.vo.downCell
		while (downCell) do
			-- 找到未消除的格子，进行图片交换
			if downCell.vo.isXc==false then
				print(cell.vo.id, "...find...", downCell.vo.id)
				local midCell=cell.cellSp
				local midType=cell.vo.type
				local midPic=cell.vo.pic

				cell.cellSp=downCell.cellSp
				cell.vo:setType(downCell.vo.type)
				cell.vo.pic=downCell.vo.pic

				downCell.cellSp=midCell
				downCell.vo:setType(midType)
				downCell.vo.pic=midPic

				downCell=nil
				findDown(cell.vo.downCell)
			else
				downCell=downCell.vo.downCell
			end
		end
	end

	local function xxt(type)
		print("ttt........", type)
		for k,v in pairs(xcTb) do
			print(v.vo.id, v.vo.type, v.vo.isXc)
		end
		print("..................")
		local allTb=xxlCellMag:ins():getCellTb()
		for k,v in pairs(allTb) do
			print(v.vo.id, v.vo.type, v.vo.isXc)
		end
	end

	xxt(1)
	-- 对所有已经消除的格子,随机生成已经消除格子的图片
	local addyTb={}--每列的起始位置
	local addIdTb={}--记下每列的id
	for k,v in pairs(xcTb) do
		print("isHc....", v.vo.id, v.vo.isHc, v.vo.type)
		if v.vo.isHc then
			v:updateCellSp()
			v.vo.isHc=nil
			v.vo.isXc=false
		else
			-- 重新生成消除块的图片，留作填充用
			v.vo:setType( xxlCellMag:ins():getGlTb()[math.random(1, 100)] )
			v.vo.pic=XC_getCellType(v.vo.type)
			v:updateCellSp()
			-- 把所有消除的格子按序列排到地图外
			local curAdd=addyTb[v.vo.lNum] or 1
			v.cellSp:setPosition(v.vo.sx, -curAdd*XC_cellW)
			addyTb[v.vo.lNum]=curAdd+1
			v.vo.isXc=true
			print("xc...", v.vo.id, v.vo.isXc)
		end
	end
	xxt(2)
	local allTb=xxlCellMag:ins():getCellTb()
	-- 让每列最上方消除块向下去找不空的，如果没有不动，如果有，拿到后让被剥夺继续参与寻找
	for i=1,XC_lNum do
		local topId=(XC_hNum-1)*XC_lNum+i
		print(i, "......find.....", topId)
		local cell=allTb[topId]
		while (cell) do
			print(cell.vo.id, cell.vo.isXc)
			if cell.vo.isXc==true then
				findDown(cell)
				cell=nil
			else
				cell=cell.vo.downCell
			end
		end
	end

	print("alll.up..")
	-- 所有格子向上移动归位
	for k,v in pairs(allTb) do
		print("move...", v.vo.id)
		v:moveCellToPos()
		print("move2...")
		v.vo.isXc=false
	end
	print("alll.up2..")
end

-- 获取格子对应的敌人
function xxlCellVoApi:getMonsterType(lNum)
	return sxrpgCfg.locList[lNum]
	-- if lNum==1 then
	-- 	return {1}
	-- elseif lNum==2 then
	-- 	return {2,1}
	-- elseif lNum==3 then
	-- 	return {2,3}
	-- elseif lNum==4 then
	-- 	return {3}
	-- elseif lNum==5 then
	-- 	return  {4,3}
	-- elseif lNum==6 then
	-- 	return {4,5}
	-- elseif lNum==7 then
	-- 	return {5}
	-- end
end

-- 检查是否是死局
function xxlCellVoApi:isMapDie()
	local maxX=XC_lNum
	local maxY=XC_hNum
	local allCellTb=xxlCellMag:ins():getCellTb()
	local allTypeTb={}
	for k,v in pairs(allCellTb) do
		if allTypeTb[v.vo.lNum]==nil then
			allTypeTb[v.vo.lNum]={}
		end
		allTypeTb[v.vo.lNum][v.vo.hNum]=v.vo:getType2()
	end

	-- G_dayin(allTypeTb)

	local function checkOne(type, tb)
		for k,v in pairs(tb) do
			local ix1=v[1][1]
			local iy1=v[1][2]
			local ix2=v[2][1]
			local iy2=v[2][2]
			local type1=allTypeTb[ix1] and allTypeTb[ix1][iy1]
			local type2=allTypeTb[ix2] and allTypeTb[ix2][iy2]
			if type==type1 and type==type2 then
				print("find....type..",type.."k..."..k, "ix1.."..ix1,"iy1.."..iy1,"ix2.."..ix2,"iy2.."..iy2)
				return true
			end
		end
	end
	local function check_top(type, x, y)
		print("...check_top")
		local tb={
			{{x-1,y+1},{x-2,y+1}},
			{{x+1,y+1},{x+2,y+1}},
			{{x-1,y+1},{x+1,y+1}},
			{{x,y+2},{x,y+3}}
		}
		return checkOne(type, tb)
	end
	local function check_bottom(type, x, y)
		print("...check_bottom")
		local tb={
			{{x-1,y-1},{x-2,y-1}},
			{{x+1,y-1},{x+2,y-1}},
			{{x-1,y-1},{x+1,y-1}},
			{{x,y-2},{x,y-3}}
		}
		return checkOne(type, tb)
	end
	local function check_left(type, x, y)
		print("...check_left")
		local tb={
			{{x-1,y+1},{x-1,y+2}},
			{{x-1,y-1},{x-1,y-2}},
			{{x-1,y-1},{x-1,y+1}},
			{{x-2,y},{x-3,y}}
		}
		return checkOne(type, tb)
	end
	local function check_right(type, x, y)
		print("...check_right")
		local tb={
			{{x+1,y+1},{x+1,y+2}},
			{{x+1,y-1},{x+1,y-2}},
			{{x+1,y-1},{x+1,y+1}},
			{{x+2,y},{x+3,y}}
		}
		return checkOne(type, tb)
	end

	local function checkAll(x,y)
		check_top(x,y)
		check_bottom(x,y)
		check_left(x,y)
		check_right(x,y)
	end

	local isFind=false
	for i=1,maxX do
		for j=1,maxY do
			local type=allTypeTb[i][j]
			print(type,i,j,".....sd.....")
			isFind=check_top(type, i, j)
			if isFind==true then
				return false
			end
			isFind=check_bottom(type, i, j)
			if isFind==true then
				return false
			end
			isFind=check_left(type, i, j)
			if isFind==true then
				return false
			end
			isFind=check_right(type, i, j)
			if isFind==true then
				return false
			end
		end
	end
	print("isFind.......", false)
	return not isFind
end