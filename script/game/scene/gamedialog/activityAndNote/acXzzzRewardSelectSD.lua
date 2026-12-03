-- 旋转指针 选择奖励弹板
acXzzzRewardSelectSD=newSmallDialog:new()

function acXzzzRewardSelectSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acXzzzRewardSelectSD:initOtherParams(params)
    if params.acType then
        self.acType = params.acType
    end
end

function acXzzzRewardSelectSD:initContent()
    local confirmCallBack = self.dataTb.confirmFun
    self.selectItemIndex = self.dataTb.curIdx
    self.reward = self.dataTb.rTb -- 可选奖励配置
    self.noCloseBtn = self.dataTb.noCloseBtn
    if self.noCloseBtn then
        self.closeBtn:setVisible(false)
    end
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
    local okBtnStr = self.dataTb.okBtnStr or getlocal("ac_zzft_lb_btnSelect")
    local selectBtn, selectMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), okBtnStr, "newUI_btn5.png", "newUI_btn5.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=8})

    -- 奖励背景
    self.bgY = 110
    self.bgH = self.dialogHeight - 50 - self.bgY
     -- 标题
    if self.dataTb.tipsText then
	    local text = G_addWrapLb(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight - 70),self.dataTb.tipsText,22,self.dialogWidth,{anchorCcp = ccp(0.5,0.5), lbType = "center",lbTypeV = "center"})
        self.bgH = self.bgH - text:getContentSize().height  - 10
    end
    G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.bgY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, self.bgH), {anchorCcp=ccp(0.5, 0), childNum=1})

    -- 奖励选择部分
	self.cellHight = 165
	self.itemWidth = 125
    
    self:refreshSelectContent()
    
    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.bgY+self.bgH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, self.bgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

function acXzzzRewardSelectSD:refreshSelectContent()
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

function acXzzzRewardSelectSD:eventHandler1(handler,fn,idx,cel)
    local strSize2 = G_getLS(20,16)
    
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.reward)/4)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.dialogWidth - 20,self.cellHight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

		local function showInfo(a, b, tag)
            local function reloadTv()
                if tag == self.selectItemIndex then -- 取消选中
                    self.selectItemIndex = nil
                else 
                    self.selectItemIndex = tag
                end
                local recordPoint = self.tv1:getRecordPoint()
                self.tv1:reloadData()
                self.tv1:recoverToRecordPoint(recordPoint)
            end
            if self.acType == "yxzhq" then
                local costProp = self.reward[tag].itemInfo

                local function getNumCallBack(numTb)
                    local ownNum = numTb[1]
                    local eachCost = costProp.num
                    if ownNum < eachCost then
                        G_showTipsDialog(getlocal("ac_gpsj_lb8", {costProp.name}))
                        do return end
                    end

                    reloadTv()
                end
                G_getModuleNumByItemId({costProp},getNumCallBack)
            else
                reloadTv()
            end
		end

		local midW1=0
		local sx=G_getCenterSx(self.dialogWidth, self.itemWidth, 4, midW1)
        local iconW = 100

		for i=1, 4 do
			local itemIndex = idx*4+i

            if self.reward[itemIndex] then
                local reward = self.reward[itemIndex].itemInfo
                local rIdx = self.reward[itemIndex].index

				local posX = sx + (i-1)*(self.itemWidth + midW1) - 10
				local posY = self.cellHight-5-iconW/2
                
				-- 奖励
				local function itemClick()
				-- 	propInfoDialog:create(sceneGame,reward,self.layerNum+3,nil,nil,nil,nil,nil,nil,true)
				-- 	return false
				end

				local icon,iconScale = G_getItemIcon(reward,iconW,true,self.layerNum)
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition(posX, posY)
				cell:addChild(icon, 1)

                if reward.type == "p" then
					G_showPropDetail2(reward.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum-1)*20-4)
				end

				local numLabel = GetTTFLabel("x"..FormatNumber(reward.num), 20)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(posX+iconW/2-5, posY-iconW/2+5)
				cell:addChild(numLabel, 2)

                local function getNumCallFunc(numTb)
                    local ownNum = numTb[1]
                    local eachPrice = reward.num
                    numLabel:setColor(ownNum < eachPrice and G_ColorRed or G_ColorWhite)
                end
                if self.acType == "yxzhq" then
                    G_getModuleNumByItemId({reward},getNumCallFunc)
                end

                -- local itemNameLb = G_addWrapLb(cell, ccp(posX, posY - 70), reward.name, G_getLS(18,16), self.itemWidth-5, {anchorCcp=ccp(0.5, 0.5),lbType="center", childNum=1, fColor=G_ColorWhite})

				-- 选择框
				G_addScale9Sp(cell, ccp(posX, posY - 80), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(40, 40), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=showInfo, layerNum=self.layerNum, tag=rIdx, touchNum=7} )
                G_addSp(cell, ccp(posX, posY - 80), "newUI_check_1.png", {anchorCcp=ccp(0.5, 0.5)})
                if self.selectItemIndex == rIdx then -- 选中的
					G_addSp(cell, ccp(posX, posY - 80), "newUI_check_2.png", {anchorCcp=ccp(0.5, 0.5)})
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

function acXzzzRewardSelectSD:dispose()
    self.layerNum = nil
    self.reward= nil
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