-- 奖励预览弹板
showRewardDialog4=newSmallDialog:new()

function showRewardDialog4:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function showRewardDialog4:disposeOther()

end

function showRewardDialog4:initContent()
    local beginY = self.dialogHeight - 55

    -- 一行描述
    if self.dataTb.topDesc then
        local topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, beginY), self.dataTb.topDesc, G_getLS(20,18), self.dialogWidth - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})

        beginY = beginY - G_getH(topDescLb) - 5
    end

    local rCfg = self.dataTb and self.dataTb.rCfg or {}
    if self.dataTb.noFormat == true then
        self.rInfo = rCfg
    else
        self.rInfo = FormatItem(rCfg, nil, true)
    end

    self.iconW = 100
    self.iconInterval = 20
    self.eachLineNum = self.dataTb.eachLineNum or 4
    -- tv
    self.cellHeight = 125
    local tvY = 20
    local tvH = beginY - tvY

    if self.dataTb.okFunc then
        tvY = 78
        tvH = beginY - tvY
        local function okBack()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            self.dataTb.okFunc()
            self:close()
        end
        local okBtn = G_addBtn(self.bgLayer, self.layerNum + 1,ccp(self.dialogWidth / 2,50),self.dataTb.okBtnStr, "newUI_btn5.png", "newUI_btn5.png", okBack,{touchNum = 10,anchorCcp=ccp(0.5,0.5)})
    end

    if self.dataTb.bottomDesc ~= nil then
        tvY = tvY + 60
        tvH = beginY - tvY
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.dialogWidth, tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    self.bgLayer:addChild(self.tv,3)

    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, tvH), {anchorCcp=ccp(0.5,0), childNum=2})

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, self.dialogHeight - 50), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

    if self.dataTb.bottomDesc ~= nil then
        G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 50), self.dataTb.bottomDesc, G_getLS(20,16), self.dialogWidth-50, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center", fColor=self.dataTb.bottomDescColor})
    end
end

function showRewardDialog4:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(#self.rInfo/self.eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.dialogWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            else
                return false
            end
        end

        local rIndex = idx+1

        -- 背景
        local iconY = self.cellHeight/2
        local iconBeginX = (self.dialogWidth-self.eachLineNum*self.iconW-(self.eachLineNum-1)*self.iconInterval)/2

        for i = 1, self.eachLineNum, 1 do
            local itemIndex = idx*self.eachLineNum + i
            if self.rInfo[itemIndex] then
                local iconX = iconBeginX + (i-1)*(self.iconW+self.iconInterval) + self.iconW/2
                -- 道具图标
                local showR = self.rInfo[itemIndex]
                local icon,iconScale = G_getItemIcon(showR,self.iconW,true,self.layerNum,checkTvScroll)
                icon:setTouchPriority(-(self.layerNum-1)*20-4)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(iconX, iconY)
                cell:addChild(icon, 1)

                if self.dataTb.showProNum then
                    local numLb=GetTTFLabel("x"..FormatNumber(showR.num),22/iconScale)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setTag(88)
                    numLb:setPosition(icon:getContentSize().width-5,5)
                    icon:addChild(numLb)
                end
    
                if showR.type=="p" then
                    G_showPropDetail2(showR.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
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