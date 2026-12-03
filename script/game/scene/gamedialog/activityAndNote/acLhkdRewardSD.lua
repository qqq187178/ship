-- 联合对抗 连胜奖励展示
acLhkdRewardSD=newSmallDialog:new()

function acLhkdRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.memberData = {}

	return nc
end

function acLhkdRewardSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    
    self.rData = self:getRData(self.dataTb.rCfg)
    -- {layerNum = layerNum, titleStr = titleStr, width = width, height = height, dataTb={tabArr=tabArr, isWinAll=isWinAll, botDesc=botDesc, rCfg=rCfgData, bgPic=bgPic, bgRect=bgRect, cellH=cellH, closePic=closePic, titleY=titleY}}

    -- 背景图
    if self.dataTb.bgPic and self.dataTb.bgRect then
        G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight), self.dataTb.bgPic, self.dataTb.bgRect, CCSizeMake(self.dialogWidth, self.dialogHeight), {anchorCcp=ccp(0.5, 1), childNum=0})
    end
    -- 关闭按钮
    if self.dataTb.closePic then
        if self.closeBtn then
            self.closeBtn:setVisible(false)
        end
        if self.closeBtnItem then
            self.closeBtnItem:setEnabled(false)
        end
    
        local function close()
            PlayEffect(audioCfg.mouseClick)
            self:closeNew()
        end
    
        local btnClose, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-15,self.dialogHeight-10), "", "ac_lhdk_closeBtn.png", "ac_lhdk_closeBtn.png", close, {anchorCcp=ccp(1, 1), childNum=2, touchNum=10})
        self.closeBtnItem = btnClose
        self.closeBtn = btnMenu
    end

    if self.dataTb.titleY and self.titleLb then
        self.titleLb:setPosition(self.dialogWidth/2, self.dataTb.titleY)
    end

    -- 底下的一行描述
    self.descH = 0
    if self.dataTb.botDesc and self.dataTb.botDesc ~= "" then
        local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.bgSize.width/2, 20), self.dataTb.botDesc, G_getLS(20,16), self.bgSize.width-20, {anchorCcp=ccp(0.5, 0), childNum=1, lbType="center", fColor=ccc3(227, 139, 105)})
        self.descH = G_getH(botDescLb) + 40
    end

    self:initRInfo()
end

function acLhkdRewardSD:getRData(rCfg)
    local rtb = {}
    for k, v in pairs(rCfg) do
        table.insert(rtb, v)
    end

    local function sortFun(a,b)
		return a.winNums<b.winNums
	end
	table.sort(rtb, sortFun)

    return rtb
end

function acLhkdRewardSD:initRInfo()
    local tvW = self.bgSize.width
    local tvY = self.descH
    local cellH = self.dataTb.cellH
    local iconNum = 4
    local tvH = self.bgSize.height - 55 - tvY

    local rBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvY), "ac_lhdk_darkBg.png", CCRect(15, 15, 1, 1), CCSizeMake(524, tvH), {anchorCcp=ccp(0.5, 0), childNum=1})

    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return math.ceil(SizeOfTable(self.rData)/4)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local iconW = 100
            local iconInterval = 20
            local iconBeginX = (tvW - iconW*iconNum - iconInterval*(iconNum-1))/2
            for i = 1, iconNum, 1 do
                local itemIdx = index*4 + i
                if self.rData[itemIdx] then
                    local rData = FormatItem(self.rData[itemIdx].r)[1]

                    local icon, iconScale = G_getItemIcon(rData, iconW, true, self.layerNum)
                    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
                    icon:setAnchorPoint(ccp(0, 0.5))
                    icon:setPosition(ccp(iconBeginX + (i - 1) * (iconW+iconInterval), cellH/2))
                    cell:addChild(icon)
                    if rData.type == "p" then
                        G_showPropDetail2(rData.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 6)
                    end
                    
                    local numLabel = GetTTFLabel("x"..FormatNumber(rData.num), 20/iconScale)
                    numLabel:setAnchorPoint(ccp(1, 0))
                    numLabel:setPosition(icon:getContentSize().width - 10, 5)
                    icon:addChild(numLabel, 1)


                    -- 连胜次数
                    if self.rData[itemIdx].winNums then
                        G_addWrapLb(icon, ccp(iconW/2/iconScale, -5), getlocal("ac_lhdk_lbWinContinue", {self.rData[itemIdx].winNums}), G_getLS(20,16)/iconScale, iconW+10, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", fColor=ccc3(34, 43, 61)})
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local tvSize=CCSizeMake(tvW, tvH)
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0, tvY)
    self.bgLayer:addChild(tv, 2)

end