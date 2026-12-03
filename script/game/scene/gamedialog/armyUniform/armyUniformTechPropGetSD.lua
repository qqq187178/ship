-- 军装制作技术 获取道具途径的弹板
armyUniformTechPropGetSD=newSmallDialog:new()

function armyUniformTechPropGetSD:new(propInfo)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.propInfo=propInfo -- 需要获取的道具

	return nc
end

function armyUniformTechPropGetSD:initContent()
    self.getWayArr = self.dataTb.getWayArr -- 获取方式

    G_addSp(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=1})

    -- 顶上的道具展示
    local iconSize = 80
    local pIcon = G_getItemIcon(self.propInfo[1], iconSize, true, self.layerNum) -- 图标
    pIcon:setAnchorPoint(ccp(0, 1))
    pIcon:setPosition(ccp(30, self.dialogHeight-75))
    pIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(pIcon, 2)
    local pName = G_addWrapLb(self.bgLayer, ccp(pIcon:getPositionX()+iconSize+30, pIcon:getPositionY()), self.propInfo[1].name, G_getLS(20, 18), 380, {anchorCcp=ccp(0,1), lbType="left", childNum=2}) -- 名字

    local function getNumCallBack(numTb)
        local propNum = numTb[1]
        if propNum and propNum>=0 then
            G_addLb(self.bgLayer, ccp(pName:getPositionX(), pIcon:getPositionY()-iconSize), getlocal("ac_qgjz_lb1", {FormatNumber(propNum)}), G_getLS(20, 18), {anchorCcp=ccp(0, 0), childNum=2}) -- 拥有数量
        end
    end
    G_getModuleNumByItemId(self.propInfo,getNumCallBack)

    self.wayCfg = {
        active={titleDesc=getlocal("activity"), desc=getlocal("auProduct_propGetDesc_active")},
        worldmap={titleDesc=getlocal("allianceDomain_collect"), desc=getlocal("auProduct_propGetDesc_worldmap")},
    }

    self.cellHeight = 125

    local tvY = 30
    local tvH = self.dialogHeight - 190 - tvY
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,2)
end

-- 跳转
function armyUniformTechPropGetSD:jumpFunc(wayKey)
    if wayKey == "active" then
        G_goToDialog("xf",self.layerNum+1,true)
    elseif wayKey == "worldmap" then
        G_goToDialog("pp",self.layerNum+1,true)
    end
    self:close()
end

function armyUniformTechPropGetSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.getWayArr)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local bgY = self.cellHeight
        local key = self.getWayArr[idx+1]
        local wayInfo = self.wayCfg[key]

        -- 背景
        local function jumpCall()
            if G_checkClickEnable()==false then
				do return end
			else
				base.setWaitTime=G_getCurDeviceMillTime()
			end
			PlayEffect(audioCfg.mouseClick)

            self:jumpFunc(key)
        end
        local cellBg = G_addSp(cell, ccp(self.dialogWidth/2, self.cellHeight), "newUI_bkg19.png", {anchorCcp=ccp(0.5, 1), childNum=1})

        -- 前往图标
        local btnJump = G_addBtn(cellBg, self.layerNum, ccp(G_getW(cellBg)-15, G_getH(cellBg)-25), "", "newUI_goto.png", "newUI_goto.png", jumpCall, {anchorCcp=ccp(1, 0.5), childNum=1})
        
        local descX = 15
        -- 标题
        G_addLb(cellBg, ccp(descX, G_getH(cellBg)-25), wayInfo.titleDesc, G_getLS(22, 20), {anchorCcp=ccp(0, 0.5), childNum=2})

        -- 描述
        local descLb = G_addWrapLb(cellBg, ccp(descX, G_getH(cellBg)-50), wayInfo.desc, G_getLS(20,18), G_getW(cellBg)-descX*2, {anchorCcp=ccp(0,1), lbType="left", childNum=2})

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end