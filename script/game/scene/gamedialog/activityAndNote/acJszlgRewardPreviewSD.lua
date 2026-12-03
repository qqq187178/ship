-- 军事展览馆 奖励预览
acJszlgRewardPreviewSD=newSmallDialog:new()

function acJszlgRewardPreviewSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.rewardTb={}

	return nc
end

function acJszlgRewardPreviewSD:initContent()
    if self.dataTb.descStr and self.dataTb.descStr ~= "" then
        G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight - 80), self.dataTb.descStr, G_getLS(20, 18), self.dialogWidth-30, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    end

    if self.dataTb.rewardCfg then
        self.rewardTb = FormatItem(self.dataTb.rewardCfg, nil, true)
    end

    self.btnStr = getlocal("confirm")
    if self.dataTb.btnStr then
        self.btnStr = self.dataTb.btnStr
    end

    self.btnEnabled = true
    if self.dataTb.btnEnabled ~= nil then
        self.btnEnabled = self.dataTb.btnEnabled
    end

    self:initRewardInfo()
end

function acJszlgRewardPreviewSD:initRewardInfo()
    local btnY = 55
    -- 背景
    local bgY = btnY*2
    local bgH = 150
    local blackBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, btnY*2), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, bgH), {anchorCcp=ccp(0.5, 0)} )
    
    local cellWidth,cellHeight = 125,110
    local cellNum = SizeOfTable(self.rewardTb)

    local rewardTv
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local rInfo = self.rewardTb[idx+1]

            local function checkTvScroll()
                if rewardTv and rewardTv:getScrollEnable()==true and rewardTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            local iconSp, iconScale = G_getItemIcon(rInfo,100,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,true,100,20,true,true)
            iconSp:setPosition(cellWidth/2,cellHeight/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(iconSp)

            if rInfo.type=="p" then
                G_showPropDetail2(rInfo.key,iconSp,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum - 1) * 20 - 4)
            end

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    rewardTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(blackBg:getContentSize().width-10,cellHeight),nil)
    rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    rewardTv:setAnchorPoint(ccp(0,0))
    rewardTv:setPosition(5,(G_getH(blackBg)-cellHeight)/2)
    rewardTv:setMaxDisToBottomOrTop(80)
    blackBg:addChild(rewardTv)

    -- 按钮
    local function btnFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:close()
    end
    local funcBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer)/2, btnY), self.btnStr, "newUI_btn5.png", "newUI_btn5.png", btnFunc, {anchorCcp=ccp(0.5,0.5)})
    funcBtn:setEnabled(self.btnEnabled)
end