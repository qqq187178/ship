-- 奖励预览弹板
acSlhtRewardSD=newSmallDialog:new()

function acSlhtRewardSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acSlhtRewardSD:disposeOther()

end

function acSlhtRewardSD:initContent()
    local beginY = self.dialogHeight - 55
    self.limitCfg = acSlhtVoApi:getAcCfg("rLimit")
    -- 大奖
    local topRBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, beginY), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, 220), {anchorCcp=ccp(0.5, 1), childNum=2})
    local titleBg_top = G_addSp(topRBg, ccp(G_getW(topRBg)/2, G_getH(topRBg)), "newUI_rankTitle3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=3})
    G_addWrapLb(titleBg_top, getCenterPoint(titleBg_top), getlocal("ac_slht_rTitle1"), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    -- 奖励展示
    local rTb = FormatItem(acSlhtVoApi:getAcCfg("cr"), nil, true)
    local iconInterval, iconW, iconY = 20, 80, 130
    local beginX_top = (G_getW(topRBg) - #rTb * (iconInterval + iconW) + iconInterval)/2 + iconW/2
    for k, v in pairs(rTb) do
        local icon = G_addItem(topRBg,self.layerNum,ccp(beginX_top+(k-1)*(iconInterval + iconW), iconY),iconW,v,{isShowNum=false,anchorCcp=ccp(0.5,0.5),childNum=3,touchNum=7})
        local rNumLb = G_addLb(topRBg, ccp(G_getPx(icon)+iconW/2-5, G_getPy(icon)-iconW/2+5), "x"..v.num, 18, {anchorCcp=ccp(1, 0), childNum=4})

        local rNum = acSlhtVoApi:getRewardGetNum(1)
        local numLb = G_addLb(topRBg, ccp(G_getPx(icon), 75), getlocal("ac_redbagback_lb3", {rNum, self.limitCfg[1]}), 18, {anchorCcp=ccp(0.5,0.5), childNum=1})
        numLb:setColor(rNum > 0 and G_ColorGreenNew or G_ColorRed)
    end

    -- 大奖描述
    G_addWrapLb(topRBg, ccp(G_getW(topRBg)/2, 30), getlocal("ac_slht_rDesc1"), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(227, 139, 105)})

    -- 奖励标题
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 100), "newUI_bkg6.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, 365), {anchorCcp=ccp(0.5,0), childNum=2})
    self.tvBg = tvBg
    local titleBg = G_addSp(tvBg, ccp(G_getW(tvBg)/2, G_getH(tvBg)), "newUI_rankTitle4.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=3})
    G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), getlocal("ac_slht_rTitle2"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    -- 其余奖励描述
    G_addWrapLb(tvBg, ccp(G_getW(tvBg)/2, 30), getlocal("ac_slht_rDesc2"), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=ccc3(227, 139, 105)})


    local rCfg = self.dataTb and self.dataTb.rCfg or {}
    if self.dataTb.noFormat == true then
        self.rInfo = rCfg
    else
        self.rInfo = FormatItem(rCfg, nil, true)
    end

    self.iconW = 80
    self.iconInterval = 20
    self.eachLineNum = 5
    -- tv
    local beginY = self.dialogHeight - 280
    self.cellHeight = 115
    local tvY = 60
    local tvH = 250

    if true then
        local function okBack()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            self:close()
        end
        local okBtn = G_addBtn(self.bgLayer, self.layerNum + 1,ccp(self.dialogWidth / 2,55),getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", okBack,{touchNum = 10,anchorCcp=ccp(0.5,0.5)})
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_getW(tvBg), tvH),nil)
    self.tv:setPosition(ccp(0, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    tvBg:addChild(self.tv,3)

    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, 170 + tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, 170), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
end

function acSlhtRewardSD:eventHandler(handler,fn,idx,cel)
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
        local iconY = 75
        local iconBeginX = (G_getW(self.tvBg)-self.eachLineNum*self.iconW-(self.eachLineNum-1)*self.iconInterval)/2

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

                local rNumLb = G_addLb(cell, ccp(G_getPx(icon)+self.iconW/2-5, G_getPy(icon)-self.iconW/2+5), "x"..showR.num, 18, {anchorCcp=ccp(1, 0), childNum=1})
    
                if showR.type=="p" then
                    G_showPropDetail2(showR.key,icon,nil,nil,self.layerNum,nil,-326,nil,-(self.layerNum-1)*20-5)
                end

                -- 剩余奖励数量
                local rNum = acSlhtVoApi:getRewardGetNum(itemIndex+1)

                if self.limitCfg[itemIndex+1] and self.limitCfg[itemIndex+1] ~= -1 then
                    local numLb = G_addLb(cell, ccp(G_getPx(icon), 17), getlocal("ac_redbagback_lb3", {rNum, self.limitCfg[itemIndex+1]}), 18, {anchorCcp=ccp(0.5,0.5), childNum=1})
                    numLb:setColor(rNum > 0 and G_ColorGreenNew or G_ColorRed)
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