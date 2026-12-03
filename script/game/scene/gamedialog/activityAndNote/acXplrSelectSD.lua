-- 芯片录入 选择奖励弹板
acXplrSelectSD=newSmallDialog:new()

function acXplrSelectSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acXplrSelectSD:initContent()
    local confirmCallBack = self.dataTb.confirmFun
    self.selectItemIndex = self.dataTb.curIdx
    self.rNum = 5

    -- 确定选择按钮
    local btnY = 60
    local function btnFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

		if self.selectItemIndex ~= nil and self.selectItemIndex ~= 0 then
			if(confirmCallBack)then
				confirmCallBack(self.selectItemIndex)
			end

			self:close()
		else
			smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zzjx_lb6"),30)
		end
    end
    local selectBtn, selectMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("ac_zzft_lb_btnSelect"), "newUI_btn5.png", "newUI_btn5.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=8})

    -- 奖励背景
    self.bgY = 110
    self.bgH = self.dialogHeight - 50 - self.bgY
    -- G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.bgY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, self.bgH), {anchorCcp=ccp(0.5, 0), childNum=1})

    -- 奖励选择部分
	self.cellHight = 115
	self.itemWidth = 125
    
    self:refreshSelectContent()
    
    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.bgY+self.bgH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, self.bgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

function acXplrSelectSD:refreshSelectContent()
    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth-20, self.bgH - 30),nil)
    self.tv1:setPosition(ccp(10, self.bgY + 15))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.tv1,1)
end

function acXplrSelectSD:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(self.rNum/4)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local function selectFunc(a, b, tag)

			if tag == self.selectItemIndex then -- 取消选中
				self.selectItemIndex = nil
			else 
				self.selectItemIndex = tag
			end
			local recordPoint = self.tv1:getRecordPoint()
			self.tv1:reloadData()
			self.tv1:recoverToRecordPoint(recordPoint)
		end

		local midW1=0
		local sx=G_getCenterSx(self.dialogWidth, self.itemWidth, 4, midW1)
        local iconW = 90

		for i=1, 4 do
			local itemIndex = idx*4+i

            if itemIndex <= self.rNum then
                -- 图标
                local iconStr = mechaVoApi:getCpuPic(itemIndex)
				local posX = sx + (i-1)*(self.itemWidth + midW1) - 10
				local posY = self.cellHight-55

                local iconBg = G_addScale9Sp(cell, ccp(posX, posY), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(100,100), {anchorCcp=ccp(0.5,0.5), childNum=0} )

                local function showCoreInfo(a, b, tag)
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    mechaVoApi:showCpuCoreSD(self.layerNum+1,self,nil,tag)
                end
                local coreIcon = G_addSp(iconBg, getCenterPoint(iconBg), iconStr, {anchorCcp=ccp(0.5, 0.5), childNum=1, touchNum=3, layerNum=self.layerNum, callFun=showCoreInfo, tag=itemIndex})
                coreIcon:setScale(iconW/G_getW(coreIcon))

				-- 选择框
                local selX, selY = G_getW(iconBg), 0
				local selBg = G_addScale9Sp(iconBg, ccp(selX, selY), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {childNum=3, anchorCcp=ccp(1, 0), opacity=0, callFun=selectFunc, layerNum=self.layerNum, tag=itemIndex, touchNum=7} )
                G_addSp(selBg, getCenterPoint(selBg), "newUI_check_1.png", {anchorCcp=ccp(0.5, 0.5), childNum=0})
                if self.selectItemIndex == itemIndex then -- 选中的
					G_addSp(selBg, getCenterPoint(selBg), "newUI_check_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
                end
            end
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

function acXplrSelectSD:dispose()
    self.layerNum = nil
	self.cellHight = nil
    self.itemWidth = nil
	self.selectItemIndex = nil
	self.tv1 = nil

    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end