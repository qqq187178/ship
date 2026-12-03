-- 海底蓝洞 当前已选择的buff
blueCaveOwnBuffSD=newSmallDialog:new()

function blueCaveOwnBuffSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function blueCaveOwnBuffSD:initContent()

    if G_isNull(self.closeBtnItem) == false then
        self.closeBtnItem:setPosition(self.dialogWidth - 35,self.dialogHeight - 30)
    end

    self.titleLb:setPositionY(self.dialogHeight - 30)

    G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-10), "newUI_line5.png", CCRect(0, 0, 21, 2), CCSizeMake(self.conW-45,3), {anchorCcp=ccp(0.5,0), childNum=3}) 
    
    local cellHeight = 220
    local floorList = blueCaveVoApi:getBuffFloorList()
    local buffList = blueCaveVoApi:getBuffData("bl")
    local selectIdxList = blueCaveVoApi:getBuffData("cl")
    local tvNum = #selectIdxList
    local rowNum = 3
    local posXTb = G_getIconSequencePosx(2, 160, self.conW/2, rowNum)
    local listTv = nil
    local iconScale = 0.75
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return tvNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(self.conW, cellHeight)
        elseif fn=="tableCellAtIndex" then

            local cell=CCTableViewCell:new()
            cell:autorelease()

            local cellIdx = idx + 1
            local descLb = G_addWrapLb(cell, ccp(self.conW/2, cellHeight-5), getlocal("blueCave_deep",{floorList[cellIdx]}), 20, 400,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=1})

            for i = 1, rowNum, 1 do
                local buffKey = buffList[cellIdx][i]
                if buffKey then
                    local buffIconSp = blueCaveVoApi:getBuffIconSp(buffKey)
                    buffIconSp:setPosition(posXTb[i], cellHeight-35)
                    buffIconSp:setAnchorPoint(ccp(0.5, 1))
                    buffIconSp:setScale(iconScale)
                    cell:addChild(buffIconSp, 1)
                    
                    local posTb = nil
                    if selectIdxList[cellIdx] == i then
                        posTb = blueCaveVoApi:getBuffRandPos(buffKey,cellIdx)
                    end
                    local descLb = G_addWrapLb(cell, ccp(G_getPx(buffIconSp), G_getPy(buffIconSp)-G_getH(buffIconSp)*iconScale-5), blueCaveVoApi:getBuffDescStr(buffKey,posTb), G_getLS(20,16), 150,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=1})

                    if selectIdxList[cellIdx] == i then
                        G_addSp(cell, ccp(G_getPx(buffIconSp)-G_getW(buffIconSp)*iconScale/2+10, G_getPy(buffIconSp)-G_getH(buffIconSp)*iconScale+13), "newUI_checkFlag_2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=1.1})
                        descLb:setColor(G_ColorEquipGreen)
                    end
                end
            end

            G_addScale9Sp(cell, ccp(self.conW/2,0), "newUI_line5.png", CCRect(0, 0, 21, 2), CCSizeMake(self.conW-45,3), {anchorCcp=ccp(0.5,0), childNum=3}) 
        
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.conW, self.conH-20),nil)
    listTv:setPosition(0, 5)
    listTv:setMaxDisToBottomOrTop(50)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:addChild(listTv,2)

    self.addTableViewForbidSp = true -- 增加屏蔽层
    self.tvForbidCfg = {{self.conH, 0}, 5}

    if tvNum < 1 then
        G_addWrapLb(self.contentBg, getCenterPoint(self.contentBg), getlocal("blueCave_buffNoSelect"), G_t4, 400,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=1})
    end
end