-- 万圣节狂欢奖励展示弹板
acWsjkhRewardSD=newSmallDialog:new()

function acWsjkhRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acWsjkhRewardSD:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    self.rewardData = self.dataTb.rInfo
    self:initRInfo()
end

function acWsjkhRewardSD:initRInfo()
    if self == nil then
        do return end
    end

    local tvW = self.bgSize.width
    local tvY = 20
    local cellH = 120
    local function tvCallBack(handler,fn,index,cel)
        if fn=="numberOfCellsInTableView" then
            return SizeOfTable(self.rewardData)
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(tvW,cellH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local bgH = cellH - 5
            local cellBg = G_addScale9Sp(cell, ccp(tvW/2, cellH), "newUI_bkg6.png", CCRect(15, 15, 1, 1), CCSizeMake(tvW-20, bgH), {anchorCcp=ccp(0.5, 1), childNum=1})

            local rInfo = self.rewardData[index + 1]
            local rd = rInfo.rd

            local titleBgStr = "newUI_taskTitleBg.png"
            local titleStr = rInfo.title

            -- 标题
            local titleBgSp = G_addSp(cellBg, ccp(0, G_getH(cellBg)), titleBgStr, {anchorCcp=ccp(0, 1), childNum=1})
            local titleLb = G_addWrapLb(titleBgSp, ccp(15, G_getH(titleBgSp)/2), titleStr, G_getLS(20,16), 490, {anchorCcp=ccp(0, 0.5), lbType="left"})

            -- 奖励
            local iconSize = 65
            local iconInterval = 7
            local iconBeginX = titleLb:getPositionX()
            local rewardIconY = 37
            for k, v in pairs(rd) do
                local iconX = iconBeginX + (k-1)*(iconSize + iconInterval)
                local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
                itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
                itemIcon:setAnchorPoint(ccp(0, 0.5))
                itemIcon:setPosition(ccp(iconX, rewardIconY))
                cellBg:addChild(itemIcon, 1)
    
                if v.type == "p" then
                    G_showPropDetail2(v.key,itemIcon,nil,nil,self.layerNum,88,-326,nil,-(self.layerNum-1)*20-4)
                end
    
                local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(itemIcon:getContentSize().width-5,5)
                itemIcon:addChild(numLb)
            end
            
            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded" then
        end
    end
    local tvSize=CCSizeMake(tvW, self.bgSize.height - 55 - tvY)
    local hd=LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tv:setMaxDisToBottomOrTop(100)
    tv:setPosition(0, tvY)
    self.bgLayer:addChild(tv, 1)

    -- 防止点穿
    local topTouchBlock = G_addScale9Sp(self.bgLayer, ccp(self.bgSize.width/2, self.dialogHeight-55), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(self.dialogWidth, 55), {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=4, layerNum=self.layerNum, opacity=0})
end