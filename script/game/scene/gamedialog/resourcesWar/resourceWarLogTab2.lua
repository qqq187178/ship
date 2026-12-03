resourceWarLogTab2=commonDialog:new()

function resourceWarLogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
	self.normalHeight=G_getLS(80,120)
	self.writeBtn=nil
	self.deleteBtn=nil
	self.unreadLabel=nil
	self.totalLabel=nil
	self.tvHeight=nil
	self.canClick=false
	self.mailClick=0
	
    self.bgLayer=nil
    self.layerNum=nil
	
    return nc
end

function resourceWarLogTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

--设置对话框里的tableView
function resourceWarLogTab2:initTableView()
	self.tvWidth=G_SW
	self.tvHeight=self.bgLayer:getContentSize().height-500

	-- top
	G_addSp(self.bgLayer, ccp(G_SW*0.5,G_SH-180), "resourceWar_titleBkg.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(self.bgLayer, ccp(G_SW*0.5,G_SH-180), getlocal("resourceWar_log_Lb4"), 20, {anchorCcp=ccp(0.5,0.5)})

	-- tv
	G_addSp(self.bgLayer, ccp(G_SW*0.5,self.tvHeight+25), "resourceWar_titleBkg.png", {anchorCcp=ccp(0.5,0.5)})
	G_addLb(self.bgLayer, ccp(G_SW*0.5,self.tvHeight+25), getlocal("resourceWar_log_Lb5"), 20, {anchorCcp=ccp(0.5,0.5)})

end

function resourceWarLogTab2:updateUI(reqData)
	self.reqData=reqData or {}
    self.reqLen=SizeOfTable(self.reqData)
    if self.tv==nil then
    	self:initTv()
    else
    	self.tv:reloadData()
    end
end

function resourceWarLogTab2:initTv()
	local sy=G_SH-260
	for i=1,3 do
		local cellVo,mapIdx=resourcesWarVoApi:getSelfTroopsVoTb(i)
		if cellVo then
			local vo=resourcesWarVoApi:getVo()
	        local cfg=resourcesWarVoApi:getVo():getTroopsInfoTb()[i][4]
	        local cellCfg=resourceFightCfg.cellList[vo.group][cfg[1]][cfg[2]]

	        local rd=FormatItem(cellCfg.reward)[1]
	        local isjcq=resourcesWarVoApi:isjcq()
	        local color=isjcq and G_ColorRed
	        local canDraw,drawNum=resourcesWarVoApi:getTroopsDrawTb(i)
	        rd.num=drawNum
	        G_addItem(self.bgLayer, self.layerNum, ccp(120, sy), 60, rd, {anchorCcp=ccp(0,0.5), touchNum=3})
	        G_addLb(self.bgLayer, ccp(220, sy), rd.name.." "..getlocal("ac_redbagback_lb3", {FormatNumber(rd.num), FormatNumber(cellCfg.maxStore)}), 20, {anchorCcp=ccp(0, 0.5), fColor=color})
	        sy=sy-66
	    end
	end

	local function callBack(...)
    	return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
 	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(10,5))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(self.normalHeight)
end


--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function resourceWarLogTab2:eventHandler(handler,fn,idx,cel)
	if fn=="numberOfCellsInTableView" then
		return 1
	elseif fn=="tableCellSizeForIndex" then
		local tmpSize
		tmpSize=CCSizeMake(self.tvWidth,self.normalHeight*self.reqLen)
		return  tmpSize
	elseif fn=="tableCellAtIndex" then
		local cell=CCTableViewCell:new()
		cell:autorelease()

		local reqTb={}
		for k,v in pairs(self.reqData) do
			table.insert(reqTb, G_Json.decode(v))
		end
		local function sortFun(a, b)
	        if a[6] and b[6] and tonumber(a[6])>tonumber(b[6]) then
	            return true
	        end
	    end
	    table.sort(reqTb, sortFun)

		
  		local cellH=self.normalHeight*self.reqLen
		local colorTb={G_ColorRed, G_ColorEquipGreen, G_ColorYellow, G_ColorEquipGreen}

		local ixs=0
		for k,v in pairs(reqTb) do
  			local sy=cellH-self.normalHeight*ixs
			ixs=ixs+1
  			-- 遍历写死转json，后端说这么写性能好?
			local timeStr=G_getDataTimeStr(tonumber(v[6]))
			local str="resourceWar_log_lbt"..v[1]
			local mapIdx=tonumber(v[2])
			local cellIdx=tonumber(v[3])
			local zlTime=tonumber(v[4]) --占领时间
			local sqTime=tonumber(v[5]) --上次收取时间
			local overTime=tonumber(v[6]) --最后收取时间
			local groupId=resourcesWarVoApi:getVo().group
			local cfg=resourceFightCfg.map[groupId][mapIdx][cellIdx]
			local mapCfg=resourceFightCfg.cellList[groupId][cfg[1]][cfg[2]]
			local hNum,lNum=resourcesWarVoApi:getCellIdByIdx(mapIdx, cellIdx)
			local resName=FormatItem(mapCfg.reward)[1].name

			local resNum=math.floor(tonumber(resourcesWarVoApi:getCurSyNum(zlTime, sqTime, overTime, mapIdx, cellIdx)))
			local descStr=getlocal(str,{mapIdx, hNum, lNum, resName.." ", FormatNumber(resNum)})

			local type=tonumber(v[1])
			if type==1 then
				local ldNum=v[9]==1 and math.floor(resNum*resourceFightCfg.serviceGrabRate) or math.floor(resNum*resourceFightCfg.grabRate)
				descStr=getlocal(str,{mapIdx, hNum, lNum, v[7], v[8], resName.." ", FormatNumber(ldNum), resName.." ", FormatNumber(resNum-ldNum)})
			elseif type==5 then
				local ldNum=v[9]==1 and math.floor(resNum*resourceFightCfg.serviceGrabRate) or math.floor(resNum*resourceFightCfg.grabRate)
				descStr=getlocal(str,{mapIdx, hNum, lNum, v[7], v[8], resName.." ", FormatNumber(ldNum), resName.." ", FormatNumber(resNum-ldNum)})
			elseif type==3 then
				if resNum==0 then
					descStr=getlocal("resourceWar_log_lbt33",{mapIdx, hNum, lNum, resName.." ", FormatNumber(resNum)})
				else
					descStr=getlocal(str,{mapIdx, hNum, lNum, resName.." ", FormatNumber(resNum)})
				end
			end
			local bkg=G_addScale9Sp(cell, ccp(0, sy), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, self.normalHeight-5), {anchorCcp=ccp(0,1)} )
			G_addLb(bkg, ccp(5, self.normalHeight*0.5), timeStr, 20, {anchorCcp=ccp(0,0.5), fColor=colorTb[v[1]]})
	    	G_addWrapLb(bkg, ccp(125, self.normalHeight*0.5), descStr, G_getLS(20,16), 500, {anchorCcp=ccp(0,0.5), fColor=colorTb[v[1]]})
	    end

		return cell
	elseif fn=="ccTouchBegan" then
		self.isMoved=false
		return true
	elseif fn=="ccTouchMoved" then
		self.isMoved=true
	elseif fn=="ccTouchEnded"  then

	end
end

function resourceWarLogTab2:refresh()
	if self~=nil then
		if self.tv~=nil then
			self.tv:reloadData()
		end
	end
end

function resourceWarLogTab2:dispose()
	self.mailClick=nil
	self.canClick=nil
	self.normalHeight=nil
	self.writeBtn=nil
	self.deleteBtn=nil
	self.unreadLabel=nil
	self.totalLabel=nil
	self.tvHeight=nil
	
    self.bgLayer=nil
    self.layerNum=nil

end






