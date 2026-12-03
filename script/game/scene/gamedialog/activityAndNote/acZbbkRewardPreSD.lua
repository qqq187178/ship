-- 装扮宝库 宝库奖励预览弹板
acZbbkRewardPreSD=newSmallDialog:new()

function acZbbkRewardPreSD:new(treasureID, withoutBtn, poolData)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.withoutBtn = withoutBtn
    nc.treasureID = treasureID
    nc.poolData = poolData

	return nc
end

function acZbbkRewardPreSD:initContent()
    self.confirmCallFun = self.dataTb.confirmFun
    self.poolCfg = acZbbkVoApi:getTreasureCfg(self.treasureID)

    -- banner
    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-45),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0})
    
    local tvBgY = 20
    local topH = 50

    -- 描述
    local descStr = getlocal("ac_zbbk_lbBarDes")
    local topDescStr = getlocal("ac_zbbk_lbExploreDesc1")
    if self.poolCfg.treasureType ~= 1 then
        local getP = acZbbkVoApi:getShopPropInfo()
        local getNum = acZbbkVoApi:getAcCfg("giftcard")
        descStr = getlocal("ac_zbbk_lbExploreGet", {getP.name, getNum})

        local ownerName = ""
        local exploreNum = 0
        if self.poolData and self.poolData[2] then
            ownerName = self.poolData[2] 
        end
        if self.poolData and self.poolData[4] then
            exploreNum = self.poolData[4] 
        end
        topDescStr = getlocal("ac_zbbk_lbExploreDesc2", {ownerName, exploreNum})
    end

    local topDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-topH), topDescStr, G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=1})
    topH = topH + G_getH(topDescLb) + 10
    local botDescLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, tvBgY), descStr, G_getLS(20,18), self.dialogWidth-20, {anchorCcp=ccp(0.5, 0),lbType="center"})
    tvBgY = tvBgY + G_getH(botDescLb) + 5
    -- 大奖图标
    local iconW = 100
    local award = FormatItem(self.poolCfg.superR)[1]
    local icon, iconScale = G_getItemIcon(award, iconW, true, self.layerNum)
    icon:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
    icon:setAnchorPoint(ccp(0.5, 1))
    icon:setPosition(ccp(self.dialogWidth/2, self.dialogHeight-topH))
    self.bgLayer:addChild(icon, 1)

    if award.type == "p" then
        G_showPropDetail2(award.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 9)
    end
    
    -- local numLabel = GetTTFLabel("x"..FormatNumber(award.num), 20/iconScale)
    -- numLabel:setAnchorPoint(ccp(1, 0))
    -- numLabel:setPosition(iconW - 10, 5)
    -- icon:addChild(numLabel, 1)
    topH = topH + iconW + 10

    -- 展示宝库总览弹板 todo
    -- local function showAllPool()
    --     if G_checkClickEnable()==false then
    --         do
    --             return
    --         end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)

    --     local function changePoolCallFunc(poolSelectData)

    --     end
    --     acZbbkVoApi:showPoolListSD(self.layerNum+1, changePoolCallFunc, 1)
    -- end
    -- G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth-10, self.dialogHeight-80), "", "new_info_btn.png", "new_info_btn_down.png", showAllPool, {anchorCcp=ccp(1, 0.5), childNum=2})

    -- 按钮
    if self.withoutBtn == false then
        local function switchFunc()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if self.confirmCallFun then
                self.confirmCallFun(self.poolData)
            end
            self:close()
        end
        local btnSwitch = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, tvBgY), getlocal("ac_zbbk_btnSwitchPool"), "newUI_btn5.png", "newUI_btn5.png", switchFunc, {anchorCcp=ccp(0.5, 0), childNum=3, touchNum=8})
        tvBgY = tvBgY + G_getH(btnSwitch) + 5
    end

    -- tv背景
    local tvBgH = self.dialogHeight - topH - tvBgY
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvBgY), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-10, tvBgH), {anchorCcp=ccp(0.5, 0)} )
    
    -- 奖励标题
    local titleBkg = G_addSp(tvBg, ccp(G_getW(tvBg)*0.5, G_getH(tvBg)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5, 1)})
    local titleLb = G_addLb(titleBkg, getCenterPoint(titleBkg), getlocal("ac_zbbk_lbRewardTitle"), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})

    -- tv
    local showRCfg = acZbbkVoApi:getAcCfg(self.poolCfg.rPool)
    local rFormat = FormatItem(showRCfg, nil, true)
    self.showRData = {}
    for k, v in pairs(rFormat) do
        if v.isflash == 1 then
        else
            table.insert(self.showRData, v)
        end
    end
    self.tvW = G_getW(tvBg)
    local tvY = 5
    local tvH = G_getH(tvBg) - tvY - G_getH(titleBkg) - 10

    -- 奖励选择部分
	self.cellHeight = 110
    
    -- tableview
    local function callBack(...)
        return self:eventHandler1(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv1=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv1:setPosition(ccp(0, tvY))
    self.tv1:setMaxDisToBottomOrTop(80)
    self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    tvBg:addChild(self.tv1,1)

    
    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvBgY+tvBgH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvBgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

function acZbbkRewardPreSD:eventHandler1(handler,fn,idx,cel)
    local eachLineNum = 4
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.showRData)/eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconW = 80
        local iconInterval = 40
        local sx=G_getCenterSx(self.tvW, iconW, eachLineNum, iconInterval)

        for i = 1, eachLineNum, 1 do
            local itemIndex = idx*eachLineNum+i
            
            local rInfo = self.showRData[itemIndex]
            if rInfo then
                -- 奖励图标
                local icon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                icon:setAnchorPoint(ccp(0.5, 1))
                icon:setPosition(ccp(sx+(i-1)*(iconW+iconInterval), self.cellHeight))
                cell:addChild(icon, 1)

                if rInfo.type == "p" then
                    G_showPropDetail2(rInfo.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                end
                
                local numLabel = GetTTFLabel("x"..FormatNumber(rInfo.num), 20)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getPositionX() + iconW/2 - 5, icon:getPositionY() - iconW + 5)
                cell:addChild(numLabel, 2)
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

function acZbbkRewardPreSD:dispose()
    self.layerNum = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end