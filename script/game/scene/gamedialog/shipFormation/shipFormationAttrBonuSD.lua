shipFormationAttrBonuSD=newSmallDialog:new()

function shipFormationAttrBonuSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 536
    nc.dialogHeight = 644
    self.selectArr = {}
    self.selectIndex = nil
	return nc
end

function shipFormationAttrBonuSD:initOtherParams(params)
    self.gid = params.gid
end

function shipFormationAttrBonuSD:initContent()
    -- self.addTableViewForbidSp = true -- 增加屏蔽层
    -- self.tvForbidCfg = { {self.dialogHeight - 85, 20}, 5}
    local function tmpHandler(a,b,c,d,e)
        local a
    end
    self.dialogLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-100,true)
    self.dialogLayer:setBSwallowsTouches(false)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-100)

    local tableData,shipuse = shipFormationVoApi:getConsumeRewardList()
    self.tableData = tableData

    local cbg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth / 2,self.dialogHeight - 89), "ship_fm_sxjc_f.png", CCRect(45, 45, 1, 1), CCSizeMake(524, 535), {anchorCcp=ccp(0.5,1)})

    local str = getlocal("ship_formation_attr_tips",{self.tableData[1].rd.name,shipuse})
    local tips3 = G_addWrapLb(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight - 63),str,G_getLS(18,16),536 / 2, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    local tbg = G_addScale9Sp(self.bgLayer, ccp(6,G_getPy(tips3) - 20), "ship_fm_ljxhyq.png", CCRect(25, 15, 1, 1), CCSizeMake(524, 30), {anchorCcp=ccp(0,1)})
    local title1 = G_addWrapLb(tbg,ccp(47,G_getH(tbg) - 15),getlocal("ship_formation_ljxh_title"),G_getLS(18,16),536 / 2, {anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
    local title2 = G_addWrapLb(tbg,ccp(G_getW(tbg) / 2 + 10,G_getH(tbg) - 15),getlocal("ship_formation_jsxg_title"),G_getLS(18,16),536 / 2, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})


   
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(524,517),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv,1)
end

function shipFormationAttrBonuSD:eventHandler(handler,fn,idx,cel,touch,eve)
    local width = 524
    local height = 92
    local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(self.tableData)==nil)then
            return 0
        end
        return #self.tableData
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData = self.tableData[idx + 1]
        local checkPos = function()
        end
        if cellData then
            local item1 = G_addItem(cell,self.layerNum,ccp(87,45),70,cellData.rd,{callFun = checkPos,touchNum = 3,isShowNum = true,anchorCcp = ccp(0.5,0.5)})
            local title2 = G_addWrapLb(cell,ccp(G_getPx(item1) + G_getW(item1) / 2 + 50,height  / 2 ),cellData.desc,G_getLS(18,16),350, {fColor = cellData.color,anchorCcp=ccp(0,0.5), lbType="left", childNum=1})
            local line = G_addSp(cell,ccp(width / 2,1),"ship_fm_fgx.png",{anchorCcp=ccp(0.5,0.5)})
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
        local a
    end
end

function shipFormationAttrBonuSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end





